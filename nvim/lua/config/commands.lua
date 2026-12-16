-- lua/config/commands.lua

-- User commands. The plugin commands mirror the built-in `vim.pack` API with
-- friendlier names; the eager plugin list lives in lua/config/pack.lua.
--
-- See: lua/config/pack.lua
-- See: lua/config/keymaps/pack.lua
-- See: lua/lib/autoformat.lua
-- See: lua/lib/search.lua

vim.api.nvim_create_user_command(
	"Setwd",
	function() vim.cmd.cd(vim.fn.expand("%:p:h")) end,
	{ desc = "Change the working directory to the current file's directory" }
)

-- Runs the grep program directly, so flags such as `-w` and `-i` can be typed,
-- and shares the result handling with the search keymaps.
-- See: lua/lib/search.lua
-- See: lua/config/autocmds.lua
vim.api.nvim_create_user_command("Grep", function(opts)
	if not opts.args:match("%S") then
		return
	end
	require("lib.search").run(("grep! %s"):format(opts.args), opts.args)
end, {
	nargs = "+",
	desc = "Grep the project for the arguments and open the quickfix (:Grep -w word)",
})

vim.api.nvim_create_user_command("FormatDisable", function() require("lib.autoformat").disable() end, { desc = "Disable autoformat on save" })
vim.api.nvim_create_user_command("FormatEnable", function() require("lib.autoformat").enable() end, { desc = "Enable autoformat on save" })
vim.api.nvim_create_user_command("FormatToggleBuffer", function() require("lib.autoformat").toggle_buffer() end, { desc = "Toggle autoformat in buffer" })

local search = require("lib.search")

vim.api.nvim_create_user_command("Recent", function(opts) search.open_recent(opts.args) end, {
	nargs = 1,
	complete = search.recent_files,
	desc = "Open a recent file by number or path",
})

vim.api.nvim_create_user_command("DiffOrig", function()
	local ft = vim.bo.filetype
	vim.cmd("leftabove vnew | set bt=nofile | r ++edit # | 0d_ | diffthis")
	vim.bo.syntax = ft
	vim.cmd("wincmd p | diffthis")
end, { desc = "Diff the buffer against the file on disk" })

-- User commands must start with an uppercase letter, so `:recent` is an
-- abbreviation that only expands when it is the first word of the command line.
vim.cmd([[cnoreabbrev <expr> recent (getcmdtype() == ':' && getcmdline() ==# 'recent') ? 'Recent' : 'recent']])
