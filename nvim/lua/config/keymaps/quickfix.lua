-- lua/config/keymaps/quickfix.lua

-- Quickfix and location list keymaps, for navigating entries and for editing
-- the list window.
--
-- See: lua/config/keymaps/search.lua
-- See: :help quickfix
-- See: :help location-list
-- See: lua/config/autocmds.lua

local km = vim.keymap.set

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

---Return the entry under the cursor in the list window, if any.
---@return table|nil
local function entry_under_cursor()
	local win = vim.fn.win_getid()
	local items = in_loclist() and vim.fn.getloclist(win) or vim.fn.getqflist()
	return items[vim.fn.line(".")]
end

---Toggle the quickfix list.
local function toggle_qflist()
	local qf_win = vim.fn.getqflist({ winid = 0 }).winid
	if qf_win ~= 0 then
		vim.cmd("cclose")
	else
		vim.cmd("copen")
	end
end

---Toggle the location list of the current window.
local function toggle_loclist()
	local loc_win = vim.fn.getloclist(0, { winid = 0 }).winid
	if loc_win ~= 0 then
		vim.cmd("lclose")
		return
	end

	-- `:lopen` fails with E776 when the window has no location list.
	local ok = pcall(vim.cmd, "lopen")
	if not ok then
		vim.notify("No location list for this window", vim.log.levels.INFO)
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

-- Quickfix list

km("n", "<leader>q", toggle_qflist, { desc = "Toggle quickfix list" })

km("n", "]q", "<cmd>cnext<cr>zz", { desc = "Next quickfix item" })
km("n", "[q", "<cmd>cprev<cr>zz", { desc = "Previous quickfix item" })
km("n", "]Q", "<cmd>clast<cr>zz", { desc = "Last quickfix item" })
km("n", "[Q", "<cmd>cfirst<cr>zz", { desc = "First quickfix item" })

km("n", "<leader>s[", "<cmd>colder<cr>", { desc = "Older quickfix list" })
km("n", "<leader>s]", "<cmd>cnewer<cr>", { desc = "Newer quickfix list" })

-- Location list

km("n", "<leader>l", toggle_loclist, { desc = "Toggle location list" })

km("n", "]l", "<cmd>lnext<cr>zz", { desc = "Next location list item" })
km("n", "[l", "<cmd>lprev<cr>zz", { desc = "Previous location list item" })
km("n", "]L", "<cmd>llast<cr>zz", { desc = "Last location list item" })
km("n", "[L", "<cmd>lfirst<cr>zz", { desc = "First location list item" })

km("n", "<leader>l[", "<cmd>lolder<cr>", { desc = "Older location list" })
km("n", "<leader>l]", "<cmd>lnewer<cr>", { desc = "Newer location list" })

-- Opens `:cdo s/|/gce | update` with the cursor at the bar. `:cdo` substitutes only
-- on the lines of the list, and the `c` flag asks before each change (y/n/a/q, and
-- `<C-c>` stops everything). Type `old/new`, or just `/new` to reuse the last search.
local replace_tail = "/gce | update"
km("n", "<leader>sq", ":cdo s/" .. replace_tail .. ("<Left>"):rep(#replace_tail), { desc = "Replace on the lines of the quickfix list, asking first" })
km("n", "<leader>sl", ":ldo s/" .. replace_tail .. ("<Left>"):rep(#replace_tail), { desc = "Replace on the lines of the location list, asking first" })

-- Keys inside the list window are buffer-local, so they are set when the
-- window opens. They work for both the quickfix and the location list window.
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("cg/quickfix_keys", { clear = true }),
	desc = "Set the keys of the quickfix window",
	pattern = "qf",
	callback = function(args)
		local function map(mode, lhs, rhs, desc) km(mode, lhs, rhs, { buffer = args.buf, silent = true, desc = desc }) end

		map("n", "dd", function()
			local line = vim.fn.line(".")
			delete_entries(line, line)
		end, "Delete entry under cursor")

		map("x", "d", function()
			local first, last = vim.fn.line("v"), vim.fn.line(".")
			if first > last then
				first, last = last, first
			end
			vim.cmd("normal! \27") -- leave visual mode
			delete_entries(first, last)
		end, "Delete selected entries")

		map("n", "<Tab>", "za", "Toggle the fold of the current file")
		map("n", "<S-Tab>", "zA", "Toggle the folds of the current file recursively")

		map("n", "o", "<cr><C-w>p", "Open entry and stay in the list")

		map("n", "<C-s>", function()
			local item = entry_under_cursor()
			if not item or item.bufnr == 0 then
				return
			end
			vim.cmd("wincmd p")
			vim.cmd("split")
			vim.cmd("buffer " .. item.bufnr)
			vim.api.nvim_win_set_cursor(0, { math.max(item.lnum, 1), math.max(item.col - 1, 0) })
			vim.cmd("normal! zz")
		end, "Open entry in a horizontal split")

		map("n", "<C-v>", function()
			local item = entry_under_cursor()
			if not item or item.bufnr == 0 then
				return
			end
			vim.cmd("wincmd p")
			vim.cmd("vsplit")
			vim.cmd("buffer " .. item.bufnr)
			vim.api.nvim_win_set_cursor(0, { math.max(item.lnum, 1), math.max(item.col - 1, 0) })
			vim.cmd("normal! zz")
		end, "Open entry in a vertical split")

		map("n", "{", function() step_history("colder", "lolder") end, "Older list")
		map("n", "}", function() step_history("cnewer", "lnewer") end, "Newer list")
	end,
})
