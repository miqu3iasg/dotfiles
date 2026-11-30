-- lua/config/keymaps/windows.lua

-- Window navigation, movement, splitting, resizing and zoom.
--
-- See: lua/modules/window_zoom.lua
-- See: :help map.txt

local keys = require("lib.keys")

keys.map("n", "<C-h>", "<C-w>h", "Move to left window")
keys.map("n", "<C-j>", "<C-w>j", "Move to lower window")
keys.map("n", "<C-k>", "<C-w>k", "Move to upper window")
keys.map("n", "<C-l>", "<C-w>l", "Move to right window")

keys.map("n", "<leader>mh", "<C-w>H", "Move window to far left")
keys.map("n", "<leader>mj", "<C-w>J", "Move window to bottom")
keys.map("n", "<leader>mk", "<C-w>K", "Move window to top")
keys.map("n", "<leader>ml", "<C-w>L", "Move window to far right")

keys.map("n", "<leader>mx", "<C-w>x", "Swap window with next")
keys.map("n", "<leader>mr", "<C-w>r", "Rotate windows")

keys.map("n", "<leader>sv", "<cmd>vsplit<CR>", "Split window vertically")
keys.map("n", "<leader>sh", "<cmd>split<CR>", "Split window horizontally")
keys.map("n", "<leader>se", "<C-w>=", "Equalize window sizes")
keys.map("n", "<leader>sc", "<cmd>close<CR>", "Close current window")
keys.map("n", "<leader>so", "<cmd>only<CR>", "Close other windows")

keys.map("n", "+", "<cmd>resize +5<cr>", "Increase window height")
keys.map("n", "_", "<cmd>resize -5<cr>", "Decrease window height")
keys.map("n", "=", "<cmd>vertical resize +5<cr>", "Increase window width")
keys.map("n", "-", "<cmd>vertical resize -5<cr>", "Decrease window width")

-- See: lua/modules/window_zoom.lua
keys.map("n", "<leader>sm", function()
	require("modules.window_zoom").toggle()
end, "Toggle window zoom")
