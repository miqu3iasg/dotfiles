-- init.lua

-- Entry point of the config. It loads options, keymaps, autocmds, commands, the
-- eager plugins and the modules, in that order.
--
-- See: doc/structure.md

vim.loader.enable()

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.commands")
require("modules.statusline").setup()
require("config.pack")
require("plugins")
require("modules.compile").setup()
require("modules.sessions").setup()
require("modules.notes").setup()

vim.cmd.colorscheme("plain")
