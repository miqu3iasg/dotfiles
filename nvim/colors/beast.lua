-- colors/beast.lua
--
-- Dark-only colorscheme where code is plain text and only strings, numbers and
-- comments carry a hue.
--
-- Opt-in settings (set before loading): vim.g.beast_transparent,
-- vim.g.beast_bold_definitions, vim.g.beast_dim_punctuation
--
-- Copyright (c) Miquéias Alves Medeiros <https://github.com/miqu3iasg>
-- SPDX-License-Identifier: MIT

vim.o.termguicolors = true
vim.cmd("runtime colors/vim.lua")
vim.g.colors_name = "beast"

local none = "NONE"
local black, surface, overlay, low, med, high = "#000000", "#101010", "#181818", "#1e1e1e", "#262626", "#303030"
local muted, subtle, soft, text, white = "#6a6a6a", "#808080", "#9a9a9a", "#cecece", "#ffffff"
local love, gold, rose, pine, foam, iris, leaf, green = "#d9777b", "#c8a351", "#d9915a", "#7c9dca", "#5ca9b6", "#ad8fc0", "#8ea076", "#86a45e"

local function hi(names, spec)
	for name in names:gmatch("%S+") do
		vim.api.nvim_set_hl(0, name, spec)
	end
end
local function link(target, names) hi(names, { link = target }) end

-- Editor UI and syntax
hi("Added MoreMsg OkMsg Question String healthSuccess", { fg = leaf })
hi("Boolean Character Constant Float Number htmlArg", { fg = iris })
hi("Changed htmlTagName mkdCode mkdCodeEnd mkdCodeStart mkdFootnotes", { fg = foam })
hi("ColorColumn CursorColumn CursorLine CursorLineSign TabLineFill", { bg = overlay })
hi("Comment Debug SpecialComment htmlEndTag htmlTag markdownDelimiter mkdRule", { fg = subtle })
hi("Conceal Ignore SpecialChar", { fg = soft })
hi(
	[[
	Conditional Define Delimiter Directory Exception Function Identifier Include Keyword Label Macro
	MsgArea Operator PreCondit PreProc Repeat Special Statement StorageClass Structure Tag Type Typedef
	htmlTagN mkdListItemLine
]],
	{ fg = text }
)
hi("CurSearch", { fg = "#ffe7b2", bg = "#7c5e1d", bold = true, underline = true })
hi("Cursor TermCursor", { reverse = true })
hi("CursorLineFold", { fg = muted, bg = overlay })
hi("CursorLineNr", { fg = rose, bg = overlay, bold = true })
hi("DiffAdd", { bg = "#1e2f19" })
hi("DiffChange", { bg = "#192b2e" })
hi("DiffDelete", { fg = muted, bg = "#2d1819" })
hi("DiffText", { bg = high, bold = true })
hi("EndOfBuffer NonText SpecialKey WinSeparator", { fg = muted })
hi("Error", { fg = love, bg = "#2a1314" })
hi("ErrorMsg Removed healthError", { fg = love })
hi("FloatBorder", { fg = muted, bg = surface })
hi("FloatFooter PmenuExtra PmenuKind", { fg = soft, bg = surface })
hi("FloatTitle PmenuMatch", { fg = text, bg = surface, bold = true })
hi("FoldColumn", { fg = muted, bg = black })
hi("Folded TabLine", { fg = subtle, bg = overlay })
hi("IncSearch", { fg = "#ffe7b2", bg = "#7c5e1d", bold = true })
hi("LineNr", { fg = "#957352", bg = black })
hi("MatchParen", { fg = white, bg = med, bold = true, underline = true })
hi("ModeMsg Title", { fg = text, bold = true })
hi("Normal NormalNC WinBar", { fg = text, bg = black })
hi("NormalFloat Pmenu", { fg = text, bg = surface })
hi("PmenuExtraSel PmenuKindSel", { fg = soft, bg = high })
hi("PmenuMatchSel PmenuSel", { fg = text, bg = high, bold = true })
hi("PmenuSbar PmenuThumb", { bg = surface })
hi("QuickFixLine SnippetTabstopActive Visual VisualNOS", { bg = high })
hi("RedrawDebugClear", { fg = black, bg = gold })
hi("RedrawDebugComposed", { fg = black, bg = pine })
hi("RedrawDebugRecompose", { fg = black, bg = love })
hi("Search", { fg = "#78aae2", bg = "#213450" })
hi("SignColumn", { bg = black })
hi("SnippetTabstop", { bg = med })
hi("SpellBad", { sp = love, undercurl = true })
hi("SpellCap", { sp = text, undercurl = true })
hi("SpellLocal", { sp = leaf, undercurl = true })
hi("SpellRare", { sp = iris, undercurl = true })
hi("StatusLine", { fg = black, bg = text, bold = true, nocombine = true })
hi("StatusLineNC", { fg = black, bg = "#8a8a8a", bold = true, nocombine = true })
hi("Substitute", { fg = white, bg = "#556c37", bold = true })
hi("TabLineSel", { fg = text, bg = black, bold = true })
hi("Todo", { fg = soft, bold = true })
hi("Underlined", { underline = true })
hi("WarningMsg healthWarning", { fg = gold })
hi("Whitespace", { fg = med })
hi("WildMenu", { fg = text, bg = high })
hi("WinBarNC", { fg = subtle, bg = black })
hi("htmlBold htmlItalic", {})
hi("mkdCodeDelimiter", { fg = rose })
hi("mkdID", { fg = foam, underline = true })
link("@markup.heading", "markdownHeadingDelimiter")
link("@markup.heading.1", "markdownH1")
link("@markup.heading.2", "markdownH2")
link("@markup.heading.3", "markdownH3")
link("@markup.heading.4", "markdownH4")
link("@markup.heading.5", "markdownH5")
link("@markup.heading.6", "markdownH6")
link("@markup.italic", "markdownItalic")
link("@markup.link.label", "markdownLinkText")
link("@markup.link.markdown_inline", "markdownLinkDelimiter")
link("@markup.link.url", "markdownUrl")
link("@markup.list", "markdownListMarker")
link("@markup.quote", "markdownBlockquote")
link("@markup.raw", "markdownCode")
link("@markup.raw.block", "markdownCodeBlock markdownCodeDelimiter")
link("@markup.strong", "markdownBold markdownBoldDelimiter markdownBoldItalic")
link("@punctuation.special.markdown", "markdownRule")
link("Cursor", "CursorIM lCursor")
link("DiffAdd", "diffAdded")
link("DiffChange", "diffChanged")
link("DiffDelete", "diffRemoved")
link("ErrorMsg", "NvimInternalError")
link("StatusLine", "StatusLineTerm")
link("StatusLineNC", "StatusLineTermNC")
link("WinSeparator", "VertSplit")
link("markdownH1", "htmlH1 markdownH1Delimiter")
link("markdownH2", "htmlH2 markdownH2Delimiter")
link("markdownH3", "htmlH3 markdownH3Delimiter")
link("markdownH4", "htmlH4 markdownH4Delimiter")
link("markdownH5", "htmlH5 markdownH5Delimiter")
link("markdownH6", "markdownH6Delimiter")
link("markdownUrl", "htmlLink mkdInlineURL mkdLink mkdLinkDef mkdURL")

-- Treesitter and LSP
hi(
	[[
	@attribute @attribute.builtin @constant.macro @constructor @define @function @function.builtin
	@function.call @function.macro @function.method @function.method.call @include @keyword
	@keyword.clojure @keyword.conditional @keyword.conditional.ternary @keyword.coroutine @keyword.debug
	@keyword.directive @keyword.directive.define @keyword.exception @keyword.function @keyword.import
	@keyword.modifier @keyword.operator @keyword.repeat @keyword.return @keyword.storage @keyword.type
	@label @lsp.mod.defaultLibrary @lsp.mod.readonly @lsp.type.class @lsp.type.decorator @lsp.type.enum
	@lsp.type.enumMember @lsp.type.function @lsp.type.interface @lsp.type.keyword @lsp.type.macro
	@lsp.type.method @lsp.type.modifier @lsp.type.namespace @lsp.type.operator @lsp.type.parameter
	@lsp.type.property @lsp.type.struct @lsp.type.type @lsp.type.typeParameter @lsp.type.variable
	@lsp.typemod.function.defaultLibrary @lsp.typemod.type.defaultLibrary
	@lsp.typemod.variable.defaultLibrary @macro @method @method.call @module @module.builtin @namespace
	@operator @preproc @property @punctuation.bracket @punctuation.delimiter @punctuation.special
	@symbol @symbol.clojure @tag @tag.attribute @tag.builtin @tag.delimiter @type @type.builtin
	@type.definition @type.qualifier @variable @variable.builtin @variable.member @variable.parameter
	@variable.parameter.builtin
]],
	{ fg = text }
)
hi(
	[[
	@character.special @label.markdown @markup.list @markup.list.unchecked @markup.quote @string.escape
	@string.special
]],
	{ fg = soft }
)
hi(
	[[
	@comment @conceal.markdown @lsp.type.comment @markup.raw.delimiter.markdown LspCodeLens
	LspCodeLensSeparator LspInlayHint
]],
	{ fg = subtle }
)
hi("@comment.error", { fg = love, bold = true })
hi("@comment.hint", { fg = leaf, bg = "#151812" })
hi("@comment.info", { fg = foam, bg = "#0e191b" })
hi("@comment.note", { fg = foam, bold = true })
hi("@comment.todo", { fg = soft, bold = true })
hi("@comment.warning", { fg = gold, bold = true })
hi("@diff.delta", { bg = "#122224" })
hi("@diff.minus", { fg = love, bg = "#2b1819" })
hi("@diff.plus", { fg = leaf, bg = "#1c2018" })
hi("@lsp.mod.deprecated", { strikethrough = true })
hi(
	[[
	@markup.heading @markup.heading.1 @markup.heading.2 @markup.heading.3 @markup.heading.4
	@markup.heading.5 @markup.heading.6 @markup.strong
]],
	{ fg = white, bold = true }
)
hi("@markup.italic @markup.raw.block", {})
hi("@markup.link", { fg = pine, underline = true })
hi("@markup.link.label", { fg = pine })
hi("@markup.link.markdown_inline @punctuation.special.markdown DiagnosticUnnecessary", { fg = muted })
hi("@markup.link.url", { fg = subtle, underline = true })
hi(
	[[
	@markup.list.checked @string.special.path DiagnosticFloatingHint DiagnosticFloatingOk DiagnosticHint
	DiagnosticOk DiagnosticSignHint DiagnosticSignOk DiagnosticVirtualLinesHint DiagnosticVirtualLinesOk
	DiagnosticVirtualTextHint DiagnosticVirtualTextOk
]],
	{ fg = leaf }
)
hi(
	[[
	@markup.math DiagnosticFloatingInfo DiagnosticInfo DiagnosticSignInfo DiagnosticVirtualLinesInfo
	DiagnosticVirtualTextInfo
]],
	{ fg = foam }
)
hi("@markup.raw", { fg = leaf, bg = low })
hi("@markup.strikethrough", { fg = subtle, strikethrough = true })
hi("@markup.underline @string.special.url", { underline = true })
hi("DiagnosticDeprecated", { sp = love, strikethrough = true })
hi(
	[[
	DiagnosticError DiagnosticFloatingError DiagnosticSignError DiagnosticVirtualLinesError
	DiagnosticVirtualTextError
]],
	{ fg = love }
)
hi(
	[[
	DiagnosticFloatingWarn DiagnosticSignWarn DiagnosticVirtualLinesWarn DiagnosticVirtualTextWarn
	DiagnosticWarn
]],
	{ fg = gold }
)
hi("DiagnosticUnderlineError", { sp = love, undercurl = true })
hi("DiagnosticUnderlineHint DiagnosticUnderlineOk", { sp = leaf, undercurl = true })
hi("DiagnosticUnderlineInfo", { sp = foam, undercurl = true })
hi("DiagnosticUnderlineWarn", { sp = gold, undercurl = true })
hi("LspReferenceRead LspReferenceText", { bg = med })
hi("LspReferenceWrite", { bg = med, underline = true })
hi("LspSignatureActiveParameter", { fg = white, bold = true, underline = true })
link("@comment", "@lsp.type.comment.c @lsp.type.comment.cpp")
link("@constant", "@lsp.typemod.variable.constant")
link("@markup.link.label", "@markup.link.label.markdown_inline")
link("@markup.raw", "@markup.raw.markdown_inline")
link("@operator", "@lsp.typemod.operator.injected")
link("@string", "@lsp.typemod.string.injected")
link("@type", "@markup.environment.name")
link("@variable", "@lsp.type.namespace.python @lsp.type.variable.svelte @lsp.typemod.variable.injected")
link("Boolean", "@boolean")
link("Character", "@character")
link("Conceal", "@conceal")
link("Constant", "@constant @constant.builtin")
link("DiagnosticError", "DiagnosticDefaultError")
link("DiagnosticHint", "DiagnosticDefaultHint")
link("DiagnosticInfo", "DiagnosticDefaultInfo")
link("DiagnosticOk", "DiagnosticDefaultOk")
link("DiagnosticWarn", "DiagnosticDefaultWarn")
link("Identifier", "@string.special.symbol")
link("Macro", "@markup.environment")
link("Number", "@float @number @number.float")
link("String", "@string @string.regexp")
link("markdownH1", "@markup.heading.1.markdown")
link("markdownH1Delimiter", "@markup.heading.1.marker.markdown")
link("markdownH2", "@markup.heading.2.markdown")
link("markdownH2Delimiter", "@markup.heading.2.marker.markdown")
link("markdownH3", "@markup.heading.3.markdown")
link("markdownH3Delimiter", "@markup.heading.3.marker.markdown")
link("markdownH4", "@markup.heading.4.markdown")
link("markdownH4Delimiter", "@markup.heading.4.marker.markdown")
link("markdownH5", "@markup.heading.5.markdown")
link("markdownH5Delimiter", "@markup.heading.5.marker.markdown")
link("markdownH6", "@markup.heading.6.markdown")
link("markdownH6Delimiter", "@markup.heading.6.marker.markdown")

-- Plugins
hi(
	[[
	AlphaButtons AvanteReversedSubtitle BlinkCmpKindCodeium BlinkCmpKindConstructor BlinkCmpKindCopilot
	BlinkCmpKindEnum BlinkCmpKindEnumMember BlinkCmpKindEvent BlinkCmpKindFile BlinkCmpKindFolder
	BlinkCmpKindFunction BlinkCmpKindMethod BlinkCmpKindModule BlinkCmpKindOperator BlinkCmpKindProperty
	BlinkCmpKindStruct BlinkCmpKindSupermaven BlinkCmpKindTabNine BufferInactiveMod BufferVisibleMod
	DapUIBreakpointsPath DapUIModifiedValue DiffviewFilePanelRootPath DiffviewFilePanelTitle
	DiffviewFolderName DiffviewReference DiffviewSecondary DiffviewStatusModified
	DiffviewStatusTypeChange DiffviewStatusUnmerged GitSignsChange GitSignsChangeNr
	GrugFarHelpWinActionPrefix GrugFarInputLabel GrugFarResultsActionMessage
	GrugFarResultsChangeIndicator GrugFarResultsPath IblScope LspSagaCodeActionContent
	LspSagaDiagnosticHeader MiniDiffSignChange MiniIconsAzure MiniIconsCyan MiniPickMatchRanges
	MiniTestPass NavicIconsClass NavicIconsEnumMember NavicIconsField NavicIconsInterface
	NavicIconsProperty NavicIconsStruct NavicIconsTypeParameter NeoTreeGitModified
	NeogitChangeBothModified NeogitChangeModified NeogitChangeUpdated NeogitFilePath NeorgMarkerTitle
	NeotestDir NotifyINFOTitle NvimTreeFileDirty NvimTreeFileNew NvimTreeFolderName NvimTreeGitDirty
	NvimTreeRootFolder RainbowDelimiterCyan RenderMarkdownChecked SnacksIndentScope TelescopeTitle
	WhichKeyGroup WhichKeyIconCyan
]],
	{ fg = foam }
)
hi(
	[[
	AlphaFooter BlinkCmpKindClass BlinkCmpKindConstant BlinkCmpKindInterface BufferInactiveTarget
	BufferVisibleTarget DapUIBreakpointsCurrentLine DapUIThread DashboardCenter
	DiffviewFilePanelSelected GrugFarHelpHeaderKey GrugFarHelpWinActionKey LspSagaCodeActionTitle
	LspSagaFinderSelection MiniIconsYellow MiniIndentscopeSymbolOff NavicIconsArray NavicIconsConstant
	NavicIconsConstructor NavicIconsEnum NavicIconsEvent NavicIconsNumber NavicIconsObject
	NavicIconsString NeotestNamespace NeotestRunning NeotestTest NotifyWARNTitle OilTrash
	RainbowDelimiterYellow WhichKeyDesc WhichKeyIconYellow
]],
	{ fg = gold }
)
hi(
	[[
	AlphaHeader BlinkCmpKindField BlinkCmpKindText BlinkCmpKindUnit DashboardHeader DiffviewPrimary
	DiffviewStatusRenamed GrugFarHelpHeader GrugFarHelpWinActionText GrugFarResultsHeader MiniIconsBlue
	NavicIconsFunction NavicIconsKeyword NeoTreeGitRenamed NeogitChangeRenamed NeotestPassed
	NvimTreeFileRenamed NvimTreeGitRenamed RainbowDelimiterBlue WhichKeyIcon WhichKeyIconAzure
	WhichKeyIconBlue
]],
	{ fg = pine }
)
hi(
	[[
	AlphaShortcut AvanteReversedTitle BlinkCmpKindSnippet BlinkCmpKindVariable DefinitionCount
	DefinitionIcon DefinitionPreviewTitle DiffviewFilePanelCounter DiffviewHash DiffviewReflogSelector
	FzfLuaHeaderBind MiniIconsOrange MiniStarterSection NavicIconsBoolean NavicIconsModule NeotestMarked
	RainbowDelimiterOrange ReferencesCount ReferencesIcon RenderMarkdownBullet SnacksPickerMatch
	TelescopeMatching WhichKeyIconOrange WhichKeyValue
]],
	{ fg = rose }
)
hi("AvantePromptInput DiffviewNormal DiffviewWinSeparator MiniTablineVisible TroubleNormal", { fg = text, bg = surface })
hi(
	[[
	AvantePromptInputBorder BlinkCmpGhostText BlinkCmpLabel BufferInactiveSign BufferVisibleSign
	CopilotSuggestion DapUIBreakpointsDisabledLine DiffviewStatusIgnored HopUnmatched
	MiniIndentscopeSymbol NavicIconsFile NavicIconsNamespace NavicIconsPackage NeoTreeGitIgnored
	NeotestWinSelect NotifyDEBUGTitle NvimTreeEmptyFolderName NvimTreeGitIgnored RenderMarkdownDash
]],
	{ fg = muted }
)
hi(
	[[
	AvanteReversedThirdTitle BlinkCmpKindKeyword BlinkCmpKindTypeParameter DapUISource DapUIType
	DashboardFooter DiffviewFilePanelConflicts GrugFarResultsLineNo GrugFarResultsStats MiniIconsPurple
	NavicIconsKey NavicIconsMethod NeoTreeGitConflict NeotestAdapterName NeotestWatching
	NotifyTRACETitle NvimTreeFileMerge NvimTreeGitMerge RainbowDelimiterViolet TargetWord VimwikiList
	WhichKey WhichKeyIconPurple
]],
	{ fg = iris }
)
hi("AvanteSubtitle", { fg = med, bg = foam })
hi("AvanteThirdTitle", { fg = med, bg = iris })
hi("AvanteTitle", { fg = high, bg = rose })
hi("BeastModeInsert", { fg = leaf, bg = black, bold = true })
hi("BeastModeNormal", { fg = text, bg = black, bold = true })
hi("BeastModeReplace", { fg = love, bg = black, bold = true })
hi("BeastModeVisual", { fg = iris, bg = black, bold = true })
hi("BlinkCmpDefault NeotestBorder NeotestExpandMarker NeotestIndent", { fg = med })
hi("BlinkCmpDoc BlinkCmpDocSeparator", { bg = low })
hi("BlinkCmpDocBorder", { fg = high })
hi(
	[[
	BlinkCmpKindColor BlinkCmpKindReference BlinkCmpKindValue DapUIWatchesEmpty DashboardShortcut
	DiffviewFilePanelDeletions DiffviewStatusBroken DiffviewStatusDeleted DiffviewStatusUnknown
	FzfLuaHeaderText GitSignsDelete GitSignsDeleteNr GrugFarResultsRemoveIndicator
	LspSagaRenamePromptPrefix MiniDepsChangeRemoved MiniDiffSignDelete MiniIconsRed MiniTestFail
	NavicIconsNull NeoTreeGitDeleted NeogitChangeDeleted NeotestFailed NeotestTarget NotifyERRORTitle
	NvimTreeFileDeleted NvimTreeGitDeleted OilOrphanLink OilOrphanLinkHidden OilOrphanLinkTargetHidden
	RainbowDelimiterRed VimwikiNoExistsLink WhichKeyIconRed
]],
	{ fg = love }
)
hi("BlinkCmpLabelDeprecated", { fg = muted, strikethrough = true })
hi(
	[[
	BlinkCmpLabelMatch CmpItemAbbr CmpItemAbbrMatchFuzzy DapUIFrameName DapUIValue DapUIVariable
	DiffviewFilePanelFileName FzfLuaFilePart MiniFilesFile NavicIconsVariable NeotestFile
	NvimTreeImageFile OilDirIcon OilFile OilPermissionSetgid OilPermissionSetuid OilPermissionSticky
	OilPermissionWrite OilSocket OilTypeFifo OilTypeFile OilTypeSocket
]],
	{ fg = text }
)
hi(
	[[
	BufferCurrent BufferCurrentIndex FzfLuaCursorLine MiniTablineCurrent NeoTreeTabActive
	NvimTreeOpenedFile RenderMarkdownCodeInline TelescopeSelection
]],
	{ fg = text, bg = overlay }
)
hi("BufferCurrentMod", { fg = foam, bg = overlay })
hi("BufferCurrentSign MiniStatuslineDevinfo", { fg = subtle, bg = overlay })
hi("BufferCurrentTarget", { fg = gold, bg = overlay })
hi(
	[[
	BufferInactive BufferInactiveIndex BufferVisible BufferVisibleIndex DiffviewFolderSign
	DiffviewStatusCopied DiffviewStatusUntracked FzfLuaBufFlagAlt FzfLuaBufFlagCur
	GitSignsCurrentLineBlame LspSagaAutoPreview MiniIconsGrey MiniJump2dDim MiniStarterFooter
	NavicIconsOperator NavicSeparator NavicText NeoTreeGitUntracked NeoTreeTabInactive
	NeogitChangeCopied NeotestSkipped NeotestUnknown NvimTreeFolderIcon OilEmpty OilFileHidden OilHidden
	OilLinkTarget OilLinkTargetHidden OilMtime OilPermissionNone OilPermissionRead OilSize
	OilSocketHidden OilTrashSourcePath RenderMarkdownQuote RenderMarkdownTableHead
	RenderMarkdownTableRow RenderMarkdownUnchecked TelescopePromptPrefix TroubleText VimwikiHR
	VimwikiHeaderChar WhichKeyIconGrey WhichKeySeparator
]],
	{ fg = subtle }
)
hi("BufferTabpageFill", { fg = none, bg = none })
hi("CmpItemAbbrDeprecated", { fg = subtle, strikethrough = true })
hi("CmpItemAbbrMatch OilDir OilPermissionExecute OilTypeDir", { fg = text, bold = true })
hi("CmpItemKind CmpItemMenu", { fg = soft })
hi(
	[[
	DapUIFloatBorder FzfLuaBorder LspFloatWinBorder LspSagaDefPreviewBorder MiniStatuslineFilename
	NotifyDEBUGBorder TelescopeBorder WhichKeyBorder
]],
	{ fg = muted, bg = surface }
)
hi(
	[[
	DiffviewFilePanelInsertions DiffviewStatusAdded GitSignsAdd GitSignsAddNr GrugFarResultsAddIndicator
	MiniDepsChangeAdded MiniDiffSignAdd MiniIconsGreen NeoTreeGitAdded NeogitChangeAdded
	NeogitChangeNewFile NvimTreeFileStaged NvimTreeGitNew NvimTreeGitStaged RainbowDelimiterGreen
	WhichKeyIconGreen
]],
	{ fg = leaf }
)
hi("FlashLabel MiniHipatternsFixme MiniStatuslineModeCommand Sneak", { fg = black, bg = love })
hi("GitSignsAddLn", { bg = "#1e2f19" })
hi("GitSignsChangeLn", { bg = "#192b2e" })
hi("GitSignsDeleteLn", { bg = "#2d1819" })
hi("HopNextKey MiniDiffOverDelete PounceAccept", { fg = love, bg = "#2b1819" })
hi("HopNextKey1 MiniDiffOverChange", { fg = foam, bg = "#122224" })
hi("HopNextKey2", { fg = pine, bg = "#191f28" })
hi("IblIndent IblWhitespace SnacksIndent SnacksIndentBlank SnacksIndentChunk", { fg = overlay })
hi(
	[[
	LspFloatWinNormal MiniClueTitle MiniDiffOverContext MiniPickBorderText MiniPickPrompt
	NeogitDiffContextHighlight NeogitHunkHeader NeogitHunkHeaderHighlight WhichKeyFloat
]],
	{ bg = surface }
)
hi("LspSagaCodeActionBorder MiniFilesTitleFocused", { fg = rose, bg = surface })
hi("LspSagaDiagnosticBorder NotifyWARNBorder", { fg = gold, bg = surface })
hi("LspSagaRenameBorder", { fg = pine, bg = surface })
hi("LspSagaSignatureHelpBorder NotifyINFOBorder", { fg = foam, bg = surface })
hi("MiniAnimateCursor", { reverse = true, nocombine = true })
hi("MiniCompletionActiveParameter MiniCursorword MiniCursorwordCurrent", { underline = true })
hi("MiniDiffOverAdd", { fg = leaf, bg = "#1c2018" })
hi("MiniHipatternsHack", { fg = black, bg = gold })
hi("MiniHipatternsNote MiniStatuslineModeInsert", { fg = black, bg = foam })
hi("MiniHipatternsTodo", { fg = black, bg = leaf })
hi("MiniJump", { sp = gold, undercurl = true })
hi("MiniJump2dSpot", { fg = gold, nocombine = true })
hi("MiniJump2dSpotAhead", { fg = foam, bg = surface, nocombine = true })
hi("MiniJump2dSpotUnique", { fg = rose, nocombine = true })
hi("MiniStarterCurrent", { nocombine = true })
hi("MiniStatuslineModeNormal MiniStatuslineModeOther", { fg = black, bg = rose })
hi("MiniStatuslineModeReplace", { fg = black, bg = pine })
hi("MiniStatuslineModeVisual", { fg = black, bg = iris })
hi("MiniTablineHidden", { fg = subtle, bg = surface })
hi("MiniTablineModifiedCurrent", { fg = overlay, bg = text })
hi("MiniTablineModifiedHidden", { fg = surface, bg = subtle })
hi("MiniTablineModifiedVisible", { fg = surface, bg = text })
hi("MiniTestEmphasis", {})
hi("MiniTrailspace ModesDelete", { bg = love })
hi("ModesCopy", { bg = gold })
hi("ModesFormat", { bg = rose })
hi("ModesInsert", { bg = foam })
hi("ModesReplace", { bg = pine })
hi("ModesVisual", { bg = iris })
hi("NeotestFocused", { fg = gold, bg = med })
hi("NoiceCursor", { fg = high, bg = text })
hi("NotifyERRORBorder", { fg = love, bg = surface })
hi("NotifyTRACEBorder TroubleCount", { fg = iris, bg = surface })
hi("OilChange", { fg = foam, bold = true })
hi("OilCopy OilCreate OilRestore", { fg = leaf, bold = true })
hi("OilDelete OilOrphanLinkTarget OilPurge", { fg = love, bold = true })
hi("OilDirHidden", { fg = subtle, bold = true })
hi("OilExecutable OilExecutableHidden", { fg = green, bold = true })
hi("OilLink OilTypeLink", { fg = text, underline = true })
hi("OilLinkHidden", { fg = subtle, underline = true })
hi("OilMove", { fg = gold, bold = true })
hi("PounceAcceptBest", { fg = gold, bg = "#282110" })
hi("RenderMarkdownCode SagaShadow TreesitterContext", { bg = overlay })
hi(
	[[
	RenderMarkdownH1Bg RenderMarkdownH2Bg RenderMarkdownH3Bg RenderMarkdownH4Bg RenderMarkdownH5Bg
	RenderMarkdownH6Bg
]],
	{ bg = "#333333" }
)
hi("SignAdd", { fg = leaf, bg = none })
hi("SignChange", { fg = foam, bg = none })
hi("SignDelete", { fg = love, bg = none })
hi("StatusLineBold", { fg = black, bg = text, bold = true })
hi("StatusLineDim", { fg = "#4a4a4a", bg = text })
hi("StatusLineError", { fg = "#8c2a2e", bg = text, bold = true })
hi("StatusLineWarn", { fg = "#664600", bg = text, bold = true })
hi("TelescopeSelectionCaret TreesitterContextLineNumber", { fg = rose, bg = overlay })
link(
	"CmpItemKind",
	[[
	CmpItemKindClass CmpItemKindFunction CmpItemKindInterface CmpItemKindMethod CmpItemKindSnippet
	CmpItemKindVariable
]]
)
link("Comment", "DiffviewFilePanelPath GrugFarInputPlaceholder MiniDepsPlaceholder MiniStarterInactive")
link("Conceal", "RenderMarkdownTableFill")
link("CurSearch", "GrugFarResultsMatch")
link("CursorLine", "MiniFilesCursorLine MiniPickMatchCurrent MiniPickPreviewLine")
link("DapUIBreakpointsPath", "DapUIBreakpointsLine DapUIDecoration DapUILineNumber DapUIScope DapUIStoppedThread")
link("DapUIThread", "DapUIBreakpointsInfo DapUIWatchesValue")
link("DapUIWatchesEmpty", "DapUIWatchesError")
link("Delimiter", "MiniMapSymbolView MiniStarterItemBullet")
link("DiagnosticFloatingError", "MiniClueNextKeyWithPostkeys")
link("DiagnosticFloatingHint", "MiniClueNextKey MiniPickHeader")
link("DiagnosticFloatingInfo", "MiniClueSeparator")
link("DiagnosticFloatingWarn", "MiniClueDescGroup MiniFilesBorderModified MiniPickBorderBusy")
link("DiagnosticHint", "MiniDepsHint")
link("DiagnosticInfo", "MiniDepsInfo")
link("DiagnosticWarn", "MiniDepsMsgBreaking")
link("DiffAdd", "MiniDepsTitleUpdate NeogitDiffAddHighlight")
link("DiffDelete", "MiniDepsTitleError NeogitDiffDeleteHighlight")
link("DiffText", "MiniDepsTitleSame")
link("Directory", "MiniFilesDirectory MiniPickIconDirectory")
link("FloatBorder", "MiniClueBorder MiniFilesBorder MiniNotifyBorder MiniPickBorder")
link("FloatTitle", "FzfLuaTitle GrugFarHelpWinHeader MiniFilesTitle MiniNotifyTitle WhichKeyTitle")
link("GrugFarResultsLineNo", "GrugFarResultsLineColumn")
link("IncSearch", "LeapLabelPrimary MiniOperatorsExchangeFrom MiniPickPreviewRegion MiniSurround SneakScope")
link("LspFloatWinBorder", "LspSagaHoverBorder LspSagaLspFinderBorder")
link("LspReferenceRead", "IlluminatedWordRead")
link("LspReferenceText", "IlluminatedWordText")
link("LspReferenceWrite", "IlluminatedWordWrite")
link("LspSagaCodeActionBorder", "LspSagaCodeActionTruncateLine")
link("LspSagaDiagnosticBorder", "LspSagaDiagnosticTruncateLine")
link("LspSagaHoverBorder", "LspSagaDocTruncateLine")
link("LspSagaSignatureHelpBorder", "LspSagaShTruncateLine")
link("MatchParen", "LeapMatch")
link("MiniPickNormal", "MiniPickIconFile")
link("MiniStatuslineDevinfo", "MiniStatuslineFileinfo")
link("MiniStatuslineFilename", "MiniStatuslineInactive")
link("MoreMsg", "MiniStarterQuery")
link("Normal", "MiniStarterItem NvimTreeNormal")
link(
	"NormalFloat",
	[[
	FzfLuaNormal MiniAnimateNormalFloat MiniClueDescSingle MiniFilesNormal MiniMapNormal
	MiniNotifyNormal MiniPickNormal NotifyBackground NotifyDEBUGBody NotifyERRORBody NotifyINFOBody
	NotifyTRACEBody NotifyWARNBody TelescopeNormal WhichKeyNormal
]]
)
link("NotifyDEBUGTitle", "NotifyDEBUGIcon")
link("NotifyERRORTitle", "NotifyERRORIcon")
link("NotifyINFOTitle", "NotifyINFOIcon")
link("NotifyTRACETitle", "NotifyTRACEIcon")
link("NotifyWARNTitle", "NotifyWARNIcon")
link("NvimTreeFolderName", "NvimTreeOpenedFolderName")
link("NvimTreeNormal", "NvimTreeSpecialFile")
link("Search", "MiniTablineTabpagesection PounceGap PounceMatch")
link("Special", "MiniMapSymbolCount")
link("StatusLineTerm", "LeapLabelSecondary NeoTreeTitleBar NvimTreeWindowPicker SneakCurrent")
link("TabLineFill", "MiniTablineFill")
link("TelescopeNormal", "TelescopePromptNormal")
link("Title", "MiniDepsTitle MiniMapSymbolLine MiniStarterHeader")
link("Visual", "MiniPickMatchMarked")
link("WarningMsg", "MiniStarterItemPrefix")
link("WinSeparator", "NeoTreeTabSeparatorActive NeoTreeTabSeparatorInactive")
link("markdownH1", "NeorgHeading1Title VimwikiHeader1")
link("markdownH1Delimiter", "NeorgHeading1Prefix")
link("markdownH2", "NeorgHeading2Title VimwikiHeader2")
link("markdownH2Delimiter", "NeorgHeading2Prefix")
link("markdownH3", "NeorgHeading3Title VimwikiHeader3")
link("markdownH3Delimiter", "NeorgHeading3Prefix")
link("markdownH4", "NeorgHeading4Title VimwikiHeader4")
link("markdownH4Delimiter", "NeorgHeading4Prefix")
link("markdownH5", "NeorgHeading5Title VimwikiHeader5")
link("markdownH5Delimiter", "NeorgHeading5Prefix")
link("markdownH6", "NeorgHeading6Title VimwikiHeader6")
link("markdownH6Delimiter", "NeorgHeading6Prefix")
link("markdownUrl", "VimwikiLink")

if vim.g.beast_transparent == true then
	hi(
		[[
		DapUIFloatBorder FloatBorder FoldColumn FzfLuaBorder LspFloatWinBorder LspSagaDefPreviewBorder
		NotifyDEBUGBorder TelescopeBorder WhichKeyBorder
	]],
		{ fg = muted, bg = none }
	)
	hi("FloatFooter PmenuExtra PmenuKind", { fg = soft, bg = none })
	hi("FloatTitle PmenuMatch TabLineSel", { fg = text, bg = none, bold = true })
	hi("Folded TelescopeNormal WinBarNC", { fg = subtle, bg = none })
	hi("IblIndent IblWhitespace", { fg = overlay, bg = none })
	hi("IblScope LspSagaSignatureHelpBorder NotifyINFOBorder", { fg = foam, bg = none })
	hi("LineNr", { fg = "#957352", bg = none })
	hi("LspSagaCodeActionBorder MiniFilesTitleFocused TreesitterContextLineNumber", { fg = rose, bg = none })
	hi("LspSagaDiagnosticBorder NotifyWARNBorder", { fg = gold, bg = none })
	hi("LspSagaRenameBorder", { fg = pine, bg = none })
	hi(
		[[
		MiniPickBorderText MiniPickPrompt PmenuSbar PmenuThumb SignColumn TreesitterContext TroubleNormal
		WhichKeyFloat WhichKeyNormal
	]],
		{ bg = none }
	)
	hi("Normal NormalFloat NormalNC Pmenu TelescopePromptNormal TelescopeSelection WinBar", { fg = text, bg = none })
	hi("NotifyERRORBorder", { fg = love, bg = none })
	hi("NotifyTRACEBorder", { fg = iris, bg = none })
	hi("TelescopeSelectionCaret", { fg = rose })
end

if vim.g.beast_bold_definitions == true then
	hi(
		[[
		@function @function.method @lsp.typemod.function.declaration @lsp.typemod.method.declaration @method
		@type.definition
	]],
		{ fg = text, bold = true }
	)
end

if vim.g.beast_dim_punctuation == true then
	hi("@punctuation.bracket @punctuation.delimiter @tag.delimiter Delimiter", { fg = soft })
end

-- :terminal palette, ANSI 0 to 15
for i, color in ipairs({
	low,
	love,
	green,
	gold,
	pine,
	iris,
	foam,
	text,
	subtle,
	"#eaacae",
	"#a9c584",
	"#d9b870",
	"#a2bee5",
	"#cdb2de",
	"#85c6d2",
	white,
}) do
	vim.g["terminal_color_" .. (i - 1)] = color
end

vim.cmd([[
	augroup beast
		autocmd!
		autocmd TermOpen * if &buftype=='terminal'
			\|setlocal winhighlight=StatusLine:StatusLineTerm,StatusLineNC:StatusLineTermNC
			\|else|setlocal winhighlight=|endif
		autocmd ColorSchemePre * autocmd! beast
	augroup END
]])
