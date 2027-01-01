-- lua/plugins/git.lua

-- Git inside Neovim, through vim-fugitive for repository operations.
--
-- Destructive remote operations are left to the terminal.
--
-- Git comes from the distribution.
--
-- $ sudo pacman -S git
--
-- See: lua/config/pack.lua (diffs.nvim)
-- See: lua/lib/git_log.lua
-- See: https://github.com/tpope/vim-fugitive

local map = require("lib.keys").map
local log = require("lib.git_log")

---Return the ordered visual selection range
---@return integer first
---@return integer last
local function visual_range()
	local a, b = vim.fn.line("."), vim.fn.line("v")
	return math.min(a, b), math.max(a, b)
end

---Run `fn` with the visual selection, leaving visual mode first since that
---clears the selection
---@param fn fun(first: integer, last: integer)
---@return fun()
local function on_selection(fn)
	return function()
		local first, last = visual_range()
		vim.cmd("normal! \27")
		fn(first, last)
		vim.cmd("redraw!")
	end
end

map("n", "<leader>gg", "<cmd>silent tab Git<cr>", "Git status")
map("n", "<leader>ga", "<cmd>silent Gwrite<cr>", "Stage current file")
map("n", "<leader>gu", "<cmd>Gread<cr>", "Restore file from index (undoable)")
map("n", "<leader>gc", "<cmd>Git commit<cr>", "Commit")
map("n", "<leader>gp", "<cmd>Git push<cr>", "Push")

map("n", "<leader>gl", log.oneline, "Git log (oneline)")
map("n", "<leader>gL", log.expanded, "Git log (expanded)")
map("n", "<leader>go", log.file, "Git log (file)")
map("n", "<leader>gf", log.func, "Git log (function)")
map("x", "<leader>go", on_selection(log.selection), "Git log (selection)")

map("n", "<leader>gd", "<cmd>silent Gvdiffsplit<cr>", "Diff against index")
map("n", "<leader>gh", "<cmd>silent Gvdiffsplit HEAD<cr>", "Diff against HEAD")
map("n", "<leader>gx", "<cmd>Gvdiffsplit!<cr>", "Resolve conflicts (3-way diff)")
map("n", "<leader>gq", "<cmd>call fugitive#DiffClose()<cr>", "Close diff")

-- In the 3-way diff, `//2` is the target (ours) and `//3` is the merge
-- (theirs). These skip the leader so picking a side stays quick.
map({ "n", "x" }, "gt", "<cmd>diffget //2<cr>", "Conflict: take ours (target)")
map({ "n", "x" }, "gh", "<cmd>diffget //3<cr>", "Conflict: take theirs (merge)")
