-- lua/language/init.lua

-- Shared LSP setup for the server modules in `servers/`, plus the toggle for
-- the whole stack. `jdtls` is started by nvim-jdtls, so only the toggle and
-- Mason know about it.
--
-- $ sudo pacman -S nodejs npm jdk-openjdk
-- :MasonInstall clangd css-lsp emmet-language-server eslint-lsp html-lsp lua-language-server marksman pyright tailwindcss-language-server vtsls jdtls
--
-- See: lua/language/lint.lua
-- See: :help lsp
-- See: doc/kickstart.md

local M = {}

local types = require("language.types")

---@type string[]
local modules = {
	"clangd",
	"cssls",
	"emmet_language_server",
	"eslint",
	"html",
	"lua_ls",
	"marksman",
	"pyright",
	"tailwindcss",
	"vtsls",
}

-- Everything the toggle starts and stops.
local managed = vim.list_extend(vim.deepcopy(modules), { "jdtls" })

---@type table<string, UserLspServerModule>
local servers = {}

require("mason").setup()
vim.schedule(function() require("mason-lspconfig").setup({ automatic_enable = false, ensure_installed = managed }) end)

-- Dynamic file watching would register thousands of watchers in large projects.
vim.lsp.config("*", {
	capabilities = vim.tbl_deep_extend("force", vim.lsp.protocol.make_client_capabilities(), {
		workspace = { didChangeWatchedFiles = { dynamicRegistration = false } },
	}),
})

for _, name in ipairs(modules) do
	local mod = require("language.servers." .. name)
	types.validate(name, mod)
	vim.lsp.config(name, mod.config)
	servers[name] = mod
end

-- Only mappings without a native default. See: :help lsp-defaults
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
	callback = function(ev)
		local function km(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc }) end

		km("i", "<C-j>", vim.lsp.buf.signature_help, "Signature help")
		km("n", "gd", vim.lsp.buf.definition, "Go to definition")
		km("n", "[e", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous diagnostic")
		km("n", "]e", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
		km(
			"n",
			"gro",
			function() vim.lsp.buf.code_action({ context = { only = { "source.organizeImports" } }, apply = true }) end,
			"Organize imports"
		)

		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		local mod = client and servers[client.name]
		if mod and mod.on_attach then
			mod.on_attach(client, ev.buf)
		end
	end,
})

vim.diagnostic.config({
	virtual_text = { prefix = "" },
	severity_sort = true,
	underline = true,
	signs = {
		linehl = {
			[vim.diagnostic.severity.ERROR] = "DiagnosticLineError",
			[vim.diagnostic.severity.WARN] = "DiagnosticLineWarn",
			[vim.diagnostic.severity.INFO] = "DiagnosticLineInfo",
			[vim.diagnostic.severity.HINT] = "DiagnosticLineHint",
		},
	},
	float = { border = vim.o.winborder },
})

-- The diagnostics display starts off.
vim.diagnostic.enable(false)

vim.keymap.set("n", "<leader>ud", function()
	local on = not vim.diagnostic.is_enabled()
	vim.diagnostic.enable(on)
	-- Re-enabling every namespace would revive a lint the lint toggle turned off.
	if on then
		require("language.lint").resync()
	end
	vim.notify("Diagnostics " .. (on and "enabled" or "disabled"))
end, { desc = "Toggle diagnostics" })

vim.keymap.set(
	"n",
	"<leader>uh",
	function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 }) end,
	{ desc = "Toggle inlay hints (buffer)" }
)

local lsp_enabled = true

---Whether the language servers are enabled.
---@return boolean
function M.enabled() return lsp_enabled end

vim.lsp.enable(modules)

vim.keymap.set("n", "<leader>ul", function()
	lsp_enabled = not lsp_enabled
	vim.lsp.enable(modules, lsp_enabled)

	if lsp_enabled then
		-- `vim.lsp.enable` does not start `jdtls`, so its open buffers start here.
		for _, buf in ipairs(vim.api.nvim_list_bufs()) do
			if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "java" then
				require("language.servers.jdtls").start(buf)
			end
		end
	else
		for _, client in ipairs(vim.lsp.get_clients()) do
			if vim.tbl_contains(managed, client.name) then
				client:stop()
			end
		end
	end

	vim.notify("LSP " .. (lsp_enabled and "enabled" or "disabled"))
end, { desc = "Toggle LSP" })

require("language.lint")

return M
