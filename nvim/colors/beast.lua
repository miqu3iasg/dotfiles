-- colors/beast.lua

-- Dark-only colorscheme where code is plain text and only strings, numbers and
-- comments carry a hue.
--
-- Loads `colors/vim.lua` first, so any group not set here stays stock.
--
-- Copyright (c) Miquéias Alves Medeiros <https://github.com/miqu3iasg>
--
-- SPDX-License-Identifier: MIT
--
-- See: lua/lib/colors.lua
-- See: :help highlight-groups

vim.cmd("runtime colors/vim.lua")
vim.g.colors_name = "beast"

local colors = require("lib.colors")

-- Tier 1: raw ramps and hues, the only place hex values for the editor live.
-- Contrast figures are against #000000. `faint` stays below the readable
-- threshold on purpose, so it only colors non-text elements such as borders
-- and folds. Violet is matched to the luminance of the string green so both
-- literals carry the same visual weight, and the status hues sit one
-- saturation tier above the syntax hues, with error the most saturated so it
-- reads as the most urgent.
local base = {
	fg = "#CECECE", -- 13.3:1
	soft = "#9A9A9A", -- 7.5:1
	muted = "#808080", -- 5.3:1
	faint = "#6A6A6A", -- 3.9:1

	black = "#000000",
	popup = "#0D0D0D",
	ambient = "#141414",
	raised = "#1E1E1E",
	hover = "#262626",
	selected = "#303030",

	string = "#8EA076",
	constant = "#AD8FC0",

	white = "#FFFFFF",
	blue = "#7C9DCA",
	blue_bright = "#A2BEE5",
	signal_blue = "#78AAE2",
	signal_cream = "#FFE7B2",

	error = "#D9777B",
	warning = "#C8A351",
	info = "#5CA9B6",
}

-- Tier 2: semantic roles. Everything below this table refers to roles only.
local p = {
	bg = base.black,
	fg = base.fg,
	soft = base.soft,
	comment = base.muted,
	string = base.string,
	constant = base.constant,
	escape = base.soft,
	punctuation = base.soft,
	faint = base.faint,

	invalid_fg = base.error,
	invalid_bg = "#2A1314", -- 6.3:1 against invalid_fg
	warning = base.warning,
	info = base.info,
	hint = base.string, -- hints are quiet, so they borrow the string green

	line_highlight = base.raised,
	popup_bg = base.popup, -- floats, completion menus and LSP docs
	cursor_line = base.ambient,
	color_column = base.ambient, -- same tone, so it crosses the cursorline seamlessly
	selection = base.selected,
	selection_highlight = base.hover,
	visual = base.selected,
	whitespace = base.hover,
	split = base.faint,
	line_nr = "#71815F", -- 5.0:1, just below comments
	line_nr_current = base.string,
	executable = base.warning,

	-- Search pairs a warm and a cool hue from opposite sides of the wheel (amber
	-- 41, blue 215), both desaturated and luminance-matched so they contrast
	-- without clashing. The current match is a deep amber block with cream text,
	-- the other matches a deep blue block with blue text, and selection stays
	-- neutral gray so it never reads as a match. Substitution previews use a deep
	-- green block, the "new text" hue, at the luminance of the amber.
	match_bg = "#213450",
	match_fg = base.signal_blue,
	current_bg = "#7C5E1D",
	current_fg = base.signal_cream,
	replace_bg = "#556C37",

	white = base.white,
	link = base.blue,
	math = base.info, -- the cool hue prose leaves unused
	code_bg = base.raised,

	-- One luminance and one saturation, with hues borrowed from the status colors.
	diff_add_bg = "#1E2F19",
	diff_delete_bg = "#2D1819",
	diff_change_bg = "#192B2E",

	statusline_bg = base.fg,
	statusline_fg = base.black,
	statusline_nc_bg = "#8A8A8A",
	statusline_nc_fg = base.black,
	statusline_dim = "#4A4A4A", -- 5.6:1 on the bar
	statusline_warn = "#664600", -- 5.5:1 on the bar
	statusline_error = "#8C2A2E", -- 5.4:1 on the bar
	badge_bg = base.black,
	tabline_bg = base.ambient,

	-- ANSI colors keep the editor's hue families but sit at the status tier,
	-- because they must carry meaning without syntax context (diffs, ls, test
	-- output).
	term = {
		black = base.black,
		red = base.error,
		green = "#86A45E",
		yellow = base.warning,
		blue = base.blue,
		magenta = base.constant,
		cyan = base.info,
		white = base.fg,
		bright_black = base.muted,
		bright_red = "#EAACAE",
		bright_green = "#A9C584",
		bright_yellow = "#D9B870",
		bright_blue = base.blue_bright,
		bright_magenta = "#CDB2DE",
		bright_cyan = "#85C6D2",
		bright_white = base.white,
	},
}

local transparent = vim.g.alabaster_transparent == true
local bg = transparent and "NONE" or p.bg
local float_bg = transparent and "NONE" or p.popup_bg
local fold_bg = transparent and "NONE" or p.cursor_line
local comment = { fg = p.comment, italic = vim.g.alabaster_italic_comments == true }

local editor = {
	Normal = { fg = p.fg, bg = bg },
	-- Reverse video keeps the cursor visible over a match, a selection or the
	-- cursorline, where a fixed color would vanish.
	Cursor = { reverse = true },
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
	Folded = { fg = p.comment, bg = fold_bg }, -- fold text is real content, so it stays readable
	Conceal = { fg = p.punctuation },
	Directory = { fg = p.fg },
	Title = { fg = p.fg, bold = true },
	-- No hue, so it never competes with search. Bold, underline and a soft tile
	-- mark two single characters without implying selection.
	MatchParen = { fg = p.white, bg = p.selection_highlight, bold = true, underline = true },
	QuickFixLine = { bg = p.selection },

	NonText = { fg = p.faint },
	EndOfBuffer = { fg = p.faint },
	Whitespace = { fg = p.whitespace },
	SpecialKey = { fg = p.faint },

	Visual = { bg = p.visual },
	VisualNOS = { bg = p.visual },

	-- Other matches carry the cool hue in fg and bg, and the current match is the
	-- single warm block. Visual replaces bg only, so inside a selection the fg
	-- still tells them apart. IncSearch, yank flashes and CurSearch share one look.
	Search = { fg = p.match_fg, bg = p.match_bg },
	CurSearch = { fg = p.current_fg, bg = p.current_bg, bold = true, underline = true },
	IncSearch = { fg = p.current_fg, bg = p.current_bg, bold = true },
	Substitute = { fg = p.white, bg = p.replace_bg, bold = true },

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

	StatusLineBold = { fg = p.statusline_fg, bg = p.statusline_bg, bold = true },
	StatusLineDim = { fg = p.statusline_dim, bg = p.statusline_bg },
	StatusLineWarn = { fg = p.statusline_warn, bg = p.statusline_bg, bold = true },
	StatusLineError = { fg = p.statusline_error, bg = p.statusline_bg, bold = true },
	BeastModeNormal = { fg = p.fg, bg = p.badge_bg, bold = true },
	BeastModeInsert = { fg = p.string, bg = p.badge_bg, bold = true },
	BeastModeVisual = { fg = p.constant, bg = p.badge_bg, bold = true },
	BeastModeReplace = { fg = p.invalid_fg, bg = p.badge_bg, bold = true },

	-- The selected tab shares the editor's black, as if attached to the page.
	TabLine = { fg = p.comment, bg = p.tabline_bg },
	TabLineFill = { bg = p.tabline_bg },
	TabLineSel = { fg = p.fg, bg = bg, bold = true },

	SpellBad = { undercurl = true, sp = p.invalid_fg },
	SpellCap = { undercurl = true, sp = p.fg },
	SpellRare = { undercurl = true, sp = p.constant },
	SpellLocal = { undercurl = true, sp = p.string },
}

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
	PmenuThumb = { bg = float_bg },
	WildMenu = { fg = p.fg, bg = p.selection },
}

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
	-- Brighter and bold, so it is findable inside a comment without adding a hue.
	Todo = { fg = p.soft, bold = true },
}

local treesitter = {
	["@comment"] = comment,
	["@lsp.type.comment"] = comment,

	-- Annotated comments reuse the status colors, so FIXME, WARN and NOTE speak
	-- the same language as diagnostics.
	["@comment.error"] = { fg = p.invalid_fg, bold = true },
	["@comment.warning"] = { fg = p.warning, bold = true },
	["@comment.note"] = { fg = p.info, bold = true },
	["@comment.todo"] = { fg = p.soft, bold = true },

	["@string.escape"] = { fg = p.escape },
	["@string.special"] = { fg = p.escape },
	-- Underline only, so a URL keeps the color of whatever contains it.
	["@string.special.url"] = { underline = true },
	["@string.special.path"] = { fg = p.string },
	["@character.special"] = { fg = p.escape },

	["@punctuation.delimiter"] = { fg = p.fg },
	["@punctuation.bracket"] = { fg = p.fg },
	["@punctuation.special"] = { fg = p.fg },
	["@tag.delimiter"] = { fg = p.fg },

	-- Markdown encodes weight in color and kind in form: white for structure and
	-- strong emphasis, green for literal text as with strings, cyan for math,
	-- blue for links with the URL itself receding to gray, and gray for
	-- scaffolding such as markers, rules, pipes and fences. Italic sets no color,
	-- so it nests inside bold, headings and links.
	["@markup.heading"] = { fg = p.white, bold = true },
	["@markup.heading.1"] = { fg = p.white, bold = true, underline = false },
	["@markup.heading.2"] = { fg = p.white, bold = true },
	["@markup.heading.3"] = { fg = p.white, bold = true },
	["@markup.heading.4"] = { fg = p.white, bold = true },
	["@markup.heading.5"] = { fg = p.white, bold = true },
	["@markup.heading.6"] = { fg = p.white, bold = true },
	["@markup.strong"] = { fg = p.white, bold = true },
	["@markup.italic"] = { italic = true },
	["@markup.strikethrough"] = { fg = p.comment, strikethrough = true },
	["@markup.underline"] = { underline = true },
	["@markup.quote"] = { fg = p.soft },
	["@markup.math"] = { fg = p.math },
	["@markup.raw"] = { fg = p.string, bg = p.code_bg },
	-- Only the inline pill has a background; fenced code keeps its own syntax colors.
	["@markup.raw.block"] = {},
	["@markup.link"] = { fg = p.link, underline = true },
	["@markup.link.label"] = { fg = p.link },
	["@markup.link.url"] = { fg = p.comment, underline = true },
	["@markup.list"] = { fg = p.punctuation },
	["@markup.list.checked"] = { fg = p.string },
	["@markup.list.unchecked"] = { fg = p.punctuation },

	-- Markdown-only refinements, so other filetypes keep the generic groups above.
	["@markup.link.markdown_inline"] = { fg = p.faint },
	["@punctuation.special.markdown"] = { fg = p.faint },
	["@label.markdown"] = { fg = p.soft },

	["@lsp.mod.deprecated"] = { strikethrough = true },
}

-- Plain text color for everything else in code, so Neovim's default links
-- (for example @type.builtin to Special, which is gray) never leak through.
local plain = {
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

	"@variable",
	"@variable.builtin",
	"@variable.parameter",
	"@variable.parameter.builtin",
	"@variable.member",
	"@property",

	"@function",
	"@function.builtin",
	"@function.call",
	"@function.macro",
	"@function.method",
	"@function.method.call",
	"@method",
	"@method.call",
	"@constructor",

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

	"@preproc",
	"@include",
	"@define",
	"@macro",
	"@constant.macro",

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

-- One treatment for every severity: the hue carries the level, and no severity
-- gets a background of its own, so errors do not look like they came from
-- another theme.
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

	healthSuccess = { fg = p.string },
	healthWarning = { fg = p.warning },
	healthError = { fg = p.invalid_fg },

	-- References are ambient, quieter than any search state; writes add an underline.
	LspReferenceText = { bg = p.selection_highlight },
	LspReferenceRead = { bg = p.selection_highlight },
	LspReferenceWrite = { bg = p.selection_highlight, underline = true },
	LspSignatureActiveParameter = { fg = p.white, bold = true, underline = true },

	-- Virtual annotations (code lens, inlay hints, blame) all read as comments.
	LspCodeLens = { fg = p.comment },
	LspCodeLensSeparator = { fg = p.comment },
	LspInlayHint = { fg = p.comment },
}

-- No fg on Add and Change, so syntax colors stay visible inside diff-mode lines.
local diff = {
	DiffAdd = { bg = p.diff_add_bg },
	DiffChange = { bg = p.diff_change_bg },
	DiffDelete = { fg = p.faint, bg = p.diff_delete_bg }, -- the fg tints the "-----" filler
	DiffText = { bg = p.selection, bold = true },

	-- Diff-like text (git commit, patch files, diff treesitter) replaces Neovim's stock colors.
	Added = { fg = p.string },
	Removed = { fg = p.invalid_fg },
	Changed = { fg = p.info },
}

local plugins = {
	CmpItemAbbr = { fg = p.fg },
	CmpItemAbbrDeprecated = { fg = p.comment, strikethrough = true },
	CmpItemAbbrMatch = { fg = p.fg, bold = true },
	CmpItemAbbrMatchFuzzy = { fg = p.fg },
	CmpItemKind = { fg = p.soft },
	CmpItemMenu = { fg = p.soft },

	-- Oil entries are told apart by style, and color only marks executables and
	-- pending actions.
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

	OilCreate = { fg = p.string, bold = true },
	OilCopy = { fg = p.string, bold = true },
	OilMove = { fg = p.warning, bold = true },
	OilChange = { fg = p.info, bold = true },
	OilDelete = { fg = p.invalid_fg, bold = true },
	OilPurge = { fg = p.invalid_fg, bold = true },
	OilRestore = { fg = p.string, bold = true },
	OilTrash = { fg = p.warning },
	OilTrashSourcePath = { fg = p.comment },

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

local links = {
	VertSplit = "WinSeparator",
	StatusLineTerm = "StatusLine",
	StatusLineTermNC = "StatusLineNC",
	lCursor = "Cursor",
	CursorIM = "Cursor",

	markdownH1 = "@markup.heading.1",
	markdownH2 = "@markup.heading.2",
	markdownH3 = "@markup.heading.3",
	markdownH4 = "@markup.heading.4",
	markdownH5 = "@markup.heading.5",
	markdownH6 = "@markup.heading.6",
	markdownHeadingDelimiter = "@markup.heading",
	markdownBold = "@markup.strong",
	markdownBoldDelimiter = "@markup.strong",
	markdownItalic = "@markup.italic",
	markdownBoldItalic = "@markup.strong",
	markdownCode = "@markup.raw",
	markdownCodeBlock = "@markup.raw.block",
	markdownCodeDelimiter = "@markup.raw.block",
	markdownLinkText = "@markup.link.label",
	markdownUrl = "@markup.link.url",
	markdownLinkDelimiter = "@markup.link.markdown_inline",
	markdownBlockquote = "@markup.quote",
	markdownListMarker = "@markup.list",
	markdownRule = "@punctuation.special.markdown",

	["@string"] = "String",
	["@string.regexp"] = "String",
	["@number"] = "Number",
	["@boolean"] = "Boolean",
	["@character"] = "Character",
	["@constant"] = "Constant",
	["@constant.builtin"] = "Constant",
}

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

colors.apply(links)
colors.apply(editor)
colors.apply(syntax)
colors.apply(popup)
colors.apply(treesitter)
colors.apply(diagnostics)
colors.apply(diff)
colors.apply(plugins)
