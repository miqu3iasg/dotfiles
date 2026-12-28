-- Lua through lua-language-server, kept mainly to type the config itself.
-- `vim.uv` types come from the luv library shipped with lua-language-server;
-- formatting stays with conform.
--
-- lua-language-server comes from Mason.
--
-- :MasonInstall lua-language-server
--
-- See: https://github.com/LuaLS/lua-language-server

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"

---@type UserLspServerModule
return {
	config = {
		cmd = { mason_bin .. "/lua-language-server", "--stdio" },
		filetypes = { "lua" },
		root_markers = { ".luarc.json", ".luarc.jsonc", ".stylua.toml", "stylua.toml", ".git" },
		settings = {
			Lua = {
				runtime = { version = "LuaJIT" },
				diagnostics = {
					globals = { "vim" },
					-- Mixing require and dofile is normal in small scripts.
					disable = { "different-requires" },
				},
				completion = {
					callSnippet = "Replace",
					keywordSnippet = "Both",
				},
				workspace = {
					checkThirdParty = false,
					library = { "${3rd}/luv/library" },
				},
			},
		},
	},
}
