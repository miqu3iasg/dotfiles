-- lua/language/servers/pyright.lua

-- Python through pyright, on `standard` type checking limited to open files,
-- with auto-import completion and inlay hints; formatting stays with conform.
--
-- pyright comes from Mason.
--
-- :MasonInstall pyright
--
-- See: https://github.com/microsoft/pyright

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"

---@type UserLspServerModule
return {
	config = {
		cmd = { mason_bin .. "/pyright-langserver", "--stdio" },
		filetypes = { "python" },
		settings = {
			python = {
				analysis = {
					typeCheckingMode = "standard",
					autoImportCompletions = true,
					autoSearchPaths = true,
					useLibraryCodeForTypes = true,
					diagnosticMode = "openFilesOnly",
					inlayHints = {
						functionReturnTypes = true,
						variableTypes = true,
					},
				},
			},
		},
	},
}
