-- lua/plugins/undotree.lua

-- Undo history tree through the undotree plugin bundled with Neovim, which
-- is optional and loaded on demand with `:packadd`.
--
-- See: :help undotree
-- See: https://neovim.io/doc/user/undotree.html

local map = require("lib.keys").map

vim.cmd.packadd("nvim.undotree")

map("n", "<leader>U", function() require("undotree").open() end, "Toggle undotree")
