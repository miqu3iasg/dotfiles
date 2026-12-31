-- lua/config/keymaps/edit.lua

-- Text changes, command-line keys and insertion of dates, filenames and UUIDs.
-- UUIDs need `uuidgen`, which comes with util-linux.
--
-- See: :help map.txt

local km = vim.keymap.set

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

km("n", "cu", [[:keeppatterns %s/\<<C-r><C-w>\>//gc<Left><Left><Left>]], { desc = "Substitute word in buffer" })
km("n", "cd", [[:keeppatterns s/\<<C-r><C-w>\>//gc<Left><Left><Left>]], { desc = "Substitute word in line" })

km("n", "<leader>cw", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Substitute word under cursor at once" })

-- The selection is taken literally (`\V`) and may span several lines.
km("x", "<leader>cw", function()
	local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
	local p = vim.fn.escape(table.concat(lines, "\n"), "\\/")
	if p == "" then
		return "<Esc>"
	end
	p = p:gsub("\n", "\\n"):gsub("<", "<lt>")
	return "<Esc>:%s/\\V" .. p .. "//g<Left><Left>"
end, { expr = true, desc = "Substitute selection at once" })

-- Web search with `g??`.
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

-- `;` enters command mode and `:` repeats character searches.
km({ "n", "v" }, ";", ":", { desc = "Enter command mode" })

km({ "n", "x", "o" }, ":", ";", {
	desc = "Repeat last f/t/F/T motion (swap)",
})

-- `<C-o>` opens the command-line window by feeding the native `<C-f>` key
-- without remapping.
km(
	"c",
	"<C-o>",
	function() vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-f>", true, false, true), "n", true) end,
	{ desc = "Open command-line window" }
)

-- With the completion menu open, `/` accepts the selected entry and lets you keep
-- going down the path. At the start of an empty search (`//`), it searches
-- within the last visual selection.
km("c", "/", function()
	if vim.fn.wildmenumode() == 1 then
		return "<C-y>"
	end
	if vim.fn.getcmdtype():match("^[/?]$") and vim.fn.getcmdline() == "" then
		return "<C-c><Esc>/\\%V"
	end
	return "/"
end, { expr = true, desc = "Accept completion, or search in selection" })

-- `<BS>` on an empty search starts an inverse search (lines NOT matching).
km("c", "<BS>", function()
	if vim.fn.getcmdtype():match("^[/?]$") and vim.fn.getcmdline() == "" then
		return "\\v^(()@!.)*$" .. ("<Left>"):rep(7)
	end
	return "<BS>"
end, { expr = true, desc = "Backspace, or inverse search" })

-- Dates, times, file names, the last search and UUIDs are inserted with `<C-r>`
-- followed by a suffix, in both insert and command-line mode. Each entry holds
-- the suffix, the Vimscript expression to evaluate and the description.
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
	km("!", "<C-r>" .. suffix, "<C-r>=" .. expr .. "<CR>", { desc = desc })
end
