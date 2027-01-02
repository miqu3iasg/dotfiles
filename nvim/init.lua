-- init.lua

-- Entry point of the config. It loads options and search setup, then keymaps,
-- autocmds, the plugin manifest and adapters, the language stack and the
-- modules, in that order.
--
-- See: doc/HAKING.rst

vim.loader.enable()

require("config.options")
require("lib.search").setup()
require("config.keymaps")
require("config.autocmds")
require("config.pack")
require("plugins")
require("language")
require("modules.compile").setup()
require("modules.sessions").setup()

vim.cmd.colorscheme("novum")
