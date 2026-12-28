-- lua/config/keymaps/editing.lua

-- Editing keymaps.
--
-- See: lua/lib/substitute.lua
-- See: :help map.txt

local km = vim.keymap.set
local substitute = require("lib.substitute")

---Clamp a destination line to the buffer range.
---@param dest integer
---@return integer
local function clamp_dest(dest) return math.max(0, math.min(dest, vim.fn.line("$"))) end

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

-- Move by screen line on wrapped text. With a [count], move by real lines.
km({ "n", "x" }, "j", function() return vim.v.count == 0 and "gj" or "j" end, { expr = true, desc = "Down one screen line" })
km({ "n", "x" }, "k", function() return vim.v.count == 0 and "gk" or "k" end, { expr = true, desc = "Up one screen line" })

km("n", "gj", "i<CR><Esc>k$", { desc = "Split line at cursor" })
km("n", "gV", "`[v`]", { desc = "Select last inserted or changed text" })

km("x", "K", function() move_selection(false) end, { desc = "Move selection up" })
km("x", "J", function() move_selection(true) end, { desc = "Move selection down" })

km("n", "vae", "ggVG", { desc = "Select the whole file." })
km("n", "yae", "ggVGy", { desc = "Yank the whole file." })
km("n", "dae", "ggVGd", { desc = "Delete the whole file." })

km("n", "zk", "<cmd>t .-1<CR>", { desc = "Duplicate line above" })
km("n", "zj", "<cmd>t .<CR>", { desc = "Duplicate line below" })
km("x", "zk", ":t '<-1<CR>gv", { silent = true, desc = "Duplicate selection above" })
km("x", "zj", ":t '><CR>gv", { silent = true, desc = "Duplicate selection below" })

km("x", "<", "<gv", { desc = "Indent selection left" })
km("x", ">", ">gv", { desc = "Indent selection right" })

km("n", "<leader>=", "mzgg=G`z", { desc = "Indent entire file" })
km("x", "<leader>=", "=gv", { desc = "Indent selection" })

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
km("x", "p", "P", { desc = "Paste over selection without yanking" })

-- Block yank and paste without trailing spaces.
km("x", "y", "zy", { desc = "Yank without trailing spaces" })
km("n", "p", "zp", { desc = "Paste after without trailing spaces" })
km("n", "P", "zP", { desc = "Paste before without trailing spaces" })

km("x", ".", ":normal .<CR>", { desc = "Repeat last change on each selected line" })

km("n", "U", "<C-r>", { desc = "Redo" })

km("n", "cu", function() substitute.prompt("%", vim.fn.expand("<cword>"), true) end, { desc = "Substitute word in buffer" })
km("n", "cd", function() substitute.prompt("", vim.fn.expand("<cword>"), true) end, { desc = "Substitute word in line" })

km("n", "<leader>cw", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Substitute word under cursor at once" })
km("x", "<leader>cw", function() substitute.selection(substitute.get_visual()) end, { desc = "Substitute selection at once" })
km("n", "<leader>cp", function() substitute.project(vim.fn.expand("<cword>"), true) end, { desc = "Substitute word in project" })
km("x", "<leader>cp", function() substitute.project(substitute.get_visual(), false) end, { desc = "Substitute selection in project" })

-- g?: Web search
-- See: https://github.com/justinmk/config/blob/master/.config/nvim/lua/my/keymaps.lua
km(
	"n",
	"g??",
	function() vim.ui.open(("https://duckduckgo.com/search?q=%s"):format(vim.fn.expand("<cword>"))) end,
	{ desc = "Web search the word below the cursor" }
)
km("x", "g??", function()
	vim.ui.open(
		("https://duckduckgo.com/search?q=%s"):format(
			vim.trim(table.concat(vim.fn.getregion(vim.fn.getpos("."), vim.fn.getpos("v"), { type = vim.fn.mode() }), " "))
		)
	)
	vim.api.nvim_input("<esc>")
end, { desc = "Web search the selecion" })

-- Multicursor `I` and `A` on each selected line. Needs built-in multicursor (`Q`).
vim.cmd([==[
let g:mc_clear_once = "\<Cmd>au InsertLeave <buffer> ++once lua vim.schedule(function() vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace('nvim.multicursor'), 0, -1) end)\<CR>"
xnoremap <expr> I (mode()=~#'[vV]'?g:mc_clear_once..'QI':'I')
xnoremap <expr> A (mode()=~#'[vV]'?g:mc_clear_once..'QA':'A')
]==])
