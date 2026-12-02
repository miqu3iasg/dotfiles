-- lua/plugins/completions.lua

-- Native LSP completion with LuaSnip for snippets, no completion plugin.
--
-- Tree-sitter CLI and system dependencies come from pacman, parsers from Neovim.
--
-- $ sudo pacman -S tree-sitter-cli nodejs npm jdk-openjdk
-- :TSInstall c java python lua scheme racket sql markdown javascript typescript
-- :TSInstall html css json jsonc yaml toml bash
--
-- See: lua/language/init.lua
-- See: :help vim.lsp.completion
-- See: https://github.com/L3MON4D3/LuaSnip

local keys = require("lib.keys")
local luasnip = require("luasnip")

-- The automatic popup only follows these; other filetypes complete on request.
---@type table<string, boolean>
local TRIGGER_FILETYPES = {
	javascript = true,
	javascriptreact = true,
	typescript = true,
	typescriptreact = true,
	html = true,
	htmlangular = true,
	css = true,
	scss = true,
	json = true,
	jsonc = true,
	yaml = true,
	toml = true,
}

-- Filetypes that also get `snippets/common.lua`.
---@type table<string, boolean>
local common_filetypes = {
	python = true,
	c = true,
	scheme = true,
	lua = true,
	java = true,
	javascript = true,
	javascriptreact = true,
	typescript = true,
	typescriptreact = true,
	sh = true,
	markdown = true,
	sql = true,
	mysql = true,
	plsql = true,
	html = true,
	css = true,
	vim = true,
}

-- Filetypes that borrow the snippets of another one.
---@type table<string, string>
local aliases = {
	scheme = "lisp",
	mysql = "sql",
	plsql = "sql",
}

-- Enable native LSP completion on every attach. The automatic popup follows
-- `TRIGGER_FILETYPES`; filetypes not in that list only complete on request.
-- Markdown stays out of the list, so note-link completion comes from
-- Obsidian's LSP only.
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("NativeLspCompletion", { clear = true }),
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if not client or not client:supports_method("textDocument/completion", ev.buf) then
			return
		end
		if vim.b[ev.buf].completion == false or require("lib.bigfile").is_big(ev.buf) then
			return
		end
		vim.lsp.completion.enable(true, client.id, ev.buf, {
			autotrigger = TRIGGER_FILETYPES[vim.bo[ev.buf].filetype] == true,
		})
	end,
})

luasnip.setup({
	enable_autosnippets = true,
	store_selection_keys = "<leader>s",
	update_events = "TextChanged,TextChangedI",
	region_check_events = "InsertEnter",
	delete_check_events = "TextChanged",
})

-- The snippets themselves load lazily below; only the inheritance is set here.
for ft in pairs(common_filetypes) do
	luasnip.filetype_extend(ft, { "common" })
end

for ft, base in pairs(aliases) do
	luasnip.filetype_extend(ft, { base })
end

-- Each snippet module is required only once.
---@type table<string, boolean>
local loaded = {}

---Require `snippets/<name>.lua` and register its snippets, reporting failures
---instead of raising. Names without a file are ignored.
---@param name string Filetype after alias resolution, or `common`.
local function load(name)
	if loaded[name] then
		return
	end

	if not vim.api.nvim_get_runtime_file("lua/snippets/" .. name .. ".lua", false)[1] then
		return
	end

	loaded[name] = true
	local module = "snippets." .. name
	local ok, snippets = pcall(require, module)
	if ok then
		luasnip.add_snippets(name, snippets)
	else
		vim.notify(("Failed to load snippets '%s': %s"):format(module, snippets), vim.log.levels.ERROR)
	end
end

---Load the snippets of a filetype, resolving aliases and adding `common`.
---@param ft string
local function load_snippets(ft)
	load(aliases[ft] or ft)
	if common_filetypes[ft] then
		load("common")
	end
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("LazySnippets", { clear = true }),
	callback = function(args) load_snippets(args.match) end,
})

-- Buffers opened before this file ran missed their FileType event.
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
	if vim.api.nvim_buf_is_loaded(buf) then
		load_snippets(vim.bo[buf].filetype)
	end
end

local function pum() return vim.fn.pumvisible() == 1 end

---Open the completion menu using LSP completion when a client supports it,
---keyword completion as a fallback. Returns the keys for the expr mapping.
---@param dir integer 1 for the next item, -1 for the previous one.
---@return string
local function open_menu(dir)
	if vim.lsp.get_clients({ bufnr = 0, method = "textDocument/completion" })[1] then
		vim.lsp.completion.get()
		return ""
	end
	return dir == 1 and "<C-n>" or "<C-p>" -- Builtin keyword completion.
end

-- The check runs on every press, so a buffer without an attached client falls
-- back to keyword completion. With the menu open the key accepts the item.
keys.map("i", "<C-y>", function()
	if pum() then
		return "<C-y>" -- Returned keys are not remapped, so this is the builtin.
	end
	return open_menu(1)
end, "LSP completion, buffer words as fallback", { expr = true })

keys.map(
	"i",
	"<CR>",
	function() return pum() and "<C-y>" or "<CR>" end,
	"Accept completion or newline",
	{ expr = true }
)

---Build a keymap callback that moves the selection or the snippet choice,
---scheduling the choice change to avoid a re-entrant jump out of the mapping.
---@param dir integer 1 for the next item, -1 for the previous one.
---@return fun(): string
local function select_item(dir)
	return function()
		if luasnip.choice_active() then
			vim.schedule(function() luasnip.change_choice(dir) end)
			return ""
		end
		if pum() then
			return dir == 1 and "<C-n>" or "<C-p>"
		end
		return open_menu(dir)
	end
end

keys.map("i", "<C-n>", select_item(1), "Next completion item / cycle snippet choice / open menu", { expr = true })
keys.map("i", "<C-p>", select_item(-1), "Prev completion item / cycle snippet choice / open menu", { expr = true })

-- A single expr mapping, so the checks run in order and fall through. An
-- active placeholder wins over the completion menu, or Tab never leaves it.
keys.map({ "i", "s" }, "<Tab>", function()
	if luasnip.expand_or_locally_jumpable() then
		return "<cmd>lua require('luasnip').expand_or_jump()<cr>"
	end
	return pum() and "<C-n>" or "<Tab>"
end, "Expand snippet, next placeholder or next completion item", { expr = true })

keys.map({ "i", "s" }, "<S-Tab>", function()
	if luasnip.locally_jumpable(-1) then
		return "<cmd>lua require('luasnip').jump(-1)<cr>"
	end
	return pum() and "<C-p>" or "<C-d>" -- Native dedent.
end, "Previous placeholder, prev completion item or dedent", { expr = true })

keys.map("i", "<C-q>", function()
	if luasnip.in_snippet() then
		luasnip.unlink_current()
	end
end, "Unlink active snippet")
