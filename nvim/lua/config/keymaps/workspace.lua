-- lua/config/keymaps/workspace.lua

-- File operations, path yanking, directories, buffers, windows and zoom.
--
-- See: lua/config/options.lua
-- See: lua/lib/buffers.lua
-- See: lua/plugins/oil.lua
-- See: :help map.txt

local buffers = require("lib.buffers")
local map = require("lib.keys").map
local paths = require("lib.paths")

---Return the current file path, or `nil` with a warning
---@return string? path
local function current_file()
	local file = vim.api.nvim_buf_get_name(0)
	if vim.bo.buftype == "" and file ~= "" then
		return file
	end
	vim.notify("Buffer is not visiting a file", vim.log.levels.WARN)
end

---Ask for a path, returned absolute, or `nil` when cancelled
---@param prompt string
---@param default string
---@return string? path
local function ask_path(prompt, default)
	local ok, input = pcall(vim.fn.input, prompt, default, "file")
	if ok and input ~= "" then
		return vim.fn.fnamemodify(vim.fs.normalize(input), ":p")
	end
end

---Ask a yes/no question, defaulting to no
---@param question string
---@return boolean
local function confirm(question) return vim.fn.confirm(question, "&Yes\n&No", 2) == 1 end

---Create the parent directory of a path, if missing
---@param path string
local function make_parent(path) vim.fn.mkdir(vim.fs.dirname(path), "p") end

local function create_file()
	local dir = vim.bo.buftype == "" and vim.fn.expand("%:p:h") or vim.fn.getcwd()
	local file = ask_path("Find or create file: ", dir .. "/")
	if not file then
		return
	end
	make_parent(file)
	vim.cmd.edit(vim.fn.fnameescape(file))
	if not vim.uv.fs_stat(file) then
		vim.cmd.write()
	end
end

local function rename_file()
	local old = current_file()
	local new = old and ask_path("Rename to: ", old)
	if not new or new == old then
		return
	end
	if vim.fn.isdirectory(new) == 1 then
		return vim.notify("Target is a directory: " .. new, vim.log.levels.ERROR)
	end
	if vim.uv.fs_stat(new) and not confirm("Overwrite " .. new .. "?") then
		return
	end

	make_parent(new)
	vim.cmd.update() -- save pending changes first
	-- Moving the file, rather than writing a copy, keeps its permissions
	if vim.fn.rename(old, new) ~= 0 then
		return vim.notify("Failed to rename to: " .. new, vim.log.levels.ERROR)
	end
	vim.cmd("keepalt file " .. vim.fn.fnameescape(new))
	vim.cmd("silent write!") -- tell Neovim the buffer now matches the new file
end

local function delete_file()
	local file = current_file()
	if not file or not confirm("Delete " .. file .. "?") then
		return
	end
	if vim.fn.delete(file) ~= 0 then
		return vim.notify("Failed to delete: " .. file, vim.log.levels.ERROR)
	end
	vim.cmd("bdelete!")
end

local function toggle_executable()
	local file = current_file()
	if not file then
		return
	end
	local perm = vim.fn.getfperm(file)
	-- Remove every `x`, or add one wherever there is an `r`
	local new = perm:find("x") and perm:gsub("x", "-") or perm:gsub("(r.)%-", "%1x")
	if perm == "" or vim.fn.setfperm(file, new) == 0 then
		return vim.notify("Failed to change permissions: " .. file, vim.log.levels.ERROR)
	end
	print("Permissions: " .. new)
end

---Map a key that copies a value to the system clipboard
---@param lhs string
---@param value fun(): string
---@param desc string
local function yank_map(lhs, value, desc)
	map("n", lhs, function()
		if vim.api.nvim_buf_get_name(0) ~= "" then
			vim.fn.setreg("+", value())
		end
	end, desc)
end

---Map a key that opens a directory in the file explorer.
---@param lhs string
---@param path string
---@param desc string
local function open_dir(lhs, path, desc)
	map("n", lhs, function() require("oil").open(vim.fn.expand(path)) end, desc)
end

---Save the current buffer and delete it, keeping the window layout.
local function save_and_delete_buffer()
	local buf = vim.api.nvim_get_current_buf()

	if buffers.save_if_modified(buf) then
		buffers.delete_keep_layout(buf)
	else
		vim.notify("Could not save buffer, not deleted", vim.log.levels.WARN)
	end
end

---Close every other normal window of the tab and delete every other buffer.
local function close_others()
	local current_win = vim.api.nvim_get_current_win()
	local current_buf = vim.api.nvim_get_current_buf()

	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if win ~= current_win and buffers.is_normal_window(win) then
			pcall(vim.api.nvim_win_close, win, true)
		end
	end

	buffers.delete_where(function(info) return info.bufnr ~= current_buf end)
end

---Whether the current tab is a zoom tab. The state lives in the tabpage-local
---`t:zoomed`, which the statusline reads.
---@return boolean
local function is_zoomed() return vim.t.zoomed == true end

---Zoom the focused window by showing it in a new tab, keeping the original
---layout in its own tab. Toggling again, or closing the zoom tab by other means,
---ends the zoom. A single window is already full screen and is left alone.
---
---See: doc/HAKING.rst
---See: lua/config/options.lua (sets `vim.o.statusline`, which reads `t:zoomed`)
local function toggle_zoom()
	if vim.fn.tabpagenr("$") > 1 and is_zoomed() then
		vim.cmd("tabclose")
	elseif vim.fn.winnr("$") > 1 then
		vim.cmd("tab split")
		vim.t.zoomed = true
	end
end

-- File operations. Create, rename, delete and save files, and show where Neovim is working.
map("n", "<leader>.", "<cmd>pwd<CR>", "Show current working directory")
map("n", "<leader>nf", create_file, "Find or create new file")
map("n", "<leader>nr", rename_file, "Rename current file")
map("n", "<leader>nd", delete_file, "Delete current file")
map("n", "<leader>nx", toggle_executable, "Toggle executable permission on current file")
map("n", "<leader>bw", "<cmd>write ++p<CR>", "Save buffer")
map("n", "<leader>bs", "<cmd>noautocmd write<CR>", "Save buffer without auto-formatting")

-- Path yanking. Copy the path, name or line reference of the current file to
-- the system clipboard.
yank_map("<leader>yp", function() return vim.fn.expand("%:p") end, "Yank absolute file path")
yank_map("<leader>yr", function() return vim.fn.expand("%:.") end, "Yank relative file path")
yank_map("<leader>yn", function() return vim.fn.expand("%:t") end, "Yank file name")
yank_map("<leader>yd", function() return vim.fn.expand("%:p:h") end, "Yank containing directory path")
yank_map("<leader>yl", function() return vim.fn.expand("%:.") .. ":" .. vim.fn.line(".") end, "Yank file and line reference")

-- Open frequently used directories in the file explorer.
open_dir("<leader>zn", paths.nvim, "Open nvim config dir")
open_dir("<leader>zw", paths.workspace, "Open workspace dir")
open_dir("<leader>zd", paths.dotfiles, "Open dotfiles directory")

-- Buffers. Cycle through buffers and close them without breaking the window layout.
map("n", "<leader>bd", save_and_delete_buffer, "Save and delete buffer")
map("n", "<leader>bo", close_others, "Close other windows and buffers")
map("n", "H", "<cmd>bprevious<CR>", "Previous buffer")
map("n", "L", "<cmd>bnext<CR>", "Next buffer")
map("n", "<leader><Space>", "<C-^>", "Toggle between last two buffers")

-- Move between windows, split them, or zoom into the focused one.
map("n", "<C-h>", "<C-w>h", "Move to left window")
map("n", "<C-j>", "<C-w>j", "Move to lower window")
map("n", "<C-k>", "<C-w>k", "Move to upper window")
map("n", "<C-l>", "<C-w>l", "Move to right window")

map("n", "<leader>sv", "<cmd>vsplit<CR>", "Split window vertically")
map("n", "<leader>sh", "<cmd>split<CR>", "Split window horizontally")
map("n", "<leader>sm", toggle_zoom, "Toggle window zoom")
