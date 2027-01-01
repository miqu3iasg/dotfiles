-- lua/config/keymaps/runtime.lua

-- View toggles, reloading, restarting and plugin maintenance with `vim.pack`.
--
-- See: :help :restart
-- See: :help vim.pack

local keys = require("lib.keys")
local map = keys.map
local toggle_wo = keys.toggle_wo

---Toggle the color column, placed after `textwidth` or at column 80.
local function toggle_colorcolumn()
	if vim.wo.colorcolumn ~= "" then
		vim.wo.colorcolumn = ""
		return
	end
	vim.wo.colorcolumn = vim.bo.textwidth > 0 and "+1" or "80"
end

---Toggle absolute and relative line numbers together.
local function toggle_numbers()
	vim.wo.number = not vim.wo.number
	vim.wo.relativenumber = vim.wo.number
end

---Delete plugins that are on disk but no longer in `vim.pack.add()`.
local function clean_plugins()
	local inactive = vim.iter(vim.pack.get()):filter(function(p) return not p.active end):map(function(p) return p.spec.name end):totable()

	if #inactive == 0 then
		vim.notify("No inactive plugins")
		return
	end
	vim.pack.del(inactive)
	vim.notify("Removed: " .. table.concat(inactive, ", "))
end

-- View toggles. Turn visual aids on and off while working.
toggle_wo("<leader>vw", "wrap", "Toggle line wrap")
toggle_wo("<leader>vl", "list", "Toggle whitespace characters")
toggle_wo("<leader>vs", "spell", "Toggle spell check")
toggle_wo("<leader>vc", "cursorline", "Toggle cursorline")

map("n", "<leader>vm", toggle_colorcolumn, "Toggle color column")
map("n", "<leader>vn", toggle_numbers, "Toggle line numbers")
map("n", "<leader>vt", function() vim.o.laststatus = vim.o.laststatus == 0 and 2 or 0 end, "Toggle status line")

-- Reloading and restarting. Apply configuration changes, by sourcing a file or restarting Neovim.
map("n", "<leader>re", "<cmd>wa | restart<cr>", "Save all changes and restart Neovim")
map("n", "<leader>rs", "<cmd>source %<cr>", "Source files")
map("n", "<leader>ru", "<cmd>update<bar>source %<cr>", "Save and source current file")

-- Plugins. Keep the plugins managed by `vim.pack` updated and remove the unused ones.
map("n", "<leader>pu", function() vim.pack.update() end, "Update plugins (vim.pack)")
map("n", "<leader>pc", clean_plugins, "Remove inactive plugins")
