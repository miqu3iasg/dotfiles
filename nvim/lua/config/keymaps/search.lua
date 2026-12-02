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

km("v", "*", [[y/\V<C-r>=escape(@", '/\')<CR><CR>]], { desc = "Search selection forward" })
km("v", "#", [[y?\V<C-r>=escape(@", '/\')<CR><CR>]], { desc = "Search selection backward" })

-- See: lua/lib/substitute.lua (pattern escaping)
km("n", "<leader>sw", function()
	vim.fn.setreg("/", substitute.escape_pattern(vim.fn.expand("<cword>"), true))
	vim.o.hlsearch = true
end, { desc = "Search word under cursor" })

km("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlights" })

-- See: lua/lib/search.lua
vim.api.nvim_create_user_command(
	"Recent",
	function(opts) search.open_recent(opts.args) end,
	{ nargs = 1, complete = search.recent_files, desc = "Open a recent file by number or path" }
)

vim.api.nvim_create_user_command(
	"RecentList",
	function() search.list_recent() end,
	{ nargs = 0, desc = "List the last recent files" }
)

km("n", "<leader>ff", ":find ", { desc = "Find file by name" })
km("n", "<leader>fb", ":ls<CR>:buffer ", { desc = "List buffers and switch" })
km("n", "<leader>fo", ":RecentList<CR>:Recent ", { desc = "List recent files and open" })
km(
	"n",
	"<leader>sg",
	function() search.grep(vim.fn.expand("<cword>"), "-F -w") end,
	{ desc = "Grep word under cursor" }
)
km("v", "<leader>sg", function() search.grep(search.get_selection(), "-F") end, { desc = "Grep selection" })
km("n", "<leader>sG", function() search.grep(vim.fn.input("Grep: ")) end, { desc = "Grep project" })
km(
	"n",
	"<leader>fl",
	function() search.buffer_grep(vim.fn.input("Buffer grep: ")) end,
	{ desc = "Grep current buffer" }
)
km("n", "<leader>sn", ":edit ~/dotfiles/nvim/**/", { desc = "Edit file in nvim config" })
km("n", "<leader>ss", ":edit ~/dev/repos/studies/**/", { desc = "Edit file in studies repo" })
