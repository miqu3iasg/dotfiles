-- lua/lib/search.lua

-- Native file finding through 'findfunc', fuzzy file finding in predefined
-- directories, and actions on every match of the last search pattern. Call
-- `setup()` once, then use the other functions from keymaps.
--
-- See: lua/config/keymaps/search.lua
-- See: lua/config/autocmds.lua
-- See: :help matchbufline()
-- See: :help 'findfunc'

local M = {}

---Directory names left out of the file list and of the git grep, matching
---'wildignore' in options.lua.
M.exclude = { ".git", "node_modules", "target", "dist" }

---Configure the fallback `grepprg` and `grepformat` for when ripgrep is
---missing, and hook `:find` up to the project file list.
function M.setup()
	if vim.fn.executable("rg") ~= 1 then
		vim.o.grepprg = "grep -rIn --exclude-dir=.git $* ."
		vim.o.grepformat = "%f:%l:%m"
	end

	if vim.fn.exists("&findfunc") == 1 then
		vim.o.findfunc = "v:lua.require'lib.search'.findfunc"
	end
end

---Get the text of the current visual selection. Must be called while still in
---visual mode, since it reads the mode and the `v` mark.
---@return string
function M.get_selection()
	local region = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
	return table.concat(region, "\n")
end

---Root of the git project that holds the current buffer, or the cwd outside one.
---@return string
function M.root() return vim.fs.root(0, ".git") or vim.uv.cwd() end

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
---directory.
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

---`find_in()` on the project root, whatever the cwd is.
function M.find_root() M.find_in(vim.fn.fnamemodify(M.root(), ":~")) end

---How many recent files `open_recent()` can pick by number.
M.recent_limit = 10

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
---Covers all recent files, not only the first `M.recent_limit`.
---@param lead string
---@return string[]
function M.recent_files(lead)
	local list = existing_recent()
	return lead == "" and list or vim.fn.matchfuzzy(list, lead)
end

---Open a recent file given its number in the recent list or its path.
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
