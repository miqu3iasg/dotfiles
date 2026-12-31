-- lua/plugins/completions.lua

-- Native completion with LuaSnip for snippets, no completion plugin.
--
-- Tree-sitter CLI and system dependencies come from pacman, parsers from Neovim.
--
-- See: lua/plugins/treesitter.lua
-- See: lua/language/init.lua
-- See: :help vim.lsp.completion

local keys = require("lib.keys")

---@module "luasnip"
local luasnip = require("luasnip")

---@alias Direction 1|-1 Forward (1) or backward (-1).

luasnip.setup({
	enable_autosnippets = true,
	store_selection_keys = "<leader>s",
	update_events = "TextChanged,TextChangedI",
	region_check_events = "InsertEnter",
	delete_check_events = "TextChanged",
})

-- Filetypes that borrow the snippets of another one.
luasnip.filetype_extend("scheme", { "lisp" })
luasnip.filetype_extend("mysql", { "sql" })
luasnip.filetype_extend("plsql", { "sql" })

-- Files in `lua/snippets/` are named after a filetype (`all.lua` is shared by
-- every one) and loaded on first use. See `:LuaSnipListAvailable`.
require("luasnip.loaders.from_lua").lazy_load({
	paths = { vim.fn.stdpath("config") .. "/lua/snippets" },
})

-- Registers the client as a completion source, only on request. `autotrigger`
-- stays off so nothing pops up while typing.
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("NativeLspCompletion", { clear = true }),
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client and client:supports_method("textDocument/completion", ev.buf) and vim.b[ev.buf].completion ~= false then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = false })
		end
	end,
})

---@class CompleteoptPresets
---@field default string Global value at startup. Restored after every override.
---@field menu string Always shows the menu, even for a single item.

---@type CompleteoptPresets
local COMPLETEOPT = {
	default = vim.o.completeopt,
	menu = "menuone,noselect,fuzzy",
}

-- A single permanent autocmd, instead of one created per keypress.
vim.api.nvim_create_autocmd({ "CompleteDone", "InsertLeave" }, {
	group = vim.api.nvim_create_augroup("CompleteoptRestore", { clear = true }),
	desc = "Restore the global completeopt after a temporary override",
	callback = function() vim.o.completeopt = COMPLETEOPT.default end,
})

---Whether the completion menu is visible.
---@return boolean
local function pum() return vim.fn.pumvisible() == 1 end

---Whether a completion is running, with or without a menu.
---@return boolean
local function completing() return pum() or vim.fn.complete_info({ "mode" }).mode ~= "" end

---Keys that open the menu with LSP items, or buffer words without a client.
---@param dir Direction Picks the keyword search direction in the fallback.
---@return string keys
local function open_menu(dir)
	local rhs = dir == 1 and "<C-n>" or "<C-p>"
	if vim.lsp.get_clients({ bufnr = 0, method = "textDocument/completion" })[1] then
		rhs = "<Cmd>lua vim.lsp.completion.get()<CR>"
	end
	-- The override is part of the key sequence, so it runs in order. Setting it
	-- while the mapping is evaluated would be undone by the `CompleteDone` of a
	-- running completion.
	return ("<Cmd>set completeopt=%s<CR>%s"):format(COMPLETEOPT.menu, rhs)
end

---Map an `expr` keymap. The callback returns the keys to feed and runs under
---`textlock`: it must not change the buffer, so defer that with `vim.schedule`.
---@param mode string|string[]
---@param lhs string
---@param callback fun(): string
---@param desc string
local function map_expr(mode, lhs, callback, desc) keys.map(mode, lhs, callback, desc, { expr = true }) end

map_expr("i", "<C-y>", function() return pum() and "<C-y>" or open_menu(1) end, "Accept item, or open the menu with LSP items (buffer words as fallback)")

map_expr("i", "<CR>", function()
	local selected = pum() and vim.fn.complete_info({ "selected" }).selected ~= -1
	return selected and "<C-y>" or "<CR>"
end, "Accept the selected item or insert a newline")

for lhs, dir in pairs({ ["<C-n>"] = 1, ["<C-p>"] = -1 }) do
	map_expr("i", lhs, function()
		if luasnip.choice_active() then
			vim.schedule(function() luasnip.change_choice(dir) end)
			return ""
		end
		return completing() and lhs or open_menu(dir)
	end, (dir == 1 and "Next" or "Previous") .. " item / snippet choice / open menu")
end

-- A running completion wins over snippets, so repeated presses keep cycling.
map_expr({ "i", "s" }, "<Tab>", function()
	if completing() then
		return "<C-n>"
	end
	if luasnip.expand_or_locally_jumpable() then
		return "<Cmd>lua require('luasnip').expand_or_jump()<CR>"
	end
	return "<Tab>"
end, "Next candidate or snippet expand/jump")

map_expr({ "i", "s" }, "<S-Tab>", function()
	if completing() then
		return "<C-p>"
	end
	if luasnip.locally_jumpable(-1) then
		return "<Cmd>lua require('luasnip').jump(-1)<CR>"
	end
	return "<C-d>" -- Native dedent.
end, "Previous candidate, previous placeholder or dedent")

keys.map("i", "<C-q>", function()
	if luasnip.in_snippet() then
		luasnip.unlink_current()
	end
end, "Unlink the active snippet")
