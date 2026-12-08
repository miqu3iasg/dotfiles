-- lua/plugins/colorschemes.lua

-- Configuration for external colorscheme plugins. The custom schemes live in
-- `colors/`; `init.lua` is the single place that picks the active theme.
--
-- See: https://github.com/rose-pine/neovim

-- Rosé Pine

require("rose-pine").setup({
	variant = "main", -- "auto" | "main" | "moon" | "dawn"
	styles = {
		bold = true,
		italic = false,
		transparency = true,
	},
	highlight_groups = {
		-- Keep the statusline opaque while the rest stays transparent.
		StatusLine = { fg = "subtle", bg = "surface" },
		StatusLineNC = { fg = "muted", bg = "surface" },
	},
})

---Force a transparent background on the groups the colorscheme may leave opaque.
local function apply_transparency()
	for _, group in ipairs({ "Normal", "NormalNC", "NormalFloat", "FloatBorder", "SignColumn", "EndOfBuffer" }) do
		local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
		hl.bg = nil
		hl.ctermbg = nil
		vim.api.nvim_set_hl(0, group, hl)
	end
end

apply_transparency()

-- Re-apply after any colorscheme change, so switching themes keeps the
-- transparent background.
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("transparent_background", { clear = true }),
	callback = apply_transparency,
})

-- Add here as needed
