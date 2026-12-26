-- lua/language/servers/emmet_language_server.lua

-- Emmet expansion for HTML, CSS and markup templates, with templ and PHP
-- added to the filetypes the server gets.
--
-- Formatting stays with prettier through conform.
--
-- emmet-language-server comes from Mason.
--
-- :MasonInstall emmet-language-server
--
-- See: https://github.com/olegtsaplin/emmet_language_server

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"

---@type UserLspServerModule
return {
	config = {
		cmd = { mason_bin .. "/emmet-language-server", "--stdio" },
		filetypes = { "templ", "html", "css", "scss", "php", "javascriptreact", "typescriptreact" },
	},
}
