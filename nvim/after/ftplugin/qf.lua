-- after/ftplugin/qf.lua

-- Buffer-local keys for the quickfix window: navigating entries and editing
-- the list window. Auto-loaded when the `qf` filetype opens, so the keys are
-- naturally buffer-local.
--
-- See: lua/config/keymaps/quickfix.lua
-- See: :help quickfix
-- See: :help location-list

local km = vim.keymap.set
local bmap = require("lib.keys").bmap

---Whether the current window is a location list window.
---@return boolean
local function in_loclist() return vim.fn.getwininfo(vim.fn.win_getid())[1].loclist == 1 end

---Delete the entries between `first` and `last` from the list that owns the
---current window, which is the location list when the window is one.
---@param first integer First line to delete.
---@param last integer Last line to delete.
local function delete_entries(first, last)
	local win = vim.fn.win_getid()
	local is_loclist = in_loclist()

	-- `getqflist` takes no window id, so the two calls cannot be unified.

	local items = is_loclist and vim.fn.getloclist(win) or vim.fn.getqflist()
	local title = is_loclist and vim.fn.getloclist(win, { title = 0 }).title or vim.fn.getqflist({ title = 0 }).title

	for i = last, first, -1 do
		table.remove(items, i)
	end

	-- The "r" action replaces the current list instead of pushing a new one
	-- onto the history, so `:colder` and `:cnewer` are not polluted.
	if is_loclist then
		vim.fn.setloclist(win, {}, "r", { items = items, title = title })
	else
		vim.fn.setqflist({}, "r", { items = items, title = title })
	end

	-- Keep the cursor near where the deleted entries were.
	local count = #items
	if count > 0 then
		vim.api.nvim_win_set_cursor(0, { math.min(first, count), 0 })
	end
end

---Run a list history command (`colder`, `cnewer`, ...) and report quietly when
---there is nothing older or newer, instead of raising the Vim error.
---@param quickfix_cmd string Command for the quickfix list.
---@param loclist_cmd string Command for the location list.
local function step_history(quickfix_cmd, loclist_cmd)
	local ok, err = pcall(vim.cmd, in_loclist() and loclist_cmd or quickfix_cmd)
	if not ok then
		local msg = tostring(err):match("E%d+:.*") or tostring(err)
		vim.notify(msg, vim.log.levels.INFO)
	end
end

---Keys inside the list window are buffer-local, so they live here, auto-loaded
---when the `qf` filetype opens. They work for both the quickfix and the
---location list window.
bmap("n", "dd", function()
	local line = vim.fn.line(".")
	delete_entries(line, line)
end, "Delete entry under cursor")

bmap("x", "d", function()
	local first, last = vim.fn.line("v"), vim.fn.line(".")
	if first > last then
		first, last = last, first
	end
	vim.cmd("normal! \27") -- leave visual mode
	delete_entries(first, last)
end, "Delete selected entries")

bmap("n", "<Tab>", "za", "Toggle the fold of the current file")
bmap("n", "<S-Tab>", "zA", "Toggle the folds of the current file recursively")

bmap("n", "o", "<cr><C-w>p", "Open entry and stay in the list")

bmap("n", "{", function() step_history("colder", "lolder") end, "Older list")
bmap("n", "}", function() step_history("cnewer", "lnewer") end, "Newer list")
