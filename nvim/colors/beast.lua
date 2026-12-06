-- colors/beast.lua

-- Dark-only colorscheme where code is plain text and only strings, numbers and
-- comments carry a hue.
--
-- Loads `colors/vim.lua` first, so any group not set here stays stock.
--
-- Copyright (c) Miquéias Alves Medeiros <https://github.com/miqu3iasg>
-- SPDX-License-Identifier: MIT
--
-- See: lua/lib/colors.lua
-- See: :help highlight-groups

vim.cmd("runtime colors/vim.lua")
vim.g.colors_name = "beast"

local colors = require("lib.colors")

-- Raw ramps and hues, the only place hex values live. Contrast is measured
-- against #000000 unless a comment says otherwise. `faint` stays below the
-- readable threshold on purpose, so it only colors borders, folds and unused
-- code. Violet matches the luminance of the string green so both literals weigh
-- the same. Status hues sit one saturation tier above syntax hues, and error is
-- the most saturated because it is the most urgent.
--
-- Surface ladder, darkest to lightest
-- black < popup < ambient < raised < hover < selected
local base = {
	fg = "#CECECE", -- 13.3 to 1
	soft = "#9A9A9A", -- 7.5 to 1
	muted = "#808080", -- 5.3 to 1
	faint = "#6A6A6A", -- 3.9 to 1

	black = "#000000",
	popup = "#101010",
	ambient = "#141414",
	raised = "#1E1E1E",
	hover = "#262626",
	selected = "#303030",

	string = "#8EA076",
	string_dim = "#71815F", -- 5.0 to 1, just below comments
	constant = "#AD8FC0",

	white = "#FFFFFF",
	blue = "#7C9DCA",
	blue_bright = "#A2BEE5",
	signal_blue = "#78AAE2",
	signal_cream = "#FFE7B2",

	error = "#D9777B",
	error_bg = "#2A1314", -- 6.3 to 1 against error
	warning = "#C8A351",
	info = "#5CA9B6",

	-- Deep blocks for search match backgrounds.
	deep_blue = "#213450",
	deep_amber = "#7C5E1D",
	deep_green = "#556C37",

	-- One luminance and one saturation, with hues borrowed from the status colors.
	diff_add = "#1E2F19",
	diff_delete = "#2D1819",
	diff_change = "#192B2E",

	-- The bar is light, so these are dark tones on it.
	bar_nc = "#8A8A8A",
	bar_dim = "#4A4A4A", -- 5.6 to 1 on the bar
	bar_warn = "#664600", -- 5.5 to 1 on the bar
	bar_error = "#8C2A2E", -- 5.4 to 1 on the bar

	-- Used only by the terminal palette and executables.
	green = "#86A45E",
	green_bright = "#A9C584",
	error_bright = "#EAACAE",
	warning_bright = "#D9B870",
	constant_bright = "#CDB2DE",
	info_bright = "#85C6D2",
}

-- Semantic roles. Everything below this table refers to roles only.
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
	invalid_bg = base.error_bg,
	warning = base.warning,
	info = base.info,
	hint = base.string, -- hints are quiet, so they borrow the string green

	popup_bg = base.popup, -- floats, completion menus and LSP docs
	cursor_line = base.ambient,
	color_column = base.ambient, -- same tone as the cursorline, so the two cross without a seam
	selection = base.selected,
	selection_highlight = base.hover,
	visual = base.selected,
	whitespace = base.hover,
	split = base.faint,
	line_nr = base.string_dim,
	line_nr_current = base.string,
	executable = base.green,

	-- Search pairs amber and blue from opposite sides of the wheel, desaturated
	-- and luminance matched so they contrast without clashing. The current match
	-- is a deep amber block with cream text and the other matches are a deep blue
	-- block with blue text. Selection stays gray so it never reads as a match.
	-- Substitution previews use a deep green block, the hue of new text.
	match_bg = base.deep_blue,
	match_fg = base.signal_blue,
	current_bg = base.deep_amber,
	current_fg = base.signal_cream,
	replace_bg = base.deep_green,

	white = base.white,
	link = base.blue,
	math = base.info, -- the cool hue that prose leaves unused
	code_bg = base.raised,

	diff_add_bg = base.diff_add,
	diff_delete_bg = base.diff_delete,
	diff_change_bg = base.diff_change,

	statusline_bg = base.fg,
	statusline_fg = base.black,
	statusline_nc_bg = base.bar_nc,
	statusline_nc_fg = base.black,
	statusline_dim = base.bar_dim,
	statusline_warn = base.bar_warn,
	statusline_error = base.bar_error,
	badge_bg = base.black,
	tabline_bg = base.ambient,

	-- ANSI colors keep the editor's hue families at the status tier, since they
	-- must carry meaning without syntax context in diffs, ls and test output.
	-- Black is lifted to `raised` so black text stays visible on a black terminal.
	term = {
		black = base.raised,
		red = base.error,
		green = base.green,
		yellow = base.warning,
		blue = base.blue,
		magenta = base.constant,
		cyan = base.info,
		white = base.fg,
		bright_black = base.muted,
		bright_red = base.error_bright,
		bright_green = base.green_bright,
		bright_yellow = base.warning_bright,
		bright_blue = base.blue_bright,
		bright_magenta = base.constant_bright,
		bright_cyan = base.info_bright,
		bright_white = base.white,
	},
}

-- Opt-in transparent background, so the terminal shows through. Floats and
-- folds follow, since a tinted float on a transparent editor would look like a box.
local transparent = vim.g.beast_transparent == true
local bg = transparent and "NONE" or p.bg
local float_bg = transparent and "NONE" or p.popup_bg
local fold_bg = transparent and "NONE" or p.cursor_line
-- Opt-in italic comments. Off by default, so comments differ from code by hue alone.
local comment = { fg = p.comment, italic = vim.g.beast_italic_comments == true }

local editor = {
	Normal = { fg = p.fg, bg = bg },
	-- Reverse video keeps the cursor visible over a match, a selection or the
	-- cursorline, where a fixed color would vanish.
	Cursor = { reverse = true },
	TermCursor = { reverse = true },
	CursorLine = { bg = p.cursor_line },
	-- The gutter groups carry the cursorline tone, so the band crosses the whole
	-- row without a break.
	CursorLineNr = { fg = p.line_nr_current, bg = p.cursor_line, bold = true },
	CursorLineFold = { fg = p.faint, bg = p.cursor_line },
	CursorLineSign = { bg = p.cursor_line },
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
	-- mark two characters without implying a selection.
	MatchParen = { fg = p.white, bg = p.selection_highlight, bold = true, underline = true },
	QuickFixLine = { bg = p.selection },

	NonText = { fg = p.faint },
	EndOfBuffer = { fg = p.faint },
	Whitespace = { fg = p.whitespace },
	SpecialKey = { fg = p.faint },

	Visual = { bg = p.visual },
	VisualNOS = { bg = p.visual },

	-- The active placeholder steps up from the inactive tile.
	SnippetTabstop = { bg = p.selection_highlight },
	SnippetTabstopActive = { bg = p.selection },

	-- Other matches carry the cool hue in fg and bg, and the current match is the
	-- single warm block. Visual replaces only bg, so the fg still tells matches
	-- apart inside a selection. IncSearch, yank flashes and CurSearch share a look.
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

	-- Custom groups that the statusline module reads. Their names belong to it.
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

-- The scrollbar and its thumb share the popup background on purpose, so no bar shows.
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
	-- Brighter and bold, so it is easy to find inside a comment without a new hue.
	Todo = { fg = p.soft, bold = true },
}

local treesitter = {
	["@comment"] = comment,
	["@lsp.type.comment"] = comment,

	-- Annotated comments reuse the status colors, so FIXME, WARN and NOTE match
	-- the diagnostics.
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

	-- Markdown encodes weight in color and kind in form. White marks structure
	-- and strong emphasis, green marks literal text like strings, cyan marks math
	-- and blue marks links, with the URL itself receding to gray. Gray also marks
	-- scaffolding such as markers, rules, pipes and fences. Italic sets no color,
	-- so it nests inside bold, headings and links. All heading levels look the
	-- same on purpose, and H1 sets underline to false to cancel the Neovim default.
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
	-- Only the inline pill has a background. Fenced code keeps its own syntax colors.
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

-- Every code group below is pinned to plain text. Neovim's default links and
-- the LSP semantic token links would otherwise route some of them through
-- colored groups, so naming each one keeps hue exclusive to strings, numbers
-- and comments.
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

-- Opt-in bold definitions. In current treesitter queries `@function` marks the
-- definition and `@function.call` marks the call, so bold alone finds
-- definitions without adding a hue.
if vim.g.beast_bold_definitions == true then
	local definitions = {
		"@function",
		"@function.method",
		"@method",
		"@type.definition",
		"@lsp.typemod.function.declaration",
		"@lsp.typemod.method.declaration",
	}
	for _, name in ipairs(definitions) do
		treesitter[name] = { fg = p.fg, bold = true }
	end
end

-- Opt-in dim punctuation. Delimiters and brackets recede to `soft`.
if vim.g.beast_dim_punctuation == true then
	for _, name in ipairs({ "@punctuation.delimiter", "@punctuation.bracket", "@tag.delimiter" }) do
		treesitter[name] = { fg = p.punctuation }
	end
	syntax.Delimiter = { fg = p.punctuation }
end

-- Every severity gets the same treatment. The hue carries the level and no
-- severity gets its own background, so errors do not look like they came from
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

	DiagnosticVirtualLinesError = { fg = p.invalid_fg },
	DiagnosticVirtualLinesWarn = { fg = p.warning },
	DiagnosticVirtualLinesInfo = { fg = p.info },
	DiagnosticVirtualLinesHint = { fg = p.hint },
	DiagnosticVirtualLinesOk = { fg = p.string },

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
	-- Unused code fades below comment level, so dead code never reads as a comment.
	DiagnosticUnnecessary = { fg = p.faint },

	healthSuccess = { fg = p.string },
	healthWarning = { fg = p.warning },
	healthError = { fg = p.invalid_fg },

	-- References are ambient and quieter than any search state. Writes add an underline.
	LspReferenceText = { bg = p.selection_highlight },
	LspReferenceRead = { bg = p.selection_highlight },
	LspReferenceWrite = { bg = p.selection_highlight, underline = true },
	LspSignatureActiveParameter = { fg = p.white, bold = true, underline = true },

	-- Virtual annotations such as code lens, inlay hints and blame read as
	-- comments. Code lens and inlay hints are italic to stay apart from real comments.
	LspCodeLens = { fg = p.comment, italic = true },
	LspCodeLensSeparator = { fg = p.comment },
	LspInlayHint = { fg = p.comment, italic = true },
}

-- Add and Change have no fg, so syntax colors stay visible inside diff lines.
local diff = {
	DiffAdd = { bg = p.diff_add_bg },
	DiffChange = { bg = p.diff_change_bg },
	DiffDelete = { fg = p.faint, bg = p.diff_delete_bg }, -- the fg tints the "-----" filler
	DiffText = { bg = p.selection, bold = true },

	-- Diff-like text such as git commits, patch files and the diff parser
	-- replaces the stock Neovim colors.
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

	-- Oil entries are told apart by style. Color only marks executables and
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

-- Legacy and treesitter groups that reuse a base group instead of repeating it.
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

-- The order is the ANSI index, with 0 to 7 normal and 8 to 15 bright.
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
