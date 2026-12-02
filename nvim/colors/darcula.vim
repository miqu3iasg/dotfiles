" colors/darcula.vim
"
" The Vim default colorscheme, just as Vim ships it.
"
" This Source Code Form is subject to the terms of the Mozilla Public
" License, v. 2.0. If a copy of the MPL was not distributed with this
" file, You can obtain one at https://mozilla.org/MPL/2.0/.
"
" SPDX-License-Identifier: MIT

if exists("g:darcula")
  finish
endif
let g:darcula = 1
highlight clear
if exists("syntax_on")
  syntax reset
endif

let g:colors_name='darcula'

let s:fg=['#C8C8C8', 7]
let s:orange=['#CC7832', 3]
let s:yellow=['#FFC66D', 11]
let s:green=['#6A8759', 2]
let s:blue=['#6897BB', 12]
let s:grey=['#808080', 8]

let s:p={
      \ 'null': ['NONE', 'NONE'],
      \ 'bg': ['#000000', 0],
      \ 'gutter': ['#080808', 0],
      \ 'fg': s:fg,
      \ 'cursor': ['#BBBBBB', 7],
      \ 'identifierUnderCaret': ['#344134', 8],
      \ 'identifierUnderCaretWrite': ['#40332B', 8],
      \ 'selection': ['#214283', 4],
      \ 'cursorLine': ['#121212', 'NONE'],
      \ 'cursorLineNr': ['#A4A3A3', 7],
      \ 'errorMsg': ['#CC666E', 9],
      \ 'error': ['#BC3F3C', 1],
      \ 'warning': ['#ABABAB', 7],
      \ 'muted': ['#606060', 8],
      \ 'link': s:blue,
      \ 'stdOutput': ['#BBBBBB', 7],
      \ 'lineNumber': ['#606060', 8],
      \ 'matchBraceFg': ['#FFEF28', 11],
      \ 'matchBraceBg': ['#3B514D', 8],
      \ 'todo': s:yellow,
      \ 'search': ['#32593D', 2],
      \ 'foldedFg': ['#8C8C8C', 7],
      \ 'foldedBg': ['#3A3A3A', 8],
      \ 'constant': s:blue,
      \ 'keyword': s:orange,
      \ 'comment': s:grey,
      \ 'docComment': s:green,
      \ 'string': s:green,
      \ 'number': s:blue,
      \ 'delimiter': s:orange,
      \ 'specialComment': s:grey,
      \ 'function': s:fg,
      \ 'diffAdd': ['#294436', 2],
      \ 'diffText': ['#385570', 6],
      \ 'diffDelete': ['#484A4A', 1],
      \ 'diffChange': ['#303C47', 4],
      \ 'addStripe': ['#384C38', 2],
      \ 'stripeWhiteSpace': ['#4C4638', 3],
      \ 'changeStripe': ['#374752', 4],
      \ 'deleteStripe': ['#666666', 1],
      \ 'typo': s:green,
      \ 'metaData': s:yellow,
      \ 'macroName': s:yellow,
      \ 'cDataStructure': s:fg,
      \ 'cStructField': s:fg,
      \ 'debug': ['#696969', 8],
      \ 'codeError': ['#532B2E', 1],
      \ 'codeWarning': ['#52503A', 8],
      \ 'errorStripe': ['#9E2927', 1],
      \ 'warnStripe': ['#BE9117', 3],
      \ 'infoStripe': ['#756D56', 8],
      \ 'hintStripe': ['#6C6C6C', 8],
      \ 'typeDef': s:orange,
      \ 'menu': ['#121212', 8],
      \ 'menuFg': ['#BBBBBB', 7],
      \ 'menuSel': ['#113A5C', 4],
      \ 'menuSBar': ['#3C3C3C', 7],
      \ 'tag': s:orange,
      \ 'entity': s:blue,
      \ 'htmlAttribute': s:fg,
      \ 'htmlString': s:green,
      \ 'tsObject': s:fg,
      \ 'statusLine': ['#3C3C3C', 8],
      \ 'statusLineFg': ['#BBBBBB', 7],
      \ 'statusLineNC': ['#787878', 8],
      \ 'statuslineFg': ['#000000', 0],
      \ 'statuslineBg': ['#D0D0D0', 7],
      \ 'statuslineNcFg': ['#3E3D32', 7],
      \ 'statuslineNcBg': ['#B0B0B0', 8],
      \ 'tabLineSel': ['#4E4E4E', 0],
      \ 'shCommand': s:yellow,
      \ 'templateLanguage': ['#232525', 0],
      \ 'rustMacro': s:yellow,
      \ 'rustLifetime': s:blue,
      \ 'duplicateFromServer': ['#5E5339', 8],
      \ 'hintBg': ['#3B3B3B', 8],
      \ 'hintFg': ['#787878', 7],
      \ 'wrapGuide': ['#2F2F2F', 8],
      \ 'UIBorder': ['#616161', 8],
      \ 'UISelection': ['#0D293E', 4],
      \ 'ANSIBlack': ['#FFFFFF', 231],
      \ 'ANSIRed': ['#FF6B68', 210],
      \ 'ANSIGreen': ['#A8C023', 142],
      \ 'ANSIYellow': ['#D6BF55', 179],
      \ 'ANSIBlue': ['#5394EC', 68],
      \ 'ANSIMagenta': ['#AE8ABE', 139],
      \ 'ANSICyan': ['#299999', 37],
      \ 'ANSIGray': ['#999999', 247],
      \ 'ANSIDarkGray': ['#555555', 240],
      \ 'ANSIBrightRed': ['#FF8785', 210],
      \ 'ANSIBrightGreen': ['#A8C023', 142],
      \ 'ANSIBrightYellow': ['#FFFF00', 226],
      \ 'ANSIBrightBlue': ['#7EAEF1', 110],
      \ 'ANSIBrightMagenta': ['#FF99FF', 219],
      \ 'ANSIBrightCyan': ['#6CDADA', 116],
      \ 'ANSIWhite': ['#1F1F1F', 234],
      \ 'UIBlue': ['#3592C4', 4],
      \ 'UIGreen': ['#499C54', 2],
      \ 'UIRed': ['#C75450', 1],
      \ 'UIBrown': ['#93896C', 3],
      \ 'searchFg': ['#A6E3B0', 0],
      \ 'curSearch': ['#5C4B12', 11],
      \ 'curSearchFg': ['#FFE066', 0],
      \ 'mdBold': ['#FFFFFF', 15],
      \ 'mdCode': s:fg,
      \ 'mdCodeBg': ['#0D0D0D', 0],
      \ 'mdItalic': s:fg,
      \ 'mdLink': s:blue,
      \ 'mdWiki': s:blue,
      \ 'mdWikiDim': s:grey,
      \ 'mdMuted': ['#707070', 8]
      \ }

" expose the palette
let darcula#palette=s:p

" helper function
function s:Hi(group, fg, ...)
  " arguments: group, fg, bg, style
  if a:0 >= 1
    let bg=a:1
  else
    let bg=s:p.null
  endif
  if a:0 >= 2 && strlen(a:2)
    let style=a:2
  else
    let style='NONE'
  endif
  let hiList = [
        \ 'hi', a:group,
        \ 'ctermfg=' . a:fg[1],
        \ 'guifg=' . a:fg[0],
        \ 'ctermbg=' . bg[1],
        \ 'guibg=' . bg[0],
        \ 'cterm=' . style,
        \ 'gui=' . style
        \ ]
  execute join(hiList)
endfunction

" expose that function
function darcula#Hi(group, fg, ...)
  if a:0 >= 2
    call s:Hi(a:group, a:fg, a:1, a:2)
  elseif a:0 == 1
    call s:Hi(a:group, a:fg, a:1)
  else
    call s:Hi(a:group, a:fg)
  endif
endfunction

call s:Hi('Normal', s:p.fg, s:p.bg)
call s:Hi('ColorColumn', s:p.null, s:p.wrapGuide)
call s:Hi('Conceal', s:p.muted, s:p.bg)
call s:Hi('Cursor', s:p.cursor)
hi! link lCursor Cursor
hi! link CursorIM Cursor
hi! link CursorColumn CursorLine
call s:Hi('CursorLine', s:p.null, s:p.cursorLine, 'NONE')
call s:Hi('DiffAdd', s:p.null, s:p.diffAdd)
call s:Hi('DiffChange', s:p.null, s:p.diffChange)
call s:Hi('DiffDelete', s:p.null, s:p.diffDelete)
call s:Hi('DiffText', s:p.null, s:p.diffText)
hi! link Directory NormalFg
hi! link EndOfBuffer NonText
call s:Hi('ErrorMsg', s:p.errorMsg)
call s:Hi('Error', s:p.error)
call s:Hi('VertSplit', s:p.muted)
call s:Hi('Folded', s:p.foldedFg, s:p.foldedBg)
hi! link FoldColumn Folded
call s:Hi('SignColumn', s:p.null, s:p.gutter)
call s:Hi('LineNr', s:p.lineNumber, s:p.gutter)
hi! link LineNrAbove LineNr
hi! link LineNrBelow LineNr
call s:Hi('CursorLineNr', s:p.cursorLineNr, s:p.cursorLine)
call s:Hi('MatchParen', s:p.matchBraceFg, s:p.matchBraceBg, 'bold')
call s:Hi('ModeMsg', s:p.stdOutput)
hi! link MoreMsg NormalFg
call s:Hi('NonText', s:p.muted)
call s:Hi('Pmenu', s:p.menuFg, s:p.menu)
call s:Hi('PmenuSel', s:p.menuFg, s:p.menuSel)
call s:Hi('PmenuSbar', s:p.menu, s:p.menu)
call s:Hi('PmenuThumb', s:p.menuSBar, s:p.menuSBar)
hi! link PmenuKind Pmenu
hi! link PmenuExtra Pmenu
hi! link PmenuKindSel PmenuSel
hi! link PmenuExtraSel PmenuSel
hi! link Question NormalFg
hi! link QuickFixLine NormalFg
call s:Hi('Search', s:p.searchFg, s:p.search)
call s:Hi('IncSearch', s:p.curSearchFg, s:p.curSearch)
call s:Hi('CurSearch', s:p.curSearchFg, s:p.curSearch, 'bold')
hi! link SpecialKey NonText
call s:Hi('SpellBad', s:p.typo, s:p.null, 'underline')
hi! link SpellCap SpellBad
hi! link SpellLocal SpellBad
hi! link SpellRare SpellBad
call s:Hi('StatusLine', s:p.statuslineFg, s:p.statuslineBg, 'bold')
call s:Hi('StatusLineNC', s:p.statuslineNcFg, s:p.statuslineNcBg, 'bold')
hi! link StatusLineTerm StatusLine
hi! link StatusLineTermNC StatusLineNC
call s:Hi('TabLine', s:p.statusLineFg, s:p.statusLine)
call s:Hi('TabLineFill', s:p.statusLine, s:p.statusLine)
call s:Hi('TabLineSel', s:p.fg, s:p.tabLineSel)
call s:Hi('Terminal', s:p.stdOutput, s:p.bg)
hi! link Title Special
call s:Hi('Visual', s:p.null, s:p.selection)
hi! link VisualNOS Visual
call s:Hi('WarningMsg', s:p.warning)
hi! link WildMenu PmenuSel
call s:Hi('Comment', s:p.comment)
hi! link Identifier NormalFg
hi! link Type Keyword
call s:Hi('Typedef', s:p.typeDef)
call s:Hi('Todo', s:p.todo, s:p.null)
hi! link Special PreProc
call s:Hi('Constant', s:p.constant, s:p.null)
call s:Hi('String', s:p.string)
hi! link Character String
call s:Hi('Number', s:p.number)
call s:Hi('Delimiter', s:p.delimiter)
call s:Hi('SpecialComment', s:p.specialComment, s:p.null)
hi! link Statement Keyword
call s:Hi('Keyword', s:p.keyword)
call s:Hi('Underlined', s:p.fg, s:p.null, 'underline')
call s:Hi('PreProc', s:p.metaData)
hi! link Tag Keyword
call s:Hi('Debug', s:p.debug, s:p.null)
hi! link Function NormalFg

" helper groups
call s:Hi('docComment', s:p.docComment, s:p.null, 'italic')
call s:Hi('NormalFg', s:p.fg)
call s:Hi('GitAddStripe', s:p.addStripe, s:p.addStripe)
call s:Hi('GitChangeStripe', s:p.changeStripe, s:p.changeStripe)
call s:Hi('GitDeleteStripe', s:p.deleteStripe, s:p.gutter)
call s:Hi('CodeError', s:p.null, s:p.codeError)
call s:Hi('CodeWarning', s:p.null, s:p.codeWarning)
call s:Hi('CodeInfo', s:p.null, s:p.infoStripe)
call s:Hi('CodeHint', s:p.hintFg, s:p.hintBg)
call s:Hi('ErrorSign', s:p.errorStripe, s:p.gutter)
call s:Hi('WarningSign', s:p.warnStripe, s:p.gutter)
call s:Hi('InfoSign', s:p.infoStripe, s:p.gutter)
call s:Hi('HintSign', s:p.hintStripe, s:p.gutter)
call s:Hi('IdentifierUnderCaret', s:p.null, s:p.identifierUnderCaret)
call s:Hi('IdentifierUnderCaretWrite', s:p.null, s:p.identifierUnderCaretWrite)
call s:Hi('InstanceField', s:p.fg)
call s:Hi('UIDialog', s:p.fg, s:p.statusLine)
call s:Hi('UIBorder', s:p.UIBorder, s:p.statusLine)
call s:Hi('UISelection', s:p.null, s:p.UISelection)

" neovim
if has('nvim')
  " the following code snippet fix an issue with CursorLine hi group
  " see https://github.com/neovim/neovim/issues/9019
  if has('termguicolors') && &termguicolors
    hi CursorLine ctermfg=white
  else
    hi CursorLine guifg=white
  endif
  hi! link NormalFloat Pmenu
  hi! link NormalNC NormalFg
  hi! link MsgArea NormalFg
  hi! link MsgSeparator StatusLine
  hi! link QuickFixLine NormalFg
  hi! link Substitute Search
  " TermCursor
  " TermCursorNC
  hi! link Whitespace NonText
  hi! link healthSuccess IncSearch
  call s:Hi('NvimInternalError', s:p.error, s:p.error)
  call s:Hi('RedrawDebugClear', s:p.fg, s:p.duplicateFromServer)
  call s:Hi('RedrawDebugComposed', s:p.fg, s:p.search)
  call s:Hi('RedrawDebugRecompose', s:p.fg, s:p.codeError)

  " nocombine is only supported by neovim
  hi StatusLineNC cterm=bold,nocombine gui=bold,nocombine

  " Terminal colors
  let g:terminal_color_0 = s:p.ANSIBlack[0]
  let g:terminal_color_1 = s:p.ANSIRed[0]
  let g:terminal_color_2 = s:p.ANSIGreen[0]
  let g:terminal_color_3 = s:p.ANSIYellow[0]
  let g:terminal_color_4 = s:p.ANSIBlue[0]
  let g:terminal_color_5 = s:p.ANSIMagenta[0]
  let g:terminal_color_6 = s:p.ANSICyan[0]
  let g:terminal_color_7 = s:p.ANSIGray[0]
  let g:terminal_color_8 = s:p.ANSIDarkGray[0]
  let g:terminal_color_9 = s:p.ANSIBrightRed[0]
  let g:terminal_color_10 = s:p.ANSIBrightGreen[0]
  let g:terminal_color_11 = s:p.ANSIBrightYellow[0]
  let g:terminal_color_12 = s:p.ANSIBrightBlue[0]
  let g:terminal_color_13 = s:p.ANSIBrightMagenta[0]
  let g:terminal_color_14 = s:p.ANSIBrightCyan[0]
  let g:terminal_color_15 = s:p.ANSIWhite[0]

  " nvim-treesitter
  hi! link TSAnnotation PreProc
  hi! link TSAttribute PreProc
  hi! link TSBoolean Keyword
  hi! link TSCharacter Character
  hi! link TSComment Comment
  hi! link TSConstructor Function
  hi! link TSConditional Keyword
  hi! link TSConstant Constant
  hi! link TSConstBuiltin Keyword
  hi! link TSConstMacro cMacroName
  hi! link TSError codeError
  hi! link TSException Keyword
  hi! link TSField InstanceField
  hi! link TSFloat Number
  hi! link TSFunction Function
  hi! link TSFuncBuiltin Normal
  hi! link TSFuncMacro cMacroName
  hi! link TSInclude Keyword
  hi! link TSKeyword Keyword
  hi! link TSKeywordFunction Keyword
  hi! link TSLabel Normal
  hi! link TSMethod Function
  hi! link TSNamespace cDataStructure
  hi! link TSNone Normal
  hi! link TSNumber Number
  hi! link TSOperator Normal
  hi! link TSParameter Normal
  hi! link TSParameterReference Normal
  hi! link TSProperty TSField
  hi! link TSPunctDelimiter Normal
  hi! link TSPunctBracket Normal
  hi! link TSPunctSpecial Keyword
  hi! link TSRepeat Keyword
  hi! link TSString String
  hi! link TSStringRegex Number
  hi! link TSStringEscape Keyword
  hi! link TSTag htmlTag
  hi! link TSTagDelimiter htmlTag
  hi! link TSText Normal
  call s:Hi('TSStrong', s:p.fg, s:p.null, 'bold')
  call s:Hi('TSEmphasis', s:p.fg, s:p.null, 'italic')
  call s:Hi('TSUnderline', s:p.fg, s:p.null, 'underline')
  call s:Hi('TSStrike', s:p.fg, s:p.null, 'strikethrough')
  call s:Hi('TSTitle', s:p.fg, s:p.null, 'bold,underline')
  hi! link TSLiteral Normal
  hi! link TSURI markdownLinkText
  hi! link TSNote CodeInfo
  hi! link TSWarning CodeWarning
  hi! link TSDanger CodeError
  hi! link TSType Normal
  hi! link TSTypeBuiltin Keyword
  hi! link TSVariable Normal
  hi! link TSVariableBuiltin Keyword

  " nvim-treesitter
  hi! link @type Normal
  hi! link @type.definition Normal
  hi! link @type.builtin Keyword
  hi! link @type.qualifier Keyword
  hi! link @module Normal
  hi! link @namespace Normal
  hi! link @constructor Function
  hi! link @attribute PreProc
  hi! link @property InstanceField
  hi! link @variable.member InstanceField
  hi! link @variable NormalFg
  hi! link @variable.parameter NormalFg
  hi! link @parameter NormalFg
  hi! link @variable.builtin Keyword
  hi! link @function NormalFg
  hi! link @function.call NormalFg
  hi! link @function.method NormalFg
  hi! link @function.method.call NormalFg
  hi! link @function.builtin NormalFg
  hi! link @function.macro cMacroName
  hi! link @method NormalFg
  hi! link @method.call NormalFg
  hi! link @lsp.type.variable NormalFg
  hi! link @lsp.type.parameter NormalFg
  hi! link @lsp.type.property InstanceField
  hi! link @lsp.type.function NormalFg
  hi! link @lsp.type.method NormalFg

  " LSP
  hi! link LspDiagnosticsDefaultError CodeError
  hi! link LspDiagnosticsDefaultWarning CodeWarning
  hi! link LspDiagnosticsDefaultInformation CodeInfo
  hi! link LspDiagnosticsDefaultHint CodeHint
  hi! link LspDiagnosticsSignError ErrorSign
  hi! link LspDiagnosticsSignWarning WarningSign
  hi! link LspDiagnosticsSignInformation InfoSign
  hi! link LspDiagnosticsSignHint HintSign
  hi! link LspReferenceText IdentifierUnderCaret
  hi! link LspReferenceRead IdentifierUnderCaret
  hi! link LspReferenceWrite IdentifierUnderCaretWrite
  hi! link LspDiagnosticsUnderlineError CodeError
  hi! link LspDiagnosticsUnderlineWarning CodeWarning
  hi! link LspDiagnosticsUnderlineInformation CodeInfo
  hi! link LspDiagnosticsUnderlineHint CodeHint
  hi! link LspDiagnosticsFloatingError NormalFloat
  hi! link LspDiagnosticsFloatingWarning NormalFloat
  hi! link LspDiagnosticsFloatingInformation NormalFloat
  hi! link LspDiagnosticsFloatingHint NormalFloat
endif

" Vim terminal colors (for :terminal)
if !has('nvim')
  let g:terminal_ansi_colors=[
        \ s:p.ANSIBlack[0],
        \ s:p.ANSIRed[0],
        \ s:p.ANSIGreen[0],
        \ s:p.ANSIYellow[0],
        \ s:p.ANSIBlue[0],
        \ s:p.ANSIMagenta[0],
        \ s:p.ANSICyan[0],
        \ s:p.ANSIGray[0],
        \ s:p.ANSIDarkGray[0],
        \ s:p.ANSIBrightRed[0],
        \ s:p.ANSIBrightGreen[0],
        \ s:p.ANSIBrightYellow[0],
        \ s:p.ANSIBrightBlue[0],
        \ s:p.ANSIBrightMagenta[0],
        \ s:p.ANSIBrightCyan[0],
        \ s:p.ANSIWhite[0]
        \ ]
endif

" C/C++
call s:Hi('cMacroName', s:p.macroName)
hi! link cConstant cMacroName
hi! link cPreInclude String
hi! link cPreProcRegion NormalFg
hi! link cUserLabel NormalFg
hi! link cDataStructureKeyword Keyword
call s:Hi('cDataStructure', s:p.cDataStructure)
hi! link cFunction Function
hi! link cppDestructor cFunction
hi! link cSemicolon Keyword
hi! link cComma Keyword
call s:Hi('cppAfterColon', s:p.cStructField)
hi! link cppBeforeColon cDataStructure
call s:Hi('cStructField', s:p.cStructField)
hi! link cppNullptr Keyword
hi! link cppTemplate Keyword
hi! link cTypedef Keyword
hi! link cppTypeName Keyword
hi! link cSpecial Keyword
hi! link cEnum Keyword
call s:Hi('cSomeMacro', s:p.macroName)

" Vim
hi! link vimOption Constant
hi! link vimFunction Function
hi! link vimContinue NonText
hi! link vimParenSep NormalFg
hi! link vimBracket PreProc
hi! link vimOper NormalFg
hi! link vimSep NormalFg
hi! link vimCommentString Comment

" XML
call s:Hi('xmlTagName', s:p.tag)
hi! link xmlEndTag xmlTagName
hi! link xmlAttrib NormalFg
hi! link xmlProcessingDelim xmlTagName
hi! link xmlDocTypeKeyword xmlTagName
hi! link xmlComment Comment
hi! link xmlCommentStart xmlComment
hi! link xmlCommentPart xmlComment
call s:Hi('xmlEntity', s:p.entity)
hi! link xmlEntityPunct xmlEntity
hi! link xmlCdata NormalFg
hi! link xmlCdataCdata xmlCdata
hi! link xmlCdataStart xmlCdata
hi! link xmlCdataEnd xmlCdata
hi! link xmlNamespace InstanceField
hi! link xmlAttribPunct NormalFg
hi! link xmlEqual xmlString

" GraphQL
hi! link graphqlTaggedTemplate NormalFg

" YAML
hi! link yamlDocumentStart NormalFg
hi! link yamlDocumentEnd NormalFg
hi! link yamlComment docComment
hi! link yamlBlockMappingKey InstanceField
hi! link yamlFlowMappingKey InstanceField
hi! link yamlKeyValueDelimiter NormalFg
hi! link yamlInteger NormalFg
hi! link yamlFloat NormalFg
hi! link yamlBlockCollectionItemStart NormalFg
call s:Hi('yamlAnchor', s:p.tag)
hi! link yamlAlias yamlAnchor
hi! link yamlBool NormalFg
hi! link yamlNodeTag NormalFg
hi! link yamlNull NormalFg
if has('nvim')
  hi! link @property.yaml InstanceField
  hi! link @field.yaml InstanceField
  hi! link @variable.member.yaml InstanceField
endif

" Markdown
call s:Hi('markdownH1', s:p.mdBold, s:p.null, 'bold')
for s:i in range(2, 6)
  execute 'hi! link markdownH' . s:i . ' markdownH1'
endfor
hi! link markdownHeadingRule markdownH1
hi! link markdownHeadingDelimiter markdownH1
call s:Hi('markdownBold', s:p.mdBold, s:p.null, 'bold')
call s:Hi('markdownBoldItalic', s:p.mdBold, s:p.null, 'bold,italic')
call s:Hi('markdownBoldDelimiter', s:p.mdMuted)
call s:Hi('markdownItalic', s:p.mdItalic, s:p.null, 'italic')
call s:Hi('markdownItalicDelimiter', s:p.mdMuted)
call s:Hi('markdownCode', s:p.mdCode, s:p.mdCodeBg)
call s:Hi('markdownCodeDelimiter', s:p.mdMuted, s:p.mdCodeBg)
call s:Hi('markdownCodeBlock', s:p.mdCode)
call s:Hi('markdownCodeLang', s:p.keyword)
call s:Hi('markdownMath', s:p.mdCode)
call s:Hi('markdownLinkText', s:p.mdLink, s:p.null, 'underline')
call s:Hi('markdownAutomaticLink', s:p.mdLink, s:p.null, 'underline')
call s:Hi('markdownUrl', s:p.mdLink, s:p.null, 'underline')
call s:Hi('markdownWikiLink', s:p.mdWiki, s:p.null, 'underline')
call s:Hi('markdownLinkDelimiter', s:p.mdMuted)
hi! link markdownLinkTextDelimiter markdownLinkDelimiter
hi! link markdownUrlDelimiter markdownLinkDelimiter
call s:Hi('markdownIdDelimiter', s:p.mdMuted)
call s:Hi('markdownIdDeclaration', s:p.mdMuted)
call s:Hi('markdownId', s:p.mdMuted)
call s:Hi('markdownListMarker', s:p.keyword)
call s:Hi('markdownOrderedListMarker', s:p.keyword)
call s:Hi('markdownTaskDone', s:p.shCommand)
call s:Hi('markdownTaskTodo', s:p.mdMuted)
call s:Hi('markdownTaskDoneText', s:p.mdMuted)
call s:Hi('markdownBlockquote', s:p.comment)
call s:Hi('markdownRule', s:p.mdMuted)
call s:Hi('markdownFootnote', s:p.mdMuted)
call s:Hi('markdownFootnoteDefinition', s:p.mdMuted)
hi! link markdownUrlTitleDelimiter markdownLinkDelimiter
hi! link mkdHeading markdownH1
hi! link mkdBold markdownBold
hi! link mkdItalic markdownItalic
hi! link mkdBoldItalic markdownBoldItalic
hi! link mkdCode markdownCode
hi! link mkdCodeStart markdownCodeLang
hi! link mkdCodeEnd markdownCodeDelimiter
hi! link mkdCodeDelimiter markdownCodeDelimiter
hi! link mkdMath markdownMath
hi! link mkdLink markdownLinkText
hi! link mkdInlineURL markdownAutomaticLink
hi! link mkdURL markdownUrl
hi! link mkdLinkDef markdownId
hi! link mkdID markdownId
hi! link mkdDelimiter markdownLinkDelimiter
hi! link mkdListItem markdownListMarker
hi! link mkdBlockquote markdownBlockquote
hi! link mkdRule markdownRule
hi! link mkdWikiLink markdownWikiLink
hi! link mkdFootnote markdownFootnote
hi! link mkdNonListItemBlock NormalFg

if has('nvim')
  hi! link @markup.heading markdownH1
  for s:i in range(1, 6)
    execute 'hi! link @markup.heading.' . s:i . ' markdownH1'
  endfor
  hi! link @markup.strong markdownBold
  hi! link @markup.italic markdownItalic
  hi! link @markup.raw markdownCode
  hi! link @markup.raw.block markdownCodeBlock
  hi! link @markup.raw.delimiter markdownCodeDelimiter
  hi! link @markup.math markdownMath
  hi! link @markup.link markdownLinkDelimiter
  hi! link @markup.link.label markdownLinkText
  hi! link @markup.link.url markdownUrl
  hi! link @markup.list markdownListMarker
  hi! link @markup.list.checked markdownTaskDoneText
  hi! link @markup.list.unchecked markdownTaskTodo
  hi! link @markup.quote markdownBlockquote
  hi! link @punctuation.special.markdown markdownRule
  hi! link @punctuation.delimiter.markdown markdownLinkDelimiter
  hi! link @string.escape.markdown markdownLinkDelimiter
  hi! link @label.markdown markdownCodeLang
  hi! link @text.title markdownH1
  hi! link @text.strong markdownBold
  hi! link @text.emphasis markdownItalic
  hi! link @text.literal markdownCode
  hi! link @text.math markdownMath
  hi! link @text.uri markdownUrl
  hi! link @text.reference markdownLinkText
endif

" Shell Script
call s:Hi('sheBang', s:p.fg, s:p.null, 'bold')
hi! link shRange NormalFg
hi! link shFunctionKey Keyword
call s:Hi('shStatement', s:p.shCommand)
hi! link bashStatement shStatement
hi! link shDerefVar NormalFg
hi! link shQuote String
call s:Hi('shHereDoc', s:p.null, s:p.templateLanguage)
call s:Hi('shRedir', s:p.fg, s:p.null, 'bold')
hi! link shDerefSimple NormalFg
hi! link shCommandSubBQ InstanceField
hi! link shOption NormalFg
hi! link shCmdSubRegion shStatement
hi! link shCommandSub NormalFg
hi! link shLoop Keyword
hi! link shCommandSub Keyword
hi! link shSet shStatement
hi! link shFunctionTwo shStatement
hi! link shCtrlSeq String
hi! link shSpecial String
hi! link shCommandSub NormalFg
hi! link shDerefSpecial NormalFg
hi! link shOperator NormalFg

" help
hi! link helpHyperTextJump Number
