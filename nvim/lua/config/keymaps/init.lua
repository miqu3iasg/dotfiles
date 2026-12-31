-- lua/config/keymaps/init.lua

-- Leader keys, which must exist before any `<leader>` mapping, and the keymap
-- module loading order.
--
-- See: :help map.txt

local M = {}

vim.g.mapleader = " "
vim.g.maplocalleader = ","

require("config.keymaps.motion")
require("config.keymaps.edit")
require("config.keymaps.workspace")
require("config.keymaps.runtime")

return M
