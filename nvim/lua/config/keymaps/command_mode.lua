-- lua/config/keymaps/command_mode.lua

-- Command-mode keymaps. `;` enters command mode and `:` repeats character
-- searches.
--
-- See: :help map.txt

local km = vim.keymap.set

km({ "n", "v" }, ";", ":", { desc = "Enter command mode" })

km({ "n", "x", "o" }, ":", ";", {
	desc = "Repeat last f/t/F/T motion (swap)",
})

-- Keeps the native `<C-f>` behavior, which opens the command-line window,
-- since `<C-f>` above moves one character forward.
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
