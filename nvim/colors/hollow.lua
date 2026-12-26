-- colors/hollow.lua
--
-- A hollowed-out variant of the Quiet colorscheme (Maxence Weynans).
--
-- Copyright (c) Maxence Weynans <neutaaaaan@gmail.com>
-- Copyright (c) Miquéias Alves Medeiros <https://github.com/miqu3iasg>
--
-- See: `:help license`
--
-- SPDX-License-Identifier: Vim

vim.o.termguicolors = true
vim.o.background = "dark"
vim.cmd("runtime colors/vim.lua")
vim.g.colors_name = "hollow"

-- Palette
local black, white, fg = "#000000", "#ffffff", "#d0d0d0"
local dim, faint, blank = "#8a8a8a", "#666666", "#2a2a2a"
local menu, line, surface, border = "#0b0b0b", "#121212", "#1f1f1f", "#4a4a4a"
local red, orange, green, blue = "#d06b6b", "#d19a5c", "#79ae7d", "#7a9fe0"
local yellow, pink = "#e6c84a", "#c2269b"

local function hi(names, spec)
	for name in names:gmatch("%S+") do
		vim.api.nvim_set_hl(0, name, spec)
	end
end
local function link(target, names) hi(names, { link = target }) end

-- Editor UI
hi("Normal SignColumn MoreMsg MsgArea Question TabLineFill TitleBar NormalFloat", { fg = fg, bg = black })
hi("ModeMsg TabLineSel WinBar ToolbarButton FloatTitle", { fg = fg, bg = black, bold = true })
hi("FoldColumn Folded TabLine WinBarNC TitleBarNC FloatFooter", { fg = dim, bg = black })
hi("Cursor", { fg = black, bg = white })
hi("CursorLine", { bg = line })
hi("CursorColumn ColorColumn LspReferenceText LspReferenceRead", { bg = surface })
hi("LspReferenceWrite", { bg = surface, underline = true })
hi("CursorLineNr", { fg = fg, bg = line, bold = true })
hi("Conceal @lsp.typemod.function.declaration @lsp.typemod.method.declaration", {})
hi("LineNr NonText FlashBackdrop LeapBackdrop HopUnmatched", { fg = faint })
hi("EndOfBuffer", { fg = dim })
hi("Whitespace SpecialKey", { fg = blank })
hi("MatchParen", { fg = white, bg = "#5c5c5c", bold = true, underline = true })
hi("QuickFixLine", { bg = line, bold = true })
hi("VertSplit WinSeparator", { fg = "#8c8c8c", bg = black })
hi("Visual", { bg = "#233a7c" })
hi("VisualNOS", { bg = "#192a5a" })
hi("Search", { fg = black, bg = yellow })
hi("IncSearch CurSearch Substitute FlashLabel LeapLabel HopNextKey HopNextKey1", { fg = white, bg = pink, bold = true })
hi("HopNextKey2", { fg = yellow, bold = true })
hi("WarningMsg", { fg = orange, bg = black })
hi("ErrorMsg", { fg = red, bg = black, bold = true })
hi("Error", { fg = red, bg = black, bold = true, reverse = true })
hi("StatusLine MsgSeparator", { fg = black, bg = "#bdbdbd", bold = true })
hi("StatusLineNC", { fg = black, bg = dim, bold = true })
hi("ToolbarLine", { bg = black })
hi("SpellBad", { sp = red, undercurl = true })
hi("SpellCap", { sp = orange, undercurl = true })
hi("SpellLocal SpellRare", { sp = dim, undercurl = true })

-- Popups
hi("FloatBorder", { fg = border, bg = black })
hi("Pmenu", { fg = fg, bg = menu })
hi("PmenuExtra PmenuKind", { fg = dim, bg = menu })
hi("PmenuSel PmenuExtraSel PmenuKindSel WildMenu", { fg = fg, bg = surface })
hi("PmenuMatch", { fg = yellow, bg = menu, bold = true })
hi("PmenuMatchSel", { fg = yellow, bg = surface, bold = true })
hi("PmenuSbar", { bg = menu })
hi("PmenuThumb", { bg = border })

-- Syntax and Treesitter: everything is `fg`, only comments and delimiters recede
hi("Constant Number String Identifier Function Statement Type PreProc Special Ignore Operator Directory", { fg = fg })
hi(
	"@module @function @function.method @function.call @function.method.call @lsp.type.function @lsp.type.method @lsp.type.operator @lsp.type.property @variable.member @property @type.builtin @boolean",
	{ fg = fg }
)
hi(
	"@string.escape @string.special @punctuation.bracket @punctuation.special @operator @keyword.operator @tag @markup.raw @string.regexp @character.special @operator.regex @keyword.operator.regex @variable.builtin.regex",
	{ fg = fg }
)
hi("@attribute @attribute.builtin @lsp.type.annotation @lsp.type.decorator", { fg = fg })
hi("@lsp.typemod.annotation.declaration", {})
hi("@function.builtin @lsp.type.parameter @variable.parameter @variable.builtin @constant.builtin @tag.attribute @property.regex @comment.note", { fg = fg })
hi("Comment Delimiter @punctuation @punctuation.delimiter @tag.delimiter @punctuation.bracket.regex @punctuation.delimiter.regex", { fg = dim })
hi("Underlined @string.special.url @markup.link", { fg = fg, underline = true })
hi("Title Todo @comment.todo @markup.heading", { fg = fg, bold = true })
hi("@comment.error", { fg = red, bold = true })
hi("@comment.warning", { fg = orange, bold = true })
hi("@comment.documentation", { fg = "#a0a0a0" })
hi("@markup.strong", { bold = true })
hi("@markup.italic", {})

-- Documentation comments: one gray per role. Every suffixed capture must be
-- listed, or it falls back to the brighter global one.
local d_tag, d_name, d_code, d_type, d_text, d_punct = "#ececec", "#d6d6d6", "#c8c8c8", "#b4b4b4", "#a0a0a0", "#6e6e6e"
local function doc(names, spec)
	for name in names:gmatch("%S+") do
		for _, lang in ipairs({ "javadoc", "luadoc", "jsdoc", "phpdoc", "doxygen" }) do
			hi(name .. "." .. lang, spec)
		end
	end
end
doc(
	"@keyword @keyword.modifier @keyword.directive @keyword.import @keyword.type @keyword.function @keyword.return @keyword.exception @keyword.conditional @keyword.repeat @label @function.macro @markup.heading",
	{ fg = d_tag, bold = true }
)
doc("@attribute @attribute.builtin", { fg = d_tag, bold = true })
doc("@variable", { fg = d_name })
doc("@tag.attribute @variable.parameter @variable.member @variable.builtin @property", { fg = d_name })
doc("@tag @type @type.builtin @type.definition @type.qualifier @constructor @module", { fg = d_type })
doc("@markup.raw @markup.raw.block", { fg = d_code, bg = line })
doc(
	"@function @function.method @function.call @function.method.call @function.builtin @string @string.escape @string.regexp @character @constant @constant.builtin @number @number.float @boolean",
	{ fg = d_code }
)
doc("@markup.link @markup.link.url @markup.link.label @string.special.url", { fg = d_type, underline = true })
doc("@string.special", { fg = d_type })
doc("@markup.strong", { fg = d_text, bold = true })
doc("@markup.italic @markup.quote", { fg = d_text })
doc("@markup.strikethrough", { fg = d_punct, strikethrough = true })
doc(
	"@tag.delimiter @punctuation @punctuation.bracket @punctuation.delimiter @punctuation.special @operator @keyword.operator @markup.list @conceal",
	{ fg = d_punct }
)
doc("@comment @spell @none", { fg = d_text })
hi("javaCommentTitle", { fg = d_text })
hi("javaDocTags jsDocTags", { fg = d_tag, bold = true })
hi("javaDocParam jsDocParam", { fg = d_name })
hi("javaDocSeeTag jsDocSeeTag", { fg = d_type, underline = true })

-- Diagnostics and LSP
for level, c in pairs({ Error = red, Warn = orange, Info = fg, Hint = dim, Ok = green }) do
	hi("Diagnostic" .. level, { fg = c })
	hi("DiagnosticUnderline" .. level, { sp = c, underline = true })
end
for level, c in pairs({ Error = { red, "#1f0d0d" }, Warn = { orange, "#1f1508" }, Info = { fg, "#141414" }, Hint = { dim, "#141414" } }) do
	hi("DiagnosticVirtualText" .. level, { fg = c[1], bg = c[2] })
	hi("DiagnosticLine" .. level, { bg = c[2] })
end
hi("DiagnosticVirtualTextOk", { fg = green, bg = "#0d1f12" })
hi("DiagnosticUnnecessary", { fg = dim })
hi("LspInlayHint", { fg = dim, bg = line })

-- Diff
hi("DiffAdd", { fg = fg, bg = "#0f1f13" })
hi("DiffChange", { fg = fg, bg = "#101a2c" })
hi("DiffDelete", { fg = red, bg = "#241214" })
hi("DiffText", { fg = white, bg = "#1f3a70", bold = true })
hi("DiffAddText", { fg = white, bg = "#1f4a2a", bold = true })
hi("DiffDeleteText", { fg = white, bg = "#5a2024", bold = true })
hi("Added", { fg = green })
hi("Changed diffLine", { fg = blue })
hi("Removed", { fg = red })
hi("diffFile", { fg = fg, bold = true })

-- Oil: entries are told apart by style, color marks pending actions
hi("OilDir OilTypeDir OilPermissionExecute", { fg = fg, bold = true })
hi("OilDirHidden", { fg = faint, bold = true })
hi("OilDirIcon OilFile OilTypeFile OilPermissionWrite", { fg = fg })
hi("OilFileHidden OilHidden OilEmpty OilPermissionNone OilLinkTargetHidden", { fg = faint })
hi("OilLink OilTypeLink", { fg = fg, underline = true })
hi("OilLinkHidden", { fg = faint, underline = true })
hi("OilSocket OilTypeSocket OilTypeFifo OilPermissionSetuid OilPermissionSetgid OilPermissionSticky", { fg = fg })
hi("OilSocketHidden", { fg = faint })
hi("OilLinkTarget OilTrashSourcePath OilSize OilMtime OilPermissionRead", { fg = dim })
hi("OilOrphanLink OilOrphanLinkHidden OilOrphanLinkTargetHidden", { fg = red })
hi("OilOrphanLinkTarget OilDelete OilPurge", { fg = red, bold = true })
hi("OilExecutable OilExecutableHidden OilCreate OilCopy OilRestore", { fg = green, bold = true })
hi("OilMove", { fg = orange, bold = true })
hi("OilChange", { fg = blue, bold = true })
hi("OilTrash", { fg = orange })

-- Markdown
hi(
	"@keyword.directive.markdown @markup.raw.delimiter.markdown @punctuation.special.markdown_inline @markup.link.markdown_inline @string.escape.markdown_inline @conceal.markdown_inline @markup.list.checked.markdown",
	{ fg = dim }
)
hi(
	"@punctuation.special.markdown @punctuation.delimiter.markdown @markup.raw.block.markdown @markup.math.markdown_inline @markup.math.markdown @markup.math.latex @markup.heading.marker.markdown",
	{ fg = fg }
)
hi("@markup.list.markdown", { fg = dim, bold = true })
hi("@markup.list.unchecked.markdown @markup.strong.markdown_inline", { fg = fg, bold = true })
hi("@markup.quote.markdown @markup.italic.markdown_inline", { fg = fg })
hi("@label.markdown", { fg = dim })
hi("@markup.strikethrough.markdown_inline", { fg = dim, strikethrough = true })
hi("@markup.raw.markdown_inline", { fg = fg, bg = line })
hi("@markup.link.label.markdown_inline", { fg = fg, underline = true })
hi("@markup.link.url.markdown_inline", { fg = dim, underline = true })
hi("@markup.heading.markdown @markup.heading.1.markdown @markup.heading.2.markdown", { fg = fg, bold = true })
hi("@markup.heading.3.markdown", { fg = fg, bold = true })
hi("@markup.heading.4.markdown @markup.heading.5.markdown", { fg = fg })
hi("@markup.heading.6.markdown", { fg = fg })
for i = 1, 6 do
	hi("@markup.heading." .. i .. ".marker.markdown", { fg = fg })
end

-- Links
link("Number", "Boolean Float")
link("Constant", "Character")
link("Statement", "Conditional Exception Keyword Label Repeat")
link("Special", "Debug SpecialChar SpecialComment Tag")
link("PreProc", "Define Include Macro PreCondit")
link("Type", "StorageClass Structure Typedef")
link("Pmenu", "MessageWindow")
link("Todo", "PopupNotification")
link("StatusLine", "StatusLineTerm")
link("StatusLineNC", "StatusLineTermNC")
link("Cursor", "TermCursor lCursor")
link("ModeMsg", "debugBreakpoint")
link("CursorLine", "debugPC")
link("Search", "FlashMatch LeapMatch")
link("CurSearch", "FlashCurrent")
link("LeapLabel", "LeapLabelPrimary")
link("Comment", "diffIndexLine diffSubname diffComment")
link("Added", "diffAdded diffNewFile @diff.plus GitSignsAdd GitSignsAddNr")
link("Removed", "diffRemoved diffOldFile @diff.minus GitSignsDelete GitSignsDeleteNr")
link("Changed", "diffChanged @diff.delta GitSignsChange GitSignsChangeNr")
link("DiffAdd", "GitSignsAddLn GitSignsAddPreview")
link("DiffChange", "GitSignsChangeLn")
link("DiffText", "GitSignsChangeInline")
link("DiffAddText", "GitSignsAddInline")
link("DiffDelete", "GitSignsDeletePreview GitSignsDeleteVirtLn")
link("DiffDeleteText", "GitSignsDeleteInline GitSignsDeleteVirtLnInLine")
for i = 1, 6 do
	link("@markup.heading." .. i .. ".markdown", "markdownH" .. i)
end
link("@markup.heading.marker.markdown", "markdownHeadingDelimiter markdownHeadingRule")
link("@markup.raw.markdown_inline", "markdownCode")
link("@markup.raw.block.markdown", "markdownCodeBlock")
link("@markup.raw.delimiter.markdown", "markdownCodeDelimiter")
link("@markup.quote.markdown", "markdownBlockquote")
link("@markup.list.markdown", "markdownListMarker markdownOrderedListMarker")
link("@punctuation.special.markdown", "markdownRule")
link("@markup.strong.markdown_inline", "markdownBold markdownBoldItalic")
link("@markup.italic.markdown_inline", "markdownItalic")
link("@markup.strikethrough.markdown_inline", "markdownStrike")
link("@markup.link.label.markdown_inline", "markdownLinkText")
link("@markup.link.url.markdown_inline", "markdownUrl markdownAutomaticLink")
link("@markup.link.markdown_inline", "markdownLinkDelimiter markdownIdDelimiter")
link("@string.escape.markdown_inline", "markdownEscape")

-- Frontmatter colors live in their own namespace, so plain YAML is not affected.
local name = "hollow_markdown"
local ns = vim.api.nvim_create_namespace(name)
local function yaml(groups, spec)
	for group in groups:gmatch("%S+") do
		vim.api.nvim_set_hl(ns, "@" .. group .. ".yaml", spec)
	end
end
yaml("property string number number.float boolean label type", { fg = fg })
yaml("constant.builtin", { fg = fg })
yaml("punctuation.delimiter punctuation.bracket", { fg = dim })

local function sync()
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "markdown" then
			vim.api.nvim_win_set_hl_ns(win, ns)
			vim.w[win][name] = true
		elseif vim.w[win][name] then
			vim.api.nvim_win_set_hl_ns(win, 0)
			vim.w[win][name] = nil
		end
	end
end
vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter", "BufEnter", "WinEnter" }, {
	group = vim.api.nvim_create_augroup(name, { clear = true }),
	callback = sync,
})
sync()
