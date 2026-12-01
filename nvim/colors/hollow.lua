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
	fg = "#E4E4E4", -- default text
	fg_alt = "#E4E4E4", -- statements, types, preproc
	string = "#CFDCB4", -- verde militar dessaturado, mesma luminância do fg
	dim = "#707070",
	comment = "#9e9e9e", -- regular comments
	doc = "#ababab", -- base color for documentation comments
	line_nr = "#585858",
	listchars = "#262626",
	-- Surfaces
	line = "#111111", -- cursorline, statusline, code blocks
	popup_bg = "#0d0d0d",
	completion_bg = "#050505", -- completion menu only (almost black)
	inlay_bg = "#0a0a0a",
	surface = "#1c1c1c",
	surface_hi = "#303030",
	border = "#444444",
	split = "#f2f2f2", -- line between splits (almost pure white)

	-- Statusline (active and inactive share the same pattern)
	statusline_fg = "#000000",
	statusline_bg = "#E4E4E4",
	statusline_nc_fg = "#000000",
	statusline_nc_bg = "#767676", -- inactive statusline, darker than the active one

	-- Accent and status
	accent = "#6382eb",
	error = "#b86a6a",
	warn = "#b09b72",
	ok = "#678a67",

	-- Diagnostic backgrounds (very dark tint of each severity color)
	error_bg = "#0f0505", -- dark red
	warn_bg = "#0f0b03", -- dark amber
	info_bg = "#070707", -- dark gray (matches the gray info color)
	hint_bg = "#050505", -- darker gray (matches the comment color)
	ok_bg = "#040d06", -- dark green

	-- Search
	search_fg = "#D6C17A", -- every match (yellow)
	search_bg = "#3D3525",
	cursearch_fg = "#ffffff", -- match under the cursor (blue, contrasts with the yellow matches)
	cursearch_bg = "#1F4FE0",

	-- Diff
	diff = {
		add_bg = "#0f1a12", -- added line
		change_bg = "#101722", -- changed line
		delete_bg = "#1a1112", -- deleted line
		text_bg = "#1f3050", -- changed text inside a line
		add_text_bg = "#1c3324", -- added text inside a line
		delete_text_bg = "#3a1f21", -- deleted text inside a line
		added = "#6f9a73",
		changed = "#6f8fb8",
		removed = "#b87a7a",
		line = "#6f8fb8", -- hunk header
	},

	-- Regex injections
	regex = {
		string = "#8a94a0",
		delimiter = "#946060",
		property = "#5f7f5f",
	},

	-- Documentation comments (javadoc, luadoc, jsdoc, ...): grays only,
	-- roles are told apart by luminance, never by hue
	docs = {
		tag = "#c6c6c6", -- @param, @return, @see, {@link ...}
		param = "#b6b6b6", -- parameter / variable names
		type = "#aeaeae", -- types
		code = "#bebebe", -- `code`, {@code ...}
		link = "#acacac", -- urls and links
		string = "#aaaaaa",
		const = "#c2c2c2",
		punct = "#808080", -- brackets, separators
	},

	-- Oil.nvim
	oil = {
		dir = "#6f9ae0", -- directories (bold)
		dir_hidden = "#4f6b9c",
		exec = "#7fb87f", -- executables (bold)
		link = "#7fb3b3",
		link_target = "#5f8a8a",
		socket = "#a58fc0",
		hidden = "#666666",
		read = "#b09b72",
		write = "#b86a6a",
		execute = "#7fb87f",
		meta = "#707070",
	},

	-- Markdown
	markdown = {
		italic = "#949494",
		strike = "#6c6c6c",
		marker = "#585858",
		block = "#b2b2b2",
		string = "#cecece", -- yaml string values
		code = "#93a0b4", -- blue-gray tint, brighter than italic
		accent = "#738296", -- same tint, dimmer, exclusive color for markup markers
	},

	-- Micro-palette for tiny luminance steps so structure, operations and
	-- values separate without ever reading as "color"
	t = {
		op = "#CCCCCC", -- + - = == => && ||
		special = "#CCCCCC", -- ${}, escapes, special regex chars
		const = "#F5F5F5", -- numbers, booleans, nil
		prop = "#D8D8D8", -- fields and properties (obj.field)
		bracket = "#AEAEAE", -- ( ) [ ] { }
		delim = "#909090", -- , ; . :
	},
}

local md = p.markdown
local t = p.t
local d = p.docs
local o = p.oil

-- Highlight groups

-- Editor UI
local editor = {
	-- Base
	Normal = { fg = p.fg, bg = p.black },
	Cursor = { fg = p.black, bg = p.white },
	CursorLine = { bg = p.line },
	CursorColumn = { bg = p.surface_hi },
	CursorLineNr = { fg = p.fg, bg = p.line, bold = true },
	ColorColumn = { bg = p.surface },
	Conceal = {},
	LineNr = { fg = p.line_nr },
	SignColumn = { fg = p.fg, bg = p.black },
	FoldColumn = { fg = p.dim, bg = p.black },
	Folded = { fg = p.dim, bg = p.black },
	EndOfBuffer = { fg = p.dim },
	NonText = { fg = p.listchars },
	Whitespace = { fg = p.listchars },
	SpecialKey = { fg = p.listchars },
	Directory = { fg = p.fg },
	MatchParen = { fg = p.search_fg, bold = true },
	QuickFixLine = { bg = p.line, bold = true },

	-- Split separators (almost pure white)
	VertSplit = { fg = p.split, bg = p.black },
	WinSeparator = { fg = p.split, bg = p.black },

	-- Selection and search
	Visual = { bg = p.border },
	VisualNOS = { bg = p.surface_hi },
	Search = { fg = p.search_fg, bg = p.search_bg },
	IncSearch = { fg = p.cursearch_fg, bg = p.cursearch_bg, bold = true },
	CurSearch = { fg = p.cursearch_fg, bg = p.cursearch_bg, bold = true },

	-- Messages
	-- TODO: add more colors here
	ModeMsg = { fg = p.fg, bg = p.black, bold = true },
	MoreMsg = { fg = p.fg, bg = p.black },
	MsgArea = { fg = p.fg, bg = p.black },
	MsgSeparator = { fg = p.border, bg = p.black },
	Question = { fg = p.fg, bg = p.black },
	WarningMsg = { fg = p.warn, bg = p.black },
	ErrorMsg = { fg = p.error, bg = p.black, bold = true },
	Error = { fg = p.error, bg = p.black, bold = true, reverse = true },
	Todo = { fg = p.warn, bold = true },

	-- Statusline, tabline, titlebar, toolbar
	StatusLine = { fg = p.statusline_fg, bg = p.statusline_bg, bold = true },
	StatusLineNC = { fg = p.statusline_nc_fg, bg = p.statusline_nc_bg, bold = true },
	TabLine = { fg = p.dim, bg = p.black },
	TabLineFill = { fg = p.fg, bg = p.black },
	TabLineSel = { fg = p.fg, bg = p.black, bold = true },
	TitleBar = { fg = p.fg, bg = p.black },
	TitleBarNC = { fg = p.dim, bg = p.black },
	ToolbarButton = { fg = p.fg, bg = p.black, bold = true },
	ToolbarLine = { bg = p.black },

	-- Spell
	SpellBad = { fg = p.error, sp = p.error, undercurl = true },
	SpellCap = { fg = p.warn, sp = p.warn, undercurl = true },
	SpellLocal = { fg = p.dim, sp = p.dim, undercurl = true },
	SpellRare = { fg = p.dim, sp = p.dim, undercurl = true },
}

-- Popups and floating windows
local popup = {
	-- Hover, documentation, diagnostics and other floats: pure black
	NormalFloat = { fg = p.fg, bg = p.black },
	FloatBorder = { fg = p.border, bg = p.black },
	FloatTitle = { fg = p.fg, bg = p.black },
	FloatFooter = { fg = p.dim, bg = p.black },

	-- Completion menu: almost black, selection is the only lighter row
	Pmenu = { fg = p.fg, bg = p.completion_bg },
	PmenuSel = { fg = p.fg, bg = p.surface },
	PmenuExtra = { fg = p.dim, bg = p.completion_bg },
	PmenuExtraSel = { fg = p.fg, bg = p.surface },
	PmenuKind = { fg = p.dim, bg = p.completion_bg },
	PmenuKindSel = { fg = p.fg, bg = p.surface },
	PmenuMatch = { fg = p.white, bg = p.completion_bg, bold = true },
	PmenuMatchSel = { fg = p.white, bg = p.surface, bold = true },
	PmenuSbar = { bg = p.completion_bg },
	PmenuThumb = { bg = p.border },
	WildMenu = { fg = p.fg, bg = p.surface_hi },
}

-- Vim syntax groups
local syntax = {
	Comment = { fg = p.comment },
	Constant = { fg = t.const },
	Number = { fg = t.const },
	String = { fg = p.string },
	Identifier = { fg = p.fg },
	Function = { fg = p.fg },
	Statement = { fg = p.fg_alt },
	Type = { fg = p.fg_alt },
	PreProc = { fg = p.fg_alt },
	Special = { fg = p.fg },
	Ignore = { fg = p.fg },
	Underlined = { fg = p.fg, underline = true },
	Title = { fg = p.fg, bold = true },

	Delimiter = { fg = t.delim },
	Operator = { fg = t.op },
}

-- Treesitter and LSP semantic tokens
local treesitter = {
	-- Comments
	["@comment.documentation"] = { fg = p.doc },
	["@comment.error"] = { fg = d.tag, bold = true },
	["@comment.warning"] = { fg = d.tag, bold = true },
	["@comment.todo"] = { fg = d.tag, bold = true },
	["@comment.note"] = { fg = d.tag, bold = true },

	-- Structure
	["@module"] = { fg = p.fg_alt },

	-- Annotations / decorators (@Override, @SpringBootApplication, ...): never italic
	["@attribute"] = { fg = p.fg_alt, italic = false },
	["@attribute.builtin"] = { fg = p.fg_alt, italic = false },
	["@lsp.type.annotation"] = { fg = p.fg_alt, italic = false },
	["@lsp.type.decorator"] = { fg = p.fg_alt, italic = false },
	["@lsp.typemod.annotation.declaration"] = { italic = false },

	-- Functions (never bold)
	["@function"] = { fg = p.fg },
	["@function.method"] = { fg = p.fg },
	["@function.call"] = { fg = p.fg },
	["@function.method.call"] = { fg = p.fg },
	["@function.builtin"] = { fg = p.fg },

	-- LSP semantic tokens
	["@lsp.type.function"] = { fg = p.fg },
	["@lsp.type.method"] = { fg = p.fg },
	["@lsp.typemod.function.declaration"] = {},
	["@lsp.typemod.method.declaration"] = {},
	["@lsp.type.operator"] = { fg = t.op },
	["@lsp.type.property"] = { fg = t.prop },

	-- Variables
	["@variable.parameter"] = { fg = p.fg, italic = true },
	["@variable.builtin"] = { fg = p.fg_alt, italic = true },
	["@variable.member"] = { fg = t.prop },
	["@property"] = { fg = t.prop },

	-- Literals
	["@boolean"] = { fg = p.fg },
	["@constant.builtin"] = { fg = t.const },
	["@string.escape"] = { fg = t.special },
	["@string.special"] = { fg = t.special },
	["@string.special.url"] = { fg = p.fg_alt, underline = true }, -- URIs (incl. the `comment` parser injection)

	-- Punctuation and operators
	["@punctuation"] = { fg = t.delim },
	["@punctuation.bracket"] = { fg = t.bracket },
	["@punctuation.delimiter"] = { fg = t.delim },
	["@punctuation.special"] = { fg = t.special }, -- ${ } in template strings
	["@operator"] = { fg = t.op },
	["@keyword.operator"] = { fg = t.op }, -- and, or, not, in, instanceof

	-- Tags
	["@tag"] = { fg = p.fg_alt },
	["@tag.delimiter"] = { fg = t.bracket },
	["@tag.attribute"] = { fg = p.fg_alt, italic = true },

	-- Generic markup
	["@markup.heading"] = { fg = p.fg, bold = true },
	["@markup.strong"] = { bold = true },
	["@markup.italic"] = { italic = true },
	["@markup.link"] = { fg = p.fg_alt, underline = true },
	["@markup.raw"] = { fg = p.fg_alt },

	-- Regex
	["@string.regexp"] = { fg = p.regex.string },
	["@character.special"] = { fg = t.special },
	["@operator.regex"] = { fg = p.warn },
	["@keyword.operator.regex"] = { fg = p.warn },
	["@punctuation.bracket.regex"] = { fg = p.dim },
	["@punctuation.delimiter.regex"] = { fg = p.regex.delimiter },
	["@property.regex"] = { fg = p.regex.property, italic = true },
	["@variable.builtin.regex"] = { fg = p.fg_alt },
}

-- Documentation comments (javadoc, luadoc, jsdoc, phpdoc, doxygen)
-- Grays only: roles are told apart by luminance, never by hue.
-- Injected parsers expose captures suffixed with the language name,
-- e.g. @keyword.luadoc (@param, @return) or @attribute.javadoc.
local docs = {}
do
	local base = {
		-- Tags (@param, @return, @throws, @see, @class, ...)
		["@keyword"] = { fg = d.tag },
		["@keyword.modifier"] = { fg = d.tag },
		["@keyword.directive"] = { fg = d.tag },
		["@attribute"] = { fg = d.tag, italic = false },
		["@tag"] = { fg = d.tag },
		["@tag.attribute"] = { fg = d.param, italic = false },
		["@label"] = { fg = d.tag },
		["@markup.heading"] = { fg = d.tag, bold = true },

		-- Parameters and names
		["@variable"] = { fg = d.param },
		["@variable.parameter"] = { fg = d.param, italic = false },
		["@variable.member"] = { fg = d.param },
		["@property"] = { fg = d.param },

		-- Types
		["@type"] = { fg = d.type },
		["@type.builtin"] = { fg = d.type },
		["@type.definition"] = { fg = d.type },
		["@module"] = { fg = d.type },

		-- Code, strings and literals
		["@markup.raw"] = { fg = d.code },
		["@string"] = { fg = d.string },
		["@constant"] = { fg = d.const },
		["@constant.builtin"] = { fg = d.const },
		["@number"] = { fg = d.const },
		["@boolean"] = { fg = d.const },

		-- Links
		["@markup.link"] = { fg = d.link, underline = true },
		["@markup.link.url"] = { fg = d.link, underline = true },
		["@markup.link.label"] = { fg = d.link },
		["@string.special.url"] = { fg = d.link, underline = true },

		-- Emphasis
		["@markup.strong"] = { fg = p.fg, bold = true },
		["@markup.italic"] = { fg = p.doc, italic = true },

		-- Punctuation
		["@punctuation"] = { fg = d.punct },
		["@punctuation.bracket"] = { fg = d.punct },
		["@punctuation.delimiter"] = { fg = d.punct },
		["@punctuation.special"] = { fg = d.punct },
		["@operator"] = { fg = d.punct },
		["@tag.delimiter"] = { fg = d.punct },

		-- Plain text inside the doc comment
		["@comment"] = { fg = p.doc },
		["@spell"] = { fg = p.doc },
	}

	for _, lang in ipairs({ "javadoc", "luadoc", "jsdoc", "phpdoc", "doxygen" }) do
		for group, spec in pairs(base) do
			docs[group .. "." .. lang] = vim.deepcopy(spec)
		end
	end
end

-- Diagnostics and LSP
local diagnostics = {
	DiagnosticError = { fg = p.error },
	DiagnosticWarn = { fg = p.warn },
	DiagnosticInfo = { fg = p.fg_alt },
	DiagnosticHint = { fg = p.comment },
	DiagnosticOk = { fg = p.ok },
	DiagnosticUnnecessary = { fg = p.comment },

	-- Virtual text: same color as the sign, with a faint background
	DiagnosticVirtualTextError = { fg = p.error, bg = p.error_bg },
	DiagnosticVirtualTextWarn = { fg = p.warn, bg = p.warn_bg },
	DiagnosticVirtualTextInfo = { fg = p.fg_alt, bg = p.info_bg },
	DiagnosticVirtualTextHint = { fg = p.comment, bg = p.hint_bg },
	DiagnosticVirtualTextOk = { fg = p.ok, bg = p.ok_bg },

	-- Full-line background (used by `signs.linehl` in vim.diagnostic.config)
	DiagnosticLineError = { bg = p.error_bg },
	DiagnosticLineWarn = { bg = p.warn_bg },
	DiagnosticLineInfo = { bg = p.info_bg },
	DiagnosticLineHint = { bg = p.hint_bg },

	-- Straight underline instead of curls
	DiagnosticUnderlineError = { sp = p.error, underline = true },
	DiagnosticUnderlineWarn = { sp = p.warn, underline = true },
	DiagnosticUnderlineInfo = { sp = p.fg_alt, underline = true },
	DiagnosticUnderlineHint = { sp = p.comment, underline = true },
	DiagnosticUnderlineOk = { sp = p.ok, underline = true },

	LspInlayHint = { fg = p.comment, bg = p.inlay_bg, italic = true },
	LspReferenceText = { bg = p.surface },
	LspReferenceRead = { bg = p.surface },
	LspReferenceWrite = { bg = p.surface, underline = true },
}

-- Diff
local diff = {
	-- Lines
	DiffAdd = { fg = p.fg, bg = p.diff.add_bg },
	DiffChange = { fg = p.fg, bg = p.diff.change_bg },
	DiffDelete = { fg = p.diff.removed, bg = p.diff.delete_bg },

	-- Text inside a line
	DiffText = { fg = p.white, bg = p.diff.text_bg, bold = true },
	DiffAddText = { fg = p.white, bg = p.diff.add_text_bg, bold = true },
	DiffDeleteText = { fg = p.white, bg = p.diff.delete_text_bg, bold = true },

	-- Signs and diff syntax
	Added = { fg = p.diff.added },
	Changed = { fg = p.diff.changed },
	Removed = { fg = p.diff.removed },
	diffFile = { fg = p.fg, bold = true },
	diffLine = { fg = p.diff.line },
}

-- Oil.nvim (file explorer)
local oil = {
	-- Entries
	OilDir = { fg = o.dir, bold = true },
	OilDirHidden = { fg = o.dir_hidden, bold = true },
	OilDirIcon = { fg = o.dir },
	OilFile = { fg = p.fg },
	OilFileHidden = { fg = o.hidden },
	OilExecutable = { fg = o.exec, bold = true },
	OilExecutableHidden = { fg = o.exec, bold = true },
	OilLink = { fg = o.link },
	OilLinkHidden = { fg = o.link_target },
	OilLinkTarget = { fg = o.link_target },
	OilLinkTargetHidden = { fg = o.hidden },
	OilOrphanLink = { fg = p.error },
	OilOrphanLinkHidden = { fg = p.error },
	OilOrphanLinkTarget = { fg = p.error, bold = true },
	OilOrphanLinkTargetHidden = { fg = p.error },
	OilSocket = { fg = o.socket },
	OilSocketHidden = { fg = o.socket },
	OilHidden = { fg = o.hidden },
	OilEmpty = { fg = o.hidden },

	-- Pending actions
	OilCreate = { fg = p.diff.added, bold = true },
	OilCopy = { fg = p.diff.added, bold = true },
	OilMove = { fg = p.warn, bold = true },
	OilChange = { fg = p.diff.changed, bold = true },
	OilDelete = { fg = p.diff.removed, bold = true },
	OilPurge = { fg = p.error, bold = true },
	OilRestore = { fg = p.ok, bold = true },
	OilTrash = { fg = p.warn },
	OilTrashSourcePath = { fg = o.meta },

	-- Columns: size, mtime, permissions
	OilSize = { fg = o.meta },
	OilMtime = { fg = o.meta },
	OilPermissionNone = { fg = o.hidden },
	OilPermissionRead = { fg = o.read },
	OilPermissionWrite = { fg = o.write },
	OilPermissionExecute = { fg = o.execute, bold = true },
	OilPermissionSetuid = { fg = o.socket },
	OilPermissionSetgid = { fg = o.socket },
	OilPermissionSticky = { fg = o.socket },
	OilTypeDir = { fg = o.dir, bold = true },
	OilTypeFile = { fg = p.fg },
	OilTypeLink = { fg = o.link },
	OilTypeSocket = { fg = o.socket },
	OilTypeFifo = { fg = o.socket },
}

-- Markdown

local markdown = {
	-- Frontmatter fences (---)
	["@keyword.directive.markdown"] = { fg = md.accent },

	-- Structural punctuation
	["@punctuation.special.markdown"] = { fg = p.fg },
	["@punctuation.delimiter.markdown"] = { fg = p.fg },

	-- Lists and task items
	["@markup.list.markdown"] = { fg = md.accent, bold = true },
	["@markup.list.checked.markdown"] = { fg = md.marker },
	["@markup.list.unchecked.markdown"] = { fg = md.accent, bold = true },

	-- Blockquote
	["@markup.quote.markdown"] = { fg = md.italic, italic = true },

	-- Code blocks
	["@markup.raw.block.markdown"] = { fg = md.block },
	["@markup.raw.delimiter.markdown"] = { fg = md.accent },
	["@label.markdown"] = { fg = md.accent, italic = true },

	-- Inline emphasis
	["@markup.strong.markdown_inline"] = { fg = p.white, bold = true },
	["@markup.italic.markdown_inline"] = { fg = md.italic, italic = true },
	["@markup.strikethrough.markdown_inline"] = { fg = md.strike, strikethrough = true },

	-- Inline code and math
	["@markup.raw.markdown_inline"] = { fg = md.code, bg = p.popup_bg },
	["@markup.math.markdown_inline"] = { fg = md.code },
	["@markup.math.markdown"] = { fg = md.code },
	["@markup.math.latex"] = { fg = md.code }, -- injected latex inside math (also affects .tex)
	["@punctuation.special.markdown_inline"] = { fg = md.code }, -- $ delimiters

	-- Inline links
	["@markup.link.markdown_inline"] = { fg = md.marker },
	["@markup.link.label.markdown_inline"] = { fg = md.code, underline = true },
	["@markup.link.url.markdown_inline"] = { fg = p.accent, underline = true },

	-- Inline escapes and conceal
	["@string.escape.markdown_inline"] = { fg = md.accent },
	["@conceal.markdown_inline"] = { fg = md.marker },
}

-- Headings (generated from the gradient table)
do
	local levels = {
		p.white,
		p.fg,
		p.fg_alt,
		p.string,
		p.string,
		p.string,
	}

	markdown["@markup.heading.markdown"] = { fg = levels[1], bold = true }
	markdown["@markup.heading.marker.markdown"] = { fg = levels[1] }

	for i, color in ipairs(levels) do
		markdown[("@markup.heading.%d.markdown"):format(i)] = { fg = color, bold = true }
		markdown[("@markup.heading.%d.marker.markdown"):format(i)] = { fg = color }
	end
end

-- Frontmatter (YAML injected into markdown), applied through its own namespace
local frontmatter = {
	["@property.yaml"] = { fg = md.accent }, -- keys
	["@string.yaml"] = { fg = md.string }, -- string values
	["@number.yaml"] = { fg = md.accent },
	["@number.float.yaml"] = { fg = md.accent },
	["@boolean.yaml"] = { fg = md.accent },
	["@constant.builtin.yaml"] = { fg = md.accent }, -- null
	["@label.yaml"] = { fg = md.accent }, -- anchors / aliases
	["@type.yaml"] = { fg = md.accent }, -- tags
	["@punctuation.delimiter.yaml"] = { fg = md.marker }, -- : - ,
	["@punctuation.bracket.yaml"] = { fg = md.marker }, -- [ ] { }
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
