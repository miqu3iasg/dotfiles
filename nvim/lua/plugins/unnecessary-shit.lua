-- lua/plugins/unnecessary-shit.lua

-- Plugins installed instead of actually coding, a dumping ground for small
-- conveniences nobody needs but I refuse to live without.
--
-- Everything here must already be installed, so `lua/config/pack.lua` must run
-- first, and the tmux navigation needs the matching tmux plugin.
--
-- See: lua/config/pack.lua

local ai = require("mini.ai")
local ts = ai.gen_spec.treesitter

require("mini.align").setup({})

-- The treesitter-based objects need the textobjects queries to exist, or they
-- silently select nothing.
-- See: lua/plugins/treesitter.lua
local ai_opts = {
	n_lines = 500,
	custom_textobjects = {
		c = ts({ a = "@class.outer", i = "@class.inner" }),
		a = ts({ a = "@parameter.outer", i = "@parameter.inner" }),
		k = ts({ a = "@code_block.outer", i = "@code_block.inner" }),
		m = ts({ a = "@comment.outer", i = "@comment.inner" }),

		-- The whole buffer, because selecting everything by hand is for peasants.
		e = function()
			return {
				from = { line = 1, col = 1 },
				to = {
					line = vim.fn.line("$"),
					col = math.max(vim.fn.getline("$"):len(), 1),
				},
			}
		end,
	},
}
ai.setup(ai_opts)

local keys = require("lib.keys")

keys.map("n", "<c-h>", "<cmd>TmuxNavigateLeft<cr>", "Tmux: navigate left")
keys.map("n", "<c-j>", "<cmd>TmuxNavigateDown<cr>", "Tmux: navigate down")
keys.map("n", "<c-k>", "<cmd>TmuxNavigateUp<cr>", "Tmux: navigate up")
keys.map("n", "<c-l>", "<cmd>TmuxNavigateRight<cr>", "Tmux: navigate right")
keys.map("n", "<c-\\>", "<cmd>TmuxNavigatePrevious<cr>", "Tmux: navigate previous")

local flash = require("flash")
-- The backdrop is off because dimming the whole screen just to jump two words
-- is dramatic and unnecessary.
flash.setup({
	prompt = {
		prefix = { { ">", "FlashPromptIcon" } },
	},
	highlight = {
		backdrop = false,
	},
	modes = {
		char = {
			jump_labels = true,
			multi_line = false,
			highlight = {
				backdrop = false,
			},
		},
	},
})

keys.map({ "n", "x", "o" }, "s", function() flash.jump() end, "Flash")
keys.map({ "n", "x", "o" }, "S", function() flash.treesitter() end, "Flash Treesitter")
keys.map("o", "r", function() flash.remote() end, "Remote Flash")
keys.map({ "o", "x" }, "R", function() flash.treesitter_search() end, "Treesitter Search")
keys.map("c", "<c-s>", function() flash.toggle() end, "Toggle Flash Search")
