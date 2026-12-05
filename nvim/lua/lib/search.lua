-- lua/lib/search.lua

-- Project and buffer search through `:grep`, `:vimgrep` and `:lvimgrep`,
-- native file finding through 'findfunc', fuzzy file finding in predefined
-- directories, recent files commands, and actions on every match of the last
-- search pattern. Call `setup()` once, then use the other functions from
-- keymaps.
--
-- See: doc/lib.md
-- See: lua/config/keymaps/search.lua
-- See: lua/config/autocmds.lua
-- See: :help matchbufline()
-- See: :help 'findfunc'

local M = {}

---Directory names left out of the file list, matching 'wildignore' in options.lua.
M.exclude = { ".git", "node_modules", "target", "dist" }

---Configure the fallback `grepprg` and `grepformat` for when ripgrep is missing,
---hook `:find` up to the project file list, and define the `:Recent` and
---`:RecentList` commands.
function M.setup()
	if vim.fn.executable("rg") ~= 1 then
		vim.o.grepprg = "grep -rIn --exclude-dir=.git $* ."
		vim.o.grepformat = "%f:%l:%m"
	end

	if vim.fn.exists("&findfunc") == 1 then
		vim.o.findfunc = "v:lua.require'lib.search'.findfunc"
	end

	-- New or removed files must show up in `:find` without waiting for the TTL.
	vim.api.nvim_create_autocmd({ "BufWritePost", "FocusGained", "DirChanged" }, {
		group = vim.api.nvim_create_augroup("lib_search_files", { clear = true }),
		callback = M.invalidate_files,
	})

	vim.api.nvim_create_user_command("Recent", function(opts) M.open_recent(opts.args) end, {
		nargs = 1,
		complete = M.recent_files,
		desc = "Open a recent file by number or path",
	})

	vim.api.nvim_create_user_command("RecentList", function() M.list_recent() end, {
		nargs = 0,
		desc = "List the last recent files",
	})

	-- User commands must start with an uppercase letter, so `:recent` is an
	-- abbreviation that only expands when it is the first word of the command line.
	vim.cmd([[cnoreabbrev <expr> recent (getcmdtype() == ':' && getcmdline() ==# 'recent') ? 'Recent' : 'recent']])
end

---Get the text of the current visual selection. Must be called while still in
---visual mode, since it reads the mode and the `v` mark.
---@return string
function M.get_selection()
	local region = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
	return table.concat(region, "\n")
end

---Run a full `:grep`-style command line, emptying the list first because a
---failed command would keep the previous one.
---@param command string Command line passed to `:silent`, such as `grep! -w -- foo`.
---@param label string Pattern shown in the no-match notification.
function M.run(command, label)
	vim.fn.setqflist({}, " ")
	vim.cmd(("silent %s"):format(command))
	vim.cmd("redraw!")

	if #vim.fn.getqflist() == 0 then
		-- An empty list does not close the window by itself, so a no-match
		-- leaves behind a useless empty window otherwise.
		vim.cmd("cclose")
		vim.notify("No matches for: " .. label, vim.log.levels.WARN)
	end
end

---Run `:grep` in the project for `pattern`, which is shell-escaped, so it is
---safe to pass raw user input.
---@param pattern string
---@param flags? string Extra flags for the grep program, such as `-F -w`.
function M.grep(pattern, flags)
	if pattern == "" then
		return
	end

	M.run(("grep! %s -- %s"):format(flags or "", vim.fn.shellescape(pattern, true)), pattern)
end

---Run `:lvimgrep` on the current buffer and open the location list when there
---are results. The pattern is a Vim regex, matched as-is.
---@param pattern string
function M.buffer_grep(pattern)
	if pattern == "" then
		return
	end

	-- A failed command keeps the previous list, so it is emptied first.
	vim.fn.setloclist(0, {}, " ")
	local ok = pcall(vim.cmd, ("lvimgrep /%s/j %%"):format(vim.fn.escape(pattern, "/")))
	if ok and #vim.fn.getloclist(0) > 0 then
		vim.cmd("lopen")
	else
		vim.cmd("lclose")
		vim.notify("No matches for: " .. pattern, vim.log.levels.WARN)
	end
end

---Run `:vimgrep` in the project, which works even without ripgrep installed.
---@param pattern string
function M.vimgrep(pattern)
	if pattern == "" then
		return
	end

	-- A failed command keeps the previous list, so it is emptied first.
	vim.fn.setqflist({}, " ")
	local ok = pcall(vim.cmd, ("silent vimgrep! /%s/j **/*"):format(vim.fn.escape(pattern, "/")))
	if not ok or #vim.fn.getqflist() == 0 then
		vim.cmd("cclose")
		vim.notify("No matches for: " .. pattern, vim.log.levels.WARN)
	end
end

local FILES_TTL_MS = 30000
local caches = {} -- [root] = { at = ms, files = string[] }

---List the files of `root` with ripgrep (which honors `.gitignore`), falling
---back to a plain directory walk when ripgrep is missing or fails. The paths
---are relative to `root`.
---@param root string
---@return string[]
local function list_files(root)
	if vim.fn.executable("rg") == 1 then
		local cmd = { "rg", "--files", "--hidden" }
		for _, name in ipairs(M.exclude) do
			vim.list_extend(cmd, { "--glob", "!" .. name })
		end
		local res = vim.system(cmd, { cwd = root, text = true }):wait()
		if res.code == 0 then
			return vim.split(res.stdout, "\n", { trimempty = true })
		end
	end

	local excluded = {}
	for _, name in ipairs(M.exclude) do
		excluded[name] = true
	end
	local files = {}
	local walk = vim.fs.dir(root, {
		depth = math.huge,
		skip = function(dir) return not excluded[vim.fs.basename(dir)] end,
	})
	for name, kind in walk do
		if kind == "file" then
			files[#files + 1] = name
		end
	end
	return files
end

---Drop the cached file lists, for every root, so the next search rebuilds them.
function M.invalidate_files() caches = {} end

---Return the file list of `root` (the cwd by default), cached for a short time.
---@param root? string
---@return string[]
function M.files(root)
	root = root or vim.uv.cwd()
	local now = vim.uv.now()
	local c = caches[root]
	if not c or now - c.at > FILES_TTL_MS then
		c = { at = now, files = list_files(root) }
		caches[root] = c
	end
	return c.files
end

---'findfunc' implementation: fuzzy-matches the cwd files against `cmdarg`.
---Used by `:find`, `:sfind` and `:tabfind`.
---@param cmdarg string
---@return string[]
function M.findfunc(cmdarg, _)
	local files = M.files()
	if cmdarg == "" then
		return files
	end
	return vim.fn.matchfuzzy(files, cmdarg)
end

---Directory of the search in progress; `nil` outside `find_in()`.
---@type string|nil
local finder_root = nil

---Completion of the `find_in()` prompt: fuzzy over the files of the active
---directory. It must be reachable through `v:lua`, so it is public.
---@param lead string
---@return string[]
function M.complete_finder(lead)
	local files = M.files(finder_root)
	if lead == "" then
		return files
	end
	return vim.fn.matchfuzzy(files, lead)
end

---Ask for a file with fuzzy completion in `dir` and open it, from any
---directory. The prompt shows where the search happens, such as
---`Find file (~/dev/repos/studies): `. Completion opens with `<Tab>`.
---@param dir string
function M.find_in(dir)
	local root = vim.fs.normalize(dir)
	finder_root = root

	local ok, answer = pcall(vim.fn.input, {
		prompt = (":edit %s/"):format(dir),
		completion = "customlist,v:lua.require'lib.search'.complete_finder",
		cancelreturn = "",
	})
	finder_root = nil
	if not ok or answer == "" then
		return
	end

	-- Enter without picking from the menu leaves only the typed text, which
	-- is not a path. In that case the best fuzzy result wins.
	local path = vim.fs.joinpath(root, answer)
	if not vim.uv.fs_stat(path) then
		local best = vim.fn.matchfuzzy(M.files(root), answer)[1]
		if not best then
			vim.notify("No file matches: " .. answer, vim.log.levels.WARN)
			return
		end
		path = vim.fs.joinpath(root, best)
	end

	vim.cmd.edit(vim.fn.fnameescape(path))
end

---How many recent files `list_recent()` lists and `open_recent()` can pick by number.
M.recent_limit = 20

---Recently opened files that still exist, relative to the cwd, most recent first.
---@return string[]
local function existing_recent()
	local seen, list = {}, {}
	for _, f in ipairs(vim.v.oldfiles) do
		local rel = vim.fn.fnamemodify(f, ":.")
		if not seen[rel] and vim.uv.fs_stat(f) then
			seen[rel] = true
			list[#list + 1] = rel
		end
	end
	return list
end

---Complete recently opened files that still exist, fuzzy-matched against `lead`.
---Covers all recent files, not only the ones listed by `list_recent()`.
---@param lead string
---@return string[]
function M.recent_files(lead)
	local list = existing_recent()
	return lead == "" and list or vim.fn.matchfuzzy(list, lead)
end

---Print the last `M.recent_limit` recent files, numbered like `:ls`.
function M.list_recent()
	local list = vim.list_slice(existing_recent(), 1, M.recent_limit)
	if #list == 0 then
		vim.notify("No recent files", vim.log.levels.WARN)
		return
	end

	local lines = {}
	for i, f in ipairs(list) do
		lines[#lines + 1] = ("%3d  %s"):format(i, f)
	end
	vim.api.nvim_echo({ { table.concat(lines, "\n") } }, false, {})
end

---Open a recent file given its number in the `list_recent()` list or its path.
---@param arg string
function M.open_recent(arg)
	local n = tonumber(arg)
	if n then
		local list = vim.list_slice(existing_recent(), 1, M.recent_limit)
		if not list[n] then
			vim.notify("No recent file #" .. n, vim.log.levels.WARN)
			return
		end
		arg = list[n]
	end
	vim.cmd.edit(vim.fn.fnameescape(arg))
end

---Return the last search pattern, notifying when there is none
---@return string|nil pattern
local function last_pattern()
	local pat = vim.fn.getreg("/")
	if pat == "" then
		vim.notify("No previous search pattern", vim.log.levels.WARN)
		return nil
	end
	return pat
end

---Prefix a pattern with a case flag, so `matchbufline()` follows 'smartcase'
---the way a search does, since the function itself ignores it
---@param pat string
---@return string
local function with_case(pat)
	if pat:find("\\[cC]") then
		return pat
	end
	-- Uppercase letters after a backslash, such as `\S`, do not count.
	local bare = pat:gsub("\\.", "")
	if vim.o.ignorecase and not (vim.o.smartcase and bare:find("%u")) then
		return "\\c" .. pat
	end
	return "\\C" .. pat
end

---Yank every match of the last search pattern into a register, one per line
---Matches that span more than one line are not supported
---@param reg? string Register name, `"` by default.
function M.yank_matches(reg)
	local pat = last_pattern()
	if not pat then
		return
	end

	local found = vim.fn.matchbufline(vim.api.nvim_get_current_buf(), with_case(pat), 1, "$")
	if #found == 0 then
		vim.notify("No matches", vim.log.levels.WARN)
		return
	end

	local texts = vim.tbl_map(function(m) return m.text end, found)
	vim.fn.setreg(reg or '"', texts, "l")
	vim.notify(("Yanked %d matches"):format(#texts))
end

---Delete every match of the last search pattern in the buffer, keeping the
---cursor, the jumplist and the search pattern untouched
function M.delete_matches()
	if not last_pattern() then
		return
	end

	local view = vim.fn.winsaveview()
	-- An empty pattern in `:s` means the last search pattern.
	local ok, err = pcall(vim.cmd, "keeppatterns keepjumps %s///ge")
	vim.fn.winrestview(view)

	if not ok then
		vim.notify(tostring(err), vim.log.levels.ERROR)
	end
end

return M
