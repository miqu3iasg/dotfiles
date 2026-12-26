-- colors/insanity.lua

-- For those who are insane.
--
-- Copyright (c) Robertus Chris <diawan@pm.me>
-- Copyright (c) Miquéias Medeiros <contatomiqueiasalvesdev@gmail.com>
--
-- See: https://github.com/bruhtus/dotfiles/blob/master/.vim/colors/insanity.vim
--
-- SPDX-License-Identifier: MIT

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
	vim.cmd("syntax reset")
end
vim.o.termguicolors = true
vim.o.background = "dark"
vim.g.colors_name = "insanity"

local none, black = "NONE", "#000000"
local surface, popup = "#111111", "#0d0d0d"
local faint, gray, fg = "#3b3b3b", "#808080", "#d8d8d8"
local guide, comment, split = "#2e2e2e", "#636262", "#5a5a5a"
local red, green, yellow, blue = "#d75f5f", "#7a9c7a", "#7d7d70", "#5f87ff"
local magenta, cyan = "#d787af", "#80bdbd"
local br_red, br_yellow, br_cyan = "#ff5f5f", "#ffd751", "#c9d6d6"

local function hi(names, spec)
	for name in names:gmatch("%S+") do
		vim.api.nvim_set_hl(0, name, spec)
	end
end
local function link(target, names) hi(names, { link = target }) end

-- Editor UI
hi("Normal", { fg = fg, bg = none, nocombine = true })
hi("NormalFloat", { bg = none })
hi("WildMenu", { fg = fg, bg = none })
hi("Pmenu", { fg = fg, bg = none, nocombine = true })
hi("PmenuSbar TabLineFill", { bg = none, nocombine = true })
hi("SignColumn @lsp.type.comment", {})
hi("FloatBorder", { fg = "#2a2a2a", bg = none })
hi("VertSplit WinSeparator", { fg = split, bg = none })
hi("ColorColumn CursorLine LspReferenceText LspReferenceRead", { bg = surface })
hi("LspReferenceWrite", { bg = surface, underline = true })
hi("Conceal", { fg = faint, nocombine = true })
hi("Cursor", { fg = black, bg = fg })
hi("TermCursorNC", { fg = black, bg = gray })
hi("CursorLineNr", { fg = comment, bold = true })
hi("LineNr LineNrAbove", { fg = comment })
hi("Whitespace IblIndent", { fg = guide })
hi("IblScope @markup.raw.delimiter @markup.list.checked", { fg = faint })
hi("Directory", { fg = blue })
hi("MatchParen", { fg = br_cyan, bg = surface, bold = true })
hi("NonText", { fg = gray, nocombine = true })
hi("Search", { fg = fg, bg = "#d75fd7" })
hi("Visual", { bg = "#2d2d2d" })
hi("ErrorMsg", { fg = br_red, nocombine = true })
hi("WarningMsg", { fg = fg, nocombine = true })
hi("QuickFixLine healthSuccess", { fg = green })
hi("Folded DiagnosticUnnecessary", { fg = gray })
hi("PmenuSel", { fg = fg, bg = surface })
hi("PmenuThumb", { bg = faint })
hi("PmenuMatch", { fg = fg, bold = true })
hi("StatusLine", { fg = fg, bg = surface, nocombine = true })
hi("StatusLineNC", { fg = "#878769", bg = popup, nocombine = true })
hi("TabLine", { fg = yellow, bg = none, nocombine = true })
hi("TabLineSel", { fg = gray, bg = none, nocombine = true })
hi("SpellBad", { undercurl = true, sp = red })
hi("SpellCap", { undercurl = true, sp = blue })

-- Diff and git
hi("DiffAdd", { fg = green, bg = "#0c130c" })
hi("DiffChange", { fg = br_yellow, bg = "#13120c" })
hi("DiffDelete", { fg = red, bg = "#130c0c" })
hi("DiffText", { fg = fg, bg = "#2a1414" })
hi("Added GitSignsAdd", { fg = green })
hi("Changed GitSignsChange", { fg = yellow })
hi("Removed GitSignsDelete", { fg = red })

-- Oil (OilExecutable needs view_options.highlight_filename in the oil setup)
hi("OilDir OilDirIcon", { fg = fg, bold = true })
hi("OilExecutable", { fg = green })

-- Syntax
hi("Title Special FunctionBuiltin @variable @function @function.method @markup.raw.block @markup.list.unchecked @markup.heading.4", { fg = fg })
hi(
	"Operator Delimiter @variable.member @variable.builtin @variable.parameter @variable.parameter.builtin @property @module.builtin @string.special.symbol @operator @keyword.operator @keyword.conditional.ternary @punctuation.bracket @punctuation.delimiter @punctuation.special @markup.raw @lsp.typemod.variable.readonly",
	{ fg = fg }
)
hi("Comment LspInlayHint @comment.documentation", { fg = comment })
hi("String", { fg = green, nocombine = true })
hi("@string.documentation", { fg = green })
hi("@string.regexp", { fg = magenta })
hi("SpecialChar Todo @string.escape @string.special @character.special @markup.math", { fg = br_cyan })
hi("Link @markup.link @markup.link.label", { fg = cyan })
hi("@string.special.url", { fg = cyan, underline = true })
hi("@constant.builtin @boolean @markup.heading.1 @markup.heading.2 @markup.heading.3", { fg = fg, bold = true })
hi("@tag.attribute", { fg = fg, italic = true })

-- Markup
hi("@markup.strong", { bold = true })
hi("@markup.italic", { fg = comment, italic = true })
hi("@markup.strikethrough", { fg = gray, strikethrough = true })
hi("@markup.underline", { underline = true })
hi("@markup.heading.5 @markup.link.url @markup.list", { fg = gray })
hi("@markup.heading.6 @markup.quote", { fg = gray, italic = true })

-- Diagnostics
hi("DiagnosticError", { fg = br_red })
hi("DiagnosticWarn DiagnosticVirtualTextWarn", { fg = yellow })
hi("DiagnosticInfo DiagnosticVirtualTextHint", { fg = cyan })
hi("DiagnosticHint", { fg = "#5fafff" })
hi("DiagnosticOk DiagnosticVirtualTextOk", { fg = green })
hi("DiagnosticVirtualTextError", { fg = red })
hi("DiagnosticVirtualTextInfo", { fg = blue })
hi("DiagnosticUnderlineError", { undercurl = true, sp = br_red })
hi("DiagnosticUnderlineWarn", { undercurl = true, sp = br_yellow })
hi("DiagnosticUnderlineInfo", { undercurl = true, sp = blue })
hi("DiagnosticUnderlineHint", { undercurl = true, sp = cyan })
hi("DiagnosticUnderlineOk", { undercurl = true, sp = green })
hi("DiagnosticDeprecated", { fg = gray, strikethrough = true })
hi("@lsp.mod.deprecated", { strikethrough = true })
for _, level in ipairs({ "Error", "Warn", "Info", "Hint", "Ok" }) do
	link("Diagnostic" .. level, "DiagnosticFloating" .. level .. " DiagnosticSign" .. level)
end

-- Links
link("Normal", "NormalNC MsgArea ModeMsg Terminal SpellLocal SpellRare TypeBuiltin Character Text Constant Underlined")
link("Normal", "diffBDiffer diffCommon diffDiffer diffIdentical diffIndexLine diffIsA diffNewFile diffNoEOL diffOldFile diffOnly diffSubname")
link("Title", "FloatTitle @markup.heading helpHeadline diffLine")
link("Comment", "FloatFooter Ignore LspCodeLens LspCodeLensSeparator @comment helpSectionDelim helpBar diffComment")
link("Search", "IncSearch CurSearch Substitute")
link("NonText", "SpecialKey EndOfBuffer")
link("StatusLine", "MsgSeparator WinBar StatuslineTerm")
link("StatusLineNC", "WinBarNC StatuslineTermNC")
link("ErrorMsg", "healthError Error @comment.error helpDeprecated")
link("WarningMsg", "healthWarning MoreMsg PopupNotification Question Debug Exception @keyword.debug @comment.warning helpWarning")
link("Cursor", "lCursor CursorIM TermCursor")
link("ColorColumn", "CursorColumn CursorLineFold")
link("CursorLineNr", "CursorLineSign")
link("LineNrAbove", "LineNrBelow")
link("Conceal", "FoldColumn")
link("Visual", "VisualNOS")
link("Pmenu", "PmenuKind PmenuExtra")
link("PmenuSel", "PmenuKindSel PmenuExtraSel MessageWindow")
link("PmenuMatch", "PmenuMatchSel")
link("TabLine", "ToolbarLine")
link("TabLineSel", "ToolbarButton")
link("MatchParen", "LspSignatureActiveParameter")
link("Link", "Statement @label helpHyperTextJump helpHyperTextEntry helpURL gitcommitSelectedFile gitcommitDiscardedFile gitcommitUntrackedFile")
link(
	"Statement",
	"Keyword Conditional Repeat Label Tag @type.qualifier @keyword @keyword.coroutine @keyword.function @keyword.import @keyword.type @keyword.modifier @keyword.repeat @keyword.return @keyword.conditional @tag"
)
link("Special", "SpecialComment Function Identifier IdentifierBuiltin PreProc Type @module @constructor @comment.note")
link("Constant", "Number Float @constant @number @number.float")
link("PreProc", "Include Define Macro PreCondit @constant.macro @attribute @attribute.builtin @function.macro @keyword.directive @keyword.directive.define")
link("Type", "StorageClass Structure Typedef @type @type.definition")
link("String", "@string helpExample helpVim helpCommand helpHeader gitcommitSummary")
link("Function", "@function.call @function.method.call")
link("FunctionBuiltin", "@function.builtin")
link("TypeBuiltin", "@type.builtin")
link("Character", "@character")
link("Exception", "@keyword.exception")
link("Todo", "@comment.todo helpNote")
link("Delimiter", "@tag.delimiter")
link("DiffAdd", "@diff.plus diffAdded")
link("DiffChange", "@diff.delta diffChanged diffFile")
link("DiffDelete", "@diff.minus diffRemoved")

-- LSP semantic tokens
link("@type", "@lsp.type.class @lsp.type.enum @lsp.type.interface @lsp.type.struct @lsp.type.type @lsp.type.typeParameter")
link("@attribute", "@lsp.type.decorator")
link("@constant", "@lsp.type.enumMember")
link("@function", "@lsp.type.function")
link("@function.macro", "@lsp.type.macro")
link("@function.method", "@lsp.type.method")
link("@module", "@lsp.type.namespace")
link("@variable.parameter", "@lsp.type.parameter")
link("@property", "@lsp.type.property")
link("@variable", "@lsp.type.variable")
link("@function.builtin", "@lsp.typemod.function.defaultLibrary")
link("@variable.builtin", "@lsp.typemod.variable.defaultLibrary")

-- Markdown
local md_title, md_blue = "#ffffff", "#6f8fef"
for _, lang in ipairs({ "markdown", "markdown_inline" }) do
	local function md(names, spec)
		for name in names:gmatch("%S+") do
			hi("@markup." .. name .. "." .. lang, spec)
		end
	end
	md("strong heading heading.1 heading.2 heading.3 heading.4 heading.5 heading.6", { fg = md_title, bold = true })
	md("italic quote", { fg = gray, italic = true })
	md("strikethrough", { strikethrough = true })
	md("underline", { underline = true })
	md("math link raw raw.block", { fg = md_blue })
	md("link.url", { fg = md_blue, underline = true })
	md("link.label", { fg = "#af8fcf" })
	md("raw.delimiter", { fg = comment })
	md("list list.checked", { fg = gray })
	md("list.unchecked", { fg = "#b393f3" })
end
hi("@markup.math.latex", { fg = md_blue })
hi("@markup.heading.marker.markdown", { fg = gray })
for i = 1, 6 do
	hi("@markup.heading." .. i .. ".marker.markdown", { fg = gray })
end
hi("@markup.raw.markdown_inline", { fg = md_blue, bg = popup }) -- inline code only

-- Frontmatter color lives in its own namespace, so plain YAML is not affected.
local name = "insanity_markdown"
local ns = vim.api.nvim_create_namespace(name)
vim.api.nvim_set_hl(ns, "@property.yaml", { fg = "#738296" })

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
