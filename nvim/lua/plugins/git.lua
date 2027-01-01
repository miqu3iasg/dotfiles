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

local keys = require("lib.keys")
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

---Apply a list of `{ mode, lhs, rhs, desc }` keymaps
---@param list table[]
---@param opts? table extra options, such as `{ buffer = bufnr }`
local function apply(list, opts)
	for _, m in ipairs(list) do
		keys.map(m[1], m[2], m[3], m[4], opts)
	end
end

-- In the 3-way diff, `//2` is the target (ours) and `//3` is the merge
-- (theirs). Only the entry point uses the leader, so picking a side stays quick.
local fugitive = {
	{ "n", "<leader>gg", "<cmd>silent tab Git<cr>", "Git status" },
	{ "n", "<leader>ga", "<cmd>silent Gwrite<cr>", "Stage current file" },
	{ "n", "<leader>gu", "<cmd>Gread<cr>", "Restore file from index (undoable)" },
	{ "n", "<leader>gc", "<cmd>Git commit<cr>", "Commit" },
	{ "n", "<leader>gp", "<cmd>Git push<cr>", "Push" },

	{ "n", "<leader>gl", log.oneline, "Git log (oneline)" },
	{ "n", "<leader>gL", log.expanded, "Git log (expanded)" },
	{ "n", "<leader>go", log.file, "Git log (file)" },
	{ "x", "<leader>go", on_selection(log.selection), "Git log (selection)" },
	{ "n", "<leader>gf", log.func, "Git log (function)" },

	{ "n", "<leader>gd", "<cmd>silent Gvdiffsplit<cr>", "Diff against index" },
	{ "n", "<leader>gh", "<cmd>silent Gvdiffsplit HEAD<cr>", "Diff against HEAD" },
	{ "n", "<leader>gx", "<cmd>Gvdiffsplit!<cr>", "Resolve conflicts (3-way diff)" },
	{ "n", "<leader>gq", "<cmd>call fugitive#DiffClose()<cr>", "Close diff" },
	{ { "n", "x" }, "gt", "<cmd>diffget //2<cr>", "Conflict: take ours (target)" },
	{ { "n", "x" }, "gh", "<cmd>diffget //3<cr>", "Conflict: take theirs (merge)" },
}

apply(fugitive)
