-- after/ftplugin/gitcommit.lua

local opt = vim.opt_local
local map = require("lib.keys").bmap

opt.spell = true
opt.spelllang = { "en", "pt_br" }
opt.complete:append("kspell")
opt.textwidth = 72
opt.wrap = true
opt.linebreak = true
opt.formatoptions:append("t")

map("i", "<C-c><C-c>", "<cmd>wq<CR>", "Save and confirm commit")
map("n", "<C-c><C-c>", "<cmd>wq<CR>", "Save and confirm commit")

map("n", "q", function()
	local standalone = #vim.api.nvim_list_tabpages() == 1
		and #vim.api.nvim_list_wins() == 1
		and #vim.fn.getbufinfo({ buflisted = 1 }) == 1

	if standalone then
		vim.cmd("cq")
	else
		vim.cmd("bwipeout!")
	end
end, "Abort commit")
