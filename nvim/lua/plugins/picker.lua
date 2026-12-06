-- lua/plugins/picker.lua
--
-- Configuration for my picker (snacks.nvim), including picker layout, prompt,
-- candidates, and on-demand preview behavior.
--
-- $ sudo pacman -S ripgrep fd
--
-- See: lua/lib/lazy.lua
-- See: https://github.com/folke/snacks.nvim

local M = {}

-- Number of candidates listed under the prompt.
local candidates = 15

-- Width of the preview window shown by <C-l>, as a fraction of the picker.
local preview_width = 0.5

-- Skipped by the file and grep pickers to keep them fast.
---@type string[]
local ignored_dirs = {
	".git",
	"node_modules",
	".venv",
	"venv",
	"__pycache__",
	".mypy_cache",
	".pytest_cache",
	".cache",
	".gradle",
	".idea",
	".next",
	"target",
	"dist",
}

---Source options shared by the file and grep pickers.
---@param prompt string
---@return table
local function search(prompt) return { prompt = prompt, hidden = true, exclude = ignored_dirs } end

-- Only built-in groups, so the picker looks like part of the editor.
local function set_highlights()
	local links = {
		SnacksPicker = "Normal",
		SnacksPickerPrompt = "Question",
		SnacksPickerListCursorLine = "CursorLine",
		SnacksPickerPreviewCursorLine = "Normal",
		SnacksPickerMatch = "Special",
		SnacksPickerDir = "Normal",
		SnacksPickerFile = "Normal",
		SnacksPickerTotals = "Comment",
	}
	for group, target in pairs(links) do
		vim.api.nvim_set_hl(0, group, { link = target })
	end
end

---Set up snacks.picker. Called once per session by `lib.lazy`, after
---snacks.nvim is loaded.
function M.after()
	local both = { mode = { "n", "i" } }

	require("snacks").setup({
		picker = {
			enabled = true,
			ui_select = true,
			prompt = " Find: ",
			layout = { cycle = true, preset = "minibuffer" },
			layouts = {
				minibuffer = {
					hidden = { "preview" },
					layout = {
						box = "vertical",
						backdrop = false,
						position = "bottom",
						width = 0,
						height = candidates + 1,
						border = "none",
						{ win = "input", height = 1, border = "none" },
						{
							box = "horizontal",
							{ win = "list", border = "none" },
							{ win = "preview", width = preview_width, border = "left" },
						},
					},
				},
			},
			icons = {
				files = { enabled = false },
				git = { enabled = false },
			},
			formatters = {
				file = { truncate = "center" },
				selected = { show_always = false, unselected = false },
			},
			win = {
				input = {
					keys = {
						["<Esc>"] = vim.tbl_extend("force", { "cancel" }, both),
						["<c-g>"] = vim.tbl_extend("force", { "cancel" }, both),
						["<c-z>"] = vim.tbl_extend("force", { "cancel" }, both),
						["<c-x>"] = vim.tbl_extend("force", { "edit_split" }, both),
						["<c-f>"] = vim.tbl_extend("force", { "preview_scroll_down" }, both),
						["<c-b>"] = vim.tbl_extend("force", { "preview_scroll_up" }, both),
						["<c-l>"] = vim.tbl_extend("force", { "toggle_preview" }, both),
						["<M-p>"] = false,
						["<c-u>"] = false,
					},
				},
				preview = {
					wo = {
						number = false,
						relativenumber = false,
						signcolumn = "no",
						foldcolumn = "0",
						cursorline = false,
					},
				},
			},
		},
	})
	set_highlights()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("plugins.snacks.hl", { clear = true }),
		callback = set_highlights,
	})
end

---Return a keymap callback that lazy-loads snacks and opens picker `name`.
---`opts` may be a table or a function returning one (evaluated on use).
---@param name string
---@param opts? table|fun(): table
---@return fun()
local function pick(name, opts)
	return function()
		require("lib.lazy").load("snacks.nvim")
		local o = type(opts) == "function" and opts() or opts
		require("snacks").picker[name](o)
	end
end

---Return opts that set the picker's cwd to `path` (expanded on use).
---@param path string
---@return fun(): table
local function cwd(path)
	return function() return { cwd = vim.fn.expand(path) } end
end

local map = require("lib.keys").map

map("n", "<leader>pf", pick("files"), "Snacks: find files in cwd")
map("n", "<leader>pd", pick("files", cwd("%:p:h")), "Snacks: find files in the buffer's directory")
map("n", "<leader>pg", pick("grep"), "Snacks: live grep in cwd")
map("n", "<leader>pw", pick("grep_word"), "Snacks: grep word under cursor")
map("v", "<leader>pw", pick("grep_word"), "Snacks: grep visual selection")
map("n", "<leader>pb", pick("buffers"), "Snacks: switch buffer")
map("n", "<leader>po", pick("recent"), "Snacks: recent files")
map("n", "<leader>ph", pick("help"), "Snacks: help tags")
map("n", "<leader>pp", pick("resume"), "Snacks: resume the last picker")
map("n", "<leader>pr", pick("files", cwd("~/dev/repos/studies")), "Snacks: find files in studies repo")
map("n", "<leader>pn", pick("files", cwd("~/dotfiles/nvim")), "Snacks: find files in nvim config")

require("lib.lazy").setup({
	src = "https://github.com/folke/snacks.nvim",
	after = M.after,
})

return M
