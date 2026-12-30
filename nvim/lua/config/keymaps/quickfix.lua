-- lua/config/keymaps/quickfix.lua

-- Quickfix and location list keymaps for navigating entries and toggling the
-- lists. Keys used inside the quickfix window live in after/ftplugin/qf.lua.
--
-- See: after/ftplugin/qf.lua
-- See: lua/config/keymaps/search.lua
-- See: :help quickfix
-- See: :help location-list

local km = vim.keymap.set

---Whether the current window is a location list window.
---@return boolean
local function in_loclist() return vim.fn.getwininfo(vim.fn.win_getid())[1].loclist == 1 end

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

-- Quickfix list

km("n", "<leader>q", toggle_qflist, { desc = "Toggle quickfix list" })

km("n", "]q", "<cmd>cnext<cr>zz", { desc = "Next quickfix item" })
km("n", "[q", "<cmd>cprev<cr>zz", { desc = "Previous quickfix item" })

-- Location list

km("n", "<leader>l", toggle_loclist, { desc = "Toggle location list" })

km("n", "]l", "<cmd>lnext<cr>zz", { desc = "Next location list item" })
km("n", "[l", "<cmd>lprev<cr>zz", { desc = "Previous location list item" })

-- Opens `:cdo s/|/gce | update` with the cursor at the bar. `:cdo` substitutes only
-- on the lines of the list, and the `c` flag asks before each change (y/n/a/q, and
-- `<C-c>` stops everything). Type `old/new`, or just `/new` to reuse the last search.
local replace_tail = "/gce | update"
km("n", "<leader>sq", ":cdo s/" .. replace_tail .. ("<Left>"):rep(#replace_tail), { desc = "Replace on the lines of the quickfix list, asking first" })
km("n", "<leader>sl", ":ldo s/" .. replace_tail .. ("<Left>"):rep(#replace_tail), { desc = "Replace on the lines of the location list, asking first" })


