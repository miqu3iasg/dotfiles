-- lua/modules/compile.lua

-- Emacs-like compile runner for this config. It runs a build command through
-- `sh -c` asynchronously. The result is reported as a progress message and every
-- parsed error goes to the quickfix list.
--
-- State is per working directory, so a new compile kills the previous one.
-- `setup()` must run once, and `init.lua` calls it at startup.
--
-- See: doc/modules.md
-- See: lua/config/autocmds.lua
-- See: :help quickfix

local M = {}

---@class CompileConfig
---@field open boolean Open the output split on every run (default: false).
---@field height integer Height of the output split, capped to half the screen (default: 25).
---@field max_lines integer Lines kept in the *compilation* buffer, oldest are dropped (default: 20000).
---@field keymaps boolean Register the keymaps (default: true).

---@type CompileConfig
M.config = {
	open = false,
	height = 25,
	max_lines = 20000,
	keymaps = true,
}

---@class CompileRun
---@field cwd string
---@field cmd string Expanded command line.
---@field obj vim.SystemObj?
---@field lines string[] Complete output lines, used to fill the quickfix list.
---@field log string[] Everything shown in the buffer (header, output, footer).
---@field partial string Incomplete last line of the stream.
---@field done boolean Finished, interrupted or replaced. Late events are ignored.
---@field exited boolean The process is gone (its exit callback ran).
---@field msg_id integer|string? Id of the progress message.
---@field reported_running boolean At least one "running" report was sent; the first one skips the rate limit.
---@field last_report integer Timestamp (ms) of the last progress update.

---@type string
local BUFFER_NAME = "*compilation*"

---Lines kept for the quickfix list. Anything past this is only shown in the buffer.
---@type integer
local QF_LIMIT = 50000

---Time between SIGTERM and SIGKILL when a run is interrupted.
---@type integer
local KILL_GRACE_MS = 2000

---Minimum time between two progress message updates.
---@type integer
local REPORT_INTERVAL_MS = 100

---Default command per filetype. The "*" key is the fallback. These are
---templates: `%`, `%:r`, `%:t:r`, ... are expanded by `vim.fn.expandcmd` only
---when the command runs, always against the current file.
---Java is special: see `java_default`.
---@type table<string, string>
local DEFAULT_COMMAND = {
	["*"] = "make -k",
	python = "python -u -X dev %",
	lua = "lua %",
	c = "cc -Wall -Wextra -g -DLOCAL -I$HOME/dev/scripts -o %:r.out % && ./%:r.out",
	cpp = "c++ -std=c++23 -Wall -Wextra -g -o %:r.out % && ./%:r.out",
	javascript = "node --enable-source-maps --trace-warnings %",
	typescript = "npx tsc --noEmit --pretty false % && npx tsx %",
}

-- The severity (`%t`) is filled when the compiler prints it, so the summary
-- can tell errors from warnings. Every other line is dropped with `%-G`.
---@type string
local ERRORFORMAT = table.concat({
	-- Maven: [ERROR] /abs/File.java:[12,35] cannot find symbol
	"[%tRROR] %f:[%l\\,%c] %m",
	"[%tRROR] %f:[%l] %m",
	"[%tARNING] %f:[%l\\,%c] %m",
	"[%tARNING] %f:[%l] %m",
	-- gcc/clang/javac/Gradle: file:line:col: error: msg
	"%f:%l:%c: fatal %trror: %m",
	"%f:%l:%c: %trror: %m",
	"%f:%l:%c: %tarning: %m",
	"%f:%l:%c: %tote: %m",
	"%f:%l: %trror: %m",
	"%f:%l: %tarning: %m",
	-- tsc
	"%f(%l\\,%c): %trror %m",
	"%f(%l\\,%c): %tarning %m",
	-- lua: file.lua:3: message
	"lua: %f:%l: %m",
	"%f:%l:%c: %m",
	"%f:%l: %m",
	-- python tracebacks
	'%A  File "%f"\\, line %l\\, in %.%#',
	"%-C  %.%#",
	"%Z%[%^ ]%\\@=%m",
	"%-G%.%#",
}, ",")

---@type table<string, CompileRun>
local running = {}

---Last command run in a directory, remembered with the filetype it was built
---for. `prompt` only reuses it when the current file is the same filetype, so
---switching languages does not reuse the previous language's command.
---@type table<string, {cmd: string, ft: string}>
local last_command = {}

---Newest run of any directory. Only this run writes into the buffer.
---@type CompileRun?
local current_run = nil

---@type integer?
local compilation_buf = nil

---Last real file buffer the user visited, used to expand `%` when the command
---is started from the *compilation* buffer or from an input popup.
---@type integer?
local last_file_buf = nil

local LEVEL = {
	success = vim.log.levels.INFO,
	failed = vim.log.levels.ERROR,
	cancel = vim.log.levels.WARN,
	running = vim.log.levels.INFO,
}

---Neovim 0.12+ has real progress messages (`nvim_echo` with `kind = "progress"`),
---updated in place through an id. Older versions fall back to `vim.notify`.
---Set to false on the first failure, so we never retry a broken API.
---@type boolean
local progress_ok = vim.fn.has("nvim-0.12") == 1

---@param msg string
---@return string
local function truncate(msg)
	local width = math.max(vim.o.columns - 20, 20)
	return vim.fn.strcharpart(msg, 0, width)
end

---Show the state of `run`. With progress messages the same message is updated
---in place while the command runs; otherwise `vim.notify` is used, throttled so
---a fast stream does not flood the message area (or a notify plugin). Either
---way the full output is always in the buffer, and the final status is always
---shown.
---@param run CompileRun
---@param status "running"|"success"|"failed"|"cancel"
---@param msg string
local function report(run, status, msg)
	-- "running" updates are rate-limited so a fast output stream does not spam.
	-- The first one (reported_running still false) always goes through, and
	-- every final status change skips the limit entirely.
	if status == "running" then
		local now = vim.uv.now()
		if run.reported_running and now - run.last_report < REPORT_INTERVAL_MS then
			return
		end
		run.last_report = now
		run.reported_running = true
	end

	if progress_ok then
		local text = "Compile: " .. (status == "running" and truncate(msg) or msg)
		local hl = (status == "failed" and "ErrorMsg") or (status == "cancel" and "WarningMsg") or nil
		local ok, id = pcall(vim.api.nvim_echo, { { text, hl } }, status ~= "running", {
			id = run.msg_id,
			kind = "progress",
			status = status,
			title = "Compile",
		})
		if ok then
			run.msg_id = id
			return
		end
		progress_ok = false
	end

	vim.notify("Compile: " .. msg, LEVEL[status] or vim.log.levels.INFO)
end

---Build the final status and message from the parsed quickfix items and the
---exit code. The exit code stays the source of truth: a non-zero exit with
---nothing parsed is never reported as "0 errors", and a zero exit is never
---reported as a failure just because some output line looked like an error.
---@param items table[] Quickfix items parsed from the output.
---@param code integer
---@return "success"|"failed" status
---@return string msg
local function summarize(items, code)
	local errors, warnings, first = 0, 0, nil

	for _, it in ipairs(items) do
		if it.valid == 1 then
			local t = (it.type or ""):upper()
			if t == "W" then
				warnings = warnings + 1
			elseif t ~= "I" and t ~= "N" then
				errors = errors + 1
				first = first or it
			end
		end
	end

	local suffix = warnings > 0 and (", %d warning(s)"):format(warnings) or ""

	if code == 0 then
		if errors > 0 then
			return "success", ("exited 0, %d error-like line(s) parsed"):format(errors) .. suffix
		end
		return "success", "0 errors" .. suffix
	end

	if errors == 0 then
		return "failed", ("exited %d, no errors parsed (see output)"):format(code) .. suffix
	end

	if errors == 1 and first then
		local name = "?"
		if first.bufnr > 0 then
			name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(first.bufnr), ":t")
		end
		local pos = first.col > 0 and ("%d:%d"):format(first.lnum, first.col) or tostring(first.lnum)
		local text = vim.trim(((first.text or ""):gsub("%s*\n%s*", " ")))
		return "failed", ("%s:%s: %s"):format(name, pos, text) .. suffix
	end

	return "failed", ("%d error(s)"):format(errors) .. suffix
end

---Buffer that `%` and the filetype refer to. This is the current buffer,
---unless it is a special one (the *compilation* buffer, quickfix, a prompt
---popup): then the last real file buffer is used.
---@return integer
local function context_buf()
	local cur = vim.api.nvim_get_current_buf()
	if vim.bo[cur].buftype == "" then
		return cur
	end
	if last_file_buf and vim.api.nvim_buf_is_valid(last_file_buf) then
		return last_file_buf
	end
	return cur
end

---Filetype of the context buffer. A `.java` file with an empty filetype (no
---ftplugin loaded yet) is treated as Java, so `:e Foo.java` works before
---`filetype` detection has run.
---@return string
local function context_ft()
	local buf = context_buf()
	local ft = vim.bo[buf].filetype
	if ft == "" and vim.api.nvim_buf_get_name(buf):match("%.java$") then
		ft = "java"
	end
	return ft
end

---Expand `%`, `%:r`, `%:t:r`, `#`, ... exactly like `:make` does.
---@param cmd string
---@return boolean ok
---@return string result Expanded command, or the error message.
local function expand(cmd)
	local ctx = context_buf()
	if ctx == vim.api.nvim_get_current_buf() then
		return pcall(vim.fn.expandcmd, cmd)
	end
	return pcall(vim.api.nvim_buf_call, ctx, function() return vim.fn.expandcmd(cmd) end)
end

-- Java

---@param path string
---@return string?
local function read_file(path)
	local f = io.open(path, "r")
	if not f then
		return nil
	end
	local content = f:read("*a")
	f:close()
	return content
end

---@param path string
---@return boolean
local function exists(path) return vim.uv.fs_stat(path) ~= nil end

---@param path string
---@return boolean
local function is_executable(path) return vim.fn.executable(path) == 1 end

---Nearest Maven/Gradle project root above `start`. A wrapper (`mvnw`/`gradlew`)
---wins over a plain build file, so a sub-module inside a multi-module project
---resolves to the top-level project that owns the wrapper.
---@param start string Directory to search upward from.
---@return string?
local function java_root(start)
	local function up(names)
		local found = vim.fs.find(names, { path = start, upward = true, limit = 1 })[1]
		return found and vim.fs.dirname(found) or nil
	end
	return up({ "mvnw", "gradlew" })
		or up({ "pom.xml", "build.gradle.kts", "build.gradle", "settings.gradle.kts", "settings.gradle" })
end

---Package declared in a Java buffer, needed to launch the class by its full name.
---@param buf integer
---@return string?
local function java_package(buf)
	for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, 80, false)) do
		local pkg = line:match("^%s*package%s+([%w_%.]+)%s*;")
		if pkg then
			return pkg
		end
	end
end

---Maven command for the project at `root`. Spring Boot projects are run;
---projects with the exec plugin are compiled and executed; anything else is
---only compiled. `-B` (batch mode) removes colors and interactive output.
---@param root string
---@return string
local function maven_command(root)
	local tool = is_executable(root .. "/mvnw") and "./mvnw" or "mvn"
	local pom = read_file(root .. "/pom.xml") or ""
	local goals = "compile"
	if pom:find("spring-boot", 1, true) then
		goals = "spring-boot:run"
	elseif pom:find("exec-maven-plugin", 1, true) then
		goals = "compile exec:java"
	end
	return ("%s -B %s"):format(tool, goals)
end

---@param text string Contents of a build.gradle(.kts) file.
---@return boolean
local function gradle_has_application_plugin(text)
	return text:find("id%s*%(?%s*[\"']application[\"']") ~= nil
		or text:find("apply%s+plugin:%s*[\"']application[\"']") ~= nil
		or text:find("plugins%s*{[^}]*%f[%w]application%f[%W]") ~= nil
end

---Gradle command for the project at `root`. Spring Boot projects use
---`bootRun`, projects with the `application` plugin use `run`, anything else
---is only compiled. `--console=plain` removes the animated console output.
---@param root string
---@return string
local function gradle_command(root)
	local tool = is_executable(root .. "/gradlew") and "./gradlew" or "gradle"
	local text = read_file(root .. "/build.gradle.kts") or read_file(root .. "/build.gradle") or ""
	local task = "classes"
	if text:find("org.springframework.boot", 1, true) then
		task = "bootRun"
	elseif gradle_has_application_plugin(text) then
		task = "run"
	end
	return ("%s --console=plain %s --stacktrace"):format(tool, task)
end

---Default command template for Java. Inside a Maven or Gradle project the whole
---application is built (and run, when it is runnable); otherwise the current
---file is compiled with `javac` and its class is launched, using the declared
---package. When the project root is not Neovim's working directory the command
---starts with a `cd` to it.
---@param buf integer
---@return string
local function java_default(buf)
	local cwd = vim.fs.normalize(vim.uv.cwd() or ".")
	local name = vim.api.nvim_buf_get_name(buf)

	local root = (name ~= "" and java_root(vim.fs.dirname(name))) or java_root(cwd)
	if root then
		local has_maven = exists(root .. "/pom.xml") or is_executable(root .. "/mvnw")
		local cmd = has_maven and maven_command(root) or gradle_command(root)
		if vim.fs.normalize(root) ~= cwd then
			cmd = ("cd %s && %s"):format(vim.fn.shellescape(root), cmd)
		end
		return cmd
	end

	local pkg = java_package(buf)
	local class = pkg and (pkg .. ".%:t:r") or "%:t:r"
	return "javac -Xlint:all -encoding UTF-8 -d out % && java -ea -cp out " .. class
end

---Return the default command template for the current filetype. It is not
---expanded here, see `expand`.
---@return string
local function default_for_ft()
	local ft = context_ft()
	if ft == "java" then
		return java_default(context_buf())
	end
	return DEFAULT_COMMAND[ft] or DEFAULT_COMMAND["*"] or ""
end

-- Buffer and windows

---Replace a range of lines. Windows whose cursor is on the last line keep
---following the output; a window the user scrolled up in stays where it is.
---@param buf integer
---@param first integer
---@param last integer
---@param lines string[]
---@param force_follow? boolean Scroll every window to the end.
local function set_buf_lines(buf, first, last, lines, force_follow)
	local count = vim.api.nvim_buf_line_count(buf)
	local follow = {}
	for _, win in ipairs(vim.fn.win_findbuf(buf)) do
		follow[win] = force_follow or vim.api.nvim_win_get_cursor(win)[1] >= count
	end

	vim.bo[buf].modifiable = true
	vim.api.nvim_buf_set_lines(buf, first, last, false, lines)
	vim.bo[buf].modifiable = false

	local n = vim.api.nvim_buf_line_count(buf)
	for win, should_follow in pairs(follow) do
		if should_follow and vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_set_cursor(win, { n, 0 })
		end
	end
end

---Drop the oldest lines when the buffer grows well past `max_lines`.
---@param buf integer
local function trim_buf(buf)
	local max = M.config.max_lines
	local n = vim.api.nvim_buf_line_count(buf)
	if n <= math.floor(max * 1.1) then
		return
	end
	vim.bo[buf].modifiable = true
	vim.api.nvim_buf_set_lines(buf, 0, n - max, false, {})
	vim.bo[buf].modifiable = false
end

---@return boolean
local function buf_alive() return compilation_buf ~= nil and vim.api.nvim_buf_is_valid(compilation_buf) end

---Window (other than the output) where a jumped-to file should open.
---@return integer?
local function target_win()
	local cur = vim.api.nvim_get_current_win()
	---@param w integer
	local function usable(w)
		if w == 0 or w == cur or not vim.api.nvim_win_is_valid(w) then
			return false
		end
		local b = vim.api.nvim_win_get_buf(w)
		return b ~= compilation_buf and vim.bo[b].buftype == ""
	end

	local prev = vim.fn.win_getid(vim.fn.winnr("#"))
	if usable(prev) then
		return prev
	end
	for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if usable(w) then
			return w
		end
	end
end

---Jump to the file and position of the error on the current output line.
local function goto_error()
	local line = vim.api.nvim_get_current_line()
	local items = vim.fn.getqflist({ lines = { line }, efm = ERRORFORMAT }).items
	local it = items and items[1]
	if not it or it.valid ~= 1 or it.bufnr <= 0 then
		return
	end

	local win = target_win()
	if win then
		vim.api.nvim_set_current_win(win)
	else
		vim.cmd("aboveleft split")
	end
	vim.cmd.buffer(it.bufnr)
	pcall(vim.api.nvim_win_set_cursor, 0, { math.max(it.lnum, 1), math.max(it.col - 1, 0) })
end

---Return the compilation buffer, creating it when needed. A new buffer is
---filled from the log of the current run, so nothing is lost if the old
---buffer was wiped while a command was running.
---@return integer
local function ensure_buf()
	if buf_alive() then
		return compilation_buf --[[@as integer]]
	end

	local buf = vim.api.nvim_create_buf(false, true)
	compilation_buf = buf
	pcall(vim.api.nvim_buf_set_name, buf, BUFFER_NAME)

	vim.bo[buf].buftype = "nofile"
	vim.bo[buf].swapfile = false
	vim.bo[buf].bufhidden = "hide"
	vim.bo[buf].buflisted = false
	vim.bo[buf].errorformat = ERRORFORMAT
	-- The `qf` filetype makes the close_utility_buffers autocmd handle this
	-- buffer.
	vim.bo[buf].filetype = "qf"

	set_buf_lines(buf, 0, -1, current_run and current_run.log or {}, true)

	-- Set after the filetype, so no ftplugin can override it.
	vim.keymap.set("n", "<CR>", goto_error, { buffer = buf, desc = "Compile: jump to the error on this line" })
	return buf
end

---Window of the current tabpage showing `buf`, if any.
---@param buf integer
---@return integer?
local function visible_win(buf)
	local tab = vim.api.nvim_get_current_tabpage()
	for _, win in ipairs(vim.fn.win_findbuf(buf)) do
		if vim.api.nvim_win_get_tabpage(win) == tab then
			return win
		end
	end
end

---Show `buf` in a bottom split, reusing the window when it is already visible.
---@param buf integer
---@param focus boolean Move the cursor to the output window.
local function show(buf, focus)
	local existing = visible_win(buf)
	if existing then
		if focus then
			vim.api.nvim_set_current_win(existing)
		end
		return
	end

	local prev = vim.api.nvim_get_current_win()
	local height = math.max(5, math.min(M.config.height, math.floor(vim.o.lines / 2)))
	vim.cmd("rightbelow " .. height .. "split")

	local win = vim.api.nvim_get_current_win()
	vim.api.nvim_win_set_buf(win, buf)
	vim.wo[win].number = false
	vim.wo[win].relativenumber = false
	vim.wo[win].signcolumn = "no"
	vim.wo[win].winfixheight = true
	vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(buf), 0 })

	if not focus and vim.api.nvim_win_is_valid(prev) then
		vim.api.nvim_set_current_win(prev)
	end
end

-- Output handling

---Append lines to the log of `run` and, if it is the newest run and the buffer
---exists, to the buffer too. This never creates the buffer or a window.
---@param run CompileRun
---@param lines string[]
local function append(run, lines)
	vim.list_extend(run.log, lines)

	local max = M.config.max_lines
	if #run.log > math.floor(max * 1.1) then
		run.log = vim.list_slice(run.log, #run.log - max + 1)
	end

	if current_run ~= run or not buf_alive() then
		return
	end
	set_buf_lines(compilation_buf --[[@as integer]], -1, -1, lines)
	trim_buf(compilation_buf --[[@as integer]])
end

---Remove what a terminal would interpret: carriage-return progress bars and
---ANSI escape sequences (colors, cursor movement). They would clutter the
---buffer and break the errorformat.
---@param line string
---@return string
local function clean(line)
	line = line:gsub("\r$", "")
	line = line:gsub(".*\r", "")
	line = line:gsub("\27%[[0-9;?]*[ -/]*[@-~]", "")
	return line
end

---@param run CompileRun
---@param lines string[]
local function emit(run, lines)
	if #lines == 0 then
		return
	end

	local cleaned = {}
	for i, line in ipairs(lines) do
		cleaned[i] = clean(line)
	end

	if #run.lines < QF_LIMIT then
		vim.list_extend(run.lines, cleaned)
	end
	append(run, cleaned)

	-- Live feedback follows the last non-blank line. The rate limit is applied
	-- inside `report`, so this works with both progress messages and the
	-- `vim.notify` fallback.
	for i = #cleaned, 1, -1 do
		if cleaned[i]:match("%S") then
			report(run, "running", cleaned[i])
			break
		end
	end
end

---Process a raw chunk. Chunks arrive split at arbitrary bytes, so only
---complete lines are emitted and the rest waits for the next chunk.
---@param run CompileRun
---@param data string
local function feed(run, data)
	if run.done then
		return
	end

	local parts = vim.split(run.partial .. data, "\n", { plain = true })
	run.partial = table.remove(parts) or ""
	emit(run, parts)
end

---Emit the pending partial line, when the stream ended without a newline.
---@param run CompileRun
local function flush(run)
	if run.done or run.partial == "" then
		return
	end
	local rest = run.partial
	run.partial = ""
	emit(run, { rest })
end

---@param run CompileRun
local function untrack(run)
	if running[run.cwd] == run then
		running[run.cwd] = nil
	end
end

---Signal the whole process group of `run`. The command is started detached
---(its own session), so build tools like make, mvn and gradle die together with
---the shell and nothing is left behind.
---@param run CompileRun
---@param sig "sigterm"|"sigkill"
local function kill_tree(run, sig)
	local obj = run.obj
	if not obj or run.exited then
		return
	end
	if vim.uv.kill(-obj.pid, sig) ~= 0 then
		pcall(obj.kill, obj, sig)
	end
end

---Write the exit status, fill the quickfix list and report the result.
---@param run CompileRun
---@param code integer
local function finish(run, code)
	-- Interrupted or replaced runs were already closed by whoever did that.
	if run.done then
		return
	end
	run.done = true
	untrack(run)

	append(run, { ("[Exited %d]"):format(code) })

	-- The output is parsed once, with the errorformat passed explicitly because
	-- quickfix commands would otherwise use the one from the current window.
	local items = vim.fn.getqflist({ lines = run.lines, efm = ERRORFORMAT }).items or {}

	-- A run that is no longer the newest must not overwrite the list of the
	-- newer one. It still reports its own result.
	if current_run == run then
		vim.fn.setqflist({}, " ", {
			items = items,
			title = "compilation: " .. run.cmd,
		})
	end

	local status, msg = summarize(items, code)
	report(run, status, msg)
end

---Stop a run that is still going and mark it as closed.
---@param run CompileRun
---@param msg string
local function abort(run, msg)
	if run.done then
		return
	end
	run.done = true
	untrack(run)

	-- Politely first, so tools can clean up; forcefully if they ignore it.
	kill_tree(run, "sigterm")
	vim.defer_fn(function() kill_tree(run, "sigkill") end, KILL_GRACE_MS)

	append(run, { "[" .. msg .. "]" })
	report(run, "cancel", msg:lower())
end

-- Public API

---Run `cmd` in `cwd`. `cmd` is a template: `%` and friends are expanded now,
---against the current file. Relative paths in the errors are resolved against
---Neovim's working directory, so `cwd` should normally be `vim.uv.cwd()`.
---@param cmd string
---@param cwd string
---@param opts? { open?: boolean } `open` shows the output split for this run.
function M.command(cmd, cwd, opts)
	opts = opts or {}

	-- This must happen before any window is opened: afterwards the current
	-- buffer could be *compilation* and `%` would not mean the file anymore.
	local ok, expanded = expand(cmd)
	if not ok then
		vim.notify("Compile: " .. tostring(expanded), vim.log.levels.ERROR)
		return
	end

	local prev = running[cwd]
	if prev then
		abort(prev, "Replaced")
	end

	-- Stored as a template with the filetype it was built for, so `prompt`
	-- can tell a tweak of the same language from a stale command of another.
	last_command[cwd] = { cmd = cmd, ft = context_ft() }

	---@type CompileRun
	local run = {
		cwd = cwd,
		cmd = expanded,
		lines = {},
		log = { cwd .. " > " .. expanded, "" },
		partial = "",
		done = false,
		exited = false,
		reported_running = false,
		last_report = 0,
	}
	current_run = run
	running[cwd] = run

	if buf_alive() then
		set_buf_lines(compilation_buf --[[@as integer]], 0, -1, run.log, true)
	end
	if M.config.open or opts.open then
		show(ensure_buf(), false)
	end

	report(run, "running", expanded)

	-- `exec 2>&1` merges stderr into stdout, so the lines keep their real order
	-- and there is a single stream to reassemble. `detach` puts the command in
	-- its own process group, see `kill_tree`.
	local spawned, obj = pcall(vim.system, { "sh", "-c", "exec 2>&1\n" .. expanded }, {
		cwd = cwd,
		text = true,
		detach = true,
		stdout = function(_, data)
			if data then
				vim.schedule(function() feed(run, data) end)
			end
		end,
	}, function(res)
		run.exited = true
		local code = res.code
		if res.signal and res.signal ~= 0 then
			code = 128 + res.signal
		end
		vim.schedule(function()
			flush(run)
			finish(run, code)
		end)
	end)

	if not spawned then
		run.done = true
		run.exited = true
		untrack(run)
		append(run, { "[Failed to start: " .. tostring(obj) .. "]" })
		report(run, "failed", "failed to start: " .. tostring(obj))
		return
	end

	run.obj = obj
end

---Prompt for a command, pre-filled with the last one or the filetype default,
---and run it.
---@param opts? { open?: boolean }
function M.prompt(opts)
	local cwd = vim.uv.cwd() or "."
	-- Prefer the last command only when it was for the same filetype as the
	-- current file: that preserves manual tweaks (extra flags, a different
	-- target) without reusing, say, the Java command on a Python file.
	local last = last_command[cwd]
	local default = (last and last.ft == context_ft() and last.cmd) or default_for_ft()
	vim.ui.input({
		prompt = "Compile: ",
		default = default,
	}, function(input)
		if input and input ~= "" then
			M.command(input, cwd, opts)
		end
	end)
end

---Prompt for a custom command with an empty input and run it. Unlike
---`M.prompt`, nothing is pre-filled. `%` and friends are still expanded.
---@param opts? { open?: boolean }
function M.custom(opts)
	local cwd = vim.uv.cwd() or "."
	vim.ui.input({
		prompt = "Compile command: ",
		completion = "shellcmd",
	}, function(input)
		if input and vim.trim(input) ~= "" then
			M.command(input, cwd, opts)
		end
	end)
end

---Rerun the last command of the current directory, or prompt when there is none.
---@param opts? { open?: boolean }
function M.recompile(opts)
	local cwd = vim.uv.cwd() or "."
	local last = last_command[cwd]
	if last then
		M.command(last.cmd, cwd, opts)
	else
		M.prompt(opts)
	end
end

---Kill the command running in the current directory.
function M.interrupt()
	local run = running[vim.uv.cwd() or "."]
	if not run then
		vim.notify("Compile: nothing is running in this directory", vim.log.levels.INFO)
		return
	end
	abort(run, "Interrupted")
end

---Open the output of the last run in a bottom split and focus it.
function M.show_output()
	if not current_run then
		vim.notify("Compile: nothing has been run yet", vim.log.levels.WARN)
		return
	end
	show(ensure_buf(), true)
end

---Register the commands and keymaps.
---@param opts? CompileConfig
function M.setup(opts)
	M.config = vim.tbl_deep_extend("force", M.config, opts or {})

	local function remember(buf)
		if vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= "" then
			last_file_buf = buf
		end
	end
	remember(vim.api.nvim_get_current_buf())

	local group = vim.api.nvim_create_augroup("compile_module", { clear = true })

	vim.api.nvim_create_autocmd("BufEnter", {
		group = group,
		desc = "Compile: remember the last file buffer to expand % from",
		callback = function(args) remember(args.buf) end,
	})

	-- The commands run detached, so they would survive Neovim without this.
	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = group,
		desc = "Compile: stop running commands on exit",
		callback = function()
			for _, run in pairs(running) do
				kill_tree(run, "sigterm")
			end
		end,
	})

	vim.api.nvim_create_user_command("Compile", function(cmd)
		local o = { open = cmd.bang }
		if cmd.args ~= "" then
			M.command(cmd.args, vim.uv.cwd() or ".", o)
		else
			M.prompt(o)
		end
	end, {
		nargs = "?",
		bang = true,
		desc = "Compile: run a build command asynchronously (! also opens the output)",
	})

	vim.api.nvim_create_user_command("Recompile", function(cmd) M.recompile({ open = cmd.bang }) end, {
		bang = true,
		desc = "Compile: rerun the last command of this directory (! also opens the output)",
	})

	vim.api.nvim_create_user_command("CompileCustom", function(cmd) M.custom({ open = cmd.bang }) end, {
		bang = true,
		desc = "Compile: run a custom command from an empty prompt (! also opens the output)",
	})

	vim.api.nvim_create_user_command(
		"CompileInterrupt",
		function() M.interrupt() end,
		{ desc = "Compile: interrupt the running command" }
	)

	vim.api.nvim_create_user_command(
		"CompileOutput",
		function() M.show_output() end,
		{ desc = "Compile: open the output of the last run" }
	)

	if M.config.keymaps then
		local km = vim.keymap.set

		km("n", "<leader>cc", function() M.prompt() end, { desc = "Compile (prompt with default)" })
		km("n", "<leader>cr", function() M.recompile() end, { desc = "Recompile (last command)" })
		km("n", "<leader>cl", function() M.custom() end, { desc = "Compile (custom command)" })
		km("n", "<leader>ck", M.interrupt, { desc = "Compile: interrupt" })
		km("n", "<leader>co", M.show_output, { desc = "Compile: open output" })
	end
end

return M
