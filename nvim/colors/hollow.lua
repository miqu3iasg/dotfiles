-- colors/hollow.lua
--
-- A hollowed-out variant of the Quiet colorscheme (Maxence Weynans).
--
-- Copyright (c) Maxence Weynans <neutaaaaan@gmail.com>
-- Copyright (c) Miquéias Alves Medeiros <https://github.com/miqu3iasg>
--
-- See: lua/lib/colors.lua
-- See: `:help license`
--
-- SPDX-License-Identifier: Vim

vim.cmd("runtime colors/vim.lua")
vim.g.colors_name = "hollow"

local colors = require("lib.colors")

-- Palette
local p = {
	-- Neutrals
	black = "#000000",
	white = "#ffffff",
	fg = "#d0d0d0", -- all code
	dim = "#8a8a8a", -- comments, delimiters: everything that is noise
	faint = "#666666", -- line numbers, ghost text, NonText
	whitespace = "#2a2a2a", -- listchars, end of buffer

	-- Surfaces (three steps, spaced enough to be told apart on most LCDs)
	menu = "#0b0b0b", -- completion menu (between black and cursorline)
	line = "#121212", -- cursorline, code spans
	surface = "#1f1f1f", -- colorcolumn, references
	border = "#4a4a4a",
	split = "#8c8c8c", -- line between splits

	-- Statusline (both gray, the inactive one a step darker)
	statusline_fg = "#000000",
	statusline_bg = "#bdbdbd",
	statusline_nc_fg = "#000000",
	statusline_nc_bg = "#8a8a8a",

	-- Status
	error = "#d06b6b",
	warn = "#d19a5c",
	ok = "#79ae7d",
	blue = "#7a9fe0", -- "changed" in signs and oil

	-- Diagnostic backgrounds (faint tint of each severity color)
	error_bg = "#1f0d0d",
	warn_bg = "#1f1508",
	info_bg = "#141414",
	hint_bg = "#141414",
	ok_bg = "#0d1f12",

	-- Search: amber blocks for every match, magenta for the current one.
	-- Complementary to each other and to the gray text, so they jump out.
	search = "#e6c84a", -- every match (solid block, black text)
	cursearch = "#c2269b", -- match under the cursor, jump labels (white text)

	-- Selection: saturated blue background, the text keeps its color
	visual = "#233a7c",
	visual_nos = "#192a5a", -- selection in a window without focus

	-- Matching bracket (neutral, so it never reads as search or selection)
	match_bg = "#5c5c5c",

	-- Documentation comments (javadoc, luadoc, jsdoc, ...): the one place where
	-- grays step up, one rung per role. Each rung is backed by a style cue
	-- (see the docs section below), so no role depends on luminance alone.
	docs = {
		tag = "#ececec", -- @param, @return, @author, @version, @since, @see, @throws
		name = "#d6d6d6", -- parameter and member names
		code = "#c8c8c8", -- `code`, {@code ...}, literals, referenced members
		type = "#b4b4b4", -- types
		link = "#b4b4b4", -- urls and {@link ...} targets
		text = "#a0a0a0", -- prose of the doc comment, above a regular comment
		punct = "#6e6e6e", -- { } [ ] | , :
	},

	-- Diff
	diff = {
		add_bg = "#0f1f13", -- added line
		change_bg = "#101a2c", -- changed line
		delete_bg = "#241214", -- deleted line
		text_bg = "#1f3a70", -- changed text inside a line
		add_text_bg = "#1f4a2a", -- added text inside a line
		delete_text_bg = "#5a2024", -- deleted text inside a line
	},
}

-- Highlight groups

-- Editor UI
local editor = {
	-- Base
	Normal = { fg = p.fg, bg = p.black },
	Cursor = { fg = p.black, bg = p.white },
	CursorLine = { bg = p.line },
	CursorColumn = { bg = p.surface },
	CursorLineNr = { fg = p.fg, bg = p.line, bold = true },
	ColorColumn = { bg = p.surface },
	Conceal = {},
	LineNr = { fg = p.faint },
	SignColumn = { fg = p.fg, bg = p.black },
	FoldColumn = { fg = p.dim, bg = p.black },
	Folded = { fg = p.dim, bg = p.black },
	EndOfBuffer = { fg = p.whitespace },
	NonText = { fg = p.faint }, -- also ghost text (blink.cmp, copilot, ...)
	Whitespace = { fg = p.whitespace },
	SpecialKey = { fg = p.whitespace },
	Directory = { fg = p.fg },
	MatchParen = { fg = p.white, bg = p.match_bg, bold = true, underline = true },
	QuickFixLine = { bg = p.line, bold = true },

	-- Split separators
	VertSplit = { fg = p.split, bg = p.black },
	WinSeparator = { fg = p.split, bg = p.black },

	-- Selection and search
	Visual = { bg = p.visual },
	VisualNOS = { bg = p.visual_nos },
	Search = { fg = p.black, bg = p.search },
	IncSearch = { fg = p.white, bg = p.cursearch, bold = true },
	CurSearch = { fg = p.white, bg = p.cursearch, bold = true },
	Substitute = { fg = p.white, bg = p.cursearch, bold = true }, -- :s preview

	-- Messages
	ModeMsg = { fg = p.fg, bg = p.black, bold = true },
	MoreMsg = { fg = p.fg, bg = p.black },
	MsgArea = { fg = p.fg, bg = p.black },
	MsgSeparator = { fg = p.statusline_fg, bg = p.statusline_bg, bold = true }, -- bar above scrolled messages (:ls, :messages, ...)
	Question = { fg = p.fg, bg = p.black },
	WarningMsg = { fg = p.warn, bg = p.black },
	ErrorMsg = { fg = p.error, bg = p.black, bold = true },
	Error = { fg = p.error, bg = p.black, bold = true, reverse = true },
	Todo = { fg = p.fg, bold = true },

	-- Statusline, tabline, winbar, titlebar, toolbar
	StatusLine = { fg = p.statusline_fg, bg = p.statusline_bg, bold = true },
	StatusLineNC = { fg = p.statusline_nc_fg, bg = p.statusline_nc_bg, bold = true },
	TabLine = { fg = p.dim, bg = p.black },
	TabLineFill = { fg = p.fg, bg = p.black },
	TabLineSel = { fg = p.fg, bg = p.black, bold = true },
	WinBar = { fg = p.fg, bg = p.black, bold = true },
	WinBarNC = { fg = p.dim, bg = p.black },
	TitleBar = { fg = p.fg, bg = p.black },
	TitleBarNC = { fg = p.dim, bg = p.black },
	ToolbarButton = { fg = p.fg, bg = p.black, bold = true },
	ToolbarLine = { bg = p.black },

	-- Spell (only the curl, the text keeps its color)
	SpellBad = { sp = p.error, undercurl = true },
	SpellCap = { sp = p.warn, undercurl = true },
	SpellLocal = { sp = p.dim, undercurl = true },
	SpellRare = { sp = p.dim, undercurl = true },
}

-- Jump plugins (flash.nvim, leap.nvim, hop.nvim): same language as search,
-- labels are the loudest thing on screen
local jump = {
	FlashLabel = { fg = p.white, bg = p.cursearch, bold = true },
	FlashBackdrop = { fg = p.faint },
	LeapLabel = { fg = p.white, bg = p.cursearch, bold = true },
	LeapBackdrop = { fg = p.faint },
	HopNextKey = { fg = p.white, bg = p.cursearch, bold = true },
	HopNextKey1 = { fg = p.white, bg = p.cursearch, bold = true },
	HopNextKey2 = { fg = p.search, bold = true },
	HopUnmatched = { fg = p.faint },
}

-- Popups and floating windows
local popup = {
	-- Hover, documentation, diagnostics and other floats: pure black
	NormalFloat = { fg = p.fg, bg = p.black },
	FloatBorder = { fg = p.border, bg = p.black },
	FloatTitle = { fg = p.fg, bg = p.black, bold = true },
	FloatFooter = { fg = p.dim, bg = p.black },

	-- Completion menu: almost black, the selected row is the only lighter one.
	-- Matched characters use the search amber so they pop while typing.
	Pmenu = { fg = p.fg, bg = p.menu },
	PmenuSel = { fg = p.fg, bg = p.surface },
	PmenuExtra = { fg = p.dim, bg = p.menu },
	PmenuExtraSel = { fg = p.fg, bg = p.surface },
	PmenuKind = { fg = p.dim, bg = p.menu },
	PmenuKindSel = { fg = p.fg, bg = p.surface },
	PmenuMatch = { fg = p.search, bg = p.menu, bold = true },
	PmenuMatchSel = { fg = p.search, bg = p.surface, bold = true },
	PmenuSbar = { bg = p.menu },
	PmenuThumb = { bg = p.border },
	WildMenu = { fg = p.fg, bg = p.surface },
}

-- Vim syntax groups
-- Everything is `fg`; only delimiters recede.
local syntax = {
	Comment = { fg = p.dim },
	Constant = { fg = p.fg },
	Number = { fg = p.fg },
	String = { fg = p.fg },
	Identifier = { fg = p.fg },
	Function = { fg = p.fg },
	Statement = { fg = p.fg },
	Type = { fg = p.fg },
	PreProc = { fg = p.fg },
	Special = { fg = p.fg },
	Ignore = { fg = p.fg },
	Underlined = { fg = p.fg, underline = true },
	Title = { fg = p.fg, bold = true },

	Delimiter = { fg = p.dim },
	Operator = { fg = p.fg },
}

-- Treesitter and LSP semantic tokens
local treesitter = {
	-- Comments
	["@comment.documentation"] = { fg = p.docs.text },
	["@comment.error"] = { fg = p.error, bold = true },
	["@comment.warning"] = { fg = p.warn, bold = true },
	["@comment.todo"] = { fg = p.fg, bold = true },
	["@comment.note"] = { fg = p.fg, italic = true },

	-- Structure
	["@module"] = { fg = p.fg },

	-- Annotations / decorators (@Override, @SpringBootApplication, ...): never italic
	["@attribute"] = { fg = p.fg, italic = false },
	["@attribute.builtin"] = { fg = p.fg, italic = false },
	["@lsp.type.annotation"] = { fg = p.fg, italic = false },
	["@lsp.type.decorator"] = { fg = p.fg, italic = false },
	["@lsp.typemod.annotation.declaration"] = { italic = false },

	-- Functions (never bold); builtins are italic
	["@function"] = { fg = p.fg },
	["@function.method"] = { fg = p.fg },
	["@function.call"] = { fg = p.fg },
	["@function.method.call"] = { fg = p.fg },
	["@function.builtin"] = { fg = p.fg, italic = true },

	-- LSP semantic tokens
	["@lsp.type.function"] = { fg = p.fg },
	["@lsp.type.method"] = { fg = p.fg },
	["@lsp.typemod.function.declaration"] = {},
	["@lsp.typemod.method.declaration"] = {},
	["@lsp.type.operator"] = { fg = p.fg },
	["@lsp.type.property"] = { fg = p.fg },
	["@lsp.type.parameter"] = { fg = p.fg, italic = true },

	-- Variables
	["@variable.parameter"] = { fg = p.fg, italic = true },
	["@variable.builtin"] = { fg = p.fg, italic = true },
	["@variable.member"] = { fg = p.fg },
	["@property"] = { fg = p.fg },

	-- Types and literals
	["@type.builtin"] = { fg = p.fg }, -- int, long, string: part of the language, not external
	["@boolean"] = { fg = p.fg },
	["@constant.builtin"] = { fg = p.fg, italic = true },
	["@string.escape"] = { fg = p.fg },
	["@string.special"] = { fg = p.fg },
	["@string.special.url"] = { fg = p.fg, underline = true }, -- URIs (incl. the `comment` parser injection)

	-- Punctuation and operators: delimiters recede, brackets and operators don't
	["@punctuation"] = { fg = p.dim },
	["@punctuation.bracket"] = { fg = p.fg },
	["@punctuation.delimiter"] = { fg = p.dim },
	["@punctuation.special"] = { fg = p.fg }, -- ${ } in template strings
	["@operator"] = { fg = p.fg },
	["@keyword.operator"] = { fg = p.fg }, -- and, or, not, in, instanceof

	-- Tags
	["@tag"] = { fg = p.fg },
	["@tag.delimiter"] = { fg = p.dim },
	["@tag.attribute"] = { fg = p.fg, italic = true },

	-- Generic markup
	["@markup.heading"] = { fg = p.fg, bold = true },
	["@markup.strong"] = { bold = true },
	["@markup.italic"] = { italic = true },
	["@markup.link"] = { fg = p.fg, underline = true },
	["@markup.raw"] = { fg = p.fg },

	-- Regex
	["@string.regexp"] = { fg = p.fg },
	["@character.special"] = { fg = p.fg },
	["@operator.regex"] = { fg = p.fg },
	["@keyword.operator.regex"] = { fg = p.fg },
	["@punctuation.bracket.regex"] = { fg = p.dim },
	["@punctuation.delimiter.regex"] = { fg = p.dim },
	["@property.regex"] = { fg = p.fg, italic = true },
	["@variable.builtin.regex"] = { fg = p.fg },
}

-- Documentation comments (javadoc, luadoc, jsdoc, phpdoc, doxygen)
-- Unlike the rest of the theme, grays step up here: one rung per role, and
-- every rung is backed by a style cue so no role relies on luminance alone.
--
--   tag    bold        @param @return @author @version @since @see @throws
--   name   italic      parameter and member names (same cue as in code)
--   code   background  `code`, {@code ...}, literals, referenced members
--   type   plain       types
--   link   underline   urls and {@link ...} targets
--   text   plain       the prose itself, one step above a regular comment
--   punct  plain       { } [ ] | , :
--
-- Injected parsers expose captures suffixed with the language name,
-- e.g. @keyword.luadoc (@param, @return) or @attribute.javadoc. When such a
-- group is missing, Neovim drops the suffix and falls back to the global
-- group (the bright `fg`), so every capture a doc parser can emit is listed.
-- If a tag still looks wrong, `:Inspect` on it shows which capture to add.
local docs = {}
do
	local d = p.docs

	local base = {
		-- Tags (@param, @return, @author, @version, @since, @throws, @see, ...)
		["@keyword"] = { fg = d.tag, bold = true },
		["@keyword.modifier"] = { fg = d.tag, bold = true },
		["@keyword.directive"] = { fg = d.tag, bold = true },
		["@keyword.import"] = { fg = d.tag, bold = true },
		["@keyword.type"] = { fg = d.tag, bold = true },
		["@keyword.function"] = { fg = d.tag, bold = true },
		["@keyword.return"] = { fg = d.tag, bold = true },
		["@keyword.exception"] = { fg = d.tag, bold = true },
		["@keyword.conditional"] = { fg = d.tag, bold = true },
		["@keyword.repeat"] = { fg = d.tag, bold = true },
		["@attribute"] = { fg = d.tag, bold = true, italic = false },
		["@attribute.builtin"] = { fg = d.tag, bold = true, italic = false },
		["@label"] = { fg = d.tag, bold = true },
		["@function.macro"] = { fg = d.tag, bold = true },
		["@markup.heading"] = { fg = d.tag, bold = true },

		-- Markup tags (<p>, <code>, ...) are structure, not documentation tags
		["@tag"] = { fg = d.type },
		["@tag.attribute"] = { fg = d.name, italic = true },
		["@tag.delimiter"] = { fg = d.punct },

		-- Parameters and member names
		["@variable"] = { fg = d.name },
		["@variable.parameter"] = { fg = d.name, italic = true },
		["@variable.member"] = { fg = d.name, italic = true },
		["@variable.builtin"] = { fg = d.name, italic = true },
		["@property"] = { fg = d.name, italic = true },

		-- Types
		["@type"] = { fg = d.type },
		["@type.builtin"] = { fg = d.type },
		["@type.definition"] = { fg = d.type },
		["@type.qualifier"] = { fg = d.type },
		["@constructor"] = { fg = d.type },
		["@module"] = { fg = d.type },

		-- Code, strings and literals (referenced members included)
		["@markup.raw"] = { fg = d.code, bg = p.line },
		["@markup.raw.block"] = { fg = d.code, bg = p.line },
		["@function"] = { fg = d.code },
		["@function.method"] = { fg = d.code },
		["@function.call"] = { fg = d.code },
		["@function.method.call"] = { fg = d.code },
		["@function.builtin"] = { fg = d.code },
		["@string"] = { fg = d.code },
		["@string.escape"] = { fg = d.code },
		["@string.regexp"] = { fg = d.code },
		["@character"] = { fg = d.code },
		["@constant"] = { fg = d.code },
		["@constant.builtin"] = { fg = d.code },
		["@number"] = { fg = d.code },
		["@number.float"] = { fg = d.code },
		["@boolean"] = { fg = d.code },

		-- Links
		["@markup.link"] = { fg = d.link, underline = true },
		["@markup.link.url"] = { fg = d.link, underline = true },
		["@markup.link.label"] = { fg = d.link, underline = true },
		["@string.special"] = { fg = d.link },
		["@string.special.url"] = { fg = d.link, underline = true },

		-- Emphasis
		["@markup.strong"] = { fg = d.text, bold = true },
		["@markup.italic"] = { fg = d.text, italic = true },
		["@markup.strikethrough"] = { fg = d.punct, strikethrough = true },
		["@markup.quote"] = { fg = d.text, italic = true },

		-- Punctuation
		["@punctuation"] = { fg = d.punct },
		["@punctuation.bracket"] = { fg = d.punct },
		["@punctuation.delimiter"] = { fg = d.punct },
		["@punctuation.special"] = { fg = d.punct },
		["@operator"] = { fg = d.punct },
		["@keyword.operator"] = { fg = d.punct },
		["@markup.list"] = { fg = d.punct },

		-- Plain text inside the doc comment
		["@comment"] = { fg = d.text },
		["@spell"] = { fg = d.text },
		["@none"] = { fg = d.text },
		["@conceal"] = { fg = d.punct },
	}

	for _, lang in ipairs({ "javadoc", "luadoc", "jsdoc", "phpdoc", "doxygen" }) do
		for group, spec in pairs(base) do
			docs[group .. "." .. lang] = vim.deepcopy(spec)
		end
	end

	-- Legacy :syntax groups, for buffers without a treesitter parser
	docs.javaCommentTitle = { fg = d.text }
	docs.javaDocTags = { fg = d.tag, bold = true }
	docs.javaDocParam = { fg = d.name, italic = true }
	docs.javaDocSeeTag = { fg = d.link, underline = true }
	docs.jsDocTags = { fg = d.tag, bold = true }
	docs.jsDocParam = { fg = d.name, italic = true }
	docs.jsDocSeeTag = { fg = d.link, underline = true }
end

-- Diagnostics and LSP
local diagnostics = {
	DiagnosticError = { fg = p.error },
	DiagnosticWarn = { fg = p.warn },
	DiagnosticInfo = { fg = p.fg },
	DiagnosticHint = { fg = p.dim },
	DiagnosticOk = { fg = p.ok },
	DiagnosticUnnecessary = { fg = p.dim },

	-- Virtual text: same color as the sign, with a faint background
	DiagnosticVirtualTextError = { fg = p.error, bg = p.error_bg },
	DiagnosticVirtualTextWarn = { fg = p.warn, bg = p.warn_bg },
	DiagnosticVirtualTextInfo = { fg = p.fg, bg = p.info_bg },
	DiagnosticVirtualTextHint = { fg = p.dim, bg = p.hint_bg },
	DiagnosticVirtualTextOk = { fg = p.ok, bg = p.ok_bg },

	-- Full-line background (used by `signs.linehl` in vim.diagnostic.config)
	DiagnosticLineError = { bg = p.error_bg },
	DiagnosticLineWarn = { bg = p.warn_bg },
	DiagnosticLineInfo = { bg = p.info_bg },
	DiagnosticLineHint = { bg = p.hint_bg },

	-- Straight underline instead of curls
	DiagnosticUnderlineError = { sp = p.error, underline = true },
	DiagnosticUnderlineWarn = { sp = p.warn, underline = true },
	DiagnosticUnderlineInfo = { sp = p.fg, underline = true },
	DiagnosticUnderlineHint = { sp = p.dim, underline = true },
	DiagnosticUnderlineOk = { sp = p.ok, underline = true },

	-- Inlay hints are "names from elsewhere": italic, like parameters
	LspInlayHint = { fg = p.dim, bg = p.line, italic = true },
	LspReferenceText = { bg = p.surface },
	LspReferenceRead = { bg = p.surface },
	LspReferenceWrite = { bg = p.surface, underline = true },
}

-- Diff
local diff = {
	-- Lines
	DiffAdd = { fg = p.fg, bg = p.diff.add_bg },
	DiffChange = { fg = p.fg, bg = p.diff.change_bg },
	DiffDelete = { fg = p.error, bg = p.diff.delete_bg },

	-- Text inside a line
	DiffText = { fg = p.white, bg = p.diff.text_bg, bold = true },
	DiffAddText = { fg = p.white, bg = p.diff.add_text_bg, bold = true },
	DiffDeleteText = { fg = p.white, bg = p.diff.delete_text_bg, bold = true },

	-- Signs and diff syntax
	Added = { fg = p.ok },
	Changed = { fg = p.blue },
	Removed = { fg = p.error },
	diffFile = { fg = p.fg, bold = true },
	diffLine = { fg = p.blue },
}

-- Oil.nvim (file explorer)
-- Entries are told apart by style; color only marks pending actions.
local oil = {
	-- Entries
	OilDir = { fg = p.fg, bold = true },
	OilDirHidden = { fg = p.faint, bold = true },
	OilDirIcon = { fg = p.fg },
	OilFile = { fg = p.fg },
	OilFileHidden = { fg = p.faint },
	OilExecutable = { fg = p.ok, bold = true },
	OilExecutableHidden = { fg = p.ok, bold = true },
	OilLink = { fg = p.fg, underline = true },
	OilLinkHidden = { fg = p.faint, underline = true },
	OilLinkTarget = { fg = p.dim },
	OilLinkTargetHidden = { fg = p.faint },
	OilOrphanLink = { fg = p.error },
	OilOrphanLinkHidden = { fg = p.error },
	OilOrphanLinkTarget = { fg = p.error, bold = true },
	OilOrphanLinkTargetHidden = { fg = p.error },
	OilSocket = { fg = p.fg, italic = true },
	OilSocketHidden = { fg = p.faint, italic = true },
	OilHidden = { fg = p.faint },
	OilEmpty = { fg = p.faint },

	-- Pending actions
	OilCreate = { fg = p.ok, bold = true },
	OilCopy = { fg = p.ok, bold = true },
	OilMove = { fg = p.warn, bold = true },
	OilChange = { fg = p.blue, bold = true },
	OilDelete = { fg = p.error, bold = true },
	OilPurge = { fg = p.error, bold = true },
	OilRestore = { fg = p.ok, bold = true },
	OilTrash = { fg = p.warn },
	OilTrashSourcePath = { fg = p.dim },

	-- Columns: size, mtime, permissions
	OilSize = { fg = p.dim },
	OilMtime = { fg = p.dim },
	OilPermissionNone = { fg = p.faint },
	OilPermissionRead = { fg = p.dim },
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
}

-- Markdown

local markdown = {
	-- Frontmatter fences (---)
	["@keyword.directive.markdown"] = { fg = p.dim },

	-- Structural punctuation
	["@punctuation.special.markdown"] = { fg = p.fg },
	["@punctuation.delimiter.markdown"] = { fg = p.fg },

	-- Lists and task items
	["@markup.list.markdown"] = { fg = p.dim, bold = true },
	["@markup.list.checked.markdown"] = { fg = p.dim },
	["@markup.list.unchecked.markdown"] = { fg = p.fg, bold = true },

	-- Blockquote
	["@markup.quote.markdown"] = { fg = p.fg, italic = true },

	-- Code blocks
	["@markup.raw.block.markdown"] = { fg = p.fg },
	["@markup.raw.delimiter.markdown"] = { fg = p.dim },
	["@label.markdown"] = { fg = p.dim, italic = true }, -- fence language

	-- Inline emphasis
	["@markup.strong.markdown_inline"] = { fg = p.fg, bold = true },
	["@markup.italic.markdown_inline"] = { fg = p.fg, italic = true },
	["@markup.strikethrough.markdown_inline"] = { fg = p.dim, strikethrough = true },

	-- Inline code and math
	["@markup.raw.markdown_inline"] = { fg = p.fg, bg = p.line },
	["@markup.math.markdown_inline"] = { fg = p.fg },
	["@markup.math.markdown"] = { fg = p.fg },
	["@markup.math.latex"] = { fg = p.fg }, -- injected latex inside math (also affects .tex)
	["@punctuation.special.markdown_inline"] = { fg = p.dim }, -- $ delimiters

	-- Inline links: the label and the url are navigable, the brackets recede
	["@markup.link.markdown_inline"] = { fg = p.dim },
	["@markup.link.label.markdown_inline"] = { fg = p.fg, underline = true },
	["@markup.link.url.markdown_inline"] = { fg = p.dim, underline = true },

	-- Inline escapes and conceal
	["@string.escape.markdown_inline"] = { fg = p.dim },
	["@conceal.markdown_inline"] = { fg = p.dim },
}

-- Headings (generated from the style table)
-- Same color on every level: bold for the top ones, italic for the rest.
do
	local levels = {
		{ bold = true },
		{ bold = true },
		{ bold = true, italic = true },
		{ italic = true },
		{ italic = true },
		{},
	}

	markdown["@markup.heading.markdown"] = vim.tbl_extend("force", { fg = p.fg }, levels[1])
	markdown["@markup.heading.marker.markdown"] = { fg = p.fg }

	for i, style in ipairs(levels) do
		markdown[("@markup.heading.%d.markdown"):format(i)] = vim.tbl_extend("force", { fg = p.fg }, style)
		markdown[("@markup.heading.%d.marker.markdown"):format(i)] = { fg = p.fg }
	end
end

-- Frontmatter (YAML injected into markdown), applied through its own namespace
local frontmatter = {
	["@property.yaml"] = { fg = p.fg }, -- keys
	["@string.yaml"] = { fg = p.fg }, -- string values
	["@number.yaml"] = { fg = p.fg },
	["@number.float.yaml"] = { fg = p.fg },
	["@boolean.yaml"] = { fg = p.fg },
	["@constant.builtin.yaml"] = { fg = p.fg, italic = true }, -- null
	["@label.yaml"] = { fg = p.fg }, -- anchors / aliases
	["@type.yaml"] = { fg = p.fg }, -- tags
	["@punctuation.delimiter.yaml"] = { fg = p.dim }, -- : - ,
	["@punctuation.bracket.yaml"] = { fg = p.dim }, -- [ ] { }
}

-- Links (hi! link)
local links = {
	-- Vim syntax
	Boolean = "Number",
	Character = "Constant",
	Conditional = "Statement",
	Debug = "Special",
	Define = "PreProc",
	Exception = "Statement",
	Float = "Number",
	Include = "PreProc",
	Keyword = "Statement",
	Label = "Statement",
	Macro = "PreProc",
	PreCondit = "PreProc",
	Repeat = "Statement",
	SpecialChar = "Special",
	SpecialComment = "Special",
	StorageClass = "Type",
	Structure = "Type",
	Tag = "Special",
	Typedef = "Type",

	-- Editor
	MessageWindow = "Pmenu",
	PopupNotification = "Todo",
	StatusLineTerm = "StatusLine",
	StatusLineTermNC = "StatusLineNC",
	TermCursor = "Cursor",
	lCursor = "Cursor",
	debugBreakpoint = "ModeMsg",
	debugPC = "CursorLine",

	-- Jump plugins: matches look like search, the current one like CurSearch
	FlashMatch = "Search",
	FlashCurrent = "CurSearch",
	LeapMatch = "Search",
	LeapLabelPrimary = "LeapLabel",

	-- Diff
	diffAdded = "Added",
	diffRemoved = "Removed",
	diffChanged = "Changed",
	diffNewFile = "Added",
	diffOldFile = "Removed",
	diffIndexLine = "Comment",
	diffSubname = "Comment",
	diffComment = "Comment",
	["@diff.plus"] = "Added",
	["@diff.minus"] = "Removed",
	["@diff.delta"] = "Changed",

	-- gitsigns.nvim
	GitSignsAdd = "Added",
	GitSignsChange = "Changed",
	GitSignsDelete = "Removed",
	GitSignsAddNr = "Added",
	GitSignsChangeNr = "Changed",
	GitSignsDeleteNr = "Removed",
	GitSignsAddLn = "DiffAdd",
	GitSignsChangeLn = "DiffChange",
	GitSignsAddInline = "DiffAddText",
	GitSignsChangeInline = "DiffText",
	GitSignsDeleteInline = "DiffDeleteText",
	GitSignsAddPreview = "DiffAdd",
	GitSignsDeletePreview = "DiffDelete",
	GitSignsDeleteVirtLn = "DiffDelete",
	GitSignsDeleteVirtLnInLine = "DiffDeleteText",

	-- Markdown legacy :syntax groups (regex highlighter)
	markdownH1 = "@markup.heading.1.markdown",
	markdownH2 = "@markup.heading.2.markdown",
	markdownH3 = "@markup.heading.3.markdown",
	markdownH4 = "@markup.heading.4.markdown",
	markdownH5 = "@markup.heading.5.markdown",
	markdownH6 = "@markup.heading.6.markdown",
	markdownHeadingDelimiter = "@markup.heading.marker.markdown",
	markdownHeadingRule = "@markup.heading.marker.markdown",
	markdownCode = "@markup.raw.markdown_inline",
	markdownCodeBlock = "@markup.raw.block.markdown",
	markdownCodeDelimiter = "@markup.raw.delimiter.markdown",
	markdownBlockquote = "@markup.quote.markdown",
	markdownListMarker = "@markup.list.markdown",
	markdownOrderedListMarker = "@markup.list.markdown",
	markdownRule = "@punctuation.special.markdown",
	markdownBold = "@markup.strong.markdown_inline",
	markdownItalic = "@markup.italic.markdown_inline",
	markdownBoldItalic = "@markup.strong.markdown_inline",
	markdownStrike = "@markup.strikethrough.markdown_inline",
	markdownLinkText = "@markup.link.label.markdown_inline",
	markdownUrl = "@markup.link.url.markdown_inline",
	markdownLinkDelimiter = "@markup.link.markdown_inline",
	markdownIdDelimiter = "@markup.link.markdown_inline",
	markdownAutomaticLink = "@markup.link.url.markdown_inline",
	markdownEscape = "@string.escape.markdown_inline",
}

-- Apply

colors.apply(links)
colors.apply(editor)
colors.apply(jump)
colors.apply(syntax)
colors.apply(popup)
colors.apply(treesitter)
colors.apply(docs)
colors.apply(diagnostics)
colors.apply(diff)
colors.apply(oil)
colors.apply(markdown)

-- Autocommands

colors.frontmatter("hollow_markdown", frontmatter)

vim.o.background = "dark"
