" colors/plain.vim
"
" The Vim default colorscheme, just as Vim ships it.
"
" Copyright (c) Miquéias Medeiros <contatomiqueiasalvesdev@gmail.com>
"
" SPDX-License-Identifier: MIT

set background=dark
hi clear
if exists("syntax_on") | syntax reset | endif
let g:colors_name = "plain"
" True color for exact diff tints; hex below matches the terminal palette
if has("termguicolors") | set termguicolors | endif
hi Normal ctermfg=NONE ctermbg=NONE guifg=NONE guibg=NONE
hi SpecialKey ctermfg=4 guifg=#6A8FB0
hi NonText term=bold ctermfg=12 gui=bold guifg=#8CAFD0
hi Directory term=bold ctermfg=4 guifg=#6A8FB0
hi ErrorMsg term=reverse cterm=NONE ctermfg=174 ctermbg=NONE gui=NONE guifg=#C97F8C guibg=NONE
hi IncSearch term=reverse cterm=NONE ctermfg=110 ctermbg=17 gui=NONE guifg=#78aae2 guibg=#213450
hi CurSearch term=reverse cterm=NONE ctermfg=110 ctermbg=17 gui=NONE guifg=#78aae2 guibg=#213450
hi Search term=reverse cterm=NONE ctermfg=230 ctermbg=94 gui=NONE guifg=#D4BE88 guibg=#3E2D1C
hi MoreMsg term=bold ctermfg=2 gui=bold guifg=#7A9A6A
hi ModeMsg term=bold cterm=bold gui=bold
hi LineNr ctermfg=130 guifg=#AF5F00
hi CursorLineNr term=bold cterm=bold ctermfg=130 gui=bold guifg=#AF5F00
hi Question term=standout ctermfg=2 gui=bold guifg=#7A9A6A
hi StatusLine term=bold,reverse cterm=bold,reverse gui=bold,reverse
hi StatusLineNC term=reverse cterm=reverse gui=reverse
hi VertSplit term=reverse cterm=reverse gui=reverse
hi Title term=bold cterm=bold gui=bold
hi Visual term=reverse cterm=NONE ctermfg=NONE ctermbg=237 gui=NONE guifg=NONE guibg=#3A3A3A
hi WarningMsg term=standout ctermfg=1 guifg=#B86A6A
hi WildMenu term=reverse cterm=NONE ctermfg=NONE ctermbg=238 gui=NONE guifg=NONE guibg=#444444
hi Folded term=reverse cterm=NONE ctermfg=243 ctermbg=233 gui=NONE guifg=#767676 guibg=#141414
hi FoldColumn term=reverse cterm=NONE ctermfg=243 ctermbg=NONE gui=NONE guifg=#767676 guibg=NONE
hi DiffAdd term=reverse cterm=NONE ctermfg=108 ctermbg=235 gui=NONE guifg=NONE guibg=#13241B
hi DiffChange term=reverse cterm=NONE ctermfg=NONE ctermbg=234 gui=NONE guifg=NONE guibg=#1C1E22
hi DiffDelete term=reverse cterm=NONE ctermfg=138 ctermbg=235 gui=NONE guifg=#A06A76 guibg=#2D171C
hi DiffText term=reverse cterm=NONE ctermfg=255 ctermbg=237 gui=NONE guifg=#F1F1F1 guibg=#2A313B
hi SignColumn term=NONE cterm=NONE ctermfg=243 ctermbg=NONE gui=NONE guifg=#767676 guibg=NONE
hi Conceal ctermfg=7 ctermbg=242 guifg=#C8C8C8 guibg=#6C6C6C
hi SpellBad term=reverse cterm=underline ctermfg=9 gui=undercurl guisp=#B86A6A
hi SpellCap term=reverse cterm=underline gui=undercurl guisp=#C8C8C8
hi SpellRare term=reverse cterm=underline gui=undercurl guisp=#C8C8C8
hi SpellLocal term=underline cterm=underline gui=undercurl guisp=#C8C8C8
hi Pmenu term=reverse cterm=NONE ctermfg=NONE ctermbg=234 gui=NONE guifg=NONE guibg=#1C1C1C
hi PmenuSel term=reverse cterm=NONE ctermfg=NONE ctermbg=238 gui=NONE guifg=NONE guibg=#444444
hi PmenuSbar term=reverse cterm=NONE ctermfg=NONE ctermbg=233 gui=NONE guifg=NONE guibg=#141414
hi PmenuThumb term=reverse cterm=NONE ctermfg=NONE ctermbg=240 gui=NONE guifg=NONE guibg=#545454
hi PmenuShadow ctermfg=242 ctermbg=0 guifg=#6C6C6C guibg=Black
hi TabLine term=underline cterm=underline ctermfg=0 ctermbg=7 gui=underline guifg=Black guibg=#C8C8C8
hi TabLineSel term=bold cterm=bold gui=bold
hi TabLineFill term=reverse cterm=reverse gui=reverse
hi CursorColumn term=reverse cterm=NONE ctermbg=235 gui=NONE guibg=#262626
hi CursorLine term=NONE cterm=NONE ctermbg=235 gui=NONE guibg=#262626
hi ColorColumn term=reverse cterm=NONE ctermbg=236 gui=NONE guibg=#303030
hi StatusLineTerm term=bold,reverse cterm=bold,reverse gui=bold,reverse
hi StatusLineTermNC term=reverse cterm=reverse gui=reverse
hi Added term=reverse cterm=NONE ctermfg=108 ctermbg=NONE gui=NONE guifg=#82B094 guibg=NONE
hi MatchParen term=reverse cterm=NONE ctermfg=231 ctermbg=240 gui=NONE guifg=#FFFFFF guibg=#545454
hi ToolbarLine term=underline ctermbg=7 guibg=#C8C8C8
hi ToolbarButton cterm=bold ctermfg=0 ctermbg=248 gui=bold guifg=Black guibg=#C8C8C8
hi Comment term=bold ctermfg=4 guifg=#6A8FB0
hi Constant ctermfg=1 guifg=#B86A6A
hi Special ctermfg=NONE guifg=NONE
hi Identifier ctermfg=NONE guifg=NONE
hi Statement ctermfg=130 gui=bold guifg=#AF5F00
hi PreProc ctermfg=130 guifg=#AF5F00
hi Type ctermfg=2 gui=bold guifg=#7A9A6A
hi Underlined cterm=underline ctermfg=NONE gui=underline guifg=NONE
hi Ignore ctermfg=15 guifg=bg
hi Changed term=reverse cterm=NONE ctermfg=245 ctermbg=NONE gui=NONE guifg=#8C96A3 guibg=NONE
hi Removed term=reverse cterm=NONE ctermfg=174 ctermbg=NONE gui=NONE guifg=#C97F8C guibg=NONE
hi Error term=reverse cterm=NONE ctermfg=174 ctermbg=52 gui=NONE guifg=#C97F8C guibg=#2D171C
hi Todo term=NONE cterm=NONE ctermfg=179 ctermbg=NONE gui=NONE guifg=#CFA66B guibg=NONE
hi Bold term=bold cterm=bold gui=bold
hi Italic term=italic cterm=italic gui=italic
hi BoldItalic term=bold,italic cterm=bold,italic gui=bold,italic
hi! link EndOfBuffer NonText
hi! link CursorLineSign SignColumn
hi! link CursorLineFold FoldColumn
hi! link VertSplitNC VertSplit
hi! link PmenuMatch Pmenu
hi! link PmenuMatchSel PmenuSel
hi! link PmenuKind Pmenu
hi! link PmenuKindSel PmenuSel
hi! link PmenuExtra Pmenu
hi! link PmenuExtraSel PmenuSel
hi! link PmenuBorder Pmenu
hi! link Popup Pmenu
hi! link PopupBorder Pmenu
hi! link PopupTitle Pmenu
hi QuickFixLine term=reverse cterm=NONE ctermfg=NONE ctermbg=235 gui=NONE guifg=NONE guibg=#262626
hi qfFileName ctermfg=110 guifg=#78aae2
hi qfLineNr ctermfg=243 guifg=#767676
hi! link TabPanel TabLine
hi! link TabPanelSel TabLineSel
hi! link TabPanelFill TabLineFill
hi! link PreInsert Added
hi! link PopupSelected PmenuSel
hi! link MessageWindow WarningMsg
hi! link PopupNotification WarningMsg
hi! link String Constant
hi! link Character Constant
hi! link Number Constant
hi! link Boolean Constant
hi! link Regexp Constant
hi! link Float Number
hi! link Function Identifier
hi! link Conditional Statement
hi! link Repeat Statement
hi! link Label Statement
hi! link Operator Statement
hi! link Keyword Statement
hi! link Exception Statement
hi! link Include PreProc
hi! link Define PreProc
hi! link Macro PreProc
hi! link PreCondit PreProc
hi! link StorageClass Type
hi! link Structure Type
hi! link Typedef Type
hi! link Tag Special
hi! link SpecialChar Special
hi! link Delimiter Special
hi! link SpecialComment Comment
hi! link Debug Special

hi DiffTextAdd term=reverse cterm=NONE ctermfg=151 ctermbg=237 gui=NONE guifg=#F1F1F1 guibg=#1F3A2B
hi! link diffAdded Added
hi! link diffChanged Changed
hi! link diffRemoved Removed

" Gitsigns and GitGutter: line, sign column and line number
hi GitSignsAdd cterm=NONE ctermfg=108 ctermbg=235 gui=NONE guifg=#82B094 guibg=#13241B
hi GitSignsAddNr cterm=NONE ctermfg=108 ctermbg=235 gui=NONE guifg=#82B094 guibg=#13241B
hi GitGutterAdd cterm=NONE ctermfg=108 ctermbg=235 gui=NONE guifg=#82B094 guibg=#13241B
hi GitGutterAddLineNr cterm=NONE ctermfg=108 ctermbg=235 gui=NONE guifg=#82B094 guibg=#13241B
hi GitSignsAddLn cterm=NONE ctermbg=235 gui=NONE guibg=#13241B
hi! link GitGutterAddLine DiffAdd
hi GitSignsChange cterm=NONE ctermfg=245 ctermbg=234 gui=NONE guifg=#8C96A3 guibg=#1C1E22
hi GitSignsChangeNr cterm=NONE ctermfg=245 ctermbg=234 gui=NONE guifg=#8C96A3 guibg=#1C1E22
hi GitGutterChange cterm=NONE ctermfg=245 ctermbg=234 gui=NONE guifg=#8C96A3 guibg=#1C1E22
hi GitGutterChangeLineNr cterm=NONE ctermfg=245 ctermbg=234 gui=NONE guifg=#8C96A3 guibg=#1C1E22
hi GitSignsChangeLn cterm=NONE ctermbg=234 gui=NONE guibg=#1C1E22
hi! link GitGutterChangeLine DiffChange
hi GitSignsDelete cterm=NONE ctermfg=174 ctermbg=235 gui=NONE guifg=#C97F8C guibg=#2D171C
hi GitSignsDeleteNr cterm=NONE ctermfg=174 ctermbg=235 gui=NONE guifg=#C97F8C guibg=#2D171C
hi GitGutterDelete cterm=NONE ctermfg=174 ctermbg=235 gui=NONE guifg=#C97F8C guibg=#2D171C
hi GitGutterDeleteLineNr cterm=NONE ctermfg=174 ctermbg=235 gui=NONE guifg=#C97F8C guibg=#2D171C
hi GitSignsDeleteLn cterm=NONE ctermbg=235 gui=NONE guibg=#2D171C
hi! link GitGutterDeleteLine DiffDelete
hi! link LineNrAbove LineNr
hi! link LineNrBelow LineNr

" Diagnostics
hi DiagnosticError term=reverse cterm=NONE ctermfg=174 ctermbg=NONE gui=NONE guifg=#C97F8C guibg=NONE
hi DiagnosticVirtualTextError term=reverse cterm=NONE ctermfg=174 ctermbg=233 gui=NONE guifg=#C97F8C guibg=#1A1114
hi DiagnosticUnderlineError cterm=underline gui=underline guisp=#C97F8C
hi DiagnosticWarn term=reverse cterm=NONE ctermfg=179 ctermbg=NONE gui=NONE guifg=#CFA66B guibg=NONE
hi DiagnosticVirtualTextWarn term=reverse cterm=NONE ctermfg=179 ctermbg=233 gui=NONE guifg=#CFA66B guibg=#17130E
hi DiagnosticUnderlineWarn cterm=underline gui=underline guisp=#CFA66B
hi DiagnosticInfo term=reverse cterm=NONE ctermfg=245 ctermbg=NONE gui=NONE guifg=#8C96A3 guibg=NONE
hi DiagnosticVirtualTextInfo term=reverse cterm=NONE ctermfg=245 ctermbg=233 gui=NONE guifg=#8C96A3 guibg=#121315
hi DiagnosticUnderlineInfo cterm=underline gui=underline guisp=#8C96A3
hi DiagnosticHint term=reverse cterm=NONE ctermfg=245 ctermbg=NONE gui=NONE guifg=#8C96A3 guibg=NONE
hi DiagnosticVirtualTextHint term=reverse cterm=NONE ctermfg=245 ctermbg=233 gui=NONE guifg=#8C96A3 guibg=#121315
hi DiagnosticUnderlineHint cterm=underline gui=underline guisp=#8C96A3
hi DiagnosticOk term=reverse cterm=NONE ctermfg=108 ctermbg=NONE gui=NONE guifg=#82B094 guibg=NONE
hi DiagnosticVirtualTextOk term=reverse cterm=NONE ctermfg=108 ctermbg=233 gui=NONE guifg=#82B094 guibg=#0F1512
hi DiagnosticUnderlineOk cterm=underline gui=underline guisp=#82B094

if has('nvim')
lua << EOF
for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
  if not hl.link and ((hl.fg and not hl.ctermfg) or (hl.bg and not hl.ctermbg)) then
    if not hl.ctermfg then hl.fg = nil end
    if not hl.ctermbg then hl.bg = nil end
    hl.default = nil
    vim.api.nvim_set_hl(0, name, hl)
  end
end
for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
  if not hl.link and (hl.bold or (hl.cterm and hl.cterm.bold)) then
    hl.bold = nil
    if hl.cterm then hl.cterm.bold = nil end
    hl.default = nil
    vim.api.nvim_set_hl(0, name, hl)
  end
end
EOF
endif

" Highlight the whole marker, colon included: "TODO:", "FIXME:", etc.
function! s:MatchTodo() abort
  if get(g:, 'colors_name', '') ==# 'plain'
    if !exists('w:plain_todo')
      let w:plain_todo = matchadd('Todo', '\C\<\%(TODO\|FIXME\|XXX\|HACK\|NOTE\|BUG\):', -1)
    endif
  elseif exists('w:plain_todo')
    silent! call matchdelete(w:plain_todo)
    unlet w:plain_todo
  endif
endfunction

augroup plain_todo
  autocmd!
  autocmd VimEnter,WinEnter,BufWinEnter,ColorScheme * call s:MatchTodo()
augroup END

call s:MatchTodo()
