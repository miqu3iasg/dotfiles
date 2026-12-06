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

-- The selection goes through register `z`, so the unnamed register keeps what was yanked.
km("v", "*", [["zy/\V<C-r>=escape(@z, '/\')<CR><CR>]], { desc = "Search selection forward" })
km("v", "#", [["zy?\V<C-r>=escape(@z, '/\')<CR><CR>]], { desc = "Search selection backward" })

-- See: lua/lib/substitute.lua (pattern escaping)
km("n", "<leader>sw", function()
	vim.fn.setreg("/", substitute.escape_pattern(vim.fn.expand("<cword>"), true))
	vim.o.hlsearch = true
end, { desc = "Search word under cursor" })

km("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlights" })

-- `:grep` and the project finder run from the project root, not from the cwd.
km("n", "<leader>ff", ":find ", { desc = "Find file by name in cwd" })
km("n", "<leader>fr", search.find_root, { desc = "Find file in project root" })
km("n", "<leader>fb", ":b ", { desc = "Switch buffers" })
km("n", "<leader>fo", ":Recent ", { desc = "Open recent file" })
km("n", "<leader>fw", function() search.grep(vim.fn.expand("<cword>"), "-F") end, { desc = "Grep word" })
km("v", "<leader>fw", function() search.grep(search.get_selection(), "-F") end, { desc = "Grep selection" })

-- Types the command and leaves the cursor where the pattern goes. Needs ripgrep
-- (see `'grepprg'`); the pattern is a ripgrep regex.
km("n", "<leader>fg", function()
	local where = vim.fn.executable("rg") == 1 and " " .. vim.fn.shellescape(search.root()) or ""
	local tail = where .. " | redraw!"
	return ":silent grep! -- " .. tail .. ("<Left>"):rep(#tail)
end, { expr = true, desc = "Grep project" })

-- The pattern is a Vim regex. The location list opens only on a match.
local buffer_tail = "/j % | lopen"
km("n", "<leader>fl", ":lvimgrep /" .. buffer_tail .. ("<Left>"):rep(#buffer_tail), { desc = "Grep current buffer" })

-- The pattern is a Vim regex. It also becomes the search pattern, so every match is
-- highlighted. The quickfix list stays closed: `noautocmd` skips the autocmd that opens it.
-- The file list comes from ripgrep, which honors .gitignore.
km("n", "<leader>fv", function()
	local files = ("`rg --files --hidden --glob '!.git' %s`"):format(vim.fn.shellescape(search.root()))
	local tail = "' | noautocmd vimgrep //g " .. files .. " | let v:hlsearch = 1"
	return ":let @/ = '" .. tail .. ("<Left>"):rep(#tail)
end, { expr = true, desc = "Vimgrep project files, highlight, list closed" })

km("n", "<leader>fn", function() search.find_in("~/dotfiles/nvim") end, { desc = "Find file in nvim config" })
km("n", "<leader>fs", function() search.find_in("~/dev/repos/studies") end, { desc = "Find file in studies repo" })
km("n", "<leader>fe", function() search.find_in("~/dev/notes") end, { desc = "Find file in notes repo" })
