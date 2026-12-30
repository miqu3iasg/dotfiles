-- init.lua

-- Entry point of the config. It loads options, keymaps, autocmds, the eager
-- plugins and the modules, in that order.
--
-- See: doc/HAKING.rst

vim.loader.enable()

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.pack")
require("plugins")
require("modules.compile").setup()
require("modules.sessions").setup()
require("modules.notes").setup()

vim.cmd.colorscheme("novum")
