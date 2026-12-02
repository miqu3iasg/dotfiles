-- colors/bruto.lua

-- For hardcore developers only.
--
-- Copyright (c) Miquéias Alves Medeiros <https://github.com/miqu3iasg>
--
-- See: :help group-name
-- See: :help treesitter-highlight
--
-- SPDX-License-Identifier: MIT

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
	vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "bruto"

---@type table<string, string>
local c = {
	black = "#000000",
	white = "#ffffff",
	gray = "#aaaaaa", -- comments, hints, inactive statusline and tabs
	blue = "#0000aa", -- menu and float background
	cyan = "#00aaaa", -- MatchParen only
	magenta = "#aa00aa",
	brown = "#aa5500", -- preproc, line numbers
	green = "#00aa00",
	red = "#aa0000",
	-- bright variants
	b_cyan = "#55ffff", -- chrome: directories, links, menu selection
	b_magenta = "#ff55ff", -- strings
	b_green = "#55ff55", -- types
	b_yellow = "#ffff55", -- statements
	b_red = "#ff5555", -- errors
	b_blue = "#5555ff", -- chrome: NonText, invisible characters
}

---@type table<string, table>
local groups = {
	-- base
	Normal = { fg = c.white, bg = c.black },
	Cursor = { fg = c.black, bg = c.white },
	CursorLine = {},
	CursorLineNr = { fg = c.b_yellow, bold = true },
	LineNr = { fg = c.brown },
	SignColumn = { fg = c.b_cyan, bg = c.black },
	ColorColumn = { bg = c.blue },
	NonText = { fg = c.b_blue, bold = true },
	Whitespace = { fg = c.b_blue },
	SpecialKey = { fg = c.b_blue },
	EndOfBuffer = { fg = c.b_blue, bold = true },
	Directory = { fg = c.b_cyan },
	MatchParen = { fg = c.white, bg = c.cyan },
	Folded = { fg = c.b_cyan, bg = c.black },
	FoldColumn = { fg = c.b_cyan, bg = c.black },
	VertSplit = { fg = c.white, bg = c.black },
	WinSeparator = { fg = c.white, bg = c.black },

	-- selection and search
	Visual = { reverse = true },
	Search = { fg = c.white, bg = c.blue },
	IncSearch = { reverse = true },
	CurSearch = { reverse = true, bold = true },

	-- statusline: reverse video, inactive ones one step darker
	StatusLine = { fg = c.black, bg = c.white, bold = true },
	StatusLineNC = { fg = c.black, bg = c.gray },
	TabLine = { fg = c.black, bg = c.gray },
	TabLineFill = { reverse = true },
	TabLineSel = { fg = c.white, bold = true },

	-- menus and floats: DOS blue
	Pmenu = { fg = c.white, bg = c.blue },
	PmenuSel = { fg = c.black, bg = c.b_cyan },
	PmenuSbar = { bg = c.b_blue },
	PmenuThumb = { bg = c.white },
	WildMenu = { fg = c.black, bg = c.b_yellow },
	NormalFloat = { fg = c.white, bg = c.blue },
	FloatBorder = { fg = c.white, bg = c.blue },
	FloatTitle = { fg = c.b_yellow, bg = c.blue, bold = true },

	-- messages
	ModeMsg = { bold = true },
	MoreMsg = { fg = c.b_green, bold = true },
	Question = { fg = c.b_green, bold = true },
	WarningMsg = { fg = c.b_yellow, bold = true },
	ErrorMsg = { fg = c.white, bg = c.red, bold = true },
	Error = { fg = c.white, bg = c.red, bold = true },
	Todo = { fg = c.black, bg = c.b_yellow },
	SpellBad = { fg = c.b_red, underline = true },
	SpellCap = { fg = c.b_yellow, underline = true },
	SpellLocal = { fg = c.b_cyan, underline = true },
	SpellRare = { fg = c.b_cyan, underline = true },

	-- syntax (elflord): base groups, everything else inherits from these
	Comment = { fg = c.gray },
	Constant = { fg = c.white, bold = true },
	String = { fg = c.b_magenta },
	Character = { fg = c.b_magenta },
	Identifier = { fg = c.white },
	Function = { fg = c.white },
	Statement = { fg = c.b_yellow },
	PreProc = { fg = c.brown },
	Type = { fg = c.b_green, bold = true },
	Special = { fg = c.white, bold = true }, -- red here would color every inheriting group
	Delimiter = { fg = c.white },
	Operator = { fg = c.white },
	Underlined = { fg = c.b_cyan, underline = true },
	Title = { fg = c.white, bold = true },
	Ignore = { fg = c.b_blue },

	-- diff: solid blocks of pure color
	DiffAdd = { fg = c.white, bg = c.green },
	DiffChange = { fg = c.white, bg = c.blue },
	DiffDelete = { fg = c.white, bg = c.red },
	DiffText = { fg = c.black, bg = c.b_yellow, bold = true },
	Added = { fg = c.b_green },
	Changed = { fg = c.b_yellow },
	Removed = { fg = c.b_red },

	-- diagnostics: no background, straight underline
	DiagnosticError = { fg = c.b_red, bold = true },
	DiagnosticWarn = { fg = c.b_yellow },
	DiagnosticInfo = { fg = c.b_cyan },
	DiagnosticHint = { fg = c.gray },
	DiagnosticOk = { fg = c.b_green },
	DiagnosticUnnecessary = { fg = c.gray },
	DiagnosticUnderlineError = { sp = c.b_red, underline = true },
	DiagnosticUnderlineWarn = { sp = c.b_yellow, underline = true },
	DiagnosticUnderlineInfo = { sp = c.b_cyan, underline = true },
	DiagnosticUnderlineHint = { sp = c.gray, underline = true },
	LspInlayHint = { fg = c.gray },
	LspReferenceText = { underline = true },
	LspReferenceRead = { underline = true },
	LspReferenceWrite = { underline = true, bold = true },

	-- treesitter: every group points at a base group above
	["@variable"] = { fg = c.white },
	["@variable.builtin"] = { link = "Statement" }, -- self, this
	["@variable.parameter"] = { link = "Identifier" },
	["@variable.member"] = { link = "Identifier" },
	["@property"] = { link = "Identifier" },
	["@module"] = { link = "Identifier" },
	["@module.builtin"] = { link = "Identifier" },

	["@constant"] = { link = "Constant" },
	["@constant.builtin"] = { link = "Constant" }, -- true, nil, null
	["@constant.macro"] = { link = "PreProc" },
	["@number"] = { link = "Constant" },
	["@number.float"] = { link = "Constant" },
	["@boolean"] = { link = "Constant" },

	["@string"] = { link = "String" },
	["@string.regexp"] = { link = "String" },
	["@string.special"] = { link = "String" },
	["@string.escape"] = { fg = c.b_yellow }, -- \n, \t inside strings
	["@character"] = { link = "Character" },
	["@character.special"] = { link = "Character" },

	["@type"] = { link = "Type" },
	["@type.builtin"] = { link = "Type" },
	["@type.definition"] = { link = "Type" },
	["@constructor"] = { link = "Function" },
	["@attribute"] = { link = "PreProc" },

	["@function"] = { link = "Function" },
	["@function.builtin"] = { link = "Function" },
	["@function.call"] = { link = "Function" },
	["@function.method"] = { link = "Function" },
	["@function.method.call"] = { link = "Function" },
	["@function.macro"] = { link = "PreProc" },

	["@keyword"] = { link = "Statement" },
	["@keyword.function"] = { link = "Statement" },
	["@keyword.return"] = { link = "Statement" },
	["@keyword.operator"] = { link = "Statement" },
	["@keyword.conditional"] = { link = "Statement" },
	["@keyword.repeat"] = { link = "Statement" },
	["@keyword.exception"] = { link = "Statement" },
	["@keyword.import"] = { link = "PreProc" },
	["@keyword.directive"] = { link = "PreProc" },
	["@keyword.directive.define"] = { link = "PreProc" },
	["@label"] = { link = "Statement" },
	["@operator"] = { link = "Operator" },

	-- punctuation stays uncolored
	["@punctuation"] = { link = "Delimiter" },
	["@punctuation.bracket"] = { link = "Delimiter" },
	["@punctuation.delimiter"] = { link = "Delimiter" },
	["@punctuation.special"] = { link = "Delimiter" },

	["@comment"] = { link = "Comment" },
	["@comment.documentation"] = { link = "Comment" },
	["@comment.error"] = { fg = c.white, bg = c.red, bold = true },
	["@comment.warning"] = { fg = c.black, bg = c.b_yellow, bold = true },
	["@comment.todo"] = { fg = c.black, bg = c.b_yellow },
	["@comment.note"] = { fg = c.black, bg = c.b_cyan },

	["@tag"] = { link = "Statement" },
	["@tag.builtin"] = { link = "Statement" },
	["@tag.attribute"] = { link = "Identifier" },
	["@tag.delimiter"] = { link = "Delimiter" },

	["@markup.heading"] = { fg = c.white, bold = true },
	["@markup.strong"] = { bold = true },
	["@markup.italic"] = {},
	["@markup.strikethrough"] = { strikethrough = true },
	["@markup.underline"] = { underline = true },
	["@markup.link"] = { fg = c.b_cyan, underline = true },
	["@markup.link.url"] = { fg = c.b_cyan, underline = true },
	["@markup.raw"] = { fg = c.b_cyan },
	["@markup.list"] = { link = "Delimiter" },

	["@diff.plus"] = { link = "Added" },
	["@diff.minus"] = { link = "Removed" },
	["@diff.delta"] = { link = "Changed" },

	-- rainbow-delimiters paints its first level red regardless of the scheme
	RainbowDelimiterRed = { fg = c.white },
	RainbowDelimiterYellow = { fg = c.white },
	RainbowDelimiterBlue = { fg = c.white },
	RainbowDelimiterOrange = { fg = c.white },
	RainbowDelimiterGreen = { fg = c.white },
	RainbowDelimiterViolet = { fg = c.white },
	RainbowDelimiterCyan = { fg = c.white },
}

for name, spec in pairs(groups) do
	vim.api.nvim_set_hl(0, name, spec)
end

-- Embedded terminal: the 16 VGA colors
---@type string[]
local term = {
	"#000000",
	"#aa0000",
	"#00aa00",
	"#aa5500",
	"#0000aa",
	"#aa00aa",
	"#00aaaa",
	"#aaaaaa",
	"#555555",
	"#ff5555",
	"#55ff55",
	"#ffff55",
	"#5555ff",
	"#ff55ff",
	"#55ffff",
	"#ffffff",
}
for i, color in ipairs(term) do
	vim.g["terminal_color_" .. (i - 1)] = color
end
