-- lua/modules/statusline.lua

-- Native statusline built on the 'statusline' option, with no plugin.
--
-- Segment functions are exposed as the global `StlLine`, because the
-- statusline string calls them through `v:lua`. `setup()` must run once.
--
-- See: doc/modules.md
-- See: lua/config/keymaps/windows.lua
-- See: :help 'statusline'

---@class Statusline
local M = {}

---@class StlBranchEntry
---@field label string Branch name, `@<sha>` for a detached HEAD, or empty outside a repository.
---@field ts number Seconds, from `now()`, at which `label` was stored.

-- Keyed by the directory the git command runs in, so frequent BufEnter and
-- WinEnter events reuse the label instead of spawning git every time.
---@type table<string, StlBranchEntry>
local branch_cache = {}

---Seconds a cached branch label is trusted before git is queried again.
---@type number
local BRANCH_TTL = 30

---Size in bytes below which the file size segment stays empty (1 MiB).
---@type number
local FILE_SIZE_MIN = 1024 * 1024

-- Beyond this many matches the search total is shown as `>999`, so huge files
-- stay cheap to redraw.
---@type integer
local SEARCH_MAXCOUNT = 999

-- Keys are `mode()` codes: `v` charwise, `V` linewise, `\22` is CTRL-V
-- (blockwise), and likewise `s`, `S` and `\19` (CTRL-S) for Select mode.
---@type table<string, boolean>
local SELECTION_MODES = {
	v = true,
	V = true,
	["\22"] = true,
	s = true,
	S = true,
	["\19"] = true,
}

-- Full path with `$HOME` shown as `~`. `%<` marks where the line is truncated
-- first when the window is too narrow.
---@type string
local PATH = "%<%{bufname() ==# '' ? '[No Name]' : fnamemodify(bufname(), ':p:~')}"

-- Line,column padded to a fixed width, so the percentage next to it does not
-- move while the column grows from 9 to 10, as in the Vim ruler. `%P` is
-- always three characters wide (`Top`, `Bot`, `All` or `42%`).
---@type string
local RULER = "%-10.(%l,%c%V%) %P "

-- Only the format is built here; the `%{...}` items are evaluated on every
-- redraw, once per window. Functions called through `v:lua` run with the window
-- being drawn as the current one, so `b:` and `vim.b` refer to its buffer.
---@type string
local ACTIVE = table.concat({
	" ",
	PATH,
	"%{v:lua.StlLine.flags()}",
	"%{v:lua.StlLine.major()}",
	"%{v:lua.StlLine.branch()}",
	"%=",
	"%{reg_recording() !=# '' ? 'REC@' . reg_recording() . '   ' : ''}",
	"%{v:lua.StlLine.selection()}",
	"%{v:lua.StlLine.search()}",
	-- "%{v:lua.StlLine.diag()}",
	"%{get(t:, 'zoomed', 0) ? '[Z]   ' : ''}",
	"%{get(b:, 'sl_file_size', '')}",
	"%{v:lua.StlLine.fileinfo()}",
	RULER,
})

-- Used for every window except the current one.
---@type string
local INACTIVE = " " .. PATH .. "%{v:lua.StlLine.flags()}%=" .. RULER

---Monotonic wall-clock time in seconds. `os.clock()` is not usable for the
---cache TTL: it measures CPU time, which barely advances while Neovim is idle.
---@return number
local function now() return vim.uv.hrtime() / 1e9 end

---Store the branch label in `b:git_branch` and redraw the statusline. Scheduled,
---because callers run inside `vim.system` callbacks, where the API is restricted.
---@param buf integer
---@param label string An empty string clears the label.
local function set_branch(buf, label)
	vim.schedule(function()
		if vim.api.nvim_buf_is_valid(buf) then
			vim.b[buf].git_branch = label
			vim.cmd.redrawstatus()
		end
	end)
end

---Cache `label` for `dir` and show it in `buf`.
---@param dir string
---@param buf integer
---@param label string
local function remember(dir, buf, label)
	branch_cache[dir] = { label = label, ts = now() }
	set_branch(buf, label)
end

---Run `git <args>` asynchronously in `dir`.
---@param args string[] Git arguments, without the leading `git`.
---@param dir string
---@param cb fun(res: vim.SystemCompleted)
---@return boolean ok `false` if the process could not be started.
---@return vim.SystemObj|string result
local function git(args, dir, cb)
	local cmd = vim.list_extend({ "git" }, args)
	return pcall(vim.system, cmd, { cwd = dir, text = true }, cb)
end

---Refresh `b:git_branch` for `buf` without blocking. Buffers with a file use the
---file's directory, the others use the current working directory.
---
---`symbolic-ref` fails on a detached HEAD, in which case the short commit hash
---is shown as `@<sha>`. Outside a repository both commands fail and the label
---is empty.
---@param buf? integer Defaults to the current buffer.
local function update_branch(buf)
	buf = (buf and buf > 0) and buf or vim.api.nvim_get_current_buf()
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end

	local name = vim.api.nvim_buf_get_name(buf)
	local dir = vim.uv.cwd()
	if name ~= "" and vim.bo[buf].buftype == "" then
		dir = vim.fs.dirname(name)
	end
	if not dir or vim.fn.isdirectory(dir) == 0 then
		vim.b[buf].git_branch = ""
		return
	end

	local cached = branch_cache[dir]
	if cached and (now() - cached.ts) < BRANCH_TTL then
		vim.b[buf].git_branch = cached.label
		return
	end
	local stale = cached and cached.label or ""

	local started = git({ "symbolic-ref", "--short", "-q", "HEAD" }, dir, function(res)
		if res.code == 0 then
			return remember(dir, buf, vim.trim(res.stdout))
		end
		local ok = git(
			{ "rev-parse", "--short", "HEAD" },
			dir,
			function(r2) remember(dir, buf, r2.code == 0 and ("@" .. vim.trim(r2.stdout)) or "") end
		)
		if not ok then
			remember(dir, buf, "")
		end
	end)

	-- The new label arrives asynchronously, so the old one stays visible
	-- meanwhile to avoid flicker when the cache expires.
	if started and stale ~= "" then
		vim.b[buf].git_branch = stale
	end
end

---@param buf integer
---@param size_str string
local function set_file_size(buf, size_str)
	if vim.api.nvim_buf_is_valid(buf) then
		vim.b[buf].sl_file_size = size_str
	end
end

---Refresh `b:sl_file_size` with the size on disk, such as `1.4M   `, using the
---largest unit below 1024. Small files and special buffers stay empty.
---@param buf? integer Defaults to the current buffer.
local function update_file_size(buf)
	buf = (buf and buf > 0) and buf or vim.api.nvim_get_current_buf()
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end

	local name = vim.api.nvim_buf_get_name(buf)
	if name == "" or vim.bo[buf].buftype ~= "" then
		set_file_size(buf, "")
		return
	end

	local size = vim.fn.getfsize(name)
	if size == nil or size < FILE_SIZE_MIN then
		set_file_size(buf, "")
		return
	end

	local units = { "B", "K", "M", "G", "T" }
	local i = 1
	while size >= 1024 and i < #units do
		size = size / 1024
		i = i + 1
	end

	set_file_size(buf, string.format("%.1f%s   ", size, units[i]))
end

---Buffer flags such as ` [+]`, ` [RO]` or ` [Help][RO]`, in the order Vim draws
---them. Empty for a regular, unmodified buffer, so no space is left behind.
---
---`[-]` marks a buffer that is not modifiable, which `[RO]` alone does not
---cover.
---@return string
function M.flags()
	local f = ""
	if vim.bo.buftype == "help" then
		f = f .. "[Help]"
	end
	if vim.wo.previewwindow then
		f = f .. "[Preview]"
	end
	if vim.bo.readonly then
		f = f .. "[RO]"
	end
	if vim.bo.modified then
		f = f .. "[+]"
	elseif not vim.bo.modifiable then
		f = f .. "[-]"
	end
	return f ~= "" and (" " .. f) or ""
end

---Encoding and line endings such as `[latin1,dos]   `, shown only when either
---differs from `utf-8` and `unix`. A buffer without a file uses the global
---'encoding', since 'fileencoding' is empty there.
---@return string
function M.fileinfo()
	local enc = vim.bo.fileencoding ~= "" and vim.bo.fileencoding or vim.o.encoding
	local ff = vim.bo.fileformat
	if enc == "utf-8" and ff == "unix" then
		return ""
	end
	return string.format("[%s,%s]   ", enc, ff)
end

---Capitalized filetype in parentheses, such as `   (Lua)`, or `   (Fundamental)`
---when there is no filetype, as Emacs names a buffer without a mode.
---@return string
function M.major()
	local ft = vim.bo.filetype
	if ft == "" then
		return "   (Fundamental)"
	end
	return "   (" .. ft:sub(1, 1):upper() .. ft:sub(2) .. ")"
end

---Branch label of the buffer being drawn, such as `   Git-main`, or
---`   Git-@3f2a9c1` on a detached HEAD. Empty outside a repository.
---@return string
function M.branch()
	local b = vim.b.git_branch
	return (b and b ~= "") and ("   Git-" .. b) or ""
end

---Diagnostic counts of the current buffer as `[E<errors> W<warnings>]   `, or an
---empty string when there are no errors or warnings.
---@return string
function M.diag()
	local c = vim.diagnostic.count(0)
	local e = c[vim.diagnostic.severity.ERROR] or 0
	local w = c[vim.diagnostic.severity.WARN] or 0
	if e == 0 and w == 0 then
		return ""
	end
	return string.format("[E%d W%d]   ", e, w)
end

---Size of the current Visual or Select selection, such as `4L 63C   `. Empty
---outside those modes and when the line being drawn belongs to another window,
---since the selection only exists in the current one.
---@return string
function M.selection()
	local winid = vim.g.statusline_winid
	if winid and winid ~= vim.api.nvim_get_current_win() then
		return ""
	end
	if not SELECTION_MODES[vim.fn.mode()] then
		return ""
	end
	local lines = math.abs(vim.fn.line("v") - vim.fn.line(".")) + 1
	local chars = vim.fn.wordcount().visual_chars or 0
	return string.format("%dL %dC   ", lines, chars)
end

---Search match counter such as `[3/12]   `, shown only in the current window
---while 'hlsearch' is active.
---
---`searchcount().incomplete` is 1 when the count timed out (total unknown) and
---2 when it passed `maxcount`.
---@return string
function M.search()
	local winid = vim.g.statusline_winid
	if winid and winid ~= vim.api.nvim_get_current_win() then
		return ""
	end
	if vim.v.hlsearch == 0 then
		return ""
	end
	local ok, sc = pcall(vim.fn.searchcount, { maxcount = SEARCH_MAXCOUNT, timeout = 100 })
	if not ok or not sc or (sc.total or 0) == 0 then
		return ""
	end
	local max = sc.maxcount
	local cur = sc.current > max and (">" .. max) or tostring(sc.current)
	local total
	if sc.incomplete == 1 then
		total = "?"
	elseif sc.incomplete == 2 or sc.total > max then
		total = ">" .. max
	else
		total = tostring(sc.total)
	end
	return string.format("[%s/%s]   ", cur, total)
end

---Statusline format for the window being drawn. Installed through `%!`, which
---runs this per window, so no option has to be swapped when focus changes.
---@return string
function M.render()
	if vim.g.statusline_winid ~= vim.api.nvim_get_current_win() then
		return INACTIVE
	end
	return ACTIVE
end

---Install the statusline and the autocmds that keep it up to date. Also hides
---the native search count, which would otherwise show in the command line.
function M.setup()
	_G.StlLine = M

	vim.opt.laststatus = 2
	vim.opt.showmode = true
	vim.opt.shortmess:append("S")
	vim.opt.statusline = "%!v:lua.StlLine.render()"

	local group = vim.api.nvim_create_augroup("StatuslineBranch", { clear = true })

	-- Writes may come from fugitive operations such as commit or checkout, so the
	-- saved buffer's directory is dropped. Registered before the refresh below,
	-- because autocmds of one event run in creation order.
	vim.api.nvim_create_autocmd("BufWritePost", {
		group = group,
		callback = function(args)
			local name = vim.api.nvim_buf_get_name(args.buf)
			if name ~= "" then
				branch_cache[vim.fs.dirname(name)] = nil
			end
		end,
	})

	-- `:cd` changes what the current directory means for unnamed and special
	-- buffers, so every cached label is dropped.
	vim.api.nvim_create_autocmd("DirChanged", {
		group = group,
		callback = function() branch_cache = {} end,
	})

	vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "FocusGained", "DirChanged" }, {
		group = group,
		callback = function(args)
			update_branch(args.buf)
			update_file_size(args.buf)
		end,
	})

	vim.api.nvim_create_autocmd("FileChangedShellPost", {
		group = group,
		callback = function(args) update_file_size(args.buf) end,
	})

	-- The selection size appears and disappears with the mode.
	vim.api.nvim_create_autocmd({ "ModeChanged", "DiagnosticChanged", "RecordingEnter", "RecordingLeave" }, {
		group = group,
		callback = function() vim.cmd.redrawstatus() end,
	})

	-- CmdlineLeave fires before the command runs, so the redraw is scheduled to
	-- let `v:hlsearch` and the search register reflect the new state.
	vim.api.nvim_create_autocmd("CmdlineLeave", {
		group = group,
		pattern = { "/", "?", ":" },
		callback = function()
			vim.schedule(function() vim.cmd.redrawstatus() end)
		end,
	})

	update_branch()
	update_file_size()
end

return M
