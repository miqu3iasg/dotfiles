" vim/.vimrc

syntax on

if executable("rg")
	set grepprg=rg\ --vimgrep\ --smart-case
endif

set ruler
set ai
set ignorecase
set smartcase
set wildignorecase
set wildignore+=*/.git/*,*/node_modules/*,*/target/*,*/dist/*
set path+=**
set clipboard=unnamedplus
set iskeyword+=-
set tabstop=4
set shiftwidth=4
set softtabstop=4
set number
set hlsearch
set relativenumber
set signcolumn=no

highlight Comment ctermfg=green

nnoremap ; :
xnoremap ; :
nnoremap : ;
xnoremap : ;
