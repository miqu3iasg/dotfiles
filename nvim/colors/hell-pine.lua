-- colors/hell-pine.lua
--
-- A darker, higher-contrast variant of Rosé Pine.
--
-- Copyright (c) abxengg <https://github.com/abxengg>
--
-- See: https://github.com/abxengg/hell-pine
-- See: https://rosepinetheme.com

local config = {
	transparent = true, -- leave the background to the terminal (for a translucent window)
	italic = false, -- comments, library functions, quotes
	bold = true, -- annotations, headings, the mode in the status line
	dim_inactive = false, -- darken windows without the cursor
	-- styles = { comments = { italic = true }, keywords = {}, functions = {}, ... } overrides per group kind
	styles = {},
	-- on_highlights = function(hl, c) hl.Normal = { fg = c.text } end, to change any group after the theme set it
	on_highlights = nil,
}

config = vim.tbl_deep_extend("force", config, vim.g.hell_pine or {})

-- Palette
local palette = {
	crust = "#131418", -- panels, the terminal, the darkest ground
	base = "#16181d", -- the editor
	surface = "#1e2026", -- floating windows, the status line
	overlay = "#2c2e34", -- widgets, menus
	inner = "#26233a", -- inputs
	black = "#28263a", -- terminal black

	muted = "#6e6a86", -- comments, inactive text
	subtle = "#908caa", -- punctuation, operators, hints
	line_nr = "#83808f",
	text = "#e0def4",

	love = "#d16d92", -- errors, deleted, macros, library functions
	gold = "#ca9f7c", -- strings, warnings
	rose = "#ebbcba", -- functions, numbers, modified
	pine = "#658789", -- keywords, constants
	foam = "#9ccfd8", -- types, information, added
	iris = "#c4a7e7", -- parameters, regular expressions, annotations

	hl_low = "#27292e", -- the cursor line
	hl_med = "#393947", -- the selection
	hl_high = "#4b495c", -- borders, matches
}

-- Highlight groups
--
-- Built from the palette c and the options o. Keywords are pine, types foam,
-- functions rose, strings gold, parameters iris; errors and library functions
-- are love; comments are muted and italic.
local function groups(c, o)
	local bg = o.transparent and "NONE" or c.base
	local float = o.transparent and "NONE" or c.surface
	local it = o.italic
	local bd = o.bold
	local s = o.styles or {}
	local function style(kind, base) return vim.tbl_extend("force", base, s[kind] or {}) end

	local g = {
		-- Editor UI
		Normal = { fg = c.text, bg = bg },
		NormalNC = { fg = c.text, bg = o.dim_inactive and c.crust or bg },
		NormalFloat = { fg = c.text, bg = float },
		FloatBorder = { fg = c.hl_high, bg = float },
		FloatTitle = { fg = c.rose, bg = float, bold = bd },
		FloatFooter = { fg = c.subtle, bg = float },
		Cursor = { fg = c.base, bg = c.text },
		lCursor = { link = "Cursor" },
		CursorIM = { link = "Cursor" },
		TermCursor = { link = "Cursor" },
		CursorLine = { bg = c.hl_low },
		CursorColumn = { bg = c.hl_low },
		ColorColumn = { bg = c.hl_low },
		CursorLineNr = { fg = c.text, bold = bd },
		LineNr = { fg = c.line_nr },
		LineNrAbove = { link = "LineNr" },
		LineNrBelow = { link = "LineNr" },
		SignColumn = { fg = c.text, bg = "NONE" },
		FoldColumn = { fg = c.muted, bg = "NONE" },
		Folded = { fg = c.subtle, bg = c.hl_low },
		Visual = { bg = c.hl_med },
		VisualNOS = { link = "Visual" },
		Search = { fg = c.text, bg = "#3a3230" }, -- gold at 20% over the editor, as findMatchBackground
		CurSearch = { fg = c.base, bg = c.gold },
		IncSearch = { link = "CurSearch" },
		Substitute = { fg = c.base, bg = c.love },
		MatchParen = { fg = c.text, bg = c.hl_med, bold = bd },
		NonText = { fg = c.muted },
		Whitespace = { fg = c.hl_high },
		SpecialKey = { fg = c.foam },
		EndOfBuffer = { fg = bg == "NONE" and c.base or bg },
		Conceal = { fg = c.subtle },
		Directory = { fg = c.foam, bold = bd },
		Title = { fg = c.rose, bold = bd },
		ErrorMsg = { fg = c.love, bold = bd },
		WarningMsg = { fg = c.gold, bold = bd },
		MoreMsg = { fg = c.iris },
		ModeMsg = { fg = c.rose },
		Question = { fg = c.gold },
		QuickFixLine = { fg = c.foam },
		WinSeparator = { fg = c.overlay },
		VertSplit = { link = "WinSeparator" },
		StatusLine = { fg = c.subtle, bg = o.transparent and "NONE" or c.crust },
		StatusLineNC = { fg = c.muted, bg = o.transparent and "NONE" or c.crust },
		WinBar = { fg = c.subtle, bg = "NONE" },
		WinBarNC = { fg = c.muted, bg = "NONE" },
		TabLine = { fg = c.subtle, bg = o.transparent and "NONE" or c.crust },
		TabLineFill = { bg = o.transparent and "NONE" or c.crust },
		TabLineSel = { fg = c.text, bg = c.overlay, bold = bd },
		Pmenu = { fg = c.subtle, bg = float },
		PmenuSel = { fg = c.text, bg = c.hl_med },
		PmenuKind = { fg = c.foam, bg = float },
		PmenuKindSel = { fg = c.foam, bg = c.hl_med },
		PmenuExtra = { fg = c.muted, bg = float },
		PmenuExtraSel = { fg = c.subtle, bg = c.hl_med },
		PmenuSbar = { bg = c.overlay },
		PmenuThumb = { bg = c.muted },
		WildMenu = { link = "PmenuSel" },
		SpellBad = { sp = c.love, undercurl = true },
		SpellCap = { sp = c.foam, undercurl = true },
		SpellLocal = { sp = c.gold, undercurl = true },
		SpellRare = { sp = c.iris, undercurl = true },
		DiffAdd = { bg = "#273339" }, -- foam at 15% over the editor, as insertedTextBackground
		DiffChange = { bg = "#2f2a2f" },
		DiffDelete = { bg = "#31222b" }, -- love at 15%
		DiffText = { bg = "#423538" },
		Added = { fg = c.foam },
		Changed = { fg = c.rose },
		Removed = { fg = c.love },

		-- Vim syntax groups
		Comment = style("comments", { fg = c.muted, italic = it }),
		Constant = { fg = c.pine },
		String = style("strings", { fg = c.gold }),
		Character = { fg = c.gold },
		Number = { fg = c.rose },
		Float = { fg = c.rose },
		Boolean = { fg = c.rose },
		Identifier = style("variables", { fg = c.text }),
		Function = style("functions", { fg = c.rose }),
		Statement = style("keywords", { fg = c.pine }),
		Conditional = style("keywords", { fg = c.pine }),
		Repeat = style("keywords", { fg = c.pine }),
		Label = { fg = c.foam },
		Operator = { fg = c.subtle },
		Keyword = style("keywords", { fg = c.pine }),
		Exception = style("keywords", { fg = c.pine }),
		PreProc = { fg = c.iris },
		Include = { fg = c.pine },
		Define = { fg = c.iris },
		Macro = { fg = c.love },
		PreCondit = { fg = c.iris },
		Type = style("types", { fg = c.foam }),
		StorageClass = { fg = c.pine },
		Structure = { fg = c.foam },
		Typedef = { fg = c.foam },
		Special = { fg = c.rose },
		SpecialChar = { fg = c.rose },
		Tag = { fg = c.foam },
		Delimiter = { fg = c.subtle },
		SpecialComment = { fg = c.iris, italic = it },
		Debug = { fg = c.love },
		Underlined = { fg = c.iris, underline = true },
		Bold = { bold = true },
		Italic = { italic = true },
		Error = { fg = c.love },
		Todo = { fg = c.base, bg = c.rose, bold = bd },

		-- Treesitter
		["@variable"] = style("variables", { fg = c.text }),
		["@variable.builtin"] = { fg = c.pine },
		["@variable.parameter"] = { fg = c.iris },
		["@variable.member"] = { fg = c.text },
		["@constant"] = { fg = c.pine },
		["@constant.builtin"] = { fg = c.rose },
		["@constant.macro"] = { fg = c.love },
		["@module"] = { fg = c.foam },
		["@label"] = { fg = c.foam },
		["@string"] = { link = "String" },
		["@string.escape"] = { fg = c.rose },
		["@string.regexp"] = { fg = c.iris },
		["@string.special"] = { fg = c.rose },
		["@string.special.url"] = { fg = c.iris, underline = true },
		["@character"] = { link = "Character" },
		["@number"] = { link = "Number" },
		["@boolean"] = { link = "Boolean" },
		["@type"] = { link = "Type" },
		["@type.builtin"] = { fg = c.foam },
		["@type.definition"] = { fg = c.foam },
		["@attribute"] = { fg = c.iris, bold = bd },
		["@property"] = { fg = c.text },
		["@function"] = { link = "Function" },
		["@function.builtin"] = { fg = c.love, italic = it },
		["@function.call"] = { fg = c.rose },
		["@function.macro"] = { fg = c.love },
		["@function.method"] = { fg = c.rose },
		["@function.method.call"] = { fg = c.rose },
		["@constructor"] = { fg = c.foam },
		["@operator"] = { fg = c.subtle },
		["@keyword"] = { link = "Keyword" },
		["@keyword.function"] = { fg = c.pine },
		["@keyword.operator"] = { fg = c.pine },
		["@keyword.return"] = { fg = c.pine },
		["@keyword.import"] = { fg = c.pine },
		["@keyword.exception"] = { fg = c.pine },
		["@keyword.conditional"] = { fg = c.pine },
		["@keyword.repeat"] = { fg = c.pine },
		["@keyword.modifier"] = { fg = c.pine },
		["@keyword.directive"] = { fg = c.iris },
		["@punctuation.delimiter"] = { fg = c.subtle },
		["@punctuation.bracket"] = { fg = c.subtle },
		["@punctuation.special"] = { fg = c.pine },
		["@comment"] = { link = "Comment" },
		["@comment.error"] = { fg = c.love, bold = bd },
		["@comment.warning"] = { fg = c.gold, bold = bd },
		["@comment.todo"] = { link = "Todo" },
		["@comment.note"] = { fg = c.foam, bold = bd },
		["@tag"] = { fg = c.foam },
		["@tag.attribute"] = { fg = c.iris, bold = bd },
		["@tag.delimiter"] = { fg = c.muted },
		["@markup.heading"] = { fg = c.rose, bold = bd },
		["@markup.strong"] = { bold = true },
		["@markup.italic"] = { italic = true },
		["@markup.strikethrough"] = { strikethrough = true },
		["@markup.underline"] = { underline = true },
		["@markup.quote"] = { fg = c.subtle, italic = it },
		["@markup.link"] = { fg = c.iris, underline = true },
		["@markup.link.url"] = { fg = c.iris, underline = true },
		["@markup.link.label"] = { fg = c.foam },
		["@markup.raw"] = { fg = c.gold },
		["@markup.list"] = { fg = c.rose },
		["@diff.plus"] = { fg = c.foam },
		["@diff.minus"] = { fg = c.love },
		["@diff.delta"] = { fg = c.rose },

		-- LSP semantic tokens
		["@lsp.type.class"] = { fg = c.foam },
		["@lsp.type.interface"] = { fg = c.foam },
		["@lsp.type.enum"] = { fg = c.foam },
		["@lsp.type.struct"] = { fg = c.foam },
		["@lsp.type.type"] = { fg = c.foam },
		["@lsp.type.typeParameter"] = { fg = c.foam },
		["@lsp.type.namespace"] = { fg = c.foam },
		["@lsp.type.function"] = { fg = c.rose },
		["@lsp.type.method"] = { fg = c.rose },
		["@lsp.type.macro"] = { fg = c.love },
		["@lsp.type.parameter"] = { fg = c.iris },
		["@lsp.type.variable"] = {},
		["@lsp.type.property"] = { fg = c.text },
		["@lsp.type.enumMember"] = { fg = c.pine },
		["@lsp.type.decorator"] = { fg = c.iris, bold = bd },
		["@lsp.type.keyword"] = { fg = c.pine },
		["@lsp.type.comment"] = {},
		["@lsp.typemod.function.defaultLibrary"] = { fg = c.love, italic = it },
		["@lsp.typemod.method.defaultLibrary"] = { fg = c.love, italic = it },
		["@lsp.mod.deprecated"] = { strikethrough = true },

		-- Diagnostics and LSP
		DiagnosticError = { fg = c.love },
		DiagnosticWarn = { fg = c.gold },
		DiagnosticInfo = { fg = c.foam },
		DiagnosticHint = { fg = c.subtle },
		DiagnosticOk = { fg = c.pine },
		DiagnosticUnderlineError = { sp = c.love, undercurl = true },
		DiagnosticUnderlineWarn = { sp = c.gold, undercurl = true },
		DiagnosticUnderlineInfo = { sp = c.foam, undercurl = true },
		DiagnosticUnderlineHint = { sp = c.subtle, undercurl = true },
		DiagnosticVirtualTextError = { fg = c.love, bg = "#2a1e26" },
		DiagnosticVirtualTextWarn = { fg = c.gold, bg = "#2a2526" },
		DiagnosticVirtualTextInfo = { fg = c.foam, bg = "#202a30" },
		DiagnosticVirtualTextHint = { fg = c.subtle, bg = c.hl_low },
		LspReferenceText = { bg = c.hl_med },
		LspReferenceRead = { bg = c.hl_med },
		LspReferenceWrite = { bg = c.hl_med },
		LspInlayHint = { fg = c.muted, italic = it },
		LspSignatureActiveParameter = { fg = c.iris, bold = bd },
		LspCodeLens = { fg = c.muted },

		-- Plugins
		GitSignsAdd = { fg = c.foam },
		GitSignsChange = { fg = c.rose },
		GitSignsDelete = { fg = c.love },
		TelescopeNormal = { link = "NormalFloat" },
		TelescopeBorder = { link = "FloatBorder" },
		TelescopeTitle = { fg = c.rose, bold = bd },
		TelescopeSelection = { fg = c.text, bg = c.hl_med },
		TelescopeMatching = { fg = c.rose, bold = bd },
		TelescopePromptPrefix = { fg = c.pine },
		WhichKey = { fg = c.rose },
		WhichKeyGroup = { fg = c.foam },
		WhichKeyDesc = { fg = c.text },
		WhichKeySeparator = { fg = c.muted },
		LazyNormal = { link = "NormalFloat" },
		LazyH1 = { fg = c.base, bg = c.rose, bold = bd },
		LazyButtonActive = { fg = c.base, bg = c.rose },
		MasonNormal = { link = "NormalFloat" },
		MasonHighlight = { fg = c.rose },
		MasonHeader = { fg = c.base, bg = c.rose, bold = bd },
		IblIndent = { fg = c.overlay },
		IblScope = { fg = c.muted },
		NvimTreeNormal = { fg = c.text, bg = o.transparent and "NONE" or c.crust },
		NvimTreeFolderIcon = { fg = c.foam },
		NvimTreeGitDirty = { fg = c.rose },
		NvimTreeGitNew = { fg = c.foam },
		NeoTreeNormal = { fg = c.text, bg = o.transparent and "NONE" or c.crust },
		NeoTreeGitModified = { fg = c.rose },
		NeoTreeGitAdded = { fg = c.foam },
		FlashLabel = { fg = c.base, bg = c.love, bold = bd },
		FidgetTitle = { fg = c.rose },
		FidgetTask = { fg = c.muted },
		NoiceCmdlinePopupBorder = { link = "FloatBorder" },
		BlinkCmpMenu = { link = "Pmenu" },
		BlinkCmpMenuBorder = { link = "FloatBorder" },
		BlinkCmpMenuSelection = { link = "PmenuSel" },
		BlinkCmpDoc = { link = "NormalFloat" },
		BlinkCmpDocBorder = { link = "FloatBorder" },
		BlinkCmpSignatureHelp = { link = "NormalFloat" },
		BlinkCmpLabelMatch = { fg = c.rose, bold = bd },
		BlinkCmpKind = { fg = c.foam },
		CmpItemAbbrMatch = { fg = c.rose, bold = bd },
		CmpItemAbbrMatchFuzzy = { fg = c.rose },
		CmpItemKind = { fg = c.foam },
		CmpItemMenu = { fg = c.muted },
		MiniStatuslineModeNormal = { fg = c.base, bg = c.rose, bold = bd },
		MiniStatuslineModeInsert = { fg = c.base, bg = c.foam, bold = bd },
		MiniStatuslineModeVisual = { fg = c.base, bg = c.iris, bold = bd },
		TroubleNormal = { link = "NormalFloat" },
		DapBreakpoint = { fg = c.love },
		DapStopped = { fg = c.gold },
	}
	return g
end

-- Apply

if vim.g.colors_name then
	vim.cmd("hi clear")
end
if vim.fn.exists("syntax_on") == 1 then
	vim.cmd("syntax reset")
end
vim.o.termguicolors = true
vim.o.background = "dark"
vim.g.colors_name = "hell-pine"

local hl = groups(palette, config)
if config.on_highlights then
	config.on_highlights(hl, palette)
end
for name, spec in pairs(hl) do
	vim.api.nvim_set_hl(0, name, spec)
end

-- Terminal colors

local c = palette
local term = {
	c.black,
	c.love,
	c.pine,
	c.gold,
	c.foam,
	c.iris,
	c.rose,
	c.text,
	c.subtle,
	c.love,
	c.pine,
	c.gold,
	c.foam,
	c.iris,
	c.rose,
	c.text,
}
for i, colour in ipairs(term) do
	vim.g["terminal_color_" .. (i - 1)] = colour
end
