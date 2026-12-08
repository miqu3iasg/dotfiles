-- after/ftplugin/git.lua

local opt = vim.opt_local
local map = require("lib.keys").bmap

opt.foldenable = false

local ftype = vim.b.fugitive_type
if (ftype == "temp" or ftype == "commit") and not vim.bo.modifiable then
	opt.bufhidden = "wipe"
	map("n", "q", "<cmd>close<CR>", "Close buffer", { nowait = true })
end

map("n", "]f", [[/^diff --git<CR>]], "Next file", { nowait = true })
map("n", "[f", [[?^diff --git<CR>]], "Previous file", { nowait = true })
map("n", "]h", [[/^@@<CR>]], "Next hunk", { nowait = true })
map("n", "[h", [[?^@@<CR>]], "Previous hunk", { nowait = true })
