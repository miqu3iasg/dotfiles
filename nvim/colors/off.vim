" Name:       off.vim

" Version:    0.1
" Maintainer: github.com/pbrisbin
" License:    The MIT License (MIT)
"
" A colorscheme meant to look like a more pleasant version of syntax off.
" Structure and what little color there is is taken from pencil.vim
"
" https://github.com/reedes/vim-colors-pencil
"
"""
hi clear

if exists('syntax_on')
    syntax reset
endif

set background=dark
let g:colors_name='off'

let s:black           = { "gui": "#212121", "cterm": "0"   }
let s:medium_gray     = { "gui": "#767676", "cterm": "243" }
let s:white           = { "gui": "#F1F1F1", "cterm": "255" }
let s:actual_white    = { "gui": "#FFFFFF", "cterm": "231" }
let s:light_black     = { "gui": "#424242", "cterm": "238" }
let s:lighter_black   = { "gui": "#545454", "cterm": "240" }
let s:subtle_black    = { "gui": "#303030", "cterm": "236" }
let s:light_gray      = { "gui": "#B2B2B2", "cterm": "249" }
let s:lighter_gray    = { "gui": "#C6C6C6", "cterm": "251" }
let s:subtle_gray     = { "gui": "#696969", "cterm": "242" }
let s:pink            = { "gui": "#fb007a", "cterm": "9"   }
let s:dark_red        = { "gui": "#C30771", "cterm": "1"   }
let s:light_red       = { "gui": "#E32791", "cterm": "1"   }
let s:orange          = { "gui": "#D75F5F", "cterm": "167" }
let s:darker_blue     = { "gui": "#005F87", "cterm": "18"  }
let s:dark_blue       = { "gui": "#008EC4", "cterm": "31"  }
let s:blue            = { "gui": "#20BBFC", "cterm": "39"  }
let s:light_blue      = { "gui": "#b6d6fd", "cterm": "153" }
let s:dark_cyan       = { "gui": "#20A5BA", "cterm": "6"   }
let s:light_cyan      = { "gui": "#4FB8CC", "cterm": "14"  }
let s:dark_green      = { "gui": "#10A778", "cterm": "2"   }
let s:light_green     = { "gui": "#5FD7A7", "cterm": "79"  }
let s:dark_purple     = { "gui": "#523C79", "cterm": "5"   }
let s:light_purple    = { "gui": "#6855DE", "cterm": "13"  }
let s:yellow          = { "gui": "#F3E430", "cterm": "11"  }
let s:dark_yellow     = { "gui": "#A89C14", "cterm": "3"   }
let s:search_bg       = { "gui": "#3E2D1C", "cterm": "94"  }
let s:search_fg       = { "gui": "#D4BE88", "cterm": "180" }
let s:search_cur_bg   = { "gui": "#505050", "cterm": "239" }
let s:search_cur_fg   = { "gui": "#F1F1F1", "cterm": "15"  }

let s:bg_darkest      = { "gui": "#0E0E0E", "cterm": "232" }
let s:bg_darker       = { "gui": "#141414", "cterm": "233" }
let s:bg_dark         = { "gui": "#1C1C1C", "cterm": "234" }
let s:bg_visual       = { "gui": "#3A3A3A", "cterm": "237" }
let s:bg_pmenu_sel    = { "gui": "#444444", "cterm": "238" }

let s:bg              = s:bg_darkest
let s:bg_subtle       = s:bg_dark
let s:fg_subtle       = s:light_black
let s:bg_subtle_comment = s:subtle_gray
let s:bg_very_subtle  = s:bg_darker
let s:norm            = s:lighter_gray
let s:norm_subtle     = s:light_gray
let s:purple          = s:light_purple
let s:cyan            = s:light_cyan
let s:green           = s:light_green
let s:red             = s:light_red
let s:visual          = s:bg_visual
let s:pmenu_sel       = s:bg_pmenu_sel
let s:pmenu_thumb     = s:lighter_black

let s:diff_add_bg     = { "gui": "#13241B", "cterm": "22"  }
let s:diff_add_hl     = { "gui": "#1F3A2B", "cterm": "28"  }
let s:diff_del_bg     = { "gui": "#2D171C", "cterm": "52"  }
let s:diff_chg_bg     = { "gui": "#1C1E22", "cterm": "234" }
let s:diff_chg_hl     = { "gui": "#2A313B", "cterm": "238" }
let s:diff_add_fg     = { "gui": "#82B094", "cterm": "108" }
let s:diff_del_fg     = { "gui": "#C97F8C", "cterm": "174" }
let s:diff_del_fill   = { "gui": "#A06A76", "cterm": "138" }
let s:diff_chg_fg     = { "gui": "#8C96A3", "cterm": "245" }

let s:md_punct        = s:subtle_gray
let s:md_marker       = { "gui": "#8C96A3", "cterm": "245" }
let s:md_code_fg      = { "gui": "#A5ADB8", "cterm": "145" }
let s:md_code_bg      = s:bg_subtle
let s:md_link         = { "gui": "#B4C0CF", "cterm": "146" }
let s:md_url          = { "gui": "#6B7685", "cterm": "243" }
let s:md_wiki         = { "gui": "#BDB4CF", "cterm": "146" }
let s:md_wiki_dim     = { "gui": "#8C84A3", "cterm": "103" }

let s:msg_error       = { "gui": "#C97F8C", "cterm": "174" }
let s:msg_error_bg    = { "gui": "#2D171C", "cterm": "52"  }
let s:msg_warn        = { "gui": "#CFA66B", "cterm": "179" }
let s:msg_warn_bg     = { "gui": "#2B2217", "cterm": "58"  }
let s:msg_info        = { "gui": "#8C96A3", "cterm": "245" }
let s:msg_ok          = { "gui": "#82B094", "cterm": "108" }
let s:diag_error_bg   = { "gui": "#1A1114", "cterm": "233" }
let s:diag_warn_bg    = { "gui": "#17130E", "cterm": "233" }
let s:diag_info_bg    = { "gui": "#121315", "cterm": "233" }
let s:diag_ok_bg      = { "gui": "#0F1512", "cterm": "233" }

" https://github.com/noahfrederick/vim-hemisu/
function! s:h(group, style)
  execute "highlight" a:group
    \ "guifg="   (has_key(a:style, "fg")    ? a:style.fg.gui   : "NONE")
    \ "guibg="   (has_key(a:style, "bg")    ? a:style.bg.gui   : "NONE")
    \ "guisp="   (has_key(a:style, "sp")    ? a:style.sp.gui   : "NONE")
    \ "gui="     (has_key(a:style, "gui")   ? a:style.gui      : "NONE")
    \ "ctermfg=" (has_key(a:style, "fg")    ? a:style.fg.cterm : "NONE")
    \ "ctermbg=" (has_key(a:style, "bg")    ? a:style.bg.cterm : "NONE")
    \ "cterm="   (has_key(a:style, "cterm") ? a:style.cterm    : "NONE")
endfunction

call s:h("Normal",        {"bg": s:bg, "fg": s:norm})
call s:h("Cursor",        {"bg": s:actual_white, "fg": s:bg })
call s:h("Comment",       {"fg": s:bg_subtle_comment})

"call s:h("Constant",      {"fg": s:cyan})
hi! link Constant         Normal
hi! link Character        Constant
hi! link Number           Constant
hi! link Boolean          Constant
hi! link Float            Constant
hi! link String           Constant

"call s:h("Identifier",    {"fg": s:dark_blue})
hi! link Identifier       Normal
hi! link Function         Identifier

"call s:h("Statement",     {"fg": s:green})
hi! link Statement        Normal
hi! link Conditional      Statement
hi! link Repeat           Statement
hi! link Label            Statement
hi! link Operator         Statement
hi! link Keyword          Statement
hi! link Exception        Statement

"call s:h("PreProc",       {"fg": s:red})
hi! link PreProc          Normal
hi! link Include          PreProc
hi! link Define           PreProc
hi! link Macro            PreProc
hi! link PreCondit        PreProc

"call s:h("Type",          {"fg": s:purple})
hi! link Type             Normal
hi! link StorageClass     Type
hi! link Structure        Type
hi! link Typedef          Type

"call s:h("Special",       {"fg": s:pink})
hi! link Special          Normal
hi! link SpecialChar      Special
hi! link Tag              Special
hi! link Delimiter        Special
hi! link SpecialComment   Special
hi! link Debug            Special

call s:h("Underlined",    {"fg": s:norm, "gui": "underline", "cterm": "underline"})
call s:h("Ignore",        {"fg": s:bg})
call s:h("Error",         {"fg": s:msg_error, "bg": s:msg_error_bg, "gui": "bold", "cterm": "bold"})
call s:h("Todo",          {"fg": s:msg_warn, "bg": s:msg_warn_bg, "gui": "bold", "cterm": "bold"})
call s:h("SpecialKey",    {"fg": s:light_green})
call s:h("NonText",       {"fg": s:medium_gray})
call s:h("Directory",     {"fg": s:norm_subtle, "gui": "bold", "cterm": "bold"})
call s:h("ErrorMsg",      {"fg": s:msg_error, "gui": "bold", "cterm": "bold"})
call s:h("IncSearch",     {"bg": s:search_cur_bg, "fg": s:search_cur_fg, "gui": "bold", "cterm": "bold"})
call s:h("CurSearch",     {"bg": s:search_cur_bg, "fg": s:search_cur_fg, "gui": "bold", "cterm": "bold"})
call s:h("Search",        {"bg": s:search_bg, "fg": s:search_fg, "gui": "bold", "cterm": "bold"})
call s:h("MoreMsg",       {"fg": s:medium_gray, "cterm": "bold", "gui": "bold"})
hi! link ModeMsg MoreMsg
call s:h("LineNr",        {"fg": s:bg_subtle_comment})
call s:h("CursorLineNr",  {"fg": s:norm, "bg": s:bg_very_subtle})
call s:h("Question",      {"fg": s:msg_info})
call s:h("StatusLine",    {"bg": s:bg_very_subtle})
call s:h("StatusLineNC",  {"bg": s:bg_very_subtle, "fg": s:medium_gray})
call s:h("VertSplit",     {"bg": s:bg_very_subtle, "fg": s:bg_very_subtle})
call s:h("Title",         {"fg": s:actual_white, "gui": "bold", "cterm": "bold"})
call s:h("Visual",        {"bg": s:visual})
call s:h("VisualNOS",     {"bg": s:bg_subtle})
call s:h("WarningMsg",    {"fg": s:msg_warn})
call s:h("WildMenu",      {"fg": s:bg, "bg": s:norm})
call s:h("Folded",        {"fg": s:medium_gray, "bg": s:bg_very_subtle})
call s:h("FoldColumn",    {"fg": s:fg_subtle})
call s:h("DiffAdd",       {"bg": s:diff_add_bg})
call s:h("DiffDelete",    {"fg": s:diff_del_fill, "bg": s:diff_del_bg})
call s:h("DiffChange",    {"bg": s:diff_chg_bg})
call s:h("DiffText",      {"fg": s:white, "bg": s:diff_chg_hl, "gui": "bold", "cterm": "bold"})
call s:h("DiffTextAdd",   {"fg": s:white, "bg": s:diff_add_hl})
call s:h("SignColumn",    {"fg": s:light_green})

if has("gui_running")
  call s:h("SpellBad",    {"gui": "underline", "sp": s:msg_error})
  call s:h("SpellCap",    {"gui": "underline", "sp": s:msg_warn})
  call s:h("SpellRare",   {"gui": "underline", "sp": s:msg_info})
  call s:h("SpellLocal",  {"gui": "underline", "sp": s:msg_ok})
else
  call s:h("SpellBad",    {"cterm": "underline", "fg": s:msg_error})
  call s:h("SpellCap",    {"cterm": "underline", "fg": s:msg_warn})
  call s:h("SpellRare",   {"cterm": "underline", "fg": s:msg_info})
  call s:h("SpellLocal",  {"cterm": "underline", "fg": s:msg_ok})
endif

call s:h("Pmenu",         {"fg": s:norm, "bg": s:bg_subtle})
call s:h("PmenuSel",      {"fg": s:norm, "bg": s:pmenu_sel, "gui": "bold", "cterm": "bold"})
call s:h("PmenuSbar",     {"bg": s:bg_very_subtle})
call s:h("PmenuThumb",    {"bg": s:pmenu_thumb})
call s:h("TabLine",       {"fg": s:norm, "bg": s:bg_very_subtle})
call s:h("TabLineSel",    {"fg": s:actual_white, "bg": s:bg_subtle, "gui": "bold", "cterm": "bold"})
call s:h("TabLineFill",   {"fg": s:norm, "bg": s:bg_very_subtle})
call s:h("CursorColumn",  {"bg": s:bg_very_subtle})
call s:h("CursorLine",    {"fg": s:norm, "bg": s:bg_very_subtle})
call s:h("CursorLineFold", {"fg": s:fg_subtle, "bg": s:bg_very_subtle})
call s:h("CursorLineSign", {"bg": s:bg_very_subtle})
call s:h("ColorColumn",   {"bg": s:bg_subtle})

call s:h("MatchParen",    {"bg": s:lighter_black, "fg": s:actual_white, "gui": "bold", "cterm": "bold"})
call s:h("qfLineNr",      {"fg": s:medium_gray})
call s:h("QuickFixLine",  {"bg": s:visual})
call s:h("qfLineNr",      {"fg": s:medium_gray})
call s:h("qfFileName",    {"fg": s:norm_subtle})
call s:h("qfError",       {"fg": s:msg_error})

" Windows, floats and invisible characters
call s:h("NormalFloat",   {"fg": s:norm, "bg": s:bg_subtle})
call s:h("FloatBorder",   {"fg": s:lighter_black, "bg": s:bg_subtle})
call s:h("FloatTitle",    {"fg": s:norm_subtle, "bg": s:bg_subtle, "gui": "bold", "cterm": "bold"})
call s:h("EndOfBuffer",   {"fg": s:bg_subtle_comment})
call s:h("Whitespace",    {"fg": s:lighter_black})
call s:h("Conceal",       {"fg": s:medium_gray})
call s:h("WinBar",        {"fg": s:norm, "bg": s:bg})
call s:h("WinBarNC",      {"fg": s:bg_subtle_comment, "bg": s:bg})
call s:h("SnippetTabstop",       {"bg": s:subtle_black})
call s:h("SnippetTabstopActive", {"bg": s:visual})
hi! link LineNrAbove      LineNr
hi! link LineNrBelow      LineNr

" Completion menu extras (matched chars: weight and brightness, no color)
call s:h("PmenuKind",     {"fg": s:norm_subtle, "bg": s:bg_subtle})
call s:h("PmenuKindSel",  {"fg": s:norm_subtle, "bg": s:pmenu_sel, "gui": "bold", "cterm": "bold"})
call s:h("PmenuExtra",    {"fg": s:medium_gray, "bg": s:bg_subtle})
call s:h("PmenuExtraSel", {"fg": s:light_gray,  "bg": s:pmenu_sel})
call s:h("PmenuMatch",    {"fg": s:actual_white, "bg": s:bg_subtle, "gui": "bold", "cterm": "bold"})
call s:h("PmenuMatchSel", {"fg": s:actual_white, "bg": s:pmenu_sel, "gui": "bold", "cterm": "bold"})

call s:h("htmlH1",        {"bg": s:bg, "fg": s:norm})
call s:h("htmlH2",        {"bg": s:bg, "fg": s:norm})
call s:h("htmlH3",        {"bg": s:bg, "fg": s:norm})
call s:h("htmlH4",        {"bg": s:bg, "fg": s:norm})
call s:h("htmlH5",        {"bg": s:bg, "fg": s:norm})
call s:h("htmlH6",        {"bg": s:bg, "fg": s:norm})

" Diff files, fugitive
call s:h("diffAdded",     {"fg": s:diff_add_fg})
call s:h("diffRemoved",   {"fg": s:diff_del_fg})
call s:h("diffChanged",   {"fg": s:diff_chg_fg})
call s:h("diffLine",      {"fg": s:diff_chg_fg})

" Neovim diff
hi! link Added            diffAdded
hi! link Removed          diffRemoved
hi! link Changed          diffChanged

" Gitsigns
hi! link GitSignsAdd      diffAdded
hi! link GitSignsChange   diffChanged
hi! link GitSignsDelete   diffRemoved
hi! link GitSignsAddNr    diffAdded
hi! link GitSignsChangeNr diffChanged
hi! link GitSignsDeleteNr diffRemoved
call s:h("GitSignsAddLn",    {"bg": s:diff_add_bg})
call s:h("GitSignsChangeLn", {"bg": s:diff_chg_bg})
call s:h("GitSignsDeleteLn", {"bg": s:diff_del_bg})
hi! link GitSignsCurrentLineBlame Comment

" Markdown
call s:h("markdownH1",  {"fg": s:actual_white, "gui": "bold", "cterm": "bold"})
hi! link markdownH2  markdownH1
hi! link markdownH3  markdownH1
hi! link markdownH4  markdownH1
hi! link markdownH5  markdownH1
hi! link markdownH6  markdownH1

call s:h("markdownHeadingDelimiter",  {"fg": s:md_marker})
call s:h("markdownHeadingRule",       {"fg": s:md_marker})
hi! link markdownH1Delimiter  markdownHeadingDelimiter
hi! link markdownH2Delimiter  markdownHeadingDelimiter
hi! link markdownH3Delimiter  markdownHeadingDelimiter
hi! link markdownH4Delimiter  markdownHeadingDelimiter
hi! link markdownH5Delimiter  markdownHeadingDelimiter
hi! link markdownH6Delimiter  markdownHeadingDelimiter

call s:h("markdownBold",        {"fg": s:actual_white, "gui": "bold", "cterm": "bold"})
call s:h("markdownItalic",      {"fg": s:norm, "gui": "italic", "cterm": "italic"})
call s:h("markdownBoldItalic",  {"fg": s:actual_white, "gui": "bold,italic", "cterm": "bold,italic"})
call s:h("markdownStrike",      {"fg": s:medium_gray, "gui": "strikethrough", "cterm": "strikethrough"})

call s:h("markdownDelimiter",  {"fg": s:md_punct})
hi! link markdownBoldDelimiter        markdownDelimiter
hi! link markdownItalicDelimiter      markdownDelimiter
hi! link markdownBoldItalicDelimiter  markdownDelimiter
hi! link markdownCodeDelimiter        markdownDelimiter
hi! link markdownLinkDelimiter        markdownDelimiter
hi! link markdownLinkTextDelimiter    markdownDelimiter
hi! link markdownIdDelimiter          markdownDelimiter
hi! link markdownUrlDelimiter         markdownDelimiter
hi! link markdownUrlTitleDelimiter    markdownDelimiter
hi! link markdownEscape               markdownDelimiter
hi! link markdownWikiLinkDelimiter    markdownDelimiter

call s:h("markdownListMarker",  {"fg": s:md_marker, "gui": "bold", "cterm": "bold"})
hi! link markdownOrderedListMarker  markdownListMarker
hi! link markdownBlockquote         markdownListMarker
call s:h("markdownRule",                {"fg": s:md_marker})
call s:h("markdownFootnote",            {"fg": s:md_marker})
call s:h("markdownFootnoteDefinition",  {"fg": s:md_marker})

call s:h("markdownCode",       {"fg": s:md_code_fg, "bg": s:md_code_bg})
call s:h("markdownCodeBlock",  {"fg": s:md_code_fg})
call s:h("markdownCodeFence",  {"fg": s:md_code_fg})

call s:h("markdownLinkText",       {"fg": s:md_link, "gui": "underline", "cterm": "underline"})
call s:h("markdownAutomaticLink",  {"fg": s:md_url, "gui": "underline", "cterm": "underline"})
call s:h("markdownUrl",            {"fg": s:md_url})
call s:h("markdownUrlTitle",       {"fg": s:md_url})
call s:h("markdownIdDeclaration",  {"fg": s:md_link})
call s:h("markdownId",             {"fg": s:md_link})

call s:h("markdownWikiLink",        {"fg": s:md_wiki, "gui": "underline", "cterm": "underline"})
call s:h("markdownWikiLinkAnchor",  {"fg": s:md_wiki_dim, "gui": "underline", "cterm": "underline"})
call s:h("markdownWikiLinkSep",     {"fg": s:md_marker})

" Wiki links and fenced code blocks
function! s:markdown_syntax()
  if get(g:, 'colors_name', '') !=# 'off'
    return
  endif
  syntax region markdownCodeFence matchgroup=markdownCodeDelimiter
    \ start="^\s*\z(`\{3,\}\)[^`]*$" end="^\s*\z1`*\s*$" keepend
  syntax region markdownCodeFence matchgroup=markdownCodeDelimiter
    \ start="^\s*\z(\~\{3,\}\)\s*[0-9A-Za-z_+-]*\s*$" end="^\s*\z1\~*\s*$" keepend
  syntax region markdownWikiLink matchgroup=markdownWikiLinkDelimiter
    \ start="!\=\[\[" end="\]\]" oneline keepend
    \ contains=markdownWikiLinkAnchor,markdownWikiLinkSep
  syntax match markdownWikiLinkAnchor "#[^|\]]*" contained
  syntax match markdownWikiLinkSep "|" contained
endfunction

augroup off_markdown
  autocmd!
  autocmd Syntax markdown call s:markdown_syntax()
augroup END

" Markdown, treesitter
if has("nvim")
  call s:h("@markup.heading",                  {"fg": s:actual_white, "gui": "bold", "cterm": "bold"})
  call s:h("@markup.strong",                   {"fg": s:actual_white, "gui": "bold", "cterm": "bold"})
  call s:h("@markup.italic",                   {"fg": s:norm, "gui": "italic", "cterm": "italic"})
  call s:h("@markup.strikethrough",            {"fg": s:medium_gray, "gui": "strikethrough", "cterm": "strikethrough"})
  call s:h("@markup.underline",                {"fg": s:norm, "gui": "underline", "cterm": "underline"})
  call s:h("@markup.math",                     {"fg": s:md_code_fg})
  call s:h("@markup.raw",                      {"fg": s:md_code_fg})
  call s:h("@markup.raw.block",                {"fg": s:md_code_fg})
  call s:h("@markup.raw.markdown",             {"fg": s:md_code_fg, "bg": s:md_code_bg})
  call s:h("@markup.raw.markdown_inline",      {"fg": s:md_code_fg, "bg": s:md_code_bg})
  call s:h("@markup.raw.block.markdown",       {"fg": s:md_code_fg, "bg": s:md_code_bg})
  call s:h("@markup.link",                     {"fg": s:md_punct})
  call s:h("@markup.link.label",               {"fg": s:md_link, "gui": "underline", "cterm": "underline"})
  call s:h("@markup.link.url",                 {"fg": s:md_url})
  call s:h("@markup.list",                     {"fg": s:md_marker, "gui": "bold", "cterm": "bold"})
  call s:h("@markup.list.checked",             {"fg": s:diff_add_fg})
  call s:h("@markup.list.unchecked",           {"fg": s:md_marker})
  call s:h("@markup.quote",                    {"fg": s:light_gray})
  call s:h("@punctuation.special.markdown",    {"fg": s:md_marker, "gui": "bold", "cterm": "bold"})
  call s:h("@punctuation.delimiter.markdown",  {"fg": s:md_punct})
  call s:h("@string.escape.markdown",          {"fg": s:md_punct})
  call s:h("@label.markdown",                  {"fg": s:md_marker})
  call s:h("@keyword.directive.markdown",      {"fg": s:bg_subtle_comment})
endif

" Diagnostics
if has("nvim")
  call s:h("DiagnosticError",  {"fg": s:msg_error})
  call s:h("DiagnosticWarn",   {"fg": s:msg_warn})
  call s:h("DiagnosticInfo",   {"fg": s:msg_info})
  call s:h("DiagnosticHint",   {"fg": s:msg_info})
  call s:h("DiagnosticOk",     {"fg": s:msg_ok})
  call s:h("DiagnosticVirtualTextError", {"fg": s:msg_error, "bg": s:diag_error_bg})
  call s:h("DiagnosticVirtualTextWarn",  {"fg": s:msg_warn,  "bg": s:diag_warn_bg})
  call s:h("DiagnosticVirtualTextInfo",  {"fg": s:msg_info,  "bg": s:diag_info_bg})
  call s:h("DiagnosticVirtualTextHint",  {"fg": s:msg_info,  "bg": s:diag_info_bg})
  call s:h("DiagnosticVirtualTextOk",    {"fg": s:msg_ok,    "bg": s:diag_ok_bg})
  call s:h("DiagnosticLineError", {"bg": s:diag_error_bg})
  call s:h("DiagnosticLineWarn",  {"bg": s:diag_warn_bg})
  call s:h("DiagnosticLineInfo",  {"bg": s:diag_info_bg})
  call s:h("DiagnosticLineHint",  {"bg": s:diag_info_bg})
  call s:h("DiagnosticLineOk",    {"bg": s:diag_ok_bg})
  call s:h("DiagnosticUnderlineError", {"gui": "underline", "cterm": "underline", "sp": s:msg_error})
  call s:h("DiagnosticUnderlineWarn",  {"gui": "underline", "cterm": "underline", "sp": s:msg_warn})
  call s:h("DiagnosticUnderlineInfo",  {"gui": "underline", "cterm": "underline", "sp": s:msg_info})
  call s:h("DiagnosticUnderlineHint",  {"gui": "underline", "cterm": "underline", "sp": s:msg_info})
  call s:h("DiagnosticUnderlineOk",    {"gui": "underline", "cterm": "underline", "sp": s:msg_ok})
endif

" Terminal ANSI colors: the muted state tones of this theme
let s:ansi = [
  \ s:black.gui,         s:msg_error.gui,  s:msg_ok.gui,   s:msg_warn.gui,
  \ s:msg_info.gui,      s:md_wiki_dim.gui, "#88A8AC",      s:norm.gui,
  \ s:medium_gray.gui,   "#E0A3AE",        "#A0CDB1",      "#E6C58F",
  \ s:md_link.gui,       s:md_wiki.gui,    "#B0CCCF",      s:actual_white.gui,
  \ ]
if has("nvim")
  for s:i in range(16)
    let g:terminal_color_{s:i} = s:ansi[s:i]
  endfor
  unlet s:i
else
  let g:terminal_ansi_colors = s:ansi
endif
