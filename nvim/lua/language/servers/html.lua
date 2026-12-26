-- lua/language/servers/html.lua

-- HTML through the VS Code HTML language service, with templ and PHP added to
-- the filetypes and its formatter delegated to conform.
--
-- html-lsp comes from Mason.
--
-- :MasonInstall html-lsp
--
-- See: https://github.com/microsoft/vscode-html-languageservice

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"

---@type UserLspServerModule
return {
	config = {
		cmd = { mason_bin .. "/vscode-html-language-server", "--stdio" },
		init_options = { provideFormatter = false },
		filetypes = { "templ", "html", "php" },
	},
}
