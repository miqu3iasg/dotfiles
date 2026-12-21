-- lua/plugins/tmux.lua
--
-- Seamless navigation between Neovim windows and tmux panes using
-- vim-tmux-navigator. Requires the matching tmux plugin to be installed
-- and configured alongside its Neovim counterpart.
--
-- sudo pacman -S tmux
--
-- See: lua/config/pack.lua
-- See: ~/dotfiles/tmux/tmux.conf

local keys = require("lib.keys")

keys.map("n", "<c-h>", "<cmd>TmuxNavigateLeft<cr>", "Tmux: navigate left")
keys.map("n", "<c-j>", "<cmd>TmuxNavigateDown<cr>", "Tmux: navigate down")
keys.map("n", "<c-k>", "<cmd>TmuxNavigateUp<cr>", "Tmux: navigate up")
keys.map("n", "<c-l>", "<cmd>TmuxNavigateRight<cr>", "Tmux: navigate right")
keys.map("n", "<c-\\>", "<cmd>TmuxNavigatePrevious<cr>", "Tmux: navigate previous")
