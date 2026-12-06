-- lua/config/keymaps/search.lua

-- Scrolling, search navigation, highlights, grep, matches of the last search
-- and file pickers.
--
-- See: lua/config/options.lua
-- See: lua/lib/search.lua
-- See: lua/config/keymaps/quickfix.lua

local km = vim.keymap.set
local search = require("lib.search")
local substitute = require("lib.substitute")

search.setup()

---Ask for a line of text. Both `<Esc>` and `<C-c>` return an empty string.
---@param prompt string
---@return string
local function ask(prompt) return vim.fn.input({ prompt = prompt, cancelreturn = "" }) end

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
-- TODO: adicionar vimgrep aqui, pode ser no grep in buffer
km("n", "<leader>ff", ":find ", { desc = "Find file by name in cwd" })
km("n", "<leader>fd", search.find_root, { desc = "Find file in project root" })
km("n", "<leader>fb", ":b ", { desc = "Switch buffers" })
km("n", "<leader>fr", ":Recent ", { desc = "Open recent file" })
km("n", "<leader>fw", function() search.grep(vim.fn.expand("<cword>"), "-F") end, { desc = "Grep word" })
km("v", "<leader>fw", function() search.grep(search.get_selection(), "-F") end, { desc = "Grep selection" })
km("n", "<leader>fg", function() search.grep(ask("Grep: ")) end, { desc = "Grep project" })
km("n", "<leader>fl", function() search.buffer_grep(ask("Grep buffer: ")) end, { desc = "Grep current buffer" })
km("n", "<leader>fn", function() search.find_in("~/dotfiles/nvim") end, { desc = "Find file in nvim config" })
km("n", "<leader>fs", function() search.find_in("~/dev/repos/studies") end, { desc = "Find file in studies repo" })
km("n", "<leader>fe", function() search.find_in("~/dev/notes") end, { desc = "Find file in notes repo" })
