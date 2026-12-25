-- lua/config/keymaps/misc.lua

-- Miscellaneous normal-mode keymaps, such as view toggles, config shortcuts,
-- the file explorer, saving, quitting, reloading and running commands.
--
-- See: lua/plugins/oil.lua
-- See: :help :restart

local keys = require("lib.keys")
local paths = require("lib.paths")
local map = keys.map
local toggle_wo = keys.toggle_wo

---Map a key that opens a file for editing.
---@param lhs string
---@param path string
---@param desc string
local function edit_file(lhs, path, desc) map("n", lhs, "<cmd>e " .. path .. "<cr>", desc) end

---Map a key that opens a directory in the file explorer.
---@param lhs string
---@param path string
---@param desc string
local function open_dir(lhs, path, desc)
	map("n", lhs, function() require("oil").open(vim.fn.expand(path)) end, desc)
end

toggle_wo("<leader>vw", "wrap", "Toggle line wrap")
toggle_wo("<leader>vl", "list", "Toggle whitespace characters")
toggle_wo("<leader>vs", "spell", "Toggle spell check")
toggle_wo("<leader>vc", "cursorline", "Toggle cursorline")

map("n", "<leader>vm", function()
	if vim.wo.colorcolumn ~= "" then
		vim.wo.colorcolumn = ""
		return
	end
	vim.wo.colorcolumn = vim.bo.textwidth > 0 and "+1" or "80"
end, "Toggle color column")

map("n", "<leader>vn", function()
	vim.wo.number = not vim.wo.number
	vim.wo.relativenumber = vim.wo.number
end, "Toggle line numbers")

map("n", "<leader>vt", function() vim.o.laststatus = vim.o.laststatus == 0 and 2 or 0 end, "Toggle status line")

open_dir("<leader>zn", paths.nvim, "Open nvim config dir")
open_dir("<leader>zw", paths.workspace, "Open workspace dir")
open_dir("<leader>zd", paths.dotfiles, "Open dotfiles directory")

-- Reload, restart and run
map("n", "<leader>re", "<cmd>wa | restart<cr>", "Save all changes and restart Neovim")
map("n", "<leader>rs", "<cmd>luafile %<cr>", "Source lua files")
map("n", "<leader>ru", "<cmd>update<bar>source %<cr>", "Save and source current file")
