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
if !has("gui_running") | set notermguicolors | endif
hi Normal ctermfg=NONE ctermbg=NONE guifg=NONE guibg=NONE
hi Normal ctermfg=NONE ctermbg=NONE guifg=NONE guibg=NONE
hi SpecialKey ctermfg=4 guifg=Blue
hi NonText term=bold ctermfg=12 gui=bold guifg=Blue
hi Directory term=bold ctermfg=4 guifg=Blue
hi ErrorMsg term=standout ctermfg=15 ctermbg=1 guifg=White guibg=Red
hi IncSearch term=bold,underline,reverse cterm=reverse gui=reverse
hi Search term=reverse ctermfg=0 ctermbg=11 guifg=Black guibg=Yellow
hi MoreMsg term=bold ctermfg=2 gui=bold guifg=SeaGreen
hi ModeMsg term=bold cterm=bold gui=bold
hi LineNr ctermfg=130 guifg=Brown
hi CursorLineNr term=bold cterm=bold ctermfg=130 gui=bold guifg=Brown
hi Question term=standout ctermfg=2 gui=bold guifg=SeaGreen
hi StatusLine term=bold,reverse cterm=bold,reverse gui=bold,reverse
hi StatusLineNC term=reverse cterm=reverse gui=reverse
hi VertSplit term=reverse cterm=reverse gui=reverse
hi Title term=bold cterm=bold gui=bold
hi Visual ctermfg=0 ctermbg=248 guifg=Black guibg=LightGrey
hi WarningMsg term=standout ctermfg=1 guifg=Red
hi WildMenu term=underline ctermfg=0 ctermbg=11 guifg=Black guibg=Yellow
hi Folded term=standout ctermfg=0 ctermbg=248 guifg=Black guibg=LightGrey
hi FoldColumn ctermfg=0 ctermbg=NONE guifg=bg
hi DiffAdd term=bold ctermfg=0 ctermbg=248 guifg=Black guibg=LightGrey
hi DiffChange term=bold ctermfg=0 ctermbg=7 guifg=Black guibg=Grey
hi DiffDelete term=bold ctermfg=0 ctermbg=9 gui=bold guifg=Black guibg=Red
hi DiffText term=reverse cterm=bold ctermfg=0 ctermbg=11 gui=bold guifg=Black guibg=Yellow
hi SignColumn ctermfg=0 ctermbg=NONE guifg=bg
hi Conceal ctermfg=7 ctermbg=242 guifg=LightGrey guibg=DarkGrey
hi SpellBad term=reverse cterm=underline ctermfg=9 gui=undercurl guisp=Red
hi SpellCap term=reverse cterm=underline gui=undercurl guisp=LightGrey
hi SpellRare term=reverse cterm=underline gui=undercurl guisp=LightGrey
hi SpellLocal term=underline cterm=underline gui=undercurl guisp=LightGrey
hi Pmenu term=reverse ctermfg=0 ctermbg=7 guifg=Black guibg=Grey
hi PmenuSel term=underline ctermfg=0 ctermbg=248 guifg=Black guibg=LightGrey
hi PmenuSbar ctermbg=242 guibg=DarkGrey
hi PmenuThumb term=reverse ctermbg=248 guibg=LightGrey
hi PmenuShadow ctermfg=242 ctermbg=0 guifg=DarkGrey guibg=Black
hi TabLine term=underline cterm=underline ctermfg=0 ctermbg=7 gui=underline guifg=Black guibg=LightGrey
hi TabLineSel term=bold cterm=bold gui=bold
hi TabLineFill term=reverse cterm=reverse gui=reverse
hi CursorColumn term=reverse cterm=NONE ctermbg=235 gui=NONE guibg=#262626
hi CursorLine term=NONE cterm=NONE ctermbg=235 gui=NONE guibg=#262626
hi ColorColumn term=reverse cterm=NONE ctermbg=236 gui=NONE guibg=#303030
hi StatusLineTerm term=bold,reverse cterm=bold,reverse gui=bold,reverse
hi StatusLineTermNC term=reverse cterm=reverse gui=reverse
hi Added ctermfg=2 guifg=SeaGreen
hi MatchParen term=reverse cterm=bold ctermfg=0 ctermbg=248 gui=bold guifg=Black guibg=LightGrey
hi ToolbarLine term=underline ctermbg=7 guibg=LightGrey
hi ToolbarButton cterm=bold ctermfg=0 ctermbg=248 gui=bold guifg=Black guibg=LightGrey
hi Comment term=bold ctermfg=4 guifg=Blue
hi Constant ctermfg=1 guifg=Magenta
hi Special ctermfg=NONE guifg=NONE
hi Identifier ctermfg=NONE guifg=NONE
hi Statement ctermfg=130 gui=bold guifg=Brown
hi PreProc ctermfg=130 guifg=Brown
hi Type ctermfg=2 gui=bold guifg=SeaGreen
hi Underlined cterm=underline ctermfg=NONE gui=underline guifg=NONE
hi Ignore ctermfg=15 guifg=bg
hi Changed ctermfg=7 guifg=Grey
hi Removed ctermfg=9 guifg=Red
hi Error term=reverse ctermfg=15 ctermbg=9 guifg=White guibg=Red
hi Todo term=bold cterm=bold ctermfg=11 ctermbg=NONE gui=bold guifg=Yellow guibg=NONE
hi Bold term=bold cterm=bold gui=bold
hi Italic term=italic cterm=italic gui=italic
hi BoldItalic term=bold,italic cterm=bold,italic gui=bold,italic
hi! link EndOfBuffer NonText
hi! link CurSearch Search
hi! link CursorLineSign SignColumn
hi! link CursorLineFold FoldColumn
hi! link VertSplitNC VertSplit
hi! link DiffTextAdd DiffText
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
hi! link QuickFixLine Search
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

" Remove o negrito de todos os grupos
lua << EOF
for name, hl in pairs(vim.api.nvim_get_hl(0, {})) do
  if not hl.link and (hl.bold or (hl.cterm and hl.cterm.bold)) then
    hl.bold = nil
    if hl.cterm then hl.cterm.bold = nil end
    hl.default = nil
    vim.api.nvim_set_hl(0, name, hl)
  end
end
EOF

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
