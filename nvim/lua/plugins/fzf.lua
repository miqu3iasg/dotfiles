-- lua/plugins/fzf.lua

-- Fuzzy finder for files, buffers, text, diagnostics and help, built on
-- fzf-lua.
--
-- The plugin lazy-loads on the first picker, and the keymaps are stubs that
-- load it on demand.
--
-- $ sudo pacman -S fzf grep ripgrep fd bat
--
-- See: lua/lib/lazy.lua
-- See: https://github.com/ibhagwan/fzf-lua

local M = {}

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

-- The ripgrep glob `-g "!name"` excludes a directory at any depth. The fd flag
-- `--exclude name` does the same for the detailed file picker.
---@param fmt string
---@return string
local function join(fmt)
	return table.concat(vim.tbl_map(function(dir) return fmt:format(dir) end, ignored_dirs), " ")
end

local rg_globs = join('-g "!%s"')
local fd_excludes = join("--exclude %s")

local function set_bar_hl()
	local cl = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false })
	local bg = cl.bg or vim.api.nvim_get_hl(0, { name = "Visual", link = false }).bg
	vim.api.nvim_set_hl(0, "FzfBar", { fg = bg, bg = bg })
end

---Set up fzf-lua. Called once per session by `lib.lazy`, after fzf-lua is
---loaded; the setup needs the module, so it cannot run as a `configure`.
function M.after()
	local fzf_lua = require("fzf-lua")

	set_bar_hl()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("FzfBar", { clear = true }),
		callback = set_bar_hl,
	})

	fzf_lua.setup({
		-- A built-in base profile goes first, so every key below overrides it.
		{ "ivy", "hide" },

		winopts = {
			fullscreen = true,
			title = false,
			title_flags = false,

			on_create = function(e)
				if e.winid and vim.api.nvim_win_is_valid(e.winid) then
					vim.api.nvim_win_set_config(e.winid, { title = "" })
				end
			end,

			preview = {
				hidden = false,
				title = false,
				wrap = true,
				scrollbar = false,
				layout = "vertical",
				vertical = "down:70%",
				winopts = {
					number = false,
					relativenumber = false,
					signcolumn = "no",
					foldcolumn = "0",
					cursorline = false,
				},
			},
		},

		hls = {
			border = "FzfBar",
			preview_border = "FzfBar",
		},

		defaults = {
			file_icons = false,
			git_icons = false,
		},

		fzf_opts = {
			["--info"] = "hidden",
			["--highlight-line"] = true,
			["--pointer"] = " ",
			["--no-scrollbar"] = true,
			["--no-separator"] = true,
			["--history"] = vim.fn.stdpath("data") .. "/fzf_history",
		},

		fzf_colors = {
			["bg+"] = { "bg", "CursorLine" },
			["fg+"] = { "fg", "Normal" },
			["prompt"] = { "fg", "Normal", "bold" },
			["info"] = { "fg", "Comment" },
			["gutter"] = { "bg", "Normal" },
			["pointer"] = { "bg", "CursorLine" },
			["marker"] = { "bg", "CursorLine" },
			["hl"] = { "fg", "Special", "bold", "underline" },
			["hl+"] = { "fg", "Special", "bold", "underline" },
		},

		previewers = {
			builtin = {
				title = false,
				treesitter = { enabled = true },
			},
		},

		-- Bind tables replace the fzf-lua defaults instead of merging with
		-- them, so `enter` and `ctrl-t` must be listed here too.
		actions = {
			files = {
				["enter"] = fzf_lua.actions.file_edit_or_qf,
				["ctrl-t"] = fzf_lua.actions.file_tabedit,
				["ctrl-x"] = fzf_lua.actions.file_split,
			},
		},

		keymap = {
			builtin = {
				["<C-f>"] = "preview-page-down",
				["<C-b>"] = "preview-page-up",
			},
			fzf = {
				["ctrl-g"] = "abort",
				["ctrl-n"] = "down",
				["ctrl-p"] = "up",
				["ctrl-k"] = "kill-line",
				["ctrl-z"] = "abort",
				["ctrl-u"] = "unix-line-discard",
				["ctrl-q"] = "select-all+accept",
			},
		},

		files = {
			fd_opts = "--color=never --hidden --type f --type l " .. fd_excludes,
			fzf_opts = { ["--exact"] = true },
		},

		-- The line and column fields are hidden from the results.
		grep = {
			prompt = "Ripgrep: ",
			rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 "
				.. rg_globs
				.. " -e",
			fzf_opts = {
				["--delimiter"] = ":",
				["--with-nth"] = "1,4..",
			},
		},
	})

	fzf_lua.register_ui_select()
end

---Load fzf-lua on first use and return it. The loader is guarded, so after the
---first keypress this is a cached require.
---@return table
local function fzf()
	require("lib.lazy").load("fzf-lua")
	return require("fzf-lua")
end

---Return a keymap callback that opens the file picker in `dir`.
---@param dir string
---@return fun()
local function files_in(dir)
	return function() fzf().files({ cwd = vim.fn.expand(dir) }) end
end

local km = vim.keymap.set

km("n", "<leader>fr", files_in("~/dev/repos/studies"), { desc = "Fzf: find files in ~/dev/repos/studies/" })
km("n", "<leader>fn", files_in("~/dotfiles/nvim"), { desc = "Fzf: find files in ~/dotfiles/nvim" })
km("n", "<leader>fd", files_in("%:p:h"), { desc = "Fzf: find files in the current buffer's directory" })
km("n", "<leader>fg", function() fzf().live_grep({ rg_glob = true }) end, { desc = "Fzf: live grep in cwd" })
km("n", "<leader>ff", function() fzf().files() end, { desc = "Fzf: find files in cwd" })
km("n", "<leader>fo", function() fzf().oldfiles() end, { desc = "Fzf: reopen recently edited files" })
km("n", "<leader>fw", function() fzf().grep_cword() end, { desc = "Fzf: grep the word under the cursor in cwd" })
km("v", "<leader>fw", function() fzf().grep_visual() end, { desc = "Fzf: grep the visual selection" })
km("n", "<leader>fc", function() fzf().resume() end, { desc = "Fzf: resume the last picker" })
km("n", "<leader>fb", function() fzf().buffers() end, { desc = "Fzf: switch buffer" })
km("n", "<leader>fh", function() fzf().helptags() end, { desc = "Fzf: Grep help tags" })

-- Notes buffers also trigger the load, so the obsidian picker resolves before
-- any picker was opened.
require("lib.lazy").setup({
	src = "https://github.com/ibhagwan/fzf-lua",
	filetypes = { "markdown" },
	after = M.after,
})

return M
