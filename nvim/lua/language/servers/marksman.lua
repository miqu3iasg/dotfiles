-- lua/language/servers/marksman.lua

-- Markdown through marksman, for note navigation.
--
-- Any folder with a README is a workspace, falling back to the file directory.
--
-- marksman comes from Mason.
--
-- :MasonInstall marksman
--
-- See: lua/plugins/markdown.lua
-- See: https://github.com/artempyanykh/marksman

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"

---@type UserLspServerModule
return {
	config = {
		cmd = { mason_bin .. "/marksman" },
		filetypes = { "markdown" },
		root_dir = function(bufnr, on_dir)
			local root = vim.fs.root(bufnr, { ".git", "README.md", "README.markdown", ".marksman.toml" })
			on_dir(root or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
		end,
	},
}
