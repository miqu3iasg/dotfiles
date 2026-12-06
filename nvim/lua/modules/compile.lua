-- lua/modules/compile.lua

-- Emacs-like compile runner for this config. It runs a build command through
-- `sh -c` asynchronously. The result is reported as a progress message.
--
-- The errorformat comes from the native `:compiler` plugins when the command
-- is a known tool (maven, gradle, javac) and falls back to ERRORFORMAT below.
--
-- State is per working directory, so a new compile kills the previous one.
-- `setup()` must run once, and `init.lua` calls it at startup.
--
-- See: doc/modules.md
-- See: lua/config/autocmds.lua
-- See: :help quickfix
-- See: :help :compiler

local M = {}

---@class CompileConfig
---@field open boolean Open the output split on every run (default: false).
---@field height integer Height of the output split, capped to half the screen (default: 25).
---@field max_lines integer Lines kept in the *compilation* buffer, oldest are dropped (default: 20000).
---@field keymaps boolean Register the keymaps (default: true).
---@field qf_open boolean Open the quickfix window when a run ends with recognized errors (default: false).
---@field native_compilers boolean Use the errorformat of the native `:compiler` plugins for known tools (default: true).
---@field detect_projects boolean Default to mvn/gradle (or their wrappers) for JVM files inside a project (default: true).

---@type CompileConfig
M.config = {
	open = false,
	height = 25,
	max_lines = 20000,
	keymaps = true,
	qf_open = false,
	native_compilers = true,
	detect_projects = true,
}

---@class CompileRun
---@field cwd string
---@field cmd string Expanded command line.
---@field efm string Errorformat used to parse this run.
---@field obj vim.SystemObj?
---@field lines string[] Complete output lines, used to fill the quickfix list.
---@field log string[] Everything shown in the buffer (header, output, footer).
---@field partial string Incomplete last line of the stream.
---@field done boolean Finished, interrupted or replaced. Late events are ignored.
---@field exited boolean The process is gone (its exit callback ran).
---@field eof boolean The stdout stream was closed.
---@field code integer? Exit code, set when the process exits.
---@field msg_id integer|string? Id of the progress message.
---@field reported_running boolean At least one "running" report was sent; the first one skips the rate limit.
---@field last_report integer Timestamp (ms) of the last progress update.
---@field qfid integer? Id of the quickfix list of this run.
---@field qf_n integer Entries appended to the quickfix list while running.
---@field last_qf_scroll integer Timestamp (ms) of the last `:cbottom`.

---@type string
local BUFFER_NAME = "*compilation*"

---Lines kept for the quickfix list. Anything past this is only shown in the buffer.
---@type integer
local QF_LIMIT = 50000

---Time between SIGTERM and SIGKILL when a run is interrupted.
---@type integer
local KILL_GRACE_MS = 2000

---Minimum time between two progress message updates (also between two
---`:cbottom` calls while the quickfix window follows the output).
---@type integer
local REPORT_INTERVAL_MS = 100

---Default command per filetype. The "*" key is the fallback. These are
---templates: `%`, `%:r`, `%:t:r`, ... are expanded by `vim.fn.expandcmd` only
---when the command runs, always against the current file. `:S` escapes the
---path for the shell, so file names with spaces work.
---@type table<string, string>
local DEFAULT_COMMAND = {
	["*"] = "make -k",
	python = "python -u -X dev %:S",
	lua = "lua %:S",
	java = "java -ea %:S",
	c = "cc -Wall -Wextra -g -DLOCAL -I$HOME/dev/scripts -o %:r:S.out %:S && ./%:r:S.out",
	cpp = "c++ -std=c++23 -Wall -Wextra -g -o %:r:S.out %:S && ./%:r:S.out",
	javascript = "node --enable-source-maps --trace-warnings %:S",
	typescript = "npx tsc --noEmit --pretty false %:S && npx tsx %:S",
}

---Filetypes that get the project default (see PROJECTS) instead of a
---single-file command.
---@type table<string, boolean>
local JVM_FT = { java = true, kotlin = true, groovy = true, scala = true }

---JVM build tools, detected by the markers of the nearest project root. The
---wrapper is preferred when it exists. When the root is not Neovim's cwd the
---root is passed explicitly, so the command works from anywhere.
---@type { markers: string[], cmd: fun(root: string): string }[]
local PROJECTS

---Native `:compiler` plugin per tool name (first word of the command, without
---its directory). The errorformat is read from it, see `load_compiler`.
---@type table<string, string>
local COMPILER_BY_TOOL = {
	mvn = "maven",
	mvnw = "maven",
	gradle = "gradle",
	gradlew = "gradle",
	javac = "javac",
}

-- Generic errorformat, used for commands without a native compiler plugin
-- (python, node, lua, gcc, tsc, `make`, compound commands, ...). The severity
-- (`%t`) is filled when the compiler prints it, so the summary can tell errors
-- from warnings. There is no catch-all at the end: lines that match nothing
-- become invalid entries in the quickfix list, so the full output stays there
-- (`:cl!`) and `:cnext` skips them.
---@type string
local ERRORFORMAT = table.concat({
	-- Maven
	"[%tRROR] %f:[%l\\,%c] %m",
	"[%tRROR] %f:[%l] %m",
	"[%tARNING] %f:[%l\\,%c] %m",
	"[%tARNING] %f:[%l] %m",
	-- gcc/clang/javac/Gradle
	"%f:%l:%c: fatal %trror: %m",
	"%f:%l:%c: %trror: %m",
	"%f:%l:%c: %tarning: %m",
	"%f:%l:%c: %tote: %m",
	"%f:%l: %trror: %m",
	"%f:%l: %tarning: %m",
	-- tsc
	"%f(%l\\,%c): %trror %m",
	"%f(%l\\,%c): %tarning %m",
	-- Java stack frames
	"%-G%*[\t ]at java.%.%#",
	"%-G%*[\t ]at jdk.%.%#",
	"%-G%*[\t ]at sun.%.%#",
	"%*[\t ]at %.%#(%f:%l)",
	-- Node stack frames
	"%-G%*[\t ]at %.%#(node:%.%#",
	"%-G%*[\t ]at node:%.%#",
	"%*[\t ]at %.%#(%f:%l:%c)",
	"%*[\t ]at %f:%l:%c",
	-- lua
	"lua: %f:%l: %m",
	"%f:%l:%c: %m",
	"%f:%l: %m",
	-- python tracebacks
	'%A  File "%f"\\, line %l\\, in %.%#',
	"%-C  %.%#",
	"%Z%[%^ ]%\\@=%m",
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

---Errorformat read from each native `:compiler` plugin. `false` means the
---plugin is missing or did not set one, so it is not tried again.
---@type table<string, string|false>
local compiler_efm = {}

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

-- Native compiler support

---Errorformat of a native `:compiler` plugin. The plugin runs in a scratch
---buffer, so it never touches the options of a real buffer. The result is
---cached; a missing plugin (E666) or one that sets nothing gives nil.
---@param name string
---@return string?
local function load_compiler(name)
	local cached = compiler_efm[name]
	if cached ~= nil then
		return cached or nil
	end

	local buf = vim.api.nvim_create_buf(false, true)
	local ok, efm = pcall(vim.api.nvim_buf_call, buf, function()
		vim.cmd.compiler(name)
		return vim.bo.errorformat
	end)
	pcall(vim.api.nvim_buf_delete, buf, { force = true })

	-- An errorformat equal to the global one means the plugin set nothing.
	if not ok or type(efm) ~= "string" or efm == "" or efm == vim.o.errorformat then
		compiler_efm[name] = false
		return nil
	end
	compiler_efm[name] = efm
	return efm
end

---Name of the tool a command starts with, without its directory or quotes.
---@param cmd string
---@return string
local function first_tool(cmd)
	local word = cmd:match("^%s*'([^']*)'") or cmd:match('^%s*"([^"]*)"') or cmd:match("^%s*(%S+)") or ""
	return vim.fn.fnamemodify(word, ":t")
end

---Errorformat for a command: the native one when it is a single known tool,
---the generic one otherwise. Compound commands (`a && b`) always use the
---generic one, since a single native format would not understand `b`.
---@param cmd string Expanded command line.
---@return string
local function efm_for(cmd)
	if not M.config.native_compilers or cmd:find("[;&|]") then
		return ERRORFORMAT
	end
	local name = COMPILER_BY_TOOL[first_tool(cmd)]
	return (name and load_compiler(name)) or ERRORFORMAT
end

-- Default command

---@param root string
---@param wrapper string
---@param fallback string
---@return string
local function tool_path(root, wrapper, fallback)
	if not vim.uv.fs_stat(root .. "/" .. wrapper) then
		return fallback
	end
	if root == vim.uv.cwd() then
		return "./" .. wrapper
	end
	return vim.fn.shellescape(root .. "/" .. wrapper)
end

PROJECTS = {
	{
		markers = { "mvnw", "pom.xml" },
		cmd = function(root)
			local dir = root == vim.uv.cwd() and "" or (" -f " .. vim.fn.shellescape(root))
			return tool_path(root, "mvnw", "mvn") .. " -B" .. dir .. " compile"
		end,
	},
	{
		markers = { "gradlew", "build.gradle", "build.gradle.kts", "settings.gradle", "settings.gradle.kts" },
		cmd = function(root)
			local dir = root == vim.uv.cwd() and "" or (" -p " .. vim.fn.shellescape(root))
			return tool_path(root, "gradlew", "gradle") .. " --console=plain" .. dir .. " compileJava"
		end,
	},
}

---Default command of the nearest JVM project root of the context buffer.
---@return string?
local function project_default()
	local all = {}
	for _, p in ipairs(PROJECTS) do
		vim.list_extend(all, p.markers)
	end

	local root = vim.fs.root(context_buf(), all)
	if not root then
		return nil
	end

	for _, p in ipairs(PROJECTS) do
		for _, marker in ipairs(p.markers) do
			if vim.uv.fs_stat(root .. "/" .. marker) then
				return p.cmd(root)
			end
		end
	end
end

---Return the default command template for the current filetype. It is not
---expanded here, see `expand`. Order: JVM project, the curated command of the
---filetype, the `makeprg` of the buffer (set by `:compiler` or an ftplugin),
---then the fallback.
---@return string
local function default_for_ft()
	local ft = context_ft()

	if M.config.detect_projects and JVM_FT[ft] then
		local cmd = project_default()
		if cmd then
			return cmd
		end
	end

	if DEFAULT_COMMAND[ft] then
		return DEFAULT_COMMAND[ft]
	end

	local mp = vim.bo[context_buf()].makeprg
	if mp ~= "" and mp ~= "make" then
		return vim.trim((mp:gsub("%$%*", "")))
	end

	return DEFAULT_COMMAND["*"] or ""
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
	local efm = vim.bo.errorformat ~= "" and vim.bo.errorformat or ERRORFORMAT
	local items = vim.fn.getqflist({ lines = { line }, efm = efm }).items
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
	vim.bo[buf].errorformat = current_run and current_run.efm or ERRORFORMAT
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

-- Quickfix list

---The list of a run is always addressed by its id, so a run can never write
---into the list of another one.
---@param run CompileRun
---@return boolean
local function qf_alive(run) return run.qfid ~= nil and vim.fn.getqflist({ id = run.qfid }).id == run.qfid end

---Create the list of `run`. Lists of older runs stay in the stack (`:colder`).
---@param run CompileRun
local function qf_start(run)
	vim.fn.setqflist({}, " ", {
		title = "compilation: " .. run.cmd,
		items = { { text = run.cwd .. " > " .. run.cmd, valid = 0 } },
	})
	run.qfid = vim.fn.getqflist({ id = 0 }).id
end

---Append raw output lines as invalid entries (`:cnext` skips them). The final
---parse replaces them, see `qf_replace`.
---@param run CompileRun
---@param lines string[]
local function qf_append(run, lines)
	if run.qf_n >= QF_LIMIT or not qf_alive(run) then
		return
	end

	local items = {}
	for i, line in ipairs(lines) do
		items[i] = { text = line, valid = 0 }
	end
	run.qf_n = run.qf_n + #items
	vim.fn.setqflist({}, "a", { id = run.qfid, items = items })

	-- Follow the output only while the quickfix window shows this very list.
	local now = vim.uv.now()
	if
		current_run == run
		and now - run.last_qf_scroll >= REPORT_INTERVAL_MS
		and vim.fn.getqflist({ id = 0 }).id == run.qfid
		and vim.fn.getqflist({ winid = 0 }).winid ~= 0
	then
		run.last_qf_scroll = now
		pcall(vim.cmd, "silent! cbottom")
	end
end

---Replace the raw lines by the parsed items. When the list was evicted from the
---stack (`'chistory'`) and this is still the newest run, it is created again.
---@param run CompileRun
---@param items table[]
local function qf_replace(run, items)
	local title = "compilation: " .. run.cmd
	if qf_alive(run) then
		vim.fn.setqflist({}, "r", { id = run.qfid, items = items, title = title })
	elseif current_run == run then
		vim.fn.setqflist({}, " ", { items = items, title = title })
		run.qfid = vim.fn.getqflist({ id = 0 }).id
	end
end

-- Output handling

---Append lines to the log of `run`, to its quickfix list, and, if it is the
---newest run and the buffer exists, to the buffer too. This never creates the
---buffer or a window.
---@param run CompileRun
---@param lines string[]
local function append(run, lines)
	vim.list_extend(run.log, lines)

	local max = M.config.max_lines
	if #run.log > math.floor(max * 1.1) then
		run.log = vim.list_slice(run.log, #run.log - max + 1)
	end

	qf_append(run, lines)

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

	-- The output is parsed once, with the errorformat of this run passed
	-- explicitly because quickfix commands would otherwise use the one from the
	-- current window.
	local items = vim.fn.getqflist({ lines = run.lines, efm = run.efm }).items or {}
	local status, msg = summarize(items, code)

	-- Header and footer as invalid entries, like in the buffer.
	table.insert(items, 1, { text = run.cwd .. " > " .. run.cmd, valid = 0 })
	items[#items + 1] = { text = ("[Exited %d]"):format(code), valid = 0 }
	qf_replace(run, items)

	report(run, status, msg)

	-- `:cwindow` only opens when there are recognized errors. The focus goes
	-- back, so the window does not steal the cursor.
	if M.config.qf_open and current_run == run and qf_alive(run) and vim.fn.getqflist({ id = 0 }).id == run.qfid then
		local prev = vim.api.nvim_get_current_win()
		pcall(vim.cmd, "cwindow")
		if vim.api.nvim_win_is_valid(prev) then
			vim.api.nvim_set_current_win(prev)
		end
	end
end

---Finish once the process exited AND its output ended. `force` skips the wait
---for EOF (a background grandchild may keep the pipe open forever).
---@param run CompileRun
---@param force? boolean
local function try_finish(run, force)
	if run.done or not run.exited then
		return
	end
	if not (run.eof or force) then
		return
	end
	flush(run)
	finish(run, run.code --[[@as integer]])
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

	-- Like `:make`: write the modified buffers first when 'autowrite' is on.
	if vim.o.autowrite then
		pcall(vim.cmd, "silent! wall")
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
		efm = efm_for(expanded),
		lines = {},
		log = { cwd .. " > " .. expanded, "" },
		partial = "",
		done = false,
		exited = false,
		eof = false,
		reported_running = false,
		last_report = 0,
		qf_n = 0,
		last_qf_scroll = 0,
	}
	current_run = run
	running[cwd] = run
	qf_start(run)

	if buf_alive() then
		vim.bo[
			compilation_buf --[[@as integer]]
		].errorformat = run.efm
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
			vim.schedule(function()
				if data then
					feed(run, data)
				else
					run.eof = true
					try_finish(run)
				end
			end)
		end,
	}, function(res)
		run.exited = true
		run.code = (res.signal and res.signal ~= 0) and (128 + res.signal) or res.code
		vim.schedule(function()
			try_finish(run)
			-- Safety net: a background grandchild may hold the pipe open.
			vim.defer_fn(function() try_finish(run, true) end, 300)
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

---Open the quickfix window with the list of the last run.
function M.show_quickfix()
	if not current_run or not current_run.qfid then
		vim.notify("Compile: nothing has been run yet", vim.log.levels.WARN)
		return
	end
	if qf_alive(current_run) then
		-- Make the list of the run the current one before opening the window.
		local nr = vim.fn.getqflist({ id = current_run.qfid, nr = 0 }).nr
		if nr > 0 then
			pcall(vim.cmd, nr .. "chistory")
		end
	end
	vim.cmd("copen")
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

	vim.api.nvim_create_user_command("CompileInterrupt", function() M.interrupt() end, { desc = "Compile: interrupt the running command" })
	vim.api.nvim_create_user_command("CompileOutput", function() M.show_output() end, { desc = "Compile: open the output of the last run" })
	vim.api.nvim_create_user_command("CompileQuickfix", function() M.show_quickfix() end, { desc = "Compile: open the quickfix list of the last run" })

	if M.config.keymaps then
		local km = vim.keymap.set
		km("n", "<leader>cc", function() M.prompt() end, { desc = "Compile (prompt with default)" })
		km("n", "<leader>cr", function() M.recompile() end, { desc = "Recompile (last command)" })
		km("n", "<leader>cl", function() M.custom() end, { desc = "Compile (custom command)" })
		km("n", "<leader>ck", M.interrupt, { desc = "Compile: interrupt" })
		km("n", "<leader>co", M.show_output, { desc = "Compile: open output" })
		km("n", "<leader>cq", M.show_quickfix, { desc = "Compile: open quickfix" })
	end
end

return M
