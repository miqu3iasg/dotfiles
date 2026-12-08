-- lua/config/keymaps/search.lua

-- Scrolling, search navigation, highlights, grep, matches of the last search
-- and file pickers.
--
-- `:grep` and the project finder run from the project root, not from the cwd.
--
-- Project grep and vimgrep run on ripgrep.
--
-- $ sudo pacman -S ripgrep
--
-- See: lua/config/options.lua
-- See: lua/config/keymaps/quickfix.lua
-- See: lua/lib/search.lua
-- See: man:rg

local km = vim.keymap.set
local paths = require("lib.paths")
local search = require("lib.search")
local substitute = require("lib.substitute")

search.setup()

km("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center cursor" })
km("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center cursor" })
km("n", "<C-f>", "<C-f>zz", { desc = "Page down and center cursor" })
km("n", "<C-b>", "<C-b>zz", { desc = "Page up and center cursor" })

km("n", "n", "nzzzv", { desc = "Next search result, center cursor and open fold" })
km("n", "N", "Nzzzv", { desc = "Previous search result, center cursor and open fold" })
km("n", "*", "*zzzv", { desc = "Search word forward and center cursor" })
km("n", "#", "#zzzv", { desc = "Search word backward and center cursor" })
km("n", "g*", "g*zzzv", { desc = "Search partial word forward and center cursor" })
km("n", "g#", "g#zzzv", { desc = "Search partial word backward and center cursor" })
km("n", "}", "}zz", { desc = "Jump to next paragraph and center cursor" })
km("n", "{", "{zz", { desc = "Jump to previous paragraph and center cursor" })

-- See: lua/lib/substitute.lua (pattern escaping)
km("n", "<leader>sw", function()
	vim.fn.setreg("/", substitute.escape_pattern(vim.fn.expand("<cword>"), true))
	vim.o.hlsearch = true
end, { desc = "Search word under cursor" })

km("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlights" })

km("n", "<leader>ff", ":find ", { desc = "Find file by name in cwd" })
km("n", "<leader>fr", search.find_root, { desc = "Find file in project root" })
km("n", "<leader>fb", ":b ", { desc = "Switch buffers" })

-- Literal grep. Does nothing when there is no text to search for.
local function grep_literal(text)
	if text and text ~= "" then
		search.grep(text, "-F")
	end
end

km("n", "<leader>fw", function() grep_literal(vim.fn.expand("<cword>")) end, { desc = "Grep word" })
km("x", "<leader>fw", function() grep_literal(search.get_selection()) end, { desc = "Grep selection" })

-- Project root quoted for the shell, with `%` and `#` protected from Ex expansion.
local function quoted_root() return vim.fn.escape(vim.fn.shellescape(search.root()), "%#") end

-- Moves the cursor left over `text`. `<Left>` counts characters, not bytes.
local function left_over(text) return ("<Left>"):rep(vim.fn.strchars(text)) end

-- Types the command and leaves the cursor where the pattern goes. Needs ripgrep
-- (see `'grepprg'`); the pattern is a ripgrep regex.
km("n", "<leader>fg", function()
	local where = vim.fn.executable("rg") == 1 and " " .. quoted_root() or ""
	local tail = where .. " | redraw!"
	return ":silent grep! -- " .. tail .. left_over(tail)
end, { expr = true, desc = "Grep project" })

-- The pattern is a Vim regex. The location list opens only on a match.
local buffer_tail = "/j % | lopen"
km("n", "<leader>fl", ":lvimgrep /" .. buffer_tail .. left_over(buffer_tail), { desc = "Grep current buffer" })

-- The pattern is a Vim regex. It also becomes the search pattern, so every match is
-- highlighted. The file list comes from ripgrep, which honors .gitignore.
km("n", "<leader>fv", function()
	if vim.fn.executable("rg") ~= 1 then
		vim.schedule(function() vim.notify("ripgrep (rg) not found", vim.log.levels.WARN) end)
		return ""
	end

	local files = ("`rg --files --hidden --glob '!.git' %s`"):format(quoted_root())
	local tail = "' | noautocmd vimgrep //gj " .. files .. " | cfirst | let v:hlsearch = 1"
	return ":let @/ = '" .. tail .. left_over(tail)
end, { expr = true, desc = "Vimgrep project files, highlight, list closed" })

km("n", "<leader>fn", function() search.find_in(paths.nvim) end, { desc = "Find file in nvim config" })
km("n", "<leader>fs", function() search.find_in(paths.studies) end, { desc = "Find file in studies repo" })
km("n", "<leader>fe", function() search.find_in(paths.notes) end, { desc = "Find file in notes repo" })
