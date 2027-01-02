-- lua/modules/compile.lua
--
-- Emacs-like compile runner (Neovim 0.12+). Runs a command through `sh -c`
-- asynchronously, reports progress and puts the output in the quickfix list
-- when the command ends or is interrupted. One command runs at a time.
--
-- See: lua/lib/paths.lua
-- See: :help quickfix
-- See: :help errorformat
-- See: :help vim.system()

local paths = require("lib.paths")

local M = {}

---@class compile.Project
---@field markers string[] Files that identify the project root.
---@field wrapper string Wrapper script, preferred when present in the root.
---@field tool string Executable used when there is no wrapper.
---@field args string Arguments, where `%s` receives the escaped root.

---Options of the progress message, see `nvim_echo`.
---@class compile.Progress : vim.api.keyset.echo_opts

---@alias compile.Status "running"|"success"|"failed"|"cancel"

---@class compile.Job
---@field obj? vim.SystemObj Set right after the process is spawned.
---@field progress compile.Progress
---@field cmd string Expanded command line.
---@field dir? string Directory of the file it was run from.
---@field chunks string[] Raw output, split into lines only at the end.

---@class compile.Memory Last command run in a directory.
---@field template string Command as typed, before expansion.
---@field cmd string Expanded command line.
---@field default? string Default command of the file it was run from.
---@field dir? string Directory of that file.

-- Default command per filetype, expanded with `expandcmd` when it runs.
---@type table<string, string>
local COMMANDS = {
	python = "python -u -X dev %:S",
	lua = "lua %:S",
	java = "java -ea %:S",
	c = "cc -Wall -Wextra -g -DLOCAL -I" .. vim.fn.shellescape(paths.dev_scripts) .. " -o %:r:S.out %:S && ./%:r:S.out",
	cpp = "c++ -std=c++23 -Wall -Wextra -g -o %:r:S.out %:S && ./%:r:S.out",
	javascript = "node --enable-source-maps --trace-warnings %:S",
	typescript = "npx tsc --noEmit --pretty false %:S && npx tsx %:S",
}
local FALLBACK = "make -k"

-- JVM files inside a project use the build tool (or its wrapper) instead.
---@type table<string, boolean>
local JVM_FT = { java = true, kotlin = true, groovy = true, scala = true }
---@type compile.Project[]
local PROJECTS = {
	{ markers = { "mvnw", "pom.xml" }, wrapper = "mvnw", tool = "mvn", args = "-B -f %s compile" },
	{
		markers = { "gradlew", "build.gradle", "build.gradle.kts", "settings.gradle", "settings.gradle.kts" },
		wrapper = "gradlew",
		tool = "gradle",
		args = "--console=plain -p %s compileJava",
	},
}

-- One errorformat for every tool, applied to one line at a time.
local EFM = table.concat({
	-- Maven
	"[%t%*[A-Z]] %f:[%l\\,%c] %m",
	"[%t%*[A-Z]] %f:[%l] %m",
	-- Kotlin
	"%t: file://%f:%l:%c %m",
	-- gcc/clang/javac ("fatal error" falls to the generic patterns below)
	"%f:%l:%c: %t%*[a-z]: %m",
	"%f:%l: %t%*[a-z]: %m",
	-- tsc
	"%f(%l\\,%c): %t%*[a-z] %m",
	-- Java and Node stack frames
	"%-G%*[\t ]at java.%.%#",
	"%-G%*[\t ]at jdk.%.%#",
	"%-G%*[\t ]at sun.%.%#",
	"%*[\t ]at %.%#(%f:%l:%c)",
	"%*[\t ]at %m(%f:%l)",
	"%*[\t ]at %f:%l:%c",
	-- lua
	"lua: %f:%l: %m",
	"%f:%l:%c: %m",
	"%f:%l: %m",
	-- python tracebacks
	'%*[ ]File "%f"\\, line %l%.%#',
}, ",")

---Time between SIGTERM and SIGKILL when a run is interrupted.
local KILL_GRACE_MS = 2000

---@type compile.Job?
local job
---Keyed by working directory.
---@type table<string, compile.Memory>
local last = {}

---Create or update the progress message. Running messages are truncated to fit
---one line and are not added to the history.
---@param progress compile.Progress
---@param status compile.Status
---@param msg string
local function echo(progress, status, msg)
	progress.status = status
	local text = status == "running" and vim.fn.strcharpart(msg, 0, math.max(vim.o.columns - 20, 20)) or msg
	local hl = (status == "failed" and "ErrorMsg") or (status == "cancel" and "WarningMsg") or nil
	progress.id = vim.api.nvim_echo({ { text, hl } }, status ~= "running", progress)
end

---Drop carriage-return progress bars and ANSI escapes.
---@param line string
---@return string
local function clean(line) return (line:gsub("\r$", ""):gsub(".*\r", ""):gsub("\27%[[0-9;?]*[ -/]*[@-~]", "")) end

---Build command of the nearest JVM project root of the current buffer.
---@return string? cmd `nil` when the buffer is not inside a project.
local function project_command()
	local all = {}
	for _, p in ipairs(PROJECTS) do
		vim.list_extend(all, p.markers)
	end
	-- The nested list gives every marker the same priority: nearest root wins.
	local root = vim.fs.root(0, { all })
	if not root then
		return nil
	end
	local maven = vim.uv.fs_stat(root .. "/mvnw") or vim.uv.fs_stat(root .. "/pom.xml")
	local p = PROJECTS[maven and 1 or 2]
	local wrapper = root .. "/" .. p.wrapper
	local tool = vim.uv.fs_stat(wrapper) and vim.fn.shellescape(wrapper) or p.tool
	return tool .. " " .. p.args:format(vim.fn.shellescape(root))
end

---Default command of the current buffer: JVM project, then filetype, then
---the fallback. Not expanded yet.
---@return string
local function default_command()
	local ft = vim.bo.filetype
	return (JVM_FT[ft] and project_command()) or COMMANDS[ft] or FALLBACK
end

---Point entries at files that exist. Java stack traces only print the file
---name, which would be taken as relative to the cwd and open an empty buffer.
---The file is searched in `dir` and then in its project. Entries that are still
---not found (JDK or library frames) become plain text.
---@param items vim.quickfix.entry[]
---@param dir? string
local function resolve(items, dir)
	local root = dir and vim.fs.root(dir, { { ".git", "pom.xml", "build.gradle", "build.gradle.kts" } })
	local found = {} ---@type table<string, string|false>

	for _, item in ipairs(items) do
		local path = item.valid == 1 and item.bufnr > 0 and vim.api.nvim_buf_get_name(item.bufnr)
		if path and not vim.uv.fs_stat(path) then
			local name = vim.fs.basename(path)
			if found[name] == nil then
				local direct = dir and vim.fs.joinpath(dir, name)
				found[name] = direct and vim.uv.fs_stat(direct) and direct or root and vim.fs.find(name, { path = root, type = "file" })[1] or false
			end
			if found[name] then
				item.bufnr = vim.fn.bufadd(found[name])
			else
				item.bufnr, item.lnum, item.col, item.valid = 0, 0, 0, false
			end
		end
	end
end

---One entry per output line. `text` is the line as printed, which is what the
---list shows. The parsed message goes to `user_data`, and lines that point to a
---file are valid, so they can be jumped to.
---@param output string
---@param dir? string Directory of the file that was run.
---@return vim.quickfix.entry[]
local function parse(output, dir)
	local items = {} ---@type vim.quickfix.entry[]
	for _, line in ipairs(vim.split(output, "\n", { plain = true, trimempty = true })) do
		line = clean(line)
		local item = vim.fn.getqflist({ lines = { line }, efm = EFM }).items[1]
		if item and item.valid == 1 then
			item.user_data, item.text = item.text, line
		else
			item = { text = line, valid = false, type = "" }
		end
		items[#items + 1] = item
	end
	resolve(items, dir)
	return items
end

---`quickfixtextfunc` of these lists: show the output exactly as printed.
---@param info { id: integer, start_idx: integer, end_idx: integer }
---@return string[]
local function raw_text(info)
	local items = vim.fn.getqflist({ id = info.id, items = 0 }).items
	local lines = {}
	for i = info.start_idx, info.end_idx do
		-- An empty string would bring back the default `file|line|` format.
		lines[#lines + 1] = items[i].text == "" and " " or items[i].text
	end
	return lines
end

---Create a new quickfix list. `items` is modified: the footer is appended.
---@param cmd string Used in the list title.
---@param items vim.quickfix.entry[]
---@param footer string
local function set_qflist(cmd, items, footer)
	table.insert(items, { text = footer, valid = 0 })
	vim.fn.setqflist({}, " ", { title = "compilation: " .. cmd, items = items, quickfixtextfunc = raw_text })
end

---Turn the output into the quickfix list and report the result.
---@param run compile.Job
---@param cmd string
---@param output string
---@param code integer Exit code, the source of truth for success or failure.
local function finish(run, cmd, output, code)
	local items = parse(output, run.dir)

	local errors, warnings, first = 0, 0, nil
	for _, item in ipairs(items) do
		local kind = item.type:upper()
		if item.valid == 1 and kind == "W" then
			warnings = warnings + 1
		elseif item.valid == 1 and kind ~= "I" and kind ~= "N" then
			errors = errors + 1
			first = first or item
		end
	end

	set_qflist(cmd, items, ("[Exited %d]"):format(code))

	-- The exit code is the source of truth, not what was parsed.
	local msg
	if code == 0 then
		msg = errors == 0 and "0 errors" or ("exited 0, %d error-like line(s)"):format(errors)
	elseif errors == 0 then
		msg = ("exited %d, no errors parsed (see quickfix)"):format(code)
	elseif errors == 1 and first and first.bufnr > 0 then
		local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(first.bufnr), ":t")
		-- Tracebacks carry no message on the frame; the last line has it.
		local message = first.user_data ~= "" and first.user_data or items[#items].text
		msg = ("%s:%d:%d: %s"):format(name, first.lnum, first.col, vim.trim(message))
	else
		msg = ("%d error(s)"):format(errors)
	end
	if warnings > 0 then
		msg = msg .. (", %d warning(s)"):format(warnings)
	end
	echo(run.progress, code == 0 and "success" or "failed", msg)
end

---Kill the running command and keep its partial output in the quickfix list.
function M.interrupt()
	if not job then
		vim.notify("Compile: nothing is running", vim.log.levels.INFO)
		return
	end
	local run = job
	job = nil
	-- A negative pid signals the whole process group (make, mvn, children).
	local pid = run.obj.pid
	vim.uv.kill(-pid, "sigterm")
	vim.defer_fn(function() vim.uv.kill(-pid, "sigkill") end, KILL_GRACE_MS)
	set_qflist(run.cmd, parse(table.concat(run.chunks), run.dir), "[Interrupted]")
	echo(run.progress, "cancel", "interrupted")
end

---Run a command asynchronously, replacing the one that is running.
---@param template string Command where `%` and friends are expanded.
---@param expanded? string Skips the expansion, to repeat a command outside a
---file buffer.
function M.run(template, expanded)
	local ok, cmd = true, expanded
	if not cmd then
		ok, cmd = pcall(vim.fn.expandcmd, template)
	end
	if not ok then
		vim.notify("Compile: " .. cmd, vim.log.levels.ERROR)
		return
	end
	if vim.o.autowrite then
		---@diagnostic disable-next-line: param-type-mismatch
		pcall(vim.cmd, "silent! wall")
	end
	if job then
		M.interrupt()
	end

	local cwd = assert(vim.uv.cwd())
	-- From quickfix or another special buffer, keep the file's default.
	local default, dir
	if vim.bo.buftype == "" then
		default, dir = default_command(), vim.fn.expand("%:p:h")
	elseif last[cwd] then
		default, dir = last[cwd].default, last[cwd].dir
	end
	last[cwd] = { template = template, cmd = cmd, default = default, dir = dir }

	local run = { progress = { kind = "progress", source = "compile", title = "Compile" }, cmd = cmd, dir = dir, chunks = {} }
	job = run
	echo(run.progress, "running", cmd)

	run.obj = vim.system({ "sh", "-c", "exec 2>&1\n" .. cmd }, {
		cwd = cwd,
		text = true,
		detach = true,
		stdout = function(_, data)
			if not data then
				return
			end
			table.insert(run.chunks, data)
			vim.schedule(function()
				local line = data:match("([^\r\n]+)%s*$")
				if job == run and line then
					echo(run.progress, "running", clean(line))
				end
			end)
		end,
	}, function(res)
		vim.schedule(function()
			-- An interrupted or replaced run is ignored.
			if job ~= run then
				return
			end
			job = nil
			local code = res.signal ~= 0 and 128 + res.signal or res.code
			finish(run, cmd, table.concat(run.chunks), code)
		end)
	end)
end

---Prompt for a command and run it, unless the input is blank.
---@param default string Text pre-filled in the prompt.
local function ask(default)
	vim.ui.input({ prompt = "Compile command: ", default = default, completion = "shellcmd" }, function(input)
		if input and vim.trim(input) ~= "" then
			M.run(input)
		end
	end)
end

---The last command of this directory, if it still applies to the current
---buffer. It stops applying when the file has another default command (other
---language or project).
---@return string? template
---@return string? cmd Expanded command, only outside file buffers.
local function remembered()
	local prev = last[vim.uv.cwd()]
	if not prev then
		return
	end
	if vim.bo.buftype ~= "" then
		return prev.template, prev.cmd
	end
	if prev.default == default_command() then
		return prev.template
	end
end

---Prompt pre-filled with the remembered command or the default of the file.
function M.prompt() ask(remembered() or default_command()) end

---Repeat the remembered command, or run the default of the current file.
---Prompts when nothing was run in this directory.
function M.recompile()
	if not last[vim.uv.cwd()] then
		return M.prompt()
	end
	local template, cmd = remembered()
	M.run(template or default_command(), cmd)
end

local NO_LINE_HL = "QuickFixLine:Normal,CursorLine:Normal"

---Turn off the line highlight in quickfix windows showing a compilation, and
---restore it when the window shows another list (`:colder`, `:grep`, ...).
local function update_line_hl()
	local compiling = vim.startswith(vim.fn.getqflist({ title = 0 }).title, "compilation: ")
	for _, win in ipairs(vim.fn.getwininfo()) do
		if win.quickfix == 1 and win.loclist == 0 then
			local wo = vim.wo[win.winid][0]
			if compiling then
				wo.winhighlight = NO_LINE_HL
			elseif wo.winhighlight == NO_LINE_HL then
				wo.winhighlight = ""
			end
		end
	end
end

---Register the user commands, the keymaps and the autocmds.
function M.setup()
	local command = vim.api.nvim_create_user_command
	command("Compile", function(c)
		if c.args ~= "" then
			M.run(c.args)
		else
			M.prompt()
		end
	end, { nargs = "?", desc = "Compile: run a build command" })
	command("Recompile", M.recompile, { desc = "Compile: rerun the last command" })
	command("CompileInterrupt", M.interrupt, { desc = "Compile: interrupt" })

	local map = vim.keymap.set
	map("n", "<leader>cc", M.prompt, { desc = "Compile (prompt with default)" })
	map("n", "<leader>cr", M.recompile, { desc = "Recompile" })
	map("n", "<leader>cl", function() ask("") end, { desc = "Compile (custom command)" })
	map("n", "<leader>ck", M.interrupt, { desc = "Compile: interrupt" })

	local group = vim.api.nvim_create_augroup("compile_module", { clear = true })

	-- The quickfix buffer gets its filetype again whenever the list changes.
	vim.api.nvim_create_autocmd("FileType", {
		group = group,
		pattern = "qf",
		callback = function() vim.schedule(update_line_hl) end,
	})

	-- Detached commands would survive Neovim without this.
	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = group,
		callback = function()
			if job then
				vim.uv.kill(-job.obj.pid, "sigterm")
			end
		end,
	})
end

return M
