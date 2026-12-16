-- colors/beast.lua
--
-- Dark-only colorscheme where code is plain text and only strings, numbers and
-- comments carry a hue.
--
-- The `main` and `light` variants are the same palette, so `background` never
-- changes the look.
--
-- Copyright (c) Miquéias Alves Medeiros <https://github.com/miqu3iasg>
-- SPDX-License-Identifier: MIT
--
-- See: lua/lib/colors.lua
-- See: :help highlight-groups

local colors = require("lib.colors")

---Name of the colorscheme. It must match the file name without extension, and
---it also names the autocommand group used for terminal windows.
---@type string
local THEME_NAME = "beast"

-- Types
-- -----

---@alias Variant "main" | "light"

---Keys that can be used to reference a palette color.
---@alias PaletteColor "base" | "surface" | "overlay" | "muted" | "subtle" | "text" | "love" | "gold" | "rose" | "pine" | "foam" | "iris" | "leaf" | "highlight_low" | "highlight_med" | "highlight_high"

---The full set of colors of a variant.
---@class Palette
---@field _nc string Background of inactive windows (`dim_inactive_windows`)
---@field base string Main background
---@field surface string Background of panels, floats and the statusline
---@field overlay string Background of selections, cursorline and popups
---@field muted string Dimmest foreground, used for line numbers and borders
---@field subtle string Dim foreground, used for comments and punctuation
---@field text string Main foreground
---@field love string Red
---@field gold string Yellow
---@field rose string Orange / pink
---@field pine string Green / dark blue
---@field foam string Cyan / light blue
---@field iris string Purple
---@field leaf string Soft green
---@field highlight_low string Subtle background highlight
---@field highlight_med string Medium background highlight
---@field highlight_high string Strong background highlight
---@field none "NONE" Transparent color

---A highlight definition. See `:help nvim_set_hl()`.
---Besides the native attributes, the following keys are handled by this
---theme and removed before the highlight is applied: `blend`, `blend_on` and
---`inherit`. Note that `blend` here is a percentage used to mix `bg` into
---`blend_on`, unlike `HighlightSpec.blend` in `lib.colors`, which is the
---native window blend level.
---@class Highlight
---@field fg? string
---@field bg? string
---@field sp? string
---@field link? string
---@field bold? boolean
---@field italic? boolean
---@field underline? boolean
---@field underdouble? boolean
---@field underdotted? boolean
---@field underdashed? boolean
---@field undercurl? boolean
---@field strikethrough? boolean
---@field reverse? boolean
---@field nocombine? boolean
---@field blend? number Percentage (0-100) of `bg` blended into `blend_on`
---@field blend_on? string Color to blend into, defaults to `palette.base`
---@field inherit? boolean When overriding, inherit the existing highlight (default `true`)
---@field _nvim_blend? number Native `winblend`-style blend, passed directly to Neovim

---Semantic color groups. Each value is a palette key or a hex color.
---@class Groups
---@field border string | PaletteColor
---@field link string | PaletteColor
---@field panel string | PaletteColor
---@field error string | PaletteColor
---@field hint string | PaletteColor
---@field info string | PaletteColor
---@field ok string | PaletteColor
---@field warn string | PaletteColor
---@field note string | PaletteColor
---@field todo string | PaletteColor
---@field git_add string | PaletteColor
---@field git_change string | PaletteColor
---@field git_delete string | PaletteColor
---@field git_dirty string | PaletteColor
---@field git_ignore string | PaletteColor
---@field git_merge string | PaletteColor
---@field git_rename string | PaletteColor
---@field git_stage string | PaletteColor
---@field git_text string | PaletteColor
---@field git_untracked string | PaletteColor
---@field h1 string | PaletteColor
---@field h2 string | PaletteColor
---@field h3 string | PaletteColor
---@field h4 string | PaletteColor
---@field h5 string | PaletteColor
---@field h6 string | PaletteColor

---@class EnableOptions
---@field legacy_highlights boolean Apply the pre-0.10 treesitter highlight groups
---@field migrations boolean Translate deprecated options to the current ones
---@field terminal boolean Set `vim.g.terminal_color_*`

---@class StyleOptions
---@field bold boolean
---@field italic boolean
---@field transparency boolean

---Behavior toggles of the theme.
---@class Options
---@field dim_inactive_windows boolean Differentiate active and inactive windows and panels
---@field extend_background_behind_borders boolean Extend the panel background behind border characters
---@field enable EnableOptions
---@field styles StyleOptions
---@field groups Groups
---@field highlight_groups table<string, Highlight> Overrides applied on top of the generated groups
---@field before_highlight fun(group: string, highlight: Highlight, palette: Palette) Called before each group is set

-- Beast toggles and extra colors
-- ------------------------------

---Opt-in behavior, read from `vim.g` the same way the original beast did.
local user = {
	transparent = vim.g.beast_transparent == true,
	italic_comments = vim.g.beast_italic_comments == true,
	bold_definitions = vim.g.beast_bold_definitions == true,
	dim_punctuation = vim.g.beast_dim_punctuation == true,
}

---Hues that have no slot in the template palette. They are used by the beast
---overrides and by the semantic groups below, and nowhere else.
---Contrast is measured against #000000.
local extra = {
	soft = "#9A9A9A", -- 7.5 to 1
	white = "#FFFFFF",

	orange_dim = "#957352", -- 4.8 to 1, just below comments, same chroma tier as the code hues
	error_bg = "#2A1314", -- 6.3 to 1 against error

	blue_bright = "#A2BEE5",
	signal_blue = "#78AAE2",
	signal_cream = "#FFE7B2",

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

-- Options
-- -------

---@type Options
local options = {
	dim_inactive_windows = false,
	extend_background_behind_borders = true,

	enable = {
		-- Beast targets the Neovim 0.10+ capture names. The legacy groups carry
		-- their own hues and would bring color back into code.
		legacy_highlights = false,
		terminal = true,
	},

	styles = {
		-- Off globally: beast asks for bold and italic explicitly, group by group.
		bold = false,
		italic = false,
		transparency = user.transparent,
	},

	groups = {
		border = "muted",
		link = "pine",
		panel = "surface",

		error = "love",
		hint = "leaf", -- hints are quiet, so they borrow the string green
		info = "foam",
		ok = "leaf",
		warn = "gold",
		note = "foam",
		todo = extra.soft,

		git_add = "leaf",
		git_change = "foam",
		git_delete = "love",
		git_dirty = "foam",
		git_ignore = "muted",
		git_merge = "iris",
		git_rename = "pine",
		git_stage = "leaf",
		git_text = "foam",
		git_untracked = "subtle",

		-- Every heading level looks the same: white and bold.
		h1 = extra.white,
		h2 = extra.white,
		h3 = extra.white,
		h4 = extra.white,
		h5 = extra.white,
		h6 = extra.white,
	},

	---Filled in below, once the palette and the beast roles exist.
	highlight_groups = {},

	---Called before each highlight group is set, after overrides are applied.
	---@diagnostic disable-next-line: unused-local
	before_highlight = function(group, highlight, palette) end,
}

-- Palette
-- -------

---Surface ladder: base < surface < overlay < highlight_low < highlight_med < highlight_high
---which is black < popup < ambient < raised < hover < selected.
---`muted` is the faint gray, which stays below the readable threshold on purpose.
---@type Palette
local dark = {
	_nc = "#000000",
	base = "#000000",
	surface = "#101010", -- floats, completion menus and LSP docs
	overlay = "#181818", -- cursorline and color column
	muted = "#6A6A6A", -- 3.9 to 1, borders, NonText, split lines
	subtle = "#808080", -- 5.3 to 1, comments
	text = "#CECECE", -- 13.3 to 1
	love = "#D9777B", -- error
	gold = "#C8A351", -- warning
	rose = "#D9915A", -- 8.2 to 1, current line number
	pine = "#7C9DCA", -- blue, links
	foam = "#5CA9B6", -- info, math
	iris = "#AD8FC0", -- constants
	leaf = "#8EA076", -- strings
	highlight_low = "#1E1E1E", -- raised: inline code, ANSI black
	highlight_med = "#262626", -- hover: references, whitespace
	highlight_high = "#303030", -- selected: visual, popup selection
	none = "NONE",
}

---Beast is dark-only, so both variants share one palette.
---@type table<Variant, Palette>
local variants = {
	main = dark,
	light = dark,
}

---Palette of the variant selected by the background option.
---@type Palette
local palette = vim.o.background == "light" and variants.light or variants.main

-- Beast roles and overrides
-- -------------------------
-- Semantic roles. Values are palette keys or hex colors, resolved by the
-- override loop below. Everything after this table refers to roles only.

local p = {
	bg = "base",
	fg = "text",
	soft = extra.soft,
	comment = "subtle",
	string = "leaf",
	constant = "iris",
	escape = extra.soft,
	punctuation = extra.soft,
	faint = "muted",

	invalid_fg = "love",
	invalid_bg = extra.error_bg,
	warning = "gold",
	info = "foam",
	hint = "leaf",

	popup_bg = "surface",
	cursor_line = "overlay",
	color_column = "overlay", -- same tone as the cursorline, so the two cross without a seam
	selection = "highlight_high",
	selection_highlight = "highlight_med",
	visual = "highlight_high",
	whitespace = "highlight_med",
	split = "muted",
	line_nr = extra.orange_dim,
	line_nr_current = "rose",
	executable = extra.green,

	-- Amber and blue are luminance-matched; selection stays gray so it never reads as a match.
	match_bg = extra.deep_blue,
	match_fg = extra.signal_blue,
	current_bg = extra.deep_amber,
	current_fg = extra.signal_cream,
	replace_bg = extra.deep_green,

	white = extra.white,
	link = "pine",
	math = "foam", -- the cool hue that prose leaves unused
	code_bg = "highlight_low",

	diff_add_bg = extra.diff_add,
	diff_delete_bg = extra.diff_delete,
	diff_change_bg = extra.diff_change,

	statusline_bg = "text",
	statusline_fg = "base",
	statusline_nc_bg = extra.bar_nc,
	statusline_nc_fg = "base",
	statusline_dim = extra.bar_dim,
	statusline_warn = extra.bar_warn,
	statusline_error = extra.bar_error,
	badge_bg = "base",
	tabline_bg = "overlay",
}

-- Opt-in transparent background, so the terminal shows through. Floats and
-- folds follow, since a tinted float on a transparent editor would look like a box.
local bg = user.transparent and "NONE" or p.bg
local float_bg = user.transparent and "NONE" or p.popup_bg
local fold_bg = user.transparent and "NONE" or p.cursor_line
-- Opt-in italic comments. Off by default, so comments differ from code by hue alone.
local comment = { fg = p.comment, italic = user.italic_comments }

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

	-- Markdown encodes weight in color and kind in form: white marks structure,
	-- green literal text, cyan math and blue links; gray marks scaffolding.
	-- Italic sets no color, so it nests, and every heading level looks the same.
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
	-- The template colors this one in transparent mode, so it is pinned back.
	["@markup.raw.markdown_inline"] = { link = "@markup.raw" },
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
	["@markup.link.label.markdown_inline"] = { link = "@markup.link.label" },
	["@punctuation.special.markdown"] = { fg = p.faint },
	["@label.markdown"] = { fg = p.soft },

	["@lsp.mod.deprecated"] = { strikethrough = true },
}

-- Every code group below is pinned to plain text, so neither Neovim's default
-- links nor the template's colors can route them through a hue.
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
	"@keyword.conditional.ternary",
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
if user.bold_definitions then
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
if user.dim_punctuation then
	for _, name in ipairs({ "@punctuation.delimiter", "@punctuation.bracket", "@tag.delimiter" }) do
		treesitter[name] = { fg = p.punctuation }
	end
	syntax.Delimiter = { fg = p.punctuation }
end

-- Every severity gets the same treatment: the hue carries the level and no
-- severity gets its own background.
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
	-- The template links these to code groups, which would drop the soft kind column.
	CmpItemKindClass = { link = "CmpItemKind" },
	CmpItemKindFunction = { link = "CmpItemKind" },
	CmpItemKindInterface = { link = "CmpItemKind" },
	CmpItemKindMethod = { link = "CmpItemKind" },
	CmpItemKindSnippet = { link = "CmpItemKind" },
	CmpItemKindVariable = { link = "CmpItemKind" },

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
	TypeDef = "Type",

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

-- Merge every beast table into the template's override slot. Beast specs are
-- complete, so they replace the template group instead of inheriting from it
-- (inheriting would keep the template's `blend`, `bg` and `italic`).
for _, set in ipairs({ links, editor, popup, syntax, treesitter, diagnostics, diff, plugins }) do
	for group, spec in pairs(set) do
		if type(spec) == "string" then
			spec = { link = spec }
		end
		options.highlight_groups[group] = vim.tbl_extend("force", {}, spec, { inherit = false })
	end
end

-- Color resolution
-- ----------------

---@type table<string, string>
local color_cache = {}

---Resolve a palette key, a Neovim color name or a hex string to a hex string.
---Returns `nil` when the color cannot be resolved.
---@param color string Palette key, color name or hex value
---@return string | nil
local function parse_color(color)
	if color_cache[color] then
		return color_cache[color]
	end

	local key = color:lower()
	local resolved = key
	if not key:find("#") then
		resolved = palette[key]
		if not resolved then
			local rgb = vim.api.nvim_get_color_by_name(key)
			resolved = rgb ~= -1 and string.format("#%06x", rgb) or nil
		end
	end

	if resolved ~= nil then
		color_cache[color] = resolved
	end
	return resolved
end

-- Highlights
-- ----------

---Resolve every highlight group, apply the user overrides and set them in Neovim.
local function set_highlights()
	local styles = options.styles

	---@type table<string, string>
	local groups = {}
	for group, color in pairs(options.groups) do
		groups[group] = parse_color(color)
	end

	---Build a border highlight, optionally extending the panel background behind it.
	---@param fg? string Border color, defaults to `groups.border`
	---@return Highlight
	local function make_border(fg)
		fg = fg or groups.border
		return {
			fg = fg,
			bg = (options.extend_background_behind_borders and not styles.transparency) and palette.surface or "NONE",
		}
	end

	---@type table<string, Highlight>
	local highlights = {}

	---Treesitter groups from before the Neovim 0.10 rename, kept for older setups.
	---@type table<string, Highlight>
	local legacy_highlights = {
		["@attribute.diff"] = { fg = palette.gold },
		["@boolean"] = { link = "Boolean" },
		["@class"] = { fg = palette.foam },
		["@conditional"] = { link = "Conditional" },
		["@field"] = { fg = palette.foam },
		["@include"] = { link = "Include" },
		["@interface"] = { fg = palette.foam },
		["@macro"] = { link = "Macro" },
		["@method"] = { fg = palette.rose },
		["@namespace"] = { link = "Include" },
		["@number"] = { link = "Number" },
		["@parameter"] = { fg = palette.iris, italic = styles.italic },
		["@preproc"] = { link = "PreProc" },
		["@punctuation"] = { fg = palette.subtle },
		["@punctuation.bracket"] = { link = "@punctuation" },
		["@punctuation.delimiter"] = { link = "@punctuation" },
		["@punctuation.special"] = { link = "@punctuation" },
		["@regexp"] = { link = "String" },
		["@repeat"] = { link = "Repeat" },
		["@storageclass"] = { link = "StorageClass" },
		["@symbol"] = { link = "Identifier" },
		["@text"] = { fg = palette.text },
		["@text.danger"] = { fg = groups.error },
		["@text.diff.add"] = { fg = groups.git_add, bg = groups.git_add, blend = 20 },
		["@text.diff.delete"] = { fg = groups.git_delete, bg = groups.git_delete, blend = 20 },
		["@text.emphasis"] = { italic = styles.italic },
		["@text.environment"] = { link = "Macro" },
		["@text.environment.name"] = { link = "Type" },
		["@text.math"] = { link = "Special" },
		["@text.note"] = { link = "SpecialComment" },
		["@text.strike"] = { strikethrough = true },
		["@text.strong"] = { bold = styles.bold },
		["@text.title"] = { link = "Title" },
		["@text.title.1.markdown"] = { link = "markdownH1" },
		["@text.title.1.marker.markdown"] = { link = "markdownH1Delimiter" },
		["@text.title.2.markdown"] = { link = "markdownH2" },
		["@text.title.2.marker.markdown"] = { link = "markdownH2Delimiter" },
		["@text.title.3.markdown"] = { link = "markdownH3" },
		["@text.title.3.marker.markdown"] = { link = "markdownH3Delimiter" },
		["@text.title.4.markdown"] = { link = "markdownH4" },
		["@text.title.4.marker.markdown"] = { link = "markdownH4Delimiter" },
		["@text.title.5.markdown"] = { link = "markdownH5" },
		["@text.title.5.marker.markdown"] = { link = "markdownH5Delimiter" },
		["@text.title.6.markdown"] = { link = "markdownH6" },
		["@text.title.6.marker.markdown"] = { link = "markdownH6Delimiter" },
		["@text.underline"] = { underline = true },
		["@text.uri"] = { fg = groups.link },
		["@text.warning"] = { fg = groups.warn },
		["@todo"] = { link = "Todo" },

		-- lukas-reineke/indent-blankline.nvim
		IndentBlanklineChar = { fg = palette.muted, nocombine = true },
		IndentBlanklineSpaceChar = { fg = palette.muted, nocombine = true },
		IndentBlanklineSpaceCharBlankline = { fg = palette.muted, nocombine = true },
	}

	---Main highlight set: editor UI, syntax, treesitter, LSP and plugins.
	---@type table<string, Highlight>
	local default_highlights = {
		ColorColumn = { bg = palette.surface },
		Conceal = { bg = "NONE" },
		CurSearch = { fg = palette.base, bg = palette.gold },
		Cursor = { fg = palette.text, bg = palette.highlight_high },
		CursorColumn = { bg = palette.overlay },
		-- CursorIM = {},
		CursorLine = { bg = palette.overlay },
		CursorLineNr = { fg = palette.text, bold = styles.bold },
		-- DarkenedPanel = { },
		-- DarkenedStatusline = {},
		DiffAdd = { bg = groups.git_add, blend = 20 },
		DiffChange = { bg = groups.git_change, blend = 20 },
		DiffDelete = { bg = groups.git_delete, blend = 20 },
		DiffText = { bg = groups.git_text, blend = 40 },
		diffAdded = { link = "DiffAdd" },
		diffChanged = { link = "DiffChange" },
		diffRemoved = { link = "DiffDelete" },
		Directory = { fg = palette.foam, bold = styles.bold },
		-- EndOfBuffer = {},
		ErrorMsg = { fg = groups.error, bold = styles.bold },
		FloatBorder = make_border(),
		FloatTitle = { fg = palette.foam, bg = groups.panel, bold = styles.bold },
		FoldColumn = { fg = palette.muted },
		Folded = { fg = palette.text, bg = groups.panel },
		IncSearch = { link = "CurSearch" },
		LineNr = { fg = palette.muted },
		MatchParen = { fg = palette.pine, bg = palette.pine, blend = 25 },
		ModeMsg = { fg = palette.subtle },
		MoreMsg = { fg = palette.iris },
		NonText = { fg = palette.muted },
		Normal = { fg = palette.text, bg = palette.base },
		NormalFloat = { bg = groups.panel },
		NormalNC = { fg = palette.text, bg = options.dim_inactive_windows and palette._nc or palette.base },
		NvimInternalError = { link = "ErrorMsg" },
		Pmenu = { fg = palette.subtle, bg = groups.panel },
		PmenuExtra = { fg = palette.muted, bg = groups.panel },
		PmenuExtraSel = { fg = palette.subtle, bg = palette.overlay },
		PmenuKind = { fg = palette.foam, bg = groups.panel },
		PmenuKindSel = { fg = palette.subtle, bg = palette.overlay },
		PmenuSbar = { bg = groups.panel },
		PmenuSel = { fg = palette.text, bg = palette.overlay },
		PmenuThumb = { bg = palette.muted },
		Question = { fg = palette.gold },
		QuickFixLine = { fg = palette.foam },
		-- RedrawDebugNormal = {},
		RedrawDebugClear = { fg = palette.base, bg = palette.gold },
		RedrawDebugComposed = { fg = palette.base, bg = palette.pine },
		RedrawDebugRecompose = { fg = palette.base, bg = palette.love },
		Search = { fg = palette.text, bg = palette.gold, blend = 20 },
		SignColumn = { fg = palette.text, bg = "NONE" },
		SpecialKey = { fg = palette.foam },
		SpellBad = { sp = palette.subtle, undercurl = true },
		SpellCap = { sp = palette.subtle, undercurl = true },
		SpellLocal = { sp = palette.subtle, undercurl = true },
		SpellRare = { sp = palette.subtle, undercurl = true },
		StatusLine = { fg = palette.subtle, bg = groups.panel },
		StatusLineNC = { fg = palette.muted, bg = groups.panel, blend = 60 },
		StatusLineTerm = { fg = palette.base, bg = palette.pine },
		StatusLineTermNC = { fg = palette.base, bg = palette.pine, blend = 60 },
		Substitute = { link = "IncSearch" },
		TabLine = { fg = palette.subtle, bg = groups.panel },
		TabLineFill = { bg = groups.panel },
		TabLineSel = { fg = palette.text, bg = palette.overlay, bold = styles.bold },
		Title = { fg = palette.foam, bold = styles.bold },
		VertSplit = { fg = groups.border },
		Visual = { bg = palette.iris, blend = 15 },
		-- VisualNOS = {},
		WarningMsg = { fg = groups.warn, bold = styles.bold },
		-- Whitespace = {},
		WildMenu = { link = "IncSearch" },
		WinBar = { fg = palette.subtle, bg = groups.panel },
		WinBarNC = { fg = palette.muted, bg = groups.panel, blend = 60 },
		WinSeparator = { fg = groups.border },

		DiagnosticError = { fg = groups.error },
		DiagnosticHint = { fg = groups.hint },
		DiagnosticInfo = { fg = groups.info },
		DiagnosticOk = { fg = groups.ok },
		DiagnosticWarn = { fg = groups.warn },
		DiagnosticDefaultError = { link = "DiagnosticError" },
		DiagnosticDefaultHint = { link = "DiagnosticHint" },
		DiagnosticDefaultInfo = { link = "DiagnosticInfo" },
		DiagnosticDefaultOk = { link = "DiagnosticOk" },
		DiagnosticDefaultWarn = { link = "DiagnosticWarn" },
		DiagnosticFloatingError = { link = "DiagnosticError" },
		DiagnosticFloatingHint = { link = "DiagnosticHint" },
		DiagnosticFloatingInfo = { link = "DiagnosticInfo" },
		DiagnosticFloatingOk = { link = "DiagnosticOk" },
		DiagnosticFloatingWarn = { link = "DiagnosticWarn" },
		DiagnosticSignError = { link = "DiagnosticError" },
		DiagnosticSignHint = { link = "DiagnosticHint" },
		DiagnosticSignInfo = { link = "DiagnosticInfo" },
		DiagnosticSignOk = { link = "DiagnosticOk" },
		DiagnosticSignWarn = { link = "DiagnosticWarn" },
		DiagnosticUnderlineError = { sp = groups.error, undercurl = true },
		DiagnosticUnderlineHint = { sp = groups.hint, undercurl = true },
		DiagnosticUnderlineInfo = { sp = groups.info, undercurl = true },
		DiagnosticUnderlineOk = { sp = groups.ok, undercurl = true },
		DiagnosticUnderlineWarn = { sp = groups.warn, undercurl = true },
		DiagnosticVirtualTextError = { fg = groups.error, bg = groups.error, blend = 10 },
		DiagnosticVirtualTextHint = { fg = groups.hint, bg = groups.hint, blend = 10 },
		DiagnosticVirtualTextInfo = { fg = groups.info, bg = groups.info, blend = 10 },
		DiagnosticVirtualTextOk = { fg = groups.ok, bg = groups.ok, blend = 10 },
		DiagnosticVirtualTextWarn = { fg = groups.warn, bg = groups.warn, blend = 10 },

		Boolean = { fg = palette.rose },
		Character = { fg = palette.gold },
		Comment = { fg = palette.subtle, italic = styles.italic },
		Conditional = { fg = palette.pine },
		Constant = { fg = palette.gold },
		Debug = { fg = palette.rose },
		Define = { fg = palette.iris },
		Delimiter = { fg = palette.subtle },
		Error = { fg = palette.love },
		Exception = { fg = palette.pine },
		Float = { fg = palette.gold },
		Function = { fg = palette.rose },
		Identifier = { fg = palette.text },
		Include = { fg = palette.pine },
		Keyword = { fg = palette.pine },
		Label = { fg = palette.foam },
		LspCodeLens = { fg = palette.subtle },
		LspCodeLensSeparator = { fg = palette.muted },
		LspInlayHint = { fg = palette.muted, bg = palette.muted, blend = 10 },
		LspReferenceRead = { bg = palette.highlight_med },
		LspReferenceText = { bg = palette.highlight_med },
		LspReferenceWrite = { bg = palette.highlight_med },
		Macro = { fg = palette.iris },
		Number = { fg = palette.gold },
		Operator = { fg = palette.subtle },
		PreCondit = { fg = palette.iris },
		PreProc = { link = "PreCondit" },
		Repeat = { fg = palette.pine },
		Special = { fg = palette.foam },
		SpecialChar = { link = "Special" },
		SpecialComment = { fg = palette.iris },
		Statement = { fg = palette.pine, bold = styles.bold },
		StorageClass = { fg = palette.foam },
		String = { fg = palette.gold },
		Structure = { fg = palette.foam },
		Tag = { fg = palette.foam },
		Todo = { fg = palette.rose, bg = palette.rose, blend = 20 },
		Type = { fg = palette.foam },
		TypeDef = { link = "Type" },
		Underlined = { fg = palette.iris, underline = true },
		Added = { fg = groups.git_add },
		Changed = { fg = groups.git_change },
		Removed = { fg = groups.git_delete },

		healthError = { fg = groups.error },
		healthSuccess = { fg = groups.info },
		healthWarning = { fg = groups.warn },

		htmlArg = { fg = palette.iris },
		htmlBold = { bold = styles.bold },
		htmlEndTag = { fg = palette.subtle },
		htmlH1 = { link = "markdownH1" },
		htmlH2 = { link = "markdownH2" },
		htmlH3 = { link = "markdownH3" },
		htmlH4 = { link = "markdownH4" },
		htmlH5 = { link = "markdownH5" },
		htmlItalic = { italic = styles.italic },
		htmlLink = { link = "markdownUrl" },
		htmlTag = { fg = palette.subtle },
		htmlTagN = { fg = palette.text },
		htmlTagName = { fg = palette.foam },

		markdownDelimiter = { fg = palette.subtle },
		markdownH1 = { fg = groups.h1, bold = styles.bold },
		markdownH1Delimiter = { link = "markdownH1" },
		markdownH2 = { fg = groups.h2, bold = styles.bold },
		markdownH2Delimiter = { link = "markdownH2" },
		markdownH3 = { fg = groups.h3, bold = styles.bold },
		markdownH3Delimiter = { link = "markdownH3" },
		markdownH4 = { fg = groups.h4, bold = styles.bold },
		markdownH4Delimiter = { link = "markdownH4" },
		markdownH5 = { fg = groups.h5, bold = styles.bold },
		markdownH5Delimiter = { link = "markdownH5" },
		markdownH6 = { fg = groups.h6, bold = styles.bold },
		markdownH6Delimiter = { link = "markdownH6" },
		markdownLinkText = { link = "markdownUrl" },
		markdownUrl = { fg = groups.link, sp = groups.link, underline = true },

		mkdCode = { fg = palette.foam, italic = styles.italic },
		mkdCodeDelimiter = { fg = palette.rose },
		mkdCodeEnd = { fg = palette.foam },
		mkdCodeStart = { fg = palette.foam },
		mkdFootnotes = { fg = palette.foam },
		mkdID = { fg = palette.foam, underline = true },
		mkdInlineURL = { link = "markdownUrl" },
		mkdLink = { link = "markdownUrl" },
		mkdLinkDef = { link = "markdownUrl" },
		mkdListItemLine = { fg = palette.text },
		mkdRule = { fg = palette.subtle },
		mkdURL = { link = "markdownUrl" },

		-- Treesitter (see :help treesitter-highlight-groups)
		["@variable"] = { fg = palette.text, italic = styles.italic },
		["@variable.builtin"] = { fg = palette.love, italic = styles.italic, bold = styles.bold },
		["@variable.parameter"] = { fg = palette.iris, italic = styles.italic },
		["@variable.parameter.builtin"] = { fg = palette.iris, italic = styles.italic, bold = styles.bold },
		["@variable.member"] = { fg = palette.foam },

		["@constant"] = { fg = palette.gold },
		["@constant.builtin"] = { fg = palette.gold, bold = styles.bold },
		["@constant.macro"] = { fg = palette.gold },

		["@module"] = { fg = palette.text },
		["@module.builtin"] = { fg = palette.text, bold = styles.bold },
		["@label"] = { link = "Label" },

		["@string"] = { link = "String" },
		-- ["@string.documentation"] = {},
		["@string.regexp"] = { fg = palette.iris },
		["@string.escape"] = { fg = palette.pine },
		["@string.special"] = { link = "String" },
		["@string.special.symbol"] = { link = "Identifier" },
		["@string.special.url"] = { fg = groups.link },
		-- ["@string.special.path"] = {},

		["@character"] = { link = "Character" },
		["@character.special"] = { link = "Character" },

		["@boolean"] = { link = "Boolean" },
		["@number"] = { link = "Number" },
		["@number.float"] = { link = "Number" },
		["@float"] = { link = "Number" },

		["@type"] = { fg = palette.foam },
		["@type.builtin"] = { fg = palette.foam, bold = styles.bold },
		-- ["@type.definition"] = {},

		["@attribute"] = { fg = palette.iris },
		["@attribute.builtin"] = { fg = palette.iris, bold = styles.bold },
		["@property"] = { fg = palette.foam, italic = styles.italic },

		["@function"] = { fg = palette.rose },
		["@function.builtin"] = { fg = palette.rose, bold = styles.bold },
		-- ["@function.call"] = {},
		["@function.macro"] = { link = "Function" },

		["@function.method"] = { fg = palette.rose },
		["@function.method.call"] = { fg = palette.iris },

		["@constructor"] = { fg = palette.foam },
		["@operator"] = { link = "Operator" },

		["@keyword"] = { link = "Keyword" },
		-- ["@keyword.coroutine"] = {},
		-- ["@keyword.function"] = {},
		["@keyword.operator"] = { fg = palette.subtle },
		["@keyword.import"] = { fg = palette.pine },
		["@keyword.storage"] = { fg = palette.foam },
		["@keyword.repeat"] = { fg = palette.pine },
		["@keyword.return"] = { fg = palette.pine },
		["@keyword.debug"] = { fg = palette.rose },
		["@keyword.exception"] = { fg = palette.pine },

		["@keyword.conditional"] = { fg = palette.pine },
		["@keyword.conditional.ternary"] = { fg = palette.pine },

		["@keyword.directive"] = { fg = palette.iris },
		["@keyword.directive.define"] = { fg = palette.iris },

		-- Punctuation
		["@punctuation.delimiter"] = { fg = palette.subtle },
		["@punctuation.bracket"] = { fg = palette.subtle },
		["@punctuation.special"] = { fg = palette.subtle },

		-- Comments
		["@comment"] = { link = "Comment" },
		-- ["@comment.documentation"] = {},

		["@comment.error"] = { fg = groups.error },
		["@comment.warning"] = { fg = groups.warn },
		["@comment.todo"] = { fg = groups.todo, bg = groups.todo, blend = 15 },
		["@comment.hint"] = { fg = groups.hint, bg = groups.hint, blend = 15 },
		["@comment.info"] = { fg = groups.info, bg = groups.info, blend = 15 },
		["@comment.note"] = { fg = groups.note, bg = groups.note, blend = 15 },

		-- Markup
		["@markup.strong"] = { bold = styles.bold },
		["@markup.italic"] = { italic = styles.italic },
		["@markup.strikethrough"] = { strikethrough = true },
		["@markup.underline"] = { underline = true },

		["@markup.heading"] = { fg = palette.foam, bold = styles.bold },

		["@markup.quote"] = { fg = palette.text },
		["@markup.math"] = { link = "Special" },
		["@markup.environment"] = { link = "Macro" },
		["@markup.environment.name"] = { link = "@type" },

		-- ["@markup.link"] = {},
		["@markup.link.markdown_inline"] = { fg = palette.subtle },
		["@markup.link.label.markdown_inline"] = { fg = palette.foam },
		["@markup.link.url"] = { fg = groups.link },

		-- ["@markup.raw"] = { bg = palette.surface },
		-- ["@markup.raw.block"] = { bg = palette.surface },
		["@markup.raw.delimiter.markdown"] = { fg = palette.subtle },

		["@markup.list"] = { fg = palette.pine },
		["@markup.list.checked"] = { fg = palette.foam, bg = palette.foam, blend = 10 },
		["@markup.list.unchecked"] = { fg = palette.text },

		-- Markdown headings
		["@markup.heading.1.markdown"] = { link = "markdownH1" },
		["@markup.heading.2.markdown"] = { link = "markdownH2" },
		["@markup.heading.3.markdown"] = { link = "markdownH3" },
		["@markup.heading.4.markdown"] = { link = "markdownH4" },
		["@markup.heading.5.markdown"] = { link = "markdownH5" },
		["@markup.heading.6.markdown"] = { link = "markdownH6" },
		["@markup.heading.1.marker.markdown"] = { link = "markdownH1Delimiter" },
		["@markup.heading.2.marker.markdown"] = { link = "markdownH2Delimiter" },
		["@markup.heading.3.marker.markdown"] = { link = "markdownH3Delimiter" },
		["@markup.heading.4.marker.markdown"] = { link = "markdownH4Delimiter" },
		["@markup.heading.5.marker.markdown"] = { link = "markdownH5Delimiter" },
		["@markup.heading.6.marker.markdown"] = { link = "markdownH6Delimiter" },

		["@diff.plus"] = { fg = groups.git_add, bg = groups.git_add, blend = 20 },
		["@diff.minus"] = { fg = groups.git_delete, bg = groups.git_delete, blend = 20 },
		["@diff.delta"] = { bg = groups.git_change, blend = 20 },

		["@tag"] = { link = "Tag" },
		["@tag.attribute"] = { fg = palette.iris },
		["@tag.delimiter"] = { fg = palette.subtle },

		-- Non-highlighting captures
		-- ["@none"] = {},
		["@conceal"] = { link = "Conceal" },
		["@conceal.markdown"] = { fg = palette.subtle },

		-- ["@spell"] = {},
		-- ["@nospell"] = {},

		-- Semantic tokens (LSP)
		["@lsp.type.comment"] = {},
		["@lsp.type.comment.c"] = { link = "@comment" },
		["@lsp.type.comment.cpp"] = { link = "@comment" },
		["@lsp.type.enum"] = { link = "@type" },
		["@lsp.type.interface"] = { link = "@interface" },
		["@lsp.type.keyword"] = { link = "@keyword" },
		["@lsp.type.namespace"] = { link = "@namespace" },
		["@lsp.type.namespace.python"] = { link = "@variable" },
		["@lsp.type.parameter"] = { link = "@parameter" },
		["@lsp.type.property"] = { link = "@property" },
		["@lsp.type.variable"] = {}, -- defer to treesitter for regular variables
		["@lsp.type.variable.svelte"] = { link = "@variable" },
		["@lsp.typemod.function.defaultLibrary"] = { link = "@function.builtin" },
		["@lsp.typemod.operator.injected"] = { link = "@operator" },
		["@lsp.typemod.string.injected"] = { link = "@string" },
		["@lsp.typemod.variable.constant"] = { link = "@constant" },
		["@lsp.typemod.variable.defaultLibrary"] = { link = "@variable.builtin" },
		["@lsp.typemod.variable.injected"] = { link = "@variable" },

		-- Plugins
		-- romgrk/barbar.nvim
		BufferCurrent = { fg = palette.text, bg = palette.overlay },
		BufferCurrentIndex = { fg = palette.text, bg = palette.overlay },
		BufferCurrentMod = { fg = palette.foam, bg = palette.overlay },
		BufferCurrentSign = { fg = palette.subtle, bg = palette.overlay },
		BufferCurrentTarget = { fg = palette.gold, bg = palette.overlay },
		BufferInactive = { fg = palette.subtle },
		BufferInactiveIndex = { fg = palette.subtle },
		BufferInactiveMod = { fg = palette.foam },
		BufferInactiveSign = { fg = palette.muted },
		BufferInactiveTarget = { fg = palette.gold },
		BufferTabpageFill = { fg = "NONE", bg = "NONE" },
		BufferVisible = { fg = palette.subtle },
		BufferVisibleIndex = { fg = palette.subtle },
		BufferVisibleMod = { fg = palette.foam },
		BufferVisibleSign = { fg = palette.muted },
		BufferVisibleTarget = { fg = palette.gold },

		-- lewis6991/gitsigns.nvim
		GitSignsAdd = { fg = groups.git_add, bg = "NONE" },
		GitSignsChange = { fg = groups.git_change, bg = "NONE" },
		GitSignsDelete = { fg = groups.git_delete, bg = "NONE" },
		SignAdd = { fg = groups.git_add, bg = "NONE" },
		SignChange = { fg = groups.git_change, bg = "NONE" },
		SignDelete = { fg = groups.git_delete, bg = "NONE" },

		-- mvllow/modes.nvim
		ModesCopy = { bg = palette.gold },
		ModesDelete = { bg = palette.love },
		ModesFormat = { bg = palette.rose },
		ModesInsert = { bg = palette.foam },
		ModesReplace = { bg = palette.pine },
		ModesVisual = { bg = palette.iris },

		-- kyazdani42/nvim-tree.lua
		NvimTreeEmptyFolderName = { fg = palette.muted },
		NvimTreeFileDeleted = { fg = groups.git_delete },
		NvimTreeFileDirty = { fg = groups.git_dirty },
		NvimTreeFileMerge = { fg = groups.git_merge },
		NvimTreeFileNew = { fg = palette.foam },
		NvimTreeFileRenamed = { fg = groups.git_rename },
		NvimTreeFileStaged = { fg = groups.git_stage },
		NvimTreeFolderIcon = { fg = palette.subtle },
		NvimTreeFolderName = { fg = palette.foam },
		NvimTreeGitDeleted = { fg = groups.git_delete },
		NvimTreeGitDirty = { fg = groups.git_dirty },
		NvimTreeGitIgnored = { fg = groups.git_ignore },
		NvimTreeGitMerge = { fg = groups.git_merge },
		NvimTreeGitNew = { fg = groups.git_add },
		NvimTreeGitRenamed = { fg = groups.git_rename },
		NvimTreeGitStaged = { fg = groups.git_stage },
		NvimTreeImageFile = { fg = palette.text },
		NvimTreeNormal = { link = "Normal" },
		NvimTreeOpenedFile = { fg = palette.text, bg = palette.overlay },
		NvimTreeOpenedFolderName = { link = "NvimTreeFolderName" },
		NvimTreeRootFolder = { fg = palette.foam, bold = styles.bold },
		NvimTreeSpecialFile = { link = "NvimTreeNormal" },
		NvimTreeWindowPicker = { link = "StatusLineTerm" },

		-- nvim-neotest/neotest
		NeotestAdapterName = { fg = palette.iris },
		NeotestBorder = { fg = palette.highlight_med },
		NeotestDir = { fg = palette.foam },
		NeotestExpandMarker = { fg = palette.highlight_med },
		NeotestFailed = { fg = palette.love },
		NeotestFile = { fg = palette.text },
		NeotestFocused = { fg = palette.gold, bg = palette.highlight_med },
		NeotestIndent = { fg = palette.highlight_med },
		NeotestMarked = { fg = palette.rose, bold = styles.bold },
		NeotestNamespace = { fg = palette.gold },
		NeotestPassed = { fg = palette.pine },
		NeotestRunning = { fg = palette.gold },
		NeotestWinSelect = { fg = palette.muted },
		NeotestSkipped = { fg = palette.subtle },
		NeotestTarget = { fg = palette.love },
		NeotestTest = { fg = palette.gold },
		NeotestUnknown = { fg = palette.subtle },
		NeotestWatching = { fg = palette.iris },

		-- nvim-neo-tree/neo-tree.nvim
		NeoTreeGitAdded = { fg = groups.git_add },
		NeoTreeGitConflict = { fg = groups.git_merge },
		NeoTreeGitDeleted = { fg = groups.git_delete },
		NeoTreeGitIgnored = { fg = groups.git_ignore },
		NeoTreeGitModified = { fg = groups.git_dirty },
		NeoTreeGitRenamed = { fg = groups.git_rename },
		NeoTreeGitUntracked = { fg = groups.git_untracked },
		NeoTreeTabActive = { fg = palette.text, bg = palette.overlay },
		NeoTreeTabInactive = { fg = palette.subtle },
		NeoTreeTabSeparatorActive = { link = "WinSeparator" },
		NeoTreeTabSeparatorInactive = { link = "WinSeparator" },
		NeoTreeTitleBar = { link = "StatusLineTerm" },

		-- folke/flash.nvim
		FlashLabel = { fg = palette.base, bg = palette.love },

		-- folke/which-key.nvim
		WhichKey = { fg = palette.iris },
		WhichKeyBorder = make_border(),
		WhichKeyDesc = { fg = palette.gold },
		WhichKeyFloat = { bg = groups.panel },
		WhichKeyGroup = { fg = palette.foam },
		WhichKeyIcon = { fg = palette.pine },
		WhichKeyIconAzure = { fg = palette.pine },
		WhichKeyIconBlue = { fg = palette.pine },
		WhichKeyIconCyan = { fg = palette.foam },
		WhichKeyIconGreen = { fg = palette.leaf },
		WhichKeyIconGrey = { fg = palette.subtle },
		WhichKeyIconOrange = { fg = palette.rose },
		WhichKeyIconPurple = { fg = palette.iris },
		WhichKeyIconRed = { fg = palette.love },
		WhichKeyIconYellow = { fg = palette.gold },
		WhichKeyNormal = { link = "NormalFloat" },
		WhichKeySeparator = { fg = palette.subtle },
		WhichKeyTitle = { link = "FloatTitle" },
		WhichKeyValue = { fg = palette.rose },

		-- lukas-reineke/indent-blankline.nvim
		IblIndent = { fg = palette.overlay },
		IblScope = { fg = palette.foam },
		IblWhitespace = { fg = palette.overlay },

		-- hrsh7th/nvim-cmp
		CmpItemAbbr = { fg = palette.subtle },
		CmpItemAbbrDeprecated = { fg = palette.subtle, strikethrough = true },
		CmpItemAbbrMatch = { fg = palette.text, bold = styles.bold },
		CmpItemAbbrMatchFuzzy = { fg = palette.text, bold = styles.bold },
		CmpItemKind = { fg = palette.subtle },
		CmpItemKindClass = { link = "StorageClass" },
		CmpItemKindFunction = { link = "Function" },
		CmpItemKindInterface = { link = "Type" },
		CmpItemKindMethod = { link = "PreProc" },
		CmpItemKindSnippet = { link = "String" },
		CmpItemKindVariable = { link = "Identifier" },

		-- NeogitOrg/neogit
		-- https://github.com/NeogitOrg/neogit/blob/master/lua/neogit/lib/hl.lua#L109-L198
		NeogitChangeAdded = { fg = groups.git_add, bold = styles.bold, italic = styles.italic },
		NeogitChangeBothModified = { fg = groups.git_change, bold = styles.bold, italic = styles.italic },
		NeogitChangeCopied = { fg = groups.git_untracked, bold = styles.bold, italic = styles.italic },
		NeogitChangeDeleted = { fg = groups.git_delete, bold = styles.bold, italic = styles.italic },
		NeogitChangeModified = { fg = groups.git_change, bold = styles.bold, italic = styles.italic },
		NeogitChangeNewFile = { fg = groups.git_stage, bold = styles.bold, italic = styles.italic },
		NeogitChangeRenamed = { fg = groups.git_rename, bold = styles.bold, italic = styles.italic },
		NeogitChangeUpdated = { fg = groups.git_change, bold = styles.bold, italic = styles.italic },
		NeogitDiffAddHighlight = { link = "DiffAdd" },
		NeogitDiffContextHighlight = { bg = palette.surface },
		NeogitDiffDeleteHighlight = { link = "DiffDelete" },
		NeogitFilePath = { fg = palette.foam, italic = styles.italic },
		NeogitHunkHeader = { bg = groups.panel },
		NeogitHunkHeaderHighlight = { bg = groups.panel },

		-- vimwiki/vimwiki
		VimwikiHR = { fg = palette.subtle },
		VimwikiHeader1 = { link = "markdownH1" },
		VimwikiHeader2 = { link = "markdownH2" },
		VimwikiHeader3 = { link = "markdownH3" },
		VimwikiHeader4 = { link = "markdownH4" },
		VimwikiHeader5 = { link = "markdownH5" },
		VimwikiHeader6 = { link = "markdownH6" },
		VimwikiHeaderChar = { fg = palette.subtle },
		VimwikiLink = { link = "markdownUrl" },
		VimwikiList = { fg = palette.iris },
		VimwikiNoExistsLink = { fg = palette.love },

		-- nvim-neorg/neorg
		NeorgHeading1Prefix = { link = "markdownH1Delimiter" },
		NeorgHeading1Title = { link = "markdownH1" },
		NeorgHeading2Prefix = { link = "markdownH2Delimiter" },
		NeorgHeading2Title = { link = "markdownH2" },
		NeorgHeading3Prefix = { link = "markdownH3Delimiter" },
		NeorgHeading3Title = { link = "markdownH3" },
		NeorgHeading4Prefix = { link = "markdownH4Delimiter" },
		NeorgHeading4Title = { link = "markdownH4" },
		NeorgHeading5Prefix = { link = "markdownH5Delimiter" },
		NeorgHeading5Title = { link = "markdownH5" },
		NeorgHeading6Prefix = { link = "markdownH6Delimiter" },
		NeorgHeading6Title = { link = "markdownH6" },
		NeorgMarkerTitle = { fg = palette.foam, bold = styles.bold },

		-- tami5/lspsaga.nvim (fork of glepnir/lspsaga.nvim)
		DefinitionCount = { fg = palette.rose },
		DefinitionIcon = { fg = palette.rose },
		DefinitionPreviewTitle = { fg = palette.rose, bold = styles.bold },
		LspFloatWinBorder = make_border(),
		LspFloatWinNormal = { bg = groups.panel },
		LspSagaAutoPreview = { fg = palette.subtle },
		LspSagaCodeActionBorder = make_border(palette.rose),
		LspSagaCodeActionContent = { fg = palette.foam },
		LspSagaCodeActionTitle = { fg = palette.gold, bold = styles.bold },
		LspSagaCodeActionTruncateLine = { link = "LspSagaCodeActionBorder" },
		LspSagaDefPreviewBorder = make_border(),
		LspSagaDiagnosticBorder = make_border(palette.gold),
		LspSagaDiagnosticHeader = { fg = palette.foam, bold = styles.bold },
		LspSagaDiagnosticTruncateLine = { link = "LspSagaDiagnosticBorder" },
		LspSagaDocTruncateLine = { link = "LspSagaHoverBorder" },
		LspSagaFinderSelection = { fg = palette.gold },
		LspSagaHoverBorder = { link = "LspFloatWinBorder" },
		LspSagaLspFinderBorder = { link = "LspFloatWinBorder" },
		LspSagaRenameBorder = make_border(palette.pine),
		LspSagaRenamePromptPrefix = { fg = palette.love },
		LspSagaShTruncateLine = { link = "LspSagaSignatureHelpBorder" },
		LspSagaSignatureHelpBorder = make_border(palette.foam),
		ReferencesCount = { fg = palette.rose },
		ReferencesIcon = { fg = palette.rose },
		SagaShadow = { bg = palette.overlay },
		TargetWord = { fg = palette.iris },

		-- ray-x/lsp_signature.nvim
		LspSignatureActiveParameter = { bg = palette.overlay },

		-- rlane/pounce.nvim
		PounceAccept = { fg = palette.love, bg = palette.love, blend = 20 },
		PounceAcceptBest = { fg = palette.gold, bg = palette.gold, blend = 20 },
		PounceGap = { link = "Search" },
		PounceMatch = { link = "Search" },

		-- ggandor/leap.nvim
		LeapLabelPrimary = { link = "IncSearch" },
		LeapLabelSecondary = { link = "StatusLineTerm" },
		LeapMatch = { link = "MatchParen" },

		-- phaazon/hop.nvim
		-- smoka7/hop.nvim
		HopNextKey = { fg = palette.love, bg = palette.love, blend = 20 },
		HopNextKey1 = { fg = palette.foam, bg = palette.foam, blend = 20 },
		HopNextKey2 = { fg = palette.pine, bg = palette.pine, blend = 20 },
		HopUnmatched = { fg = palette.muted },

		-- nvim-telescope/telescope.nvim
		TelescopeBorder = make_border(),
		TelescopeMatching = { fg = palette.rose },
		TelescopeNormal = { link = "NormalFloat" },
		TelescopePromptNormal = { link = "TelescopeNormal" },
		TelescopePromptPrefix = { fg = palette.subtle },
		TelescopeSelection = { fg = palette.text, bg = palette.overlay },
		TelescopeSelectionCaret = { fg = palette.rose, bg = palette.overlay },
		TelescopeTitle = { fg = palette.foam, bold = styles.bold },

		-- ibhagwan/fzf-lua
		FzfLuaBorder = make_border(),
		FzfLuaBufFlagAlt = { fg = palette.subtle },
		FzfLuaBufFlagCur = { fg = palette.subtle },
		FzfLuaCursorLine = { fg = palette.text, bg = palette.overlay },
		FzfLuaFilePart = { fg = palette.text },
		FzfLuaHeaderBind = { fg = palette.rose },
		FzfLuaHeaderText = { fg = palette.love },
		FzfLuaNormal = { link = "NormalFloat" },
		FzfLuaTitle = { link = "FloatTitle" },

		-- rcarriga/nvim-notify
		NotifyBackground = { link = "NormalFloat" },
		NotifyDEBUGBody = { link = "NormalFloat" },
		NotifyDEBUGBorder = make_border(),
		NotifyDEBUGIcon = { link = "NotifyDEBUGTitle" },
		NotifyDEBUGTitle = { fg = palette.muted },
		NotifyERRORBody = { link = "NormalFloat" },
		NotifyERRORBorder = make_border(groups.error),
		NotifyERRORIcon = { link = "NotifyERRORTitle" },
		NotifyERRORTitle = { fg = groups.error },
		NotifyINFOBody = { link = "NormalFloat" },
		NotifyINFOBorder = make_border(groups.info),
		NotifyINFOIcon = { link = "NotifyINFOTitle" },
		NotifyINFOTitle = { fg = groups.info },
		NotifyTRACEBody = { link = "NormalFloat" },
		NotifyTRACEBorder = make_border(palette.iris),
		NotifyTRACEIcon = { link = "NotifyTRACETitle" },
		NotifyTRACETitle = { fg = palette.iris },
		NotifyWARNBody = { link = "NormalFloat" },
		NotifyWARNBorder = make_border(groups.warn),
		NotifyWARNIcon = { link = "NotifyWARNTitle" },
		NotifyWARNTitle = { fg = groups.warn },

		-- rcarriga/nvim-dap-ui
		DapUIBreakpointsCurrentLine = { fg = palette.gold, bold = styles.bold },
		DapUIBreakpointsDisabledLine = { fg = palette.muted },
		DapUIBreakpointsInfo = { link = "DapUIThread" },
		DapUIBreakpointsLine = { link = "DapUIBreakpointsPath" },
		DapUIBreakpointsPath = { fg = palette.foam },
		DapUIDecoration = { link = "DapUIBreakpointsPath" },
		DapUIFloatBorder = make_border(),
		DapUIFrameName = { fg = palette.text },
		DapUILineNumber = { link = "DapUIBreakpointsPath" },
		DapUIModifiedValue = { fg = palette.foam, bold = styles.bold },
		DapUIScope = { link = "DapUIBreakpointsPath" },
		DapUISource = { fg = palette.iris },
		DapUIStoppedThread = { link = "DapUIBreakpointsPath" },
		DapUIThread = { fg = palette.gold },
		DapUIValue = { fg = palette.text },
		DapUIVariable = { fg = palette.text },
		DapUIType = { fg = palette.iris },
		DapUIWatchesEmpty = { fg = palette.love },
		DapUIWatchesError = { link = "DapUIWatchesEmpty" },
		DapUIWatchesValue = { link = "DapUIThread" },

		-- glepnir/dashboard-nvim
		DashboardCenter = { fg = palette.gold },
		DashboardFooter = { fg = palette.iris },
		DashboardHeader = { fg = palette.pine },
		DashboardShortcut = { fg = palette.love },

		-- SmiteshP/nvim-navic
		NavicIconsArray = { fg = palette.gold },
		NavicIconsBoolean = { fg = palette.rose },
		NavicIconsClass = { fg = palette.foam },
		NavicIconsConstant = { fg = palette.gold },
		NavicIconsConstructor = { fg = palette.gold },
		NavicIconsEnum = { fg = palette.gold },
		NavicIconsEnumMember = { fg = palette.foam },
		NavicIconsEvent = { fg = palette.gold },
		NavicIconsField = { fg = palette.foam },
		NavicIconsFile = { fg = palette.muted },
		NavicIconsFunction = { fg = palette.pine },
		NavicIconsInterface = { fg = palette.foam },
		NavicIconsKey = { fg = palette.iris },
		NavicIconsKeyword = { fg = palette.pine },
		NavicIconsMethod = { fg = palette.iris },
		NavicIconsModule = { fg = palette.rose },
		NavicIconsNamespace = { fg = palette.muted },
		NavicIconsNull = { fg = palette.love },
		NavicIconsNumber = { fg = palette.gold },
		NavicIconsObject = { fg = palette.gold },
		NavicIconsOperator = { fg = palette.subtle },
		NavicIconsPackage = { fg = palette.muted },
		NavicIconsProperty = { fg = palette.foam },
		NavicIconsString = { fg = palette.gold },
		NavicIconsStruct = { fg = palette.foam },
		NavicIconsTypeParameter = { fg = palette.foam },
		NavicIconsVariable = { fg = palette.text },
		NavicSeparator = { fg = palette.subtle },
		NavicText = { fg = palette.subtle },

		-- folke/noice.nvim
		NoiceCursor = { fg = palette.highlight_high, bg = palette.text },

		-- folke/trouble.nvim
		TroubleText = { fg = palette.subtle },
		TroubleCount = { fg = palette.iris, bg = palette.surface },
		TroubleNormal = { fg = palette.text, bg = groups.panel },

		-- echasnovski/mini.nvim
		MiniAnimateCursor = { reverse = true, nocombine = true },
		MiniAnimateNormalFloat = { link = "NormalFloat" },

		MiniClueBorder = { link = "FloatBorder" },
		MiniClueDescGroup = { link = "DiagnosticFloatingWarn" },
		MiniClueDescSingle = { link = "NormalFloat" },
		MiniClueNextKey = { link = "DiagnosticFloatingHint" },
		MiniClueNextKeyWithPostkeys = { link = "DiagnosticFloatingError" },
		MiniClueSeparator = { link = "DiagnosticFloatingInfo" },
		MiniClueTitle = { bg = groups.panel, bold = styles.bold },

		MiniCompletionActiveParameter = { underline = true },

		MiniCursorword = { underline = true },
		MiniCursorwordCurrent = { underline = true },

		MiniDepsChangeAdded = { fg = groups.git_add },
		MiniDepsChangeRemoved = { fg = groups.git_delete },
		MiniDepsHint = { link = "DiagnosticHint" },
		MiniDepsInfo = { link = "DiagnosticInfo" },
		MiniDepsMsgBreaking = { link = "DiagnosticWarn" },
		MiniDepsPlaceholder = { link = "Comment" },
		MiniDepsTitle = { link = "Title" },
		MiniDepsTitleError = { link = "DiffDelete" },
		MiniDepsTitleSame = { link = "DiffText" },
		MiniDepsTitleUpdate = { link = "DiffAdd" },

		MiniDiffOverAdd = { fg = groups.git_add, bg = groups.git_add, blend = 20 },
		MiniDiffOverChange = { fg = groups.git_change, bg = groups.git_change, blend = 20 },
		MiniDiffOverContext = { bg = palette.surface },
		MiniDiffOverDelete = { fg = groups.git_delete, bg = groups.git_delete, blend = 20 },
		MiniDiffSignAdd = { fg = groups.git_add },
		MiniDiffSignChange = { fg = groups.git_change },
		MiniDiffSignDelete = { fg = groups.git_delete },

		MiniFilesBorder = { link = "FloatBorder" },
		MiniFilesBorderModified = { link = "DiagnosticFloatingWarn" },
		MiniFilesCursorLine = { link = "CursorLine" },
		MiniFilesDirectory = { link = "Directory" },
		MiniFilesFile = { fg = palette.text },
		MiniFilesNormal = { link = "NormalFloat" },
		MiniFilesTitle = { link = "FloatTitle" },
		MiniFilesTitleFocused = { fg = palette.rose, bg = groups.panel, bold = styles.bold },

		MiniHipatternsFixme = { fg = palette.base, bg = groups.error, bold = styles.bold },
		MiniHipatternsHack = { fg = palette.base, bg = groups.warn, bold = styles.bold },
		MiniHipatternsNote = { fg = palette.base, bg = groups.info, bold = styles.bold },
		MiniHipatternsTodo = { fg = palette.base, bg = groups.hint, bold = styles.bold },

		MiniIconsAzure = { fg = palette.foam },
		MiniIconsBlue = { fg = palette.pine },
		MiniIconsCyan = { fg = palette.foam },
		MiniIconsGreen = { fg = palette.leaf },
		MiniIconsGrey = { fg = palette.subtle },
		MiniIconsOrange = { fg = palette.rose },
		MiniIconsPurple = { fg = palette.iris },
		MiniIconsRed = { fg = palette.love },
		MiniIconsYellow = { fg = palette.gold },

		MiniIndentscopeSymbol = { fg = palette.muted },
		MiniIndentscopeSymbolOff = { fg = palette.gold },

		MiniJump = { sp = palette.gold, undercurl = true },

		MiniJump2dDim = { fg = palette.subtle },
		MiniJump2dSpot = { fg = palette.gold, bold = styles.bold, nocombine = true },
		MiniJump2dSpotAhead = { fg = palette.foam, bg = palette.surface, nocombine = true },
		MiniJump2dSpotUnique = { fg = palette.rose, bold = styles.bold, nocombine = true },

		MiniMapNormal = { link = "NormalFloat" },
		MiniMapSymbolCount = { link = "Special" },
		MiniMapSymbolLine = { link = "Title" },
		MiniMapSymbolView = { link = "Delimiter" },

		MiniNotifyBorder = { link = "FloatBorder" },
		MiniNotifyNormal = { link = "NormalFloat" },
		MiniNotifyTitle = { link = "FloatTitle" },

		MiniOperatorsExchangeFrom = { link = "IncSearch" },

		MiniPickBorder = { link = "FloatBorder" },
		MiniPickBorderBusy = { link = "DiagnosticFloatingWarn" },
		MiniPickBorderText = { bg = groups.panel },
		MiniPickIconDirectory = { link = "Directory" },
		MiniPickIconFile = { link = "MiniPickNormal" },
		MiniPickHeader = { link = "DiagnosticFloatingHint" },
		MiniPickMatchCurrent = { link = "CursorLine" },
		MiniPickMatchMarked = { link = "Visual" },
		MiniPickMatchRanges = { fg = palette.foam },
		MiniPickNormal = { link = "NormalFloat" },
		MiniPickPreviewLine = { link = "CursorLine" },
		MiniPickPreviewRegion = { link = "IncSearch" },
		MiniPickPrompt = { bg = groups.panel, bold = styles.bold },

		MiniStarterCurrent = { nocombine = true },
		MiniStarterFooter = { fg = palette.subtle },
		MiniStarterHeader = { link = "Title" },
		MiniStarterInactive = { link = "Comment" },
		MiniStarterItem = { link = "Normal" },
		MiniStarterItemBullet = { link = "Delimiter" },
		MiniStarterItemPrefix = { link = "WarningMsg" },
		MiniStarterSection = { fg = palette.rose },
		MiniStarterQuery = { link = "MoreMsg" },

		MiniStatuslineDevinfo = { fg = palette.subtle, bg = palette.overlay },
		MiniStatuslineFileinfo = { link = "MiniStatuslineDevinfo" },
		MiniStatuslineFilename = { fg = palette.muted, bg = palette.surface },
		MiniStatuslineInactive = { link = "MiniStatuslineFilename" },
		MiniStatuslineModeCommand = { fg = palette.base, bg = palette.love, bold = styles.bold },
		MiniStatuslineModeInsert = { fg = palette.base, bg = palette.foam, bold = styles.bold },
		MiniStatuslineModeNormal = { fg = palette.base, bg = palette.rose, bold = styles.bold },
		MiniStatuslineModeOther = { fg = palette.base, bg = palette.rose, bold = styles.bold },
		MiniStatuslineModeReplace = { fg = palette.base, bg = palette.pine, bold = styles.bold },
		MiniStatuslineModeVisual = { fg = palette.base, bg = palette.iris, bold = styles.bold },

		MiniSurround = { link = "IncSearch" },

		MiniTablineCurrent = { fg = palette.text, bg = palette.overlay, bold = styles.bold },
		MiniTablineFill = { link = "TabLineFill" },
		MiniTablineHidden = { fg = palette.subtle, bg = groups.panel },
		MiniTablineModifiedCurrent = { fg = palette.overlay, bg = palette.text, bold = styles.bold },
		MiniTablineModifiedHidden = { fg = groups.panel, bg = palette.subtle },
		MiniTablineModifiedVisible = { fg = groups.panel, bg = palette.text },
		MiniTablineTabpagesection = { link = "Search" },
		MiniTablineVisible = { fg = palette.text, bg = groups.panel },

		MiniTestEmphasis = { bold = styles.bold },
		MiniTestFail = { fg = palette.love, bold = styles.bold },
		MiniTestPass = { fg = palette.foam, bold = styles.bold },

		MiniTrailspace = { bg = palette.love },

		-- goolord/alpha-nvim
		AlphaButtons = { fg = palette.foam },
		AlphaFooter = { fg = palette.gold },
		AlphaHeader = { fg = palette.pine },
		AlphaShortcut = { fg = palette.rose },

		-- github/copilot.vim
		CopilotSuggestion = { fg = palette.muted, italic = styles.italic },

		-- nvim-treesitter/nvim-treesitter-context
		TreesitterContext = { bg = palette.overlay },
		TreesitterContextLineNumber = { fg = palette.rose, bg = palette.overlay },

		-- RRethy/vim-illuminate
		IlluminatedWordRead = { link = "LspReferenceRead" },
		IlluminatedWordText = { link = "LspReferenceText" },
		IlluminatedWordWrite = { link = "LspReferenceWrite" },

		-- HiPhish/rainbow-delimiters.nvim
		RainbowDelimiterBlue = { fg = palette.pine },
		RainbowDelimiterCyan = { fg = palette.foam },
		RainbowDelimiterGreen = { fg = palette.leaf },
		RainbowDelimiterOrange = { fg = palette.rose },
		RainbowDelimiterRed = { fg = palette.love },
		RainbowDelimiterViolet = { fg = palette.iris },
		RainbowDelimiterYellow = { fg = palette.gold },

		-- MeanderingProgrammer/render-markdown.nvim
		RenderMarkdownBullet = { fg = palette.rose },
		RenderMarkdownChecked = { fg = palette.foam },
		RenderMarkdownCode = { bg = palette.overlay },
		RenderMarkdownCodeInline = { fg = palette.text, bg = palette.overlay },
		RenderMarkdownDash = { fg = palette.muted },
		RenderMarkdownH1Bg = { bg = groups.h1, blend = 20 },
		RenderMarkdownH2Bg = { bg = groups.h2, blend = 20 },
		RenderMarkdownH3Bg = { bg = groups.h3, blend = 20 },
		RenderMarkdownH4Bg = { bg = groups.h4, blend = 20 },
		RenderMarkdownH5Bg = { bg = groups.h5, blend = 20 },
		RenderMarkdownH6Bg = { bg = groups.h6, blend = 20 },
		RenderMarkdownQuote = { fg = palette.subtle },
		RenderMarkdownTableFill = { link = "Conceal" },
		RenderMarkdownTableHead = { fg = palette.subtle },
		RenderMarkdownTableRow = { fg = palette.subtle },
		RenderMarkdownUnchecked = { fg = palette.subtle },

		-- MagicDuck/grug-far.nvim
		GrugFarHelpHeader = { fg = palette.pine },
		GrugFarHelpHeaderKey = { fg = palette.gold },
		GrugFarHelpWinActionKey = { fg = palette.gold },
		GrugFarHelpWinActionPrefix = { fg = palette.foam },
		GrugFarHelpWinActionText = { fg = palette.pine },
		GrugFarHelpWinHeader = { link = "FloatTitle" },
		GrugFarInputLabel = { fg = palette.foam },
		GrugFarInputPlaceholder = { link = "Comment" },
		GrugFarResultsActionMessage = { fg = palette.foam },
		GrugFarResultsChangeIndicator = { fg = groups.git_change },
		GrugFarResultsRemoveIndicator = { fg = groups.git_delete },
		GrugFarResultsAddIndicator = { fg = groups.git_add },
		GrugFarResultsHeader = { fg = palette.pine },
		GrugFarResultsLineNo = { fg = palette.iris },
		GrugFarResultsLineColumn = { link = "GrugFarResultsLineNo" },
		GrugFarResultsMatch = { link = "CurSearch" },
		GrugFarResultsPath = { fg = palette.foam },
		GrugFarResultsStats = { fg = palette.iris },

		-- yetone/avante.nvim
		AvanteTitle = { fg = palette.highlight_high, bg = palette.rose },
		AvanteReversedTitle = { fg = palette.rose },
		AvanteSubtitle = { fg = palette.highlight_med, bg = palette.foam },
		AvanteReversedSubtitle = { fg = palette.foam },
		AvanteThirdTitle = { fg = palette.highlight_med, bg = palette.iris },
		AvanteReversedThirdTitle = { fg = palette.iris },
		AvantePromptInput = { fg = palette.text, bg = groups.panel },
		AvantePromptInputBorder = { fg = groups.border },

		-- Saghen/blink.cmp
		BlinkCmpDoc = { bg = palette.highlight_low },
		BlinkCmpDocSeparator = { bg = palette.highlight_low },
		BlinkCmpDocBorder = { fg = palette.highlight_high },
		BlinkCmpGhostText = { fg = palette.muted },

		BlinkCmpLabel = { fg = palette.muted },
		BlinkCmpLabelDeprecated = { fg = palette.muted, strikethrough = true },
		BlinkCmpLabelMatch = { fg = palette.text, bold = styles.bold },

		BlinkCmpDefault = { fg = palette.highlight_med },
		BlinkCmpKindText = { fg = palette.pine },
		BlinkCmpKindMethod = { fg = palette.foam },
		BlinkCmpKindFunction = { fg = palette.foam },
		BlinkCmpKindConstructor = { fg = palette.foam },
		BlinkCmpKindField = { fg = palette.pine },
		BlinkCmpKindVariable = { fg = palette.rose },
		BlinkCmpKindClass = { fg = palette.gold },
		BlinkCmpKindInterface = { fg = palette.gold },
		BlinkCmpKindModule = { fg = palette.foam },
		BlinkCmpKindProperty = { fg = palette.foam },
		BlinkCmpKindUnit = { fg = palette.pine },
		BlinkCmpKindValue = { fg = palette.love },
		BlinkCmpKindKeyword = { fg = palette.iris },
		BlinkCmpKindSnippet = { fg = palette.rose },
		BlinkCmpKindColor = { fg = palette.love },
		BlinkCmpKindFile = { fg = palette.foam },
		BlinkCmpKindReference = { fg = palette.love },
		BlinkCmpKindFolder = { fg = palette.foam },
		BlinkCmpKindEnum = { fg = palette.foam },
		BlinkCmpKindEnumMember = { fg = palette.foam },
		BlinkCmpKindConstant = { fg = palette.gold },
		BlinkCmpKindStruct = { fg = palette.foam },
		BlinkCmpKindEvent = { fg = palette.foam },
		BlinkCmpKindOperator = { fg = palette.foam },
		BlinkCmpKindTypeParameter = { fg = palette.iris },
		BlinkCmpKindCodeium = { fg = palette.foam },
		BlinkCmpKindCopilot = { fg = palette.foam },
		BlinkCmpKindSupermaven = { fg = palette.foam },
		BlinkCmpKindTabNine = { fg = palette.foam },

		-- folke/snacks.nvim
		SnacksIndent = { fg = palette.overlay },
		SnacksIndentChunk = { fg = palette.overlay },
		SnacksIndentBlank = { fg = palette.overlay },
		SnacksIndentScope = { fg = palette.foam },

		SnacksPickerMatch = { fg = palette.rose, bold = styles.bold },

		-- justinmk/vim-sneak
		Sneak = { fg = palette.base, bg = palette.love },
		SneakCurrent = { link = "StatusLineTerm" },
		SneakScope = { link = "IncSearch" },

		-- sindrets/diffview.nvim
		DiffviewPrimary = { fg = palette.pine },
		DiffviewSecondary = { fg = palette.foam },
		DiffviewNormal = { fg = palette.text, bg = palette.surface },
		DiffviewWinSeparator = { fg = palette.text, bg = palette.surface },

		DiffviewFilePanelTitle = { fg = palette.foam, bold = styles.bold },
		DiffviewFilePanelCounter = { fg = palette.rose },
		DiffviewFilePanelRootPath = { fg = palette.foam, bold = styles.bold },
		DiffviewFilePanelFileName = { fg = palette.text },
		DiffviewFilePanelSelected = { fg = palette.gold },
		DiffviewFilePanelPath = { link = "Comment" },

		DiffviewFilePanelInsertions = { fg = groups.git_add },
		DiffviewFilePanelDeletions = { fg = groups.git_delete },
		DiffviewFilePanelConflicts = { fg = groups.git_merge },
		DiffviewFolderName = { fg = palette.foam, bold = styles.bold },
		DiffviewFolderSign = { fg = palette.subtle },
		DiffviewHash = { fg = palette.rose },
		DiffviewReference = { fg = palette.foam, bold = styles.bold },
		DiffviewReflogSelector = { fg = palette.rose },
		DiffviewStatusAdded = { fg = groups.git_add },
		DiffviewStatusUntracked = { fg = groups.git_untracked },
		DiffviewStatusModified = { fg = groups.git_change },
		DiffviewStatusRenamed = { fg = groups.git_rename },
		DiffviewStatusCopied = { fg = groups.git_untracked },
		DiffviewStatusTypeChange = { fg = groups.git_change },
		DiffviewStatusUnmerged = { fg = groups.git_change },
		DiffviewStatusUnknown = { fg = groups.git_delete },
		DiffviewStatusDeleted = { fg = groups.git_delete },
		DiffviewStatusBroken = { fg = groups.git_delete },
		DiffviewStatusIgnored = { fg = groups.git_ignore },
	}

	---Overrides applied on top of the defaults when `styles.transparency` is enabled.
	---@type table<string, Highlight>
	local transparency_highlights = {
		DiagnosticVirtualTextError = { fg = groups.error },
		DiagnosticVirtualTextHint = { fg = groups.hint },
		DiagnosticVirtualTextInfo = { fg = groups.info },
		DiagnosticVirtualTextOk = { fg = groups.ok },
		DiagnosticVirtualTextWarn = { fg = groups.warn },

		FloatBorder = { fg = palette.muted, bg = "NONE" },
		FloatTitle = { fg = palette.foam, bg = "NONE", bold = styles.bold },
		Folded = { fg = palette.text, bg = "NONE" },
		NormalFloat = { bg = "NONE" },
		Normal = { fg = palette.text, bg = "NONE" },
		NormalNC = { fg = palette.text, bg = options.dim_inactive_windows and palette._nc or "NONE" },
		Pmenu = { fg = palette.subtle, bg = "NONE" },
		PmenuExtra = { fg = palette.text, bg = "NONE" },
		PmenuKind = { fg = palette.foam, bg = "NONE" },
		SignColumn = { fg = palette.text, bg = "NONE" },
		StatusLine = { fg = palette.subtle, bg = "NONE" },
		StatusLineNC = { fg = palette.muted, bg = "NONE" },
		TabLine = { bg = "NONE", fg = palette.subtle },
		TabLineFill = { bg = "NONE" },
		TabLineSel = { fg = palette.text, bg = "NONE", bold = styles.bold },

		-- ["@markup.raw"] = { bg = "none" },
		["@markup.raw.markdown_inline"] = { fg = palette.gold },
		-- ["@markup.raw.block"] = { bg = "none" },

		TelescopeNormal = { fg = palette.subtle, bg = "NONE" },
		TelescopePromptNormal = { fg = palette.text, bg = "NONE" },
		TelescopeSelection = { fg = palette.text, bg = "NONE", bold = styles.bold },
		TelescopeSelectionCaret = { fg = palette.rose },

		TroubleNormal = { bg = "NONE" },

		WhichKeyFloat = { bg = "NONE" },
		WhichKeyNormal = { bg = "NONE" },

		IblIndent = { fg = palette.overlay, bg = "NONE" },
		IblScope = { fg = palette.foam, bg = "NONE" },
		IblWhitespace = { fg = palette.overlay, bg = "NONE" },

		TreesitterContext = { bg = "NONE" },
		TreesitterContextLineNumber = { fg = palette.rose, bg = "NONE" },

		MiniFilesTitleFocused = { fg = palette.rose, bg = "NONE", bold = styles.bold },

		MiniPickPrompt = { bg = "NONE", bold = styles.bold },
		MiniPickBorderText = { bg = "NONE" },
	}

	if options.enable.legacy_highlights then
		for group, highlight in pairs(legacy_highlights) do
			highlights[group] = highlight
		end
	end
	for group, highlight in pairs(default_highlights) do
		highlights[group] = highlight
	end
	if styles.transparency then
		for group, highlight in pairs(transparency_highlights) do
			highlights[group] = highlight
		end
	end

	-- Reconcile highlights with config
	if options.highlight_groups ~= nil and next(options.highlight_groups) ~= nil then
		for group, highlight in pairs(options.highlight_groups) do
			local existing = highlights[group] or {}
			-- Traverse link due to
			-- "If link is used in combination with other attributes; only the link will take effect"
			-- see: https://neovim.io/doc/user/api.html#nvim_set_hl()
			while existing.link ~= nil do
				existing = highlights[existing.link] or {}
			end
			local parsed = vim.tbl_extend("force", {}, highlight)

			if highlight.fg ~= nil then
				parsed.fg = parse_color(highlight.fg) or highlight.fg
			end
			if highlight.bg ~= nil then
				parsed.bg = parse_color(highlight.bg) or highlight.bg
			end
			if highlight.sp ~= nil then
				parsed.sp = parse_color(highlight.sp) or highlight.sp
			end

			if (highlight.inherit == nil or highlight.inherit) and existing ~= nil then
				parsed.inherit = nil
				highlights[group] = vim.tbl_extend("force", existing, parsed)
			else
				parsed.inherit = nil
				highlights[group] = parsed
			end
		end
	end

	for group, highlight in pairs(highlights) do
		if options.before_highlight ~= nil then
			options.before_highlight(group, highlight, palette)
		end

		if highlight.blend ~= nil and (highlight.blend >= 0 and highlight.blend <= 100) and highlight.bg ~= nil and highlight.bg:match("^#%x%x%x%x%x%x$") then
			local blend_on = highlight.blend_on and parse_color(highlight.blend_on) or palette.base
			highlight.bg = colors.blend(highlight.bg, blend_on, highlight.blend / 100)
		end

		highlight.blend = nil
		highlight.blend_on = nil

		if highlight._nvim_blend ~= nil then
			highlight.blend = highlight._nvim_blend
		end
	end

	colors.apply(highlights)

	-- Terminal colors
	if options.enable.terminal then
		-- The order is the ANSI index, with 0 to 7 normal and 8 to 15 bright.
		-- ANSI keeps the hue families at the status tier; black is lifted to
		-- `highlight_low` so black text stays visible on a black terminal.
		colors.terminal_colors({
			palette.highlight_low, -- black
			palette.love, -- red
			extra.green, -- green
			palette.gold, -- yellow
			palette.pine, -- blue
			palette.iris, -- magenta
			palette.foam, -- cyan
			palette.text, -- white
			palette.subtle, -- bright black
			extra.error_bright, -- bright red
			extra.green_bright, -- bright green
			extra.warning_bright, -- bright yellow
			extra.blue_bright, -- bright blue
			extra.constant_bright, -- bright magenta
			extra.info_bright, -- bright cyan
			extra.white, -- bright white
		})

		-- Support StatusLineTerm & StatusLineTermNC from vim
		vim.cmd(([[
		augroup %s
			autocmd!
			autocmd TermOpen * if &buftype=='terminal'
				\|setlocal winhighlight=StatusLine:StatusLineTerm,StatusLineNC:StatusLineTermNC
				\|else|setlocal winhighlight=|endif
			autocmd ColorSchemePre * autocmd! %s
		augroup END
		]]):format(THEME_NAME, THEME_NAME))
	end
end

-- Apply
-- -----

vim.opt.termguicolors = true
-- Loads `colors/vim.lua` first, so any group not set here stays stock. It also
-- clears the previous scheme, which replaces the template's `hi clear`.
vim.cmd("runtime colors/vim.lua")
vim.g.colors_name = THEME_NAME

set_highlights()
