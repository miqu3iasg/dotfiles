-- lua/config/keymaps/editing.lua

-- Editing keymaps.
--
-- See: lua/lib/substitute.lua
-- See: lua/lib/search.lua
-- See: :help map.txt

local km = vim.keymap.set
local substitute = require("lib.substitute")
local search = require("lib.search")

---Clamp a destination line to the buffer range.
---@param dest integer
---@return integer
local function clamp_dest(dest) return math.max(0, math.min(dest, vim.fn.line("$"))) end

---Move the current line by `[count]` lines, which is 1 by default.
---@param down boolean
local function move_line(down)
	local lnum, n = vim.fn.line("."), vim.v.count1
	local dest = down and (lnum + n) or (lnum - n - 1)
	if pcall(vim.cmd, ("move %d"):format(clamp_dest(dest))) then
		vim.cmd("normal! ==")
	end
end

---Move the visual selection by `[count]` lines, which is 1 by default.
---@param down boolean
local function move_selection(down)
	local n = vim.v.count1
	-- Leaving visual mode sets the '< and '> marks.
	vim.cmd("normal! " .. vim.keycode("<Esc>"))
	local first, last = vim.fn.line("'<"), vim.fn.line("'>")
	local dest = down and (last + n) or (first - n - 1)
	pcall(vim.cmd, ("%d,%dmove %d"):format(first, last, clamp_dest(dest)))
	vim.cmd("normal! gv=gv")
end

km("n", "ZK", function() move_line(false) end, { desc = "Move line up" })
km("n", "ZJ", function() move_line(true) end, { desc = "Move line down" })
km("x", "K", function() move_selection(false) end, { desc = "Move selection up" })
km("x", "J", function() move_selection(true) end, { desc = "Move selection down" })

km("n", "zk", "<cmd>t .-1<CR>", { desc = "Duplicate line above" })
km("n", "zj", "<cmd>t .<CR>", { desc = "Duplicate line below" })
km("x", "zk", ":t '<-1<CR>gv", { silent = true, desc = "Duplicate selection above" })
km("x", "zj", ":t '><CR>gv", { silent = true, desc = "Duplicate selection below" })

km("n", "dK", [[:<C-u>exe "k' <Bar> -" . v:count1 . ',-1d_'<CR>g``]], { silent = true, desc = "Delete line(s) above" })
km("n", "dJ", [[:<C-u>exe "k' <Bar> +1,+" . v:count1 . 'd_'<CR>g``]], { silent = true, desc = "Delete line(s) below" })

km("x", "<", "<gv", { desc = "Indent selection left" })
km("x", ">", ">gv", { desc = "Indent selection right" })

km("n", "<leader>=", function()
	local view = vim.fn.winsaveview()
	vim.cmd("keepjumps normal! gg=G")
	vim.fn.winrestview(view)
end, { desc = "Indent entire file" })

km("x", "<leader>=", function()
	local view = vim.fn.winsaveview()
	vim.cmd("normal! =")
	vim.fn.winrestview(view)
	vim.cmd("normal! gv")
end, { desc = "Indent selection" })

-- Keeps the [count] (`3J` joins 3 lines) and doesn't clobber mark `z`.
km("n", "J", function()
	local view = vim.fn.winsaveview()
	vim.cmd.normal({ ("%dJ"):format(vim.v.count1), bang = true })
	vim.fn.winrestview(view)
end, { desc = "Join lines, keep cursor position" })

km("n", "S", '"_cc', { desc = "Replace line without yanking" })
km("n", "C", '"_C', { desc = "Replace to end of line without yanking" })
km("n", "c", '"_c', { desc = "Change without overwriting yank register" })
km("x", "c", '"_c', { desc = "Change selection without yanking" })
km("n", "x", '"_x', { desc = "Delete char without yanking" })
km("n", "X", '"_X', { desc = "Delete char before cursor without yanking" })
km("x", "x", '"_x', { desc = "Delete selection without yanking" })

km("x", ".", ":normal .<CR>", { desc = "Repeat last change on each selected line" })
km("n", "gV", "`[v`]", { desc = "Select last changed/yanked/put text" })

km("x", "p", "P", { desc = "Paste over selection without yanking" })

km("n", "U", "<C-r>", { desc = "Redo" })

km("n", "cu", function() substitute.prompt("%", vim.fn.expand("<cword>"), true) end, { desc = "Substitute word in buffer" })
km("n", "cd", function() substitute.prompt("s", vim.fn.expand("<cword>"), true) end, { desc = "Substitute word in line" })

km("n", "<leader>cw", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Substitute word under cursor at once" })
km("x", "<leader>cw", function() substitute.selection(substitute.get_visual()) end, { desc = "Substitute selection at once" })
km("n", "<leader>cp", function() substitute.project(vim.fn.expand("<cword>"), true) end, { desc = "Substitute word in project" })
km("x", "<leader>cp", function() substitute.project(substitute.get_visual(), false) end, { desc = "Substitute selection in project" })

km("n", "<leader>ds", search.delete_matches, { desc = "Delete every match of the last search" })

-- <C-g>U keeps cursor movement from splitting the undo sequence.
km("i", "<C-a>", "<C-g>U<Home>", { desc = "Beginning of line" })
km("i", "<C-f>", "<C-g>U<Right>", { desc = "Forward char" })
km("i", "<C-b>", "<C-g>U<Left>", { desc = "Backward char" })
km("i", "<C-l>", "<C-o>zz", { desc = "Recenter" })
km("i", "<C-d>", "<Del>", { desc = "Delete char forward" })
km("i", "<C-u>", "<C-g>u<C-u>", { desc = "Delete to start of line (undoable)" })
km("i", "<C-w>", "<C-g>u<C-w>", { desc = "Delete word backward (undoable)" })
km("i", "<C-e>", function() return vim.fn.pumvisible() == 1 and "<C-e>" or "<End>" end, { expr = true, desc = "End of line (or cancel completion)" })
km("i", "<C-k>", function() return vim.fn.col(".") > #vim.fn.getline(".") and "<Del>" or "<C-g>u<C-o>D" end, { expr = true, desc = "Kill to end of line" })
