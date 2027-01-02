-- lua/plugins/git.lua

-- Git inside Neovim, through vim-fugitive for repository operations.
--
-- Destructive remote operations are left to the terminal.
--
-- diffs.nvim is declared and configured here because `vim.g.diffs` must be set
-- immediately before its `vim.pack.add`. `PackChanged` is already registered by
-- `config/pack.lua`, which loads first.
--
-- Git comes from the distribution.
--
-- $ sudo pacman -S git
--
-- See: lua/config/pack.lua
-- See: lua/lib/git.lua
-- See: lua/lib/search.lua
-- See: https://github.com/tpope/vim-fugitive
-- See: :help diffs.nvim

local git = require("lib.git")
local keys = require("lib.keys")
local map = keys.map
local search = require("lib.search")

-- diffs.nvim reads `vim.g.diffs` when it loads, so this must come before
-- `vim.pack.add`. It needs a Tree-sitter parser for `diff` and for the languages
-- shown in the hunks (`:TSInstall diff`).
vim.g.diffs = {
	highlights = {
		treesitter = { max_lines = 1000 },
		vim = { max_lines = 1000 },
	},
	integrations = {
		fugitive = true,
	},
}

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

---Open a `git log` view with `args`, if there are any.
---@param args string|nil
local function open_log(args)
	if args then
		vim.cmd(("-tab Git log %s"):format(args))
	end
end

---Type a grep of the Git-tracked files in the project.
local function grep_tracked() keys.type_cmd((":Ggrep! %s '"):format(git.regex_flag()), "' -- " .. git.pathspecs(search.exclude) .. " | cwindow") end

map("n", "<leader>gg", "<cmd>silent tab Git<cr>", "Git status")
map("n", "<leader>ga", "<cmd>silent Gwrite<cr>", "Stage current file")
map("n", "<leader>gu", "<cmd>Gread<cr>", "Restore file from index (undoable)")
map("n", "<leader>gc", "<cmd>Git commit<cr>", "Commit")
map("n", "<leader>gp", "<cmd>Git push<cr>", "Push")

map("n", "<leader>gl", function() open_log(git.oneline_log_args()) end, "Git log (oneline)")
map("n", "<leader>gL", function() open_log(git.expanded_log_args()) end, "Git log (expanded)")
map("n", "<leader>go", function() open_log(git.file_log_args()) end, "Git log (file)")
map("n", "<leader>gf", function() open_log(git.func_log_args()) end, "Git log (function)")
map("x", "<leader>go", on_selection(function(first, last) open_log(git.selection_log_args(first, last)) end), "Git log (selection)")
map("n", "<leader>ft", grep_tracked, "Grep Git-tracked files in project, type pattern", { silent = false })

map("n", "<leader>gd", "<cmd>silent Gvdiffsplit<cr>", "Diff against index")
map("n", "<leader>gh", "<cmd>silent Gvdiffsplit HEAD<cr>", "Diff against HEAD")
map("n", "<leader>gx", "<cmd>Gvdiffsplit!<cr>", "Resolve conflicts (3-way diff)")
map("n", "<leader>gq", "<cmd>call fugitive#DiffClose()<cr>", "Close diff")

-- In the 3-way diff, `//2` is the target (ours) and `//3` is the merge
-- (theirs). These skip the leader so picking a side stays quick.
map({ "n", "x" }, "gt", "<cmd>diffget //2<cr>", "Conflict: take ours (target)")
map({ "n", "x" }, "gh", "<cmd>diffget //3<cr>", "Conflict: take theirs (merge)")
