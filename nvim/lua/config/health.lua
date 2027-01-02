-- lua/config/health.lua

-- Health check for the external executables the features rely on, runnable as
-- `:checkhealth config` and found by a bare `:checkhealth`.
--
-- A missing core tool is an error, a missing per-language tool is a warning.
--
-- See: README.md
-- See: :help checkhealth

local M = {}

---Report one executable requirement.
---@param tool string
---@param why string What the tool feeds.
---@param optional? boolean Warn instead of error when missing.
local function check_tool(tool, why, optional)
	if vim.fn.executable(tool) == 1 then
		vim.health.ok(("%s is installed (%s)"):format(tool, why))
	elseif optional then
		vim.health.warn(("%s is not installed (optional: %s)"):format(tool, why))
	else
		vim.health.error(("%s is not installed (%s)"):format(tool, why))
	end
end

---Base tools, needed by several features at once.
local function check_base()
	vim.health.start("base tools")

	check_tool("git", "fugitive")
	check_tool("tmux", "split navigation through vim-tmux-navigator", true)
	check_tool("rg", "'grepprg' and :Grep")
	check_tool("node", "language servers installed through Mason")
	check_tool("npm", "language servers installed through Mason")

	-- LuaSnip compiles jsregexp with `make` at install and update time and only
	-- warns when it fails, so the missing toolchain is a warning.
	check_tool("make", "LuaSnip jsregexp build", true)
	check_tool("cc", "LuaSnip jsregexp build", true)
end

---Formatters run by conform on demand and on save. Missing ones only disable
---the format of their filetype. Keep this list in agreement with
---`formatters_by_ft` in lua/plugins/formatting.lua; `:ConformInfo` shows the
---live formatter view.
local function check_formatters()
	vim.health.start("formatters (conform)")

	check_tool("stylua", "Lua", true)
	check_tool("clang-format", "C and C++", true)
	check_tool("google-java-format", "Java", true)
	check_tool("ruff", "Python", true)
	check_tool("shfmt", "shell", true)
	check_tool("prettierd", "web filetypes", true)
	check_tool("prettier", "Markdown and web filetypes, fallback of prettierd", true)
	check_tool("yamlfmt", "YAML", true)
	check_tool("xmlformat", "XML", true)
	check_tool("sql-formatter", "SQL", true)
	check_tool("dockerfmt", "Dockerfile", true)
	check_tool("terraform", "Terraform", true)
	check_tool("asmfmt", "assembly", true)
end

---Markdown export and preview through pandoc.
local function check_documents()
	vim.health.start("documents")

	check_tool("pandoc", "Pandoc export and preview", true)
	check_tool("zathura", "PDF preview", true)
end

---Java tools, used by the jdtls module, which is started outside the LSP stack.
local function check_java()
	vim.health.start("java")

	check_tool("java", "jdtls", true)
	check_tool("python3", "jdtls installation", true)
end

function M.check()
	check_base()
	check_formatters()
	check_documents()
	check_java()
end

return M
