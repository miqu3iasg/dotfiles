-- colors/beast.lua
--
-- Beast: a minimal variant of the Alabaster port: default text, muted green strings,
-- muted violet numbers/constants, and comments. Everything else is plain fg.
--
-- Based on Alabaster by mcncl <https://github.com/mcncl/alabaster.nvim>
-- Copyright (c) mcncl <https://github.com/mcncl>
-- Copyright (c) Miquéias Alves Medeiros <https://github.com/miqu3iasg>

-- SPDX-License-Identifier: MIT

vim.cmd("runtime colors/vim.lua")
vim.g.colors_name = "beast"

local colors = require("lib.colors")

-- Palette (dark only)
--
-- Tier 1: raw ramps and hues. Only these hold hex values for the editor.
local base = {
	-- Neutral text ramp (contrast on #000000)
	fg = "#CECECE", -- 13.3  body text, identifiers, keywords, punctuation in code
	soft = "#9A9A9A", --  7.5  secondary glyphs: escapes, list markers, menu kinds
	muted = "#808080", --  5.3  comments and every other annotation
	faint = "#6A6A6A", --  3.9  non-text only: borders, separators, `~`, folds

	-- Surface ramp
	black = "#000000",
	ambient = "#141414", -- guides: cursorline/column, colorcolumn, tabline, folds
	raised = "#1E1E1E", -- floats, menus, popups
	hover = "#262626", -- soft emphasis: LSP references, whitespace marks
	selected = "#303030", -- strong emphasis: visual, menu selection, match paren

	-- Syntax hues (quiet). Violet is matched to the string green's luminance
	-- so both literals carry the same visual weight.
	string = "#8EA076", -- hue 86, sat 18%
	constant = "#AD8FC0", -- hue 277, sat 28%

	-- Status hues (one saturation tier up, matched luminance)
	error = "#D9777B", -- hue 358: the most saturated, so it reads as most urgent
	warning = "#C8A351", -- hue 41
	info = "#5CA9B6", -- hue 189
}

-- Tier 2: semantic roles. The rest of the file speaks only in roles.
local p = {
	-- Base
	bg = base.black,
	fg = base.fg,
	soft = base.soft,
	comment = base.muted,
	string = base.string,
	constant = base.constant,
	escape = base.soft,
	punctuation = base.soft,
	faint = base.faint,

	-- Status
	invalid_fg = base.error,
	invalid_bg = "#2A1314", -- error hue, very dark: 6.3:1 against invalid_fg
	warning = base.warning,
	info = base.info,
	hint = base.string, -- hints are quiet, so they borrow the string green

	-- Surfaces
	line_highlight = base.raised, -- popups/floats
	cursor_line = base.ambient, -- cursorline / cursorcolumn
	color_column = base.ambient, -- same tone, so the colorcolumn crosses the cursorline seamlessly
	selection = base.selected,
	selection_highlight = base.hover,
	visual = base.selected,
	whitespace = base.hover, -- listchars: present but never competing
	split = base.faint, -- one border weight for splits and float borders alike
	line_nr = "#71815F", -- hue 88, string green dimmed: 5.0:1, just below comments
	line_nr_current = base.string, -- current line number (same as string)
	executable = base.warning, -- oil: one amber in the whole system

	-- Search: dim amber for all matches, solid amber block for the current one
	find_match = "#3B2F14", -- keeps strings/constants >= 4.5:1 inside a match
	current_match = base.warning,

	-- Diff: one luminance and one saturation, hues borrowed from the status colors
	diff_add_bg = "#1E2F19",
	diff_delete_bg = "#2D1819",
	diff_change_bg = "#192B2E",

	-- Statusline
	statusline_bg = base.fg, -- inverted bar: same as fg
	statusline_fg = base.black, -- inverted bar: same as bg
	statusline_nc_bg = "#8A8A8A", -- inactive: a step darker
	statusline_nc_fg = base.black,
	statusline_dim = "#4A4A4A", -- separators and filetype on the light bar: 5.6:1
	statusline_warn = "#664600", -- warning hue, dark: 5.5:1 on the light bar
	statusline_error = "#8C2A2E", -- error hue, dark: 5.4:1 on the light bar
	badge_bg = base.black, -- mode badge: inverted back to dark
	tabline_bg = base.ambient,

	-- Terminal (ANSI)
	-- Same hue families as the editor. ANSI colors must carry meaning without
	-- syntax context (diffs, ls, test output), so they sit at the status tier.
	term = {
		black = base.black,
		red = base.error,
		green = "#86A45E",
		yellow = base.warning,
		blue = "#7C9DCA",
		magenta = base.constant,
		cyan = base.info,
		white = base.fg,
		bright_black = base.muted,
		bright_red = "#EAACAE",
		bright_green = "#A9C584",
		bright_yellow = "#D9B870",
		bright_blue = "#A2BEE5",
		bright_magenta = "#CDB2DE",
		bright_cyan = "#85C6D2",
		bright_white = "#FFFFFF",
	},
}

-- Options
local transparent = vim.g.alabaster_transparent == true
local bg = transparent and "NONE" or p.bg
local float_bg = transparent and "NONE" or p.line_highlight
local fold_bg = transparent and "NONE" or p.cursor_line
local comment = { fg = p.comment, italic = vim.g.alabaster_italic_comments == true }

-- Editor UI
local editor = {
	Normal = { fg = p.fg, bg = bg },
	Cursor = { fg = p.bg, bg = p.fg },
	TermCursor = { reverse = true },
	CursorLine = { bg = p.cursor_line },
	CursorLineNr = { fg = p.line_nr_current, bg = bg, bold = true },
	CursorLineFold = { fg = p.faint, bg = bg },
	CursorLineSign = { bg = bg },
	CursorColumn = { bg = p.cursor_line },
	ColorColumn = { bg = p.color_column },
	LineNr = { fg = p.line_nr, bg = bg },
	SignColumn = { bg = bg },
	FoldColumn = { fg = p.faint, bg = bg },
	Folded = { fg = p.comment, bg = fold_bg }, -- fold text is real content: keep it readable
	Conceal = { fg = p.punctuation },
	Directory = { fg = p.fg },
	Title = { fg = p.fg, bold = true },
	MatchParen = { bg = p.selection, bold = true },
	QuickFixLine = { bg = p.selection },

	-- The tilde column is part of Vim's face: quiet, but always there.
	NonText = { fg = p.faint },
	EndOfBuffer = { fg = p.faint },
	Whitespace = { fg = p.whitespace },
	SpecialKey = { fg = p.faint },

	Visual = { bg = p.visual },
	VisualNOS = { bg = p.visual },

	-- Search: dim amber for every match, a solid amber block (reverse-video in
	-- spirit) for the one you are on. :s previews use the same block.
	Search = { bg = p.find_match },
	CurSearch = { fg = p.bg, bg = p.current_match },
	IncSearch = { fg = p.bg, bg = p.current_match },
	Substitute = { fg = p.bg, bg = p.current_match },

	WinSeparator = { fg = p.split },
	WinBar = { fg = p.fg, bg = bg },
	WinBarNC = { fg = p.comment, bg = bg },

	MsgArea = { fg = p.fg },
	ModeMsg = { fg = p.fg, bold = true },
	MoreMsg = { fg = p.string },
	OkMsg = { fg = p.string },
	Question = { fg = p.string },
	WarningMsg = { fg = p.warning },
	ErrorMsg = { fg = p.invalid_fg },

	StatusLine = { fg = p.statusline_fg, bg = p.statusline_bg, bold = true, nocombine = true },
	StatusLineNC = { fg = p.statusline_nc_fg, bg = p.statusline_nc_bg, bold = true, nocombine = true },

	-- Statusline parts (see lib/statusline.lua): inverted bar + dark mode badge
	StatusLineBold = { fg = p.statusline_fg, bg = p.statusline_bg, bold = true },
	StatusLineDim = { fg = p.statusline_dim, bg = p.statusline_bg },
	StatusLineWarn = { fg = p.statusline_warn, bg = p.statusline_bg, bold = true },
	StatusLineError = { fg = p.statusline_error, bg = p.statusline_bg, bold = true },
	BeastModeNormal = { fg = p.fg, bg = p.badge_bg, bold = true },
	BeastModeInsert = { fg = p.string, bg = p.badge_bg, bold = true },
	BeastModeVisual = { fg = p.constant, bg = p.badge_bg, bold = true },
	BeastModeReplace = { fg = p.invalid_fg, bg = p.badge_bg, bold = true },

	-- Tabline: the selected tab shares the editor's black, as if attached to the page.
	TabLine = { fg = p.comment, bg = p.tabline_bg },
	TabLineFill = { bg = p.tabline_bg },
	TabLineSel = { fg = p.fg, bg = bg, bold = true },

	SpellBad = { undercurl = true, sp = p.invalid_fg },
	SpellCap = { undercurl = true, sp = p.fg },
	SpellRare = { undercurl = true, sp = p.constant },
	SpellLocal = { undercurl = true, sp = p.string },
}

-- Popups and floating windows
local popup = {
	NormalFloat = { fg = p.fg, bg = float_bg },
	FloatBorder = { fg = p.faint, bg = float_bg },
	FloatTitle = { fg = p.fg, bg = float_bg, bold = true },
	FloatFooter = { fg = p.soft, bg = float_bg },

	Pmenu = { fg = p.fg, bg = float_bg },
	PmenuSel = { fg = p.fg, bg = p.selection, bold = true },
	PmenuKind = { fg = p.soft, bg = float_bg },
	PmenuKindSel = { fg = p.soft, bg = p.selection },
	PmenuExtra = { fg = p.soft, bg = float_bg },
	PmenuExtraSel = { fg = p.soft, bg = p.selection },
	PmenuMatch = { fg = p.fg, bg = float_bg, bold = true },
	PmenuMatchSel = { fg = p.fg, bg = p.selection, bold = true },
	PmenuSbar = { bg = float_bg },
	PmenuThumb = { bg = p.comment },
	WildMenu = { fg = p.fg, bg = p.selection },
}

-- Vim syntax groups
local syntax = {
	Comment = comment,
	Constant = { fg = p.constant },
	Character = { fg = p.constant },
	Number = { fg = p.constant },
	Boolean = { fg = p.constant },
	Float = { fg = p.constant },
	String = { fg = p.string },

	Identifier = { fg = p.fg },
	Function = { fg = p.fg },

	Statement = { fg = p.fg },
	Conditional = { fg = p.fg },
	Repeat = { fg = p.fg },
	Label = { fg = p.fg },
	Operator = { fg = p.fg },
	Keyword = { fg = p.fg },
	Exception = { fg = p.fg },

	PreProc = { fg = p.fg },
	Include = { fg = p.fg },
	Define = { fg = p.fg },
	Macro = { fg = p.fg },
	PreCondit = { fg = p.fg },

	Type = { fg = p.fg },
	StorageClass = { fg = p.fg },
	Structure = { fg = p.fg },
	Typedef = { fg = p.fg },

	Special = { fg = p.fg },
	SpecialChar = { fg = p.escape },
	Tag = { fg = p.fg },
	Delimiter = { fg = p.fg },
	SpecialComment = { fg = p.comment },
	Debug = { fg = p.comment },

	Underlined = { underline = true },
	Ignore = { fg = p.punctuation },
	Error = { fg = p.invalid_fg, bg = p.invalid_bg },
	-- Todo needs to be findable inside a comment without adding a hue: brighter + bold.
	Todo = { fg = p.soft, bold = true },
}

-- Treesitter and LSP semantic tokens
local treesitter = {
	["@comment"] = comment,
	["@lsp.type.comment"] = comment,

	-- Annotated comments reuse the status colors, so FIXME/WARN/NOTE speak
	-- the same language as diagnostics.
	["@comment.error"] = { fg = p.invalid_fg, bold = true },
	["@comment.warning"] = { fg = p.warning, bold = true },
	["@comment.note"] = { fg = p.info, bold = true },
	["@comment.todo"] = { fg = p.soft, bold = true },

	["@string.escape"] = { fg = p.escape },
	["@string.special"] = { fg = p.escape },
	-- Underline only: a URL keeps the color of whatever contains it (string or comment).
	["@string.special.url"] = { underline = true },
	["@string.special.path"] = { fg = p.string },
	["@character.special"] = { fg = p.escape },

	["@punctuation.delimiter"] = { fg = p.fg },
	["@punctuation.bracket"] = { fg = p.fg },
	["@punctuation.special"] = { fg = p.fg },
	["@tag.delimiter"] = { fg = p.fg },

	-- Markup
	["@markup.heading"] = { fg = p.fg, bold = true },
	["@markup.strong"] = { bold = true },
	["@markup.italic"] = { italic = true },
	["@markup.strikethrough"] = { strikethrough = true },
	["@markup.underline"] = { underline = true },
	["@markup.quote"] = { fg = p.comment, italic = true },
	["@markup.math"] = { fg = p.fg },
	["@markup.link"] = { fg = p.fg, underline = true },
	["@markup.link.label"] = { fg = p.fg },
	["@markup.link.url"] = { fg = p.string, underline = true },
	["@markup.raw"] = { fg = p.string },
	["@markup.raw.block"] = { fg = p.string },
	["@markup.list"] = { fg = p.punctuation },
	["@markup.list.checked"] = { fg = p.string },
	["@markup.list.unchecked"] = { fg = p.punctuation },

	["@lsp.mod.deprecated"] = { strikethrough = true },
}

-- Everything else in code uses the default text color, so Neovim's default
-- links (e.g. @type.builtin -> Special, which is gray) never leak through.
local plain = {
	-- Keywords and operators
	"@keyword",
	"@keyword.function",
	"@keyword.operator",
	"@keyword.return",
	"@keyword.type",
	"@keyword.modifier",
	"@keyword.storage",
	"@keyword.import",
	"@keyword.conditional",
	"@keyword.repeat",
	"@keyword.exception",
	"@keyword.directive",
	"@keyword.directive.define",
	"@keyword.coroutine",
	"@keyword.debug",
	"@operator",

	-- Variables
	"@variable",
	"@variable.builtin",
	"@variable.parameter",
	"@variable.parameter.builtin",
	"@variable.member",
	"@property",

	-- Functions
	"@function",
	"@function.builtin",
	"@function.call",
	"@function.macro",
	"@function.method",
	"@function.method.call",
	"@method",
	"@method.call",
	"@constructor",

	-- Types and structure
	"@type",
	"@type.builtin",
	"@type.qualifier",
	"@type.definition",
	"@namespace",
	"@module",
	"@module.builtin",
	"@label",
	"@attribute",
	"@attribute.builtin",
	"@tag",
	"@tag.builtin",
	"@tag.attribute",
	"@symbol",
	"@symbol.clojure",
	"@keyword.clojure",

	-- Preprocessor
	"@preproc",
	"@include",
	"@define",
	"@macro",
	"@constant.macro",

	-- LSP semantic tokens
	"@lsp.type.class",
	"@lsp.type.decorator",
	"@lsp.type.enum",
	"@lsp.type.enumMember",
	"@lsp.type.function",
	"@lsp.type.interface",
	"@lsp.type.keyword",
	"@lsp.type.macro",
	"@lsp.type.method",
	"@lsp.type.modifier",
	"@lsp.type.namespace",
	"@lsp.type.operator",
	"@lsp.type.parameter",
	"@lsp.type.property",
	"@lsp.type.struct",
	"@lsp.type.type",
	"@lsp.type.typeParameter",
	"@lsp.type.variable",
	"@lsp.mod.defaultLibrary",
	"@lsp.mod.readonly",
	"@lsp.typemod.function.defaultLibrary",
	"@lsp.typemod.variable.defaultLibrary",
	"@lsp.typemod.type.defaultLibrary",
}

for _, name in ipairs(plain) do
	treesitter[name] = { fg = p.fg }
end

-- Diagnostics and LSP
-- One treatment for every severity: the hue carries the level. No severity gets
-- a background of its own, so errors do not look like they came from another theme.
local diagnostics = {
	DiagnosticError = { fg = p.invalid_fg },
	DiagnosticWarn = { fg = p.warning },
	DiagnosticInfo = { fg = p.info },
	DiagnosticHint = { fg = p.hint },
	DiagnosticOk = { fg = p.string },

	DiagnosticVirtualTextError = { fg = p.invalid_fg },
	DiagnosticVirtualTextWarn = { fg = p.warning },
	DiagnosticVirtualTextInfo = { fg = p.info },
	DiagnosticVirtualTextHint = { fg = p.hint },
	DiagnosticVirtualTextOk = { fg = p.string },

	DiagnosticUnderlineError = { undercurl = true, sp = p.invalid_fg },
	DiagnosticUnderlineWarn = { undercurl = true, sp = p.warning },
	DiagnosticUnderlineInfo = { undercurl = true, sp = p.info },
	DiagnosticUnderlineHint = { undercurl = true, sp = p.hint },
	DiagnosticUnderlineOk = { undercurl = true, sp = p.string },

	DiagnosticSignError = { fg = p.invalid_fg },
	DiagnosticSignWarn = { fg = p.warning },
	DiagnosticSignInfo = { fg = p.info },
	DiagnosticSignHint = { fg = p.hint },
	DiagnosticSignOk = { fg = p.string },

	DiagnosticFloatingError = { fg = p.invalid_fg },
	DiagnosticFloatingWarn = { fg = p.warning },
	DiagnosticFloatingInfo = { fg = p.info },
	DiagnosticFloatingHint = { fg = p.hint },
	DiagnosticFloatingOk = { fg = p.string },

	DiagnosticDeprecated = { strikethrough = true, sp = p.invalid_fg },

	-- :checkhealth
	healthSuccess = { fg = p.string },
	healthWarning = { fg = p.warning },
	healthError = { fg = p.invalid_fg },

	LspReferenceText = { bg = p.selection_highlight },
	LspReferenceRead = { bg = p.selection_highlight },
	LspReferenceWrite = { bg = p.selection_highlight },

	-- Virtual annotations (code lens, inlay hints, blame) all read as comments.
	LspCodeLens = { fg = p.comment },
	LspCodeLensSeparator = { fg = p.comment },
	LspInlayHint = { fg = p.comment },
}

-- Diff
-- No fg on Add/Change: syntax colors stay visible inside diff-mode lines.
local diff = {
	DiffAdd = { bg = p.diff_add_bg },
	DiffChange = { bg = p.diff_change_bg },
	DiffDelete = { fg = p.faint, bg = p.diff_delete_bg }, -- fg tints the "-----" filler
	DiffText = { bg = p.selection, bold = true },

	-- Diff-like text (git commit, patch files, diff treesitter): replaces Neovim's stock colors.
	Added = { fg = p.string },
	Removed = { fg = p.invalid_fg },
	Changed = { fg = p.info },
}

-- Plugins
local plugins = {
	-- nvim-cmp
	CmpItemAbbr = { fg = p.fg },
	CmpItemAbbrDeprecated = { fg = p.comment, strikethrough = true },
	CmpItemAbbrMatch = { fg = p.fg, bold = true },
	CmpItemAbbrMatchFuzzy = { fg = p.fg },
	CmpItemKind = { fg = p.soft },
	CmpItemMenu = { fg = p.soft },

	-- oil.nvim
	-- Entries are told apart by style; color only marks executables and pending actions.
	OilDir = { fg = p.fg, bold = true },
	OilDirHidden = { fg = p.comment, bold = true },
	OilDirIcon = { fg = p.fg },
	OilFile = { fg = p.fg },
	OilFileHidden = { fg = p.comment },
	OilExecutable = { fg = p.executable, bold = true },
	OilExecutableHidden = { fg = p.executable, bold = true },
	OilLink = { fg = p.fg, underline = true },
	OilLinkHidden = { fg = p.comment, underline = true },
	OilLinkTarget = { fg = p.comment },
	OilLinkTargetHidden = { fg = p.comment },
	OilOrphanLink = { fg = p.invalid_fg },
	OilOrphanLinkHidden = { fg = p.invalid_fg },
	OilOrphanLinkTarget = { fg = p.invalid_fg, bold = true },
	OilOrphanLinkTargetHidden = { fg = p.invalid_fg },
	OilSocket = { fg = p.fg, italic = true },
	OilSocketHidden = { fg = p.comment, italic = true },
	OilHidden = { fg = p.comment },
	OilEmpty = { fg = p.comment },

	-- oil.nvim: pending actions
	OilCreate = { fg = p.string, bold = true },
	OilCopy = { fg = p.string, bold = true },
	OilMove = { fg = p.warning, bold = true },
	OilChange = { fg = p.info, bold = true },
	OilDelete = { fg = p.invalid_fg, bold = true },
	OilPurge = { fg = p.invalid_fg, bold = true },
	OilRestore = { fg = p.string, bold = true },
	OilTrash = { fg = p.warning },
	OilTrashSourcePath = { fg = p.comment },

	-- oil.nvim: columns (size, mtime, permissions, type)
	OilSize = { fg = p.comment },
	OilMtime = { fg = p.comment },
	OilPermissionNone = { fg = p.comment },
	OilPermissionRead = { fg = p.comment },
	OilPermissionWrite = { fg = p.fg },
	OilPermissionExecute = { fg = p.fg, bold = true },
	OilPermissionSetuid = { fg = p.fg, italic = true },
	OilPermissionSetgid = { fg = p.fg, italic = true },
	OilPermissionSticky = { fg = p.fg, italic = true },
	OilTypeDir = { fg = p.fg, bold = true },
	OilTypeFile = { fg = p.fg },
	OilTypeLink = { fg = p.fg, underline = true },
	OilTypeSocket = { fg = p.fg, italic = true },
	OilTypeFifo = { fg = p.fg, italic = true },

	-- gitsigns.nvim
	GitSignsAdd = { fg = p.string },
	GitSignsChange = { fg = p.info },
	GitSignsDelete = { fg = p.invalid_fg },
	GitSignsAddNr = { fg = p.string },
	GitSignsChangeNr = { fg = p.info },
	GitSignsDeleteNr = { fg = p.invalid_fg },
	GitSignsAddLn = { bg = p.diff_add_bg },
	GitSignsChangeLn = { bg = p.diff_change_bg },
	GitSignsDeleteLn = { bg = p.diff_delete_bg },
	GitSignsCurrentLineBlame = { fg = p.comment },
}

-- Links (hi! link)
local links = {
	VertSplit = "WinSeparator",
	StatusLineTerm = "StatusLine",
	StatusLineTermNC = "StatusLineNC",
	lCursor = "Cursor",
	CursorIM = "Cursor",

	["@string"] = "String",
	["@string.regexp"] = "String",
	["@number"] = "Number",
	["@boolean"] = "Boolean",
	["@character"] = "Character",
	["@constant"] = "Constant",
	["@constant.builtin"] = "Constant",
}

-- Terminal colors
local term = {
	p.term.black,
	p.term.red,
	p.term.green,
	p.term.yellow,
	p.term.blue,
	p.term.magenta,
	p.term.cyan,
	p.term.white,
	p.term.bright_black,
	p.term.bright_red,
	p.term.bright_green,
	p.term.bright_yellow,
	p.term.bright_blue,
	p.term.bright_magenta,
	p.term.bright_cyan,
	p.term.bright_white,
}

for i, color in ipairs(term) do
	vim.g["terminal_color_" .. (i - 1)] = color
end

-- Apply
colors.apply(links)
colors.apply(editor)
colors.apply(syntax)
colors.apply(popup)
colors.apply(treesitter)
colors.apply(diagnostics)
colors.apply(diff)
colors.apply(plugins)
