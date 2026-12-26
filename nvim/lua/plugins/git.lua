-- lua/plugins/git.lua

-- Git inside Neovim, through vim-fugitive for repository operations and
-- gitsigns.nvim for hunk-level changes.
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
-- See: https://github.com/lewis6991/gitsigns.nvim

local keys = require("lib.keys")
local log = require("lib.git_log")
local git_signs = require("gitsigns")

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("GitFugitiveBlame", { clear = true }),
	pattern = "fugitiveblame",
	callback = function() vim.cmd("vertical resize 45") end,
})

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

local overlay = false
local signs = false

---Show or hide the gitsigns marks. The sign column is off by default, so it is
---shown and hidden along with them.
---@param on boolean
local function set_signs(on)
	signs = on
	local column = on and "yes" or "no"
	vim.o.signcolumn = column
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		vim.wo[win].signcolumn = column
	end
	git_signs.toggle_signs(on)
end

---Toggle only the gutter marks, for a quick look at what changed
local function toggle_gutter() set_signs(not signs) end

---Give the sign and the line number the background of the line highlight, so
---the colored band spans the sign column, the number column and the text. Without
---`full`, they keep only the foreground color. Pure deletions have no line
---highlight, so they are left alone.
---@param full boolean
local function style_signs(full)
	for _, kind in ipairs({ "Add", "Change", "Changedelete" }) do
		local line = vim.api.nvim_get_hl(0, { name = "GitSigns" .. kind .. "Ln", link = false })
		local sign = vim.api.nvim_get_hl(0, { name = "GitSigns" .. kind, link = false })
		local hl = { fg = sign.fg, bg = full and line.bg or nil }
		vim.api.nvim_set_hl(0, "GitSigns" .. kind, hl)
		vim.api.nvim_set_hl(0, "GitSigns" .. kind .. "Nr", hl)
	end
end

---Toggle deleted lines, line highlights, number highlights and gutter signs
---together
local function toggle_overlay()
	overlay = not overlay
	style_signs(overlay)
	set_signs(overlay)
	git_signs.toggle_deleted(overlay)
	git_signs.toggle_linehl(overlay)
	git_signs.toggle_numhl(overlay)
end

---Hunk motion that falls back to the native diff motions in diff mode
---@param direction "next"|"prev"
---@return fun()
local function nav(direction)
	return function()
		if vim.wo.diff then
			vim.cmd.normal({ direction == "next" and "]c" or "[c", bang = true })
		else
			git_signs.nav_hunk(direction, { navigation_message = false })
		end
	end
end

-- Buffer-local, so the native hunk motions keep working outside tracked
-- buffers and in diff mode, such as `Gvdiffsplit`.
local hunk = {
	{ "n", "]c", nav("next"), "Next hunk" },
	{ "n", "[c", nav("prev"), "Prev hunk" },

	{ "n", "<leader>hs", git_signs.stage_hunk, "Stage/unstage hunk" },
	{ "n", "<leader>hr", git_signs.reset_hunk, "Reset hunk" },
	{ "x", "<leader>hs", function() git_signs.stage_hunk({ visual_range() }) end, "Stage/unstage selection" },
	{ "x", "<leader>hr", function() git_signs.reset_hunk({ visual_range() }) end, "Reset selection" },

	{ "n", "<leader>hd", toggle_overlay, "Toggle diff overlay" },
	{ "n", "<leader>hg", toggle_gutter, "Toggle gutter signs" },
}

---Classic diff characters, shared by the unstaged and staged signs
local sign_text = {
	add = { text = "+" },
	change = { text = "~" },
	delete = { text = "_" },
	topdelete = { text = "‾" },
	changedelete = { text = "~" },
	untracked = { text = "?" },
}

git_signs.setup({
	signs = sign_text,
	signs_staged = sign_text,
	signcolumn = false,
	numhl = false,
	word_diff = false,
	current_line_blame = false,
	on_attach = function(bufnr) apply(hunk, { buffer = bufnr }) end,
})

-- A colorscheme change clears the groups and gitsigns defines them again, so
-- the current style is applied after it.
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("GitSignsFullWidth", { clear = true }),
	callback = function()
		vim.schedule(function() style_signs(overlay) end)
	end,
})
