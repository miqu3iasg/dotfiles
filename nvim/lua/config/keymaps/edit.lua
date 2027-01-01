-- lua/config/keymaps/edit.lua

-- Text changes: lines, indentation, registers, substitution, multicursor and
-- insertion of dates, filenames and UUIDs.
--
-- UUIDs need `uuidgen`, which comes with util-linux. Mappings that leave text on
-- the command line pass `silent = false`, so that the text is shown.
--
-- See: :help map.txt

local map = require("lib.keys").map

---Join `[count]` lines, keeping the view and without touching any mark.
local function join_lines()
	local view = vim.fn.winsaveview()
	vim.cmd.normal({ ("%dJ"):format(vim.v.count1), bang = true })
	vim.fn.winrestview(view)
end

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

---Build the keys that substitute the selection in the whole buffer. The
---selection is taken literally (`\V`) and may span several lines.
---@return string keys
local function substitute_selection()
	local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
	local p = vim.fn.escape(table.concat(lines, "\n"), "\\/")
	if p == "" then
		return "<Esc>"
	end
	p = p:gsub("\n", "\\n"):gsub("<", "<lt>")
	return "<Esc>:%s/\\V" .. p .. "//g<Left><Left>"
end

-- Break the line at the cursor, or join lines without moving it.
map("n", "gj", "i<CR><Esc>k$", "Split line at cursor")
map("n", "J", join_lines, "Join lines, keep cursor position")

-- Shift the selected lines up or down and reindent them.
map("x", "K", function() move_selection(false) end, "Move selection up")
map("x", "J", function() move_selection(true) end, "Move selection down")

-- Copy the current line or the selection above or below itself.
map("n", "zk", "<cmd>t .-1<CR>", "Duplicate line above")
map("n", "zj", "<cmd>t .<CR>", "Duplicate line below")
map("x", "zk", ":t '<-1<CR>gv", "Duplicate selection above")
map("x", "zj", ":t '><CR>gv", "Duplicate selection below")

-- Select again the text that was just inserted, changed or pasted.
map("n", "gV", "`[v`]", "Select last inserted or changed text")

-- Indentation. Indent without losing the selection, or reindent the whole file
-- and return to where the cursor was.
map("x", "<", "<gv", "Indent selection left")
map("x", ">", ">gv", "Indent selection right")
map("n", "<leader>=", "mzgg=G`z", "Indent entire file")
map("x", "<leader>=", "=gv", "Indent selection")

-- Registers. Changes and deletions don't overwrite the yank register, and block
-- yank and paste drop trailing spaces.
map("n", "S", '"_cc', "Replace line without yanking")
map("n", "C", '"_C', "Replace to end of line without yanking")
map("n", "c", '"_c', "Change without overwriting yank register")
map("x", "c", '"_c', "Change selection without yanking")
map("n", "x", '"_x', "Delete char without yanking")
map("n", "X", '"_X', "Delete char before cursor without yanking")
map("x", "x", '"_x', "Delete selection without yanking")
map("x", "y", "zy", "Yank without trailing spaces")
map("x", "p", "P", "Paste over selection without yanking")
map("n", "p", "zp", "Paste after without trailing spaces")
map("n", "P", "zP", "Paste before without trailing spaces")

-- Substitution. Prepare a `:s` command from the word under the cursor or from
-- the selection, leaving the cursor where the replacement is typed.
map("n", "cu", [[:keeppatterns %s/\<<C-r><C-w>\>//gc<Left><Left><Left>]], "Substitute word in buffer", { silent = false })
map("n", "cd", [[:keeppatterns s/\<<C-r><C-w>\>//gc<Left><Left><Left>]], "Substitute word in line", { silent = false })
map("n", "<leader>cw", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], "Substitute word under cursor at once", { silent = false })
map("x", "<leader>cw", substitute_selection, "Substitute selection at once", { expr = true, silent = false })

-- Multicursor. `I` and `A` act on each selected line. Needs built-in multicursor (`Q`).
vim.cmd([==[
let g:mc_clear_once = "\<Cmd>au InsertLeave <buffer> ++once lua vim.schedule(function() "
let g:mc_clear_once ..= "vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace('nvim.multicursor'), 0, -1) end)\<CR>"
xnoremap <expr> I (mode()=~#'[vV]'?g:mc_clear_once..'QI':'I')
xnoremap <expr> A (mode()=~#'[vV]'?g:mc_clear_once..'QA':'A')
]==])

-- Redo and repeat. Redo with `U`, and repeat the last change on every selected line.
map("n", "U", "<C-r>", "Redo")
map("x", ".", ":normal .<CR>", "Repeat last change on each selected line")

-- Insertions. Type `<C-r>` followed by a suffix, in both insert and
-- command-line mode. Each entry holds the suffix, the Vimscript expression and
-- the description.
---@type [string, string, string][]
local inserts = {
	{ "<C-d>i", "strftime('%F')", "Date: ISO (YYYY-MM-DD)" },
	{ "<C-d>c", "strftime('%Y%m%d')", "Date: compact (YYYYMMDD)" },
	{ "<C-d>b", "strftime('%d/%m/%Y')", "Date: Brazilian (DD/MM/YYYY)" },
	{ "<C-t>t", "strftime('%H:%M')", "Time (HH:MM)" },
	{ "<C-t>i", "strftime('%Y-%m-%dT%H:%M')", "Timestamp: ISO (YYYY-MM-DDTHH:MM)" },
	{ "<C-t>c", "strftime('%Y%m%d%H%M')", "Timestamp: compact (YYYYMMDDHHMM)" },
	{ "<C-n>n", "expand('%:t:r')", "Filename: name only" },
	{ "<C-n>e", "expand('%:t')", "Filename: with extension" },
	{ "<C-n>d", "expand('%:.:h')", "Filename: directory" },
	{ "?", "substitute(getreg('/'), '[<>\\\\]', '', 'g')", "Last search, plain" },
	{ "<C-u>", "trim(system('uuidgen'))", "UUID" },
}

for _, item in ipairs(inserts) do
	local suffix, expr, desc = item[1], item[2], item[3]
	map("!", "<C-r>" .. suffix, "<C-r>=" .. expr .. "<CR>", desc, { silent = false })
end
