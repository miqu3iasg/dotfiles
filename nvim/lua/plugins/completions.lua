-- lua/plugins/completions.lua

-- Native completion with LuaSnip for snippets, no completion plugin.
--
-- Tree-sitter CLI and system dependencies come from pacman, parsers from Neovim.
--
-- $ sudo pacman -S tree-sitter-cli nodejs npm jdk-openjdk
-- :TSInstall c java python lua scheme racket sql markdown javascript typescript
-- :TSInstall html css json jsonc yaml toml bash
--
-- See: lua/config/options.lua
-- See: lua/language/init.lua
-- See: :help ins-completion
-- See: :help vim.lsp.completion
-- See: https://github.com/L3MON4D3/LuaSnip

local keys = require("lib.keys")

---@module "luasnip"
local luasnip = require("luasnip")

---@alias Direction 1|-1 Forward (1) or backward (-1).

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

luasnip.setup({
	enable_autosnippets = true,
	store_selection_keys = "<leader>s",
	update_events = "TextChanged,TextChangedI",
	region_check_events = "InsertEnter",
	delete_check_events = "TextChanged",
})

for ft in pairs(common_filetypes) do
	luasnip.filetype_extend(ft, { "common" })
end

for ft, base in pairs(aliases) do
	luasnip.filetype_extend(ft, { base })
end

-- Each file in `lua/snippets/` is named after a filetype (`common.lua` holds the
-- shared ones) and is loaded the first time that filetype is used. Check what is
-- available for the current buffer with `:LuaSnipListAvailable`.
require("luasnip.loaders.from_lua").lazy_load({
	paths = { vim.fn.stdpath("config") .. "/lua/snippets" },
})

---Whether native LSP completion may be enabled for a buffer.
---Disabled per buffer with `vim.b.completion = false`, and on big files.
---@param buf integer
---@return boolean
local function completion_allowed(buf) return vim.b[buf].completion ~= false and not require("lib.bigfile").is_big(buf) end

-- Registers the client as a completion source, only on request. `autotrigger`
-- stays off so nothing pops up while typing.
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("NativeLspCompletion", { clear = true }),
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if client and client:supports_method("textDocument/completion", ev.buf) and completion_allowed(ev.buf) then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = false })
		end
	end,
})

---@alias CompleteoptPreset "menu"|"inline"

---@class CompleteoptPresets
---@field default string Global value at startup. Restored after every override.
---@field menu string Always shows the menu, even for a single item.
---@field inline string No menu: the first match is inserted in place.

---@type CompleteoptPresets
local COMPLETEOPT = {
	default = vim.o.completeopt,
	menu = "menuone,noselect,fuzzy",
	inline = "fuzzy",
}

-- A single permanent autocmd, instead of one created per keypress.
vim.api.nvim_create_autocmd({ "CompleteDone", "InsertLeave" }, {
	group = vim.api.nvim_create_augroup("CompleteoptRestore", { clear = true }),
	desc = "Restore the global completeopt after a temporary override",
	callback = function() vim.o.completeopt = COMPLETEOPT.default end,
})

---Prefix keys with a `completeopt` override for the completion they start.
---
---The override is part of the key sequence, so it runs in order with the
---other keys. Setting it while the mapping is evaluated would be undone by the
---`CompleteDone` of a preceding `<C-e>`.
---@param preset CompleteoptPreset
---@param rhs string Keys that start the completion.
---@return string keys
local function with_completeopt(preset, rhs) return ("<Cmd>set completeopt=%s<CR>%s"):format(COMPLETEOPT[preset], rhs) end

---Whether the completion menu is visible.
---@return boolean
local function pum() return vim.fn.pumvisible() == 1 end

---Whether a completion is running, with or without a menu.
---@return boolean
local function completing() return pum() or vim.fn.complete_info({ "mode" }).mode ~= "" end

---Whether a menu item is selected. With `noselect` none is, until the user moves.
---@return boolean
local function item_selected() return vim.fn.complete_info({ "selected" }).selected ~= -1 end

---Whether the character before the cursor belongs to a word, per 'iskeyword'.
---@return boolean
local function has_word_before()
	local col = vim.api.nvim_win_get_cursor(0)[2]
	return vim.fn.match(vim.api.nvim_get_current_line():sub(1, col), [[\k$]]) ~= -1
end

---Whether a client attached to the current buffer can provide completion.
---@return boolean
local function has_lsp_completion() return vim.lsp.get_clients({ bufnr = 0, method = "textDocument/completion" })[1] ~= nil end

-- Calling these from an expr mapping would run under `textlock`, so they are
-- fed as commands.
local SNIPPET_EXPAND_OR_JUMP = "<Cmd>lua require('luasnip').expand_or_jump()<CR>"
local SNIPPET_JUMP_PREV = "<Cmd>lua require('luasnip').jump(-1)<CR>"

---Keys that move to the next or previous candidate of the running completion.
---
---Without a menu the completion is the inline one, which searches backward, so
---`<C-p>` is the next candidate there.
---@param dir Direction
---@return string keys
local function cycle(dir)
	local down = (dir == 1) == pum()
	return down and "<C-n>" or "<C-p>"
end

---Keys that open the menu with LSP items, or buffer words without a client.
---@param dir Direction Picks the keyword search direction in the fallback.
---@return string keys
local function open_menu(dir)
	local rhs = has_lsp_completion() and "<Cmd>lua vim.lsp.completion.get()<CR>" or (dir == 1 and "<C-n>" or "<C-p>")
	return with_completeopt("menu", rhs)
end

---Keys that complete the word before the cursor in place, without a menu.
---@return string keys
local function complete_inline() return with_completeopt("inline", "<C-p>") end

---Map an `expr` keymap. The callback returns the keys to feed and runs under
---`textlock`: it must not change the buffer, so defer that with `vim.schedule`.
---@param mode string|string[]
---@param lhs string
---@param callback fun(): string
---@param desc string
local function map_expr(mode, lhs, callback, desc) keys.map(mode, lhs, callback, desc, { expr = true }) end

---Build a callback that moves the snippet choice when one is active, the
---completion selection when one is running, and opens the menu otherwise. The
---choice change is scheduled to avoid a re-entrant jump out of the mapping.
---@param dir Direction
---@return fun(): string
local function select_item(dir)
	return function()
		if luasnip.choice_active() then
			vim.schedule(function() luasnip.change_choice(dir) end)
			return ""
		end
		return completing() and cycle(dir) or open_menu(dir)
	end
end

-- With the menu open the key accepts the item. Otherwise it opens the menu,
-- after undoing a word that <Tab> inserted, so the search starts from what was
-- typed.
map_expr("i", "<C-y>", function()
	if pum() then
		return "<C-y>" -- Returned keys are not remapped, so this is the builtin.
	end
	return (completing() and "<C-e>" or "") .. open_menu(1)
end, "Accept item, or open the menu with LSP items (buffer words as fallback)")

-- A selected item is accepted. With none selected the key is a plain newline,
-- so the menu never swallows it.
map_expr("i", "<CR>", function() return pum() and item_selected() and "<C-y>" or "<CR>" end, "Accept the selected item or insert a newline")

map_expr("i", "<C-n>", select_item(1), "Next item / snippet choice / open menu")
map_expr("i", "<C-p>", select_item(-1), "Previous item / snippet choice / open menu")

map_expr("i", "<C-j>", function()
	if pum() then
		return cycle(1)
	end
	vim.schedule(vim.lsp.buf.signature_help)
	return ""
end, "Next item / signature help")

map_expr("i", "<C-k>", function() return pum() and cycle(-1) or "<C-k>" end, "Previous item / digraph")

-- A single mapping, so the checks run in order and fall through. A running
-- completion wins over snippets, so repeated presses keep cycling.
map_expr({ "i", "s" }, "<Tab>", function()
	if completing() then
		return cycle(1)
	end
	if luasnip.expand_or_locally_jumpable() then
		return SNIPPET_EXPAND_OR_JUMP
	end
	if vim.fn.mode() == "i" and has_word_before() then
		return complete_inline()
	end
	return "<Tab>"
end, "Next candidate, snippet jump or complete the word in place")

map_expr({ "i", "s" }, "<S-Tab>", function()
	if completing() then
		return cycle(-1)
	end
	if luasnip.locally_jumpable(-1) then
		return SNIPPET_JUMP_PREV
	end
	return "<C-d>" -- Native dedent.
end, "Previous candidate, previous placeholder or dedent")

keys.map("i", "<C-q>", function()
	if luasnip.in_snippet() then
		luasnip.unlink_current()
	end
end, "Unlink the active snippet")
