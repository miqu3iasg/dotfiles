-- lua/plugins/picker.lua
--
-- Configuration for my picker (fzf-lua). Mostly fzf-lua defaults: a minimal
-- bottom split, no icons, a header with the keybinds, and the keymaps.
--
-- $ sudo pacman -S fzf ripgrep fd
--
-- See: lua/lib/lazy.lua
-- See: https://github.com/ibhagwan/fzf-lua

local keys = require("lib.keys")

local M = {}

local header_base = "<c-l> preview | <c-f>/<c-b> scroll preview"
local header_files = "<enter> open | <c-x> split | " .. header_base
local header_buffers = "<enter> open | <c-x> delete | " .. header_base

---Set up fzf-lua. Called once per session by `lib.lazy`, after fzf-lua is loaded.
function M.after()
	local fzf = require("fzf-lua")
	local actions = fzf.actions

	-- Clean up the picker split
	vim.api.nvim_create_autocmd("FileType", {
		group = vim.api.nvim_create_augroup("picker_split", { clear = true }),
		pattern = "fzf",
		callback = function()
			local win = vim.api.nvim_get_current_win()
			vim.schedule(function()
				if not vim.api.nvim_win_is_valid(win) then
					return
				end
				local wo = vim.wo[win]
				wo.number = false
				wo.relativenumber = false
				wo.signcolumn = "no"
				wo.statusline = " "
				local wh = wo.winhighlight
				wo.winhighlight = (wh ~= "" and wh .. "," or "") .. "StatusLine:Normal,StatusLineNC:Normal"
			end)
		end,
	})
	local function file_actions()
		return {
			["enter"] = actions.file_edit_or_qf,
			["ctrl-x"] = actions.file_split,
			["ctrl-s"] = false,
		}
	end

	fzf.setup({
		winopts = {
			split = "botright 12new",
			border = "none",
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
		fzf_opts = {
			["--layout"] = "default",
			-- ["--info"] = "inline-right",
			["--info"] = "default",
			["--no-separator"] = false,
		},
		keymap = {
			builtin = {
				["<C-l>"] = "toggle-preview",
				["<C-f>"] = "preview-page-down",
				["<C-b>"] = "preview-page-up",
			},
		},
		-- <c-x> split only exists in the pickers below, so only they say so
		-- in the header.
		files = { actions = file_actions(), fzf_opts = { ["--header"] = header_files } },
		oldfiles = { actions = file_actions(), fzf_opts = { ["--header"] = header_files } },
		grep = { actions = file_actions(), fzf_opts = { ["--header"] = header_files } },
		helptags = {
			actions = {
				["enter"] = actions.help,
				["ctrl-x"] = actions.help_split,
				["ctrl-s"] = false,
			},
			fzf_opts = { ["--header"] = header_files },
		},
		-- <c-x> deletes the buffer here (fzf-lua default).
		buffers = { fzf_opts = { ["--header"] = header_buffers } },
	})
	fzf.register_ui_select()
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

		return { cwd = vim.uv.fs_stat(dir) and dir or vim.uv.cwd() }
	end
end

local mappings = {
	{ "n", "<leader>pf", pick("files"), "Fzf: find files in cwd" },
	{ "n", "<leader>pt", pick("git_files"), "Fzf: find git-tracked files" },
	{ "n", "<leader>pd", pick("files", cwd("%:p:h")), "Fzf: find files in the buffer's directory" },
	{ "n", "<leader>ps", pick("files", cwd("~/dev/repos/studies")), "Fzf: find files in studies repo" },
	{ "n", "<leader>pn", pick("files", cwd("~/dotfiles/nvim")), "Fzf: find files in nvim config" },

	{ "n", "<leader>pg", pick("live_grep"), "Fzf: live grep in cwd" },
	{ "n", "<leader>pw", pick("grep_cword"), "Fzf: grep word under cursor" },
	{ "v", "<leader>pw", pick("grep_visual"), "Fzf: grep visual selection" },
	{ "n", "<leader>ph", pick("helptags"), "Fzf: help tags" },

	{ "n", "<leader>pb", pick("buffers"), "Fzf: switch buffer" },
	{ "n", "<leader>po", pick("oldfiles"), "Fzf: recent files" },
	{ "n", "<leader>pp", pick("resume"), "Fzf: resume the last picker" },
}

for _, m in ipairs(mappings) do
	keys.map(unpack(m))
end

require("lib.lazy").setup({
	src = "https://github.com/ibhagwan/fzf-lua",
	after = M.after,
})

return M
