-- lua/plugins/picker.lua
--
-- Configuration for my picker (fzf-lua). Mostly fzf-lua defaults: a minimal
-- bottom split, no icons and the keymaps. A few colors and fzf options are
-- tuned so it looks like the rest of Neovim.
--
-- $ sudo pacman -S fzf ripgrep fd
--
-- See: lua/lib/lazy.lua
-- See: https://github.com/ibhagwan/fzf-lua

local keys = require("lib.keys")

local M = {}

-- Skipped by the file and grep pickers to keep them fast.
---@type string[]
local ignored_dirs = {
	".git",
	".jj",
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

---Return one command-line flag per ignored directory.
---@param fmt string format of a single flag, with `%s` for the directory
---@return string
local function exclude_flags(fmt)
	local flags = vim.tbl_map(function(dir) return fmt:format(dir) end, ignored_dirs)
	return table.concat(flags, " ")
end

local fd_opts = "--color=never --type f --type l " .. exclude_flags("--exclude %s")

-- `-e` must stay last: the search pattern is appended right after it.
local rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 " .. exclude_flags('-g "!%s"') .. " -e"

---Set up fzf-lua. Called once per session by `lib.lazy`, after fzf-lua is loaded.
function M.after()
	local fzf = require("fzf-lua")
	local actions = fzf.actions

	fzf.setup({
		winopts = {
			split = "botright 12new",
			border = "none",
			on_create = function(e)
				local win = e.winid or vim.api.nvim_get_current_win()
				vim.schedule(function()
					if not vim.api.nvim_win_is_valid(win) then
						return
					end
					local wo = vim.wo[win][0]
					wo.statusline = " "
					local wh = wo.winhighlight
					wo.winhighlight = (wh ~= "" and wh .. "," or "") .. "StatusLine:Normal,StatusLineNC:Normal"
				end)
			end,
			preview = {
				hidden = true,
				scrollbar = false,
				winopts = {
					number = false,
					relativenumber = false,
					signcolumn = "no",
					foldcolumn = "0",
					cursorline = false,
				},
			},
		},
		-- Inherit the fzf colors from the colorscheme, then tweak.
		fzf_colors = {
			["header"] = { "fg", "Comment" },
			["prompt"] = { "fg", "Normal" },
		},
		fzf_opts = {
			["--layout"] = "default",
			["--info"] = "inline-right",
			["--no-separator"] = true,
		},
		keymap = {
			builtin = {
				true, -- inherit defaults
				["<C-l>"] = "toggle-preview",
				["<C-f>"] = "preview-page-down",
				["<C-b>"] = "preview-page-up",
			},
		},
		-- Shared by every file-like picker (files, git_files, grep, oldfiles...).
		actions = {
			files = {
				true, -- inherit defaults
				["ctrl-x"] = actions.file_split,
				["ctrl-s"] = false,
			},
		},
		files = { hidden = true, fd_opts = fd_opts },
		grep = { hidden = true, rg_opts = rg_opts },
		helptags = {
			actions = {
				-- `:help` already opens in a split.
				["ctrl-x"] = actions.help,
				["ctrl-s"] = false,
			},
		},
	})
	fzf.register_ui_select()
end

---Placeholder for `vim.ui.select`: loads fzf-lua on first use, which then
---registers the real implementation, and forwards the call to it.
local function lazy_ui_select(...)
	require("lib.lazy").load("fzf-lua")
	assert(vim.ui.select ~= lazy_ui_select, "fzf-lua did not register vim.ui.select")
	vim.ui.select(...)
end

---Return a keymap callback that lazy-loads fzf-lua and opens picker `name`.
---`opts` may be a table or a function returning one (evaluated on use).
---@param name string
---@param opts? table|fun(): table
---@return fun()
local function pick(name, opts)
	return function()
		require("lib.lazy").load("fzf-lua")
		local o = type(opts) == "function" and opts() or opts
		require("fzf-lua")[name](o)
	end
end

---Return opts that set the picker's cwd to `path` (expanded on use).
---Falls back to the current cwd if the expanded path is not a directory
---(e.g. terminal or `oil://` buffers).
---@param path string
---@return fun(): table
local function cwd(path)
	return function()
		local dir = vim.fn.expand(path)

		return { cwd = vim.fn.isdirectory(dir) == 1 and dir or vim.uv.cwd() }
	end
end

local mappings = {
	{ "n", "<leader>pf", pick("files"), "Fzf: find files in cwd" },
	{ "n", "<leader>pt", pick("git_files"), "Fzf: find git-tracked files" },
	{ "n", "<leader>pd", pick("files", cwd("%:p:h")), "Fzf: find files in the buffer's directory" },
	{ "n", "<leader>ps", pick("files", cwd("~/dev/repos/studies")), "Fzf: find files in studies repo" },
	{ "n", "<leader>pn", pick("files", cwd("~/dotfiles/nvim")), "Fzf: find files in nvim config" },

	{ "n", "<leader>pg", pick("live_grep", { prompt = "Grep: " }), "Fzf: live grep in cwd" },
	{ "n", "<leader>pw", pick("grep_cword"), "Fzf: grep word under cursor" },
	{ "x", "<leader>pw", pick("grep_visual"), "Fzf: grep visual selection" },
	{ "n", "<leader>ph", pick("helptags"), "Fzf: help tags" },

	{ "n", "<leader>pb", pick("buffers"), "Fzf: switch buffer" },
	{ "n", "<leader>po", pick("oldfiles"), "Fzf: recent files" },
	{ "n", "<leader>pp", pick("resume"), "Fzf: resume the last picker" },
}

for _, m in ipairs(mappings) do
	keys.map(unpack(m))
end

-- Must come before `lib.lazy.setup`, so it never overwrites fzf-lua's version.
vim.ui.select = lazy_ui_select

require("lib.lazy").setup({
	src = "https://github.com/ibhagwan/fzf-lua",
	after = M.after,
})

return M
