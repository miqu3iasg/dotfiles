" vim/.vimrc
"
" Editor options, autocmds, user commands and keymaps ported from the Neovim
" config (dotfiles/nvim), reduced to Vim built-ins only. No plugins, no Lua.
"
" The nvim config is left untouched; this file only reimplements what can be
" done with plain Vimscript.

" ---------------------------------------------------------------------------
" Leader keys (must exist before any <leader> mapping)
" ---------------------------------------------------------------------------
let mapleader = " "
let maplocalleader = ","

" ---------------------------------------------------------------------------
" Options (portable subset of lua/config/options.lua)
" ---------------------------------------------------------------------------
" Use ripgrep for :grep when available.
if executable("rg")
	set grepprg=rg\ --vimgrep\ --smart-case
endif

set hidden
set history=10000
set showtabline=0
set switchbuf=uselast
set noshowcmd
set mouse=
set nowrap
set nostartofline
set nolist
set listchars=tab:¬·,trail:•,nbsp:·,space:·
set diffopt+=algorithm:histogram
set diffopt+=indent-heuristic
set ignorecase
set smartcase
set wildignorecase
set wildignore+=*/.git/*,*/node_modules/*,*/target/*,*/dist/*
set completeopt=menuone,noselect,menu
set path+=**
set wildmenu
set wildmode=full
set pumheight=15

set backspace=indent,eol,start
set belloff=all
set matchpairs+=<:>
set nrformats-=octal
set isfname+=@-@
set formatoptions-=o
set clipboard=unnamedplus
set virtualedit=block
set iskeyword+=-
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4

set splitright
set splitbelow
set laststatus=2

set nonumber
set norelativenumber
set scrolloff=4
set sidescrolloff=5
set cmdheight=1
set signcolumn=no
set termguicolors
set notitle
set titlestring=%t
set background=dark
set display+=lastline
set more

set shortmess+=aIWsF
set shortmess-=S

set foldmethod=manual
set foldlevel=99
set foldopen-=hor

" Persistent undo (no swap/backup files needed).
set noswapfile
set nobackup
if !isdirectory(expand('~/.vim/undo'))
	call mkdir(expand('~/.vim/undo'), 'p')
endif
set undodir=~/.vim/undo
set undofile
set undolevels=10000

set sessionoptions=buffers,curdir,tabpages,winsize,help,globals,skiprtp,folds,terminal

if has('gui_running')
	set guicursor=a:block
endif

" Syntax highlighting and filetype plugins.
syntax on
filetype plugin indent on

" ---------------------------------------------------------------------------
" netrw (built-in file explorer, replaces canola/oil from the nvim config)
" ---------------------------------------------------------------------------
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_winsize = 25
let g:netrw_keepdir = 0
let g:netrw_hide = 0

" Open the built-in explorer (netrw) on a directory, mirroring the oil
" shortcuts from the nvim config.
nnoremap <leader>e :Explore %:p:h<CR>
nnoremap <leader>zn :Explore ~/dotfiles/nvim<CR>
nnoremap <leader>zz :Explore ~/dotfiles/zsh<CR>
nnoremap <leader>zw :Explore ~/dev/repos<CR>
nnoremap <leader>zd :Explore ~/dotfiles<CR>
nnoremap <leader>zb :Explore ~/dotfiles/scripts<CR>

" Open the parent directory of the current file in netrw (mirrors the
" `go` -> Oil mapping from the nvim config).
nnoremap go :Explore %:p:h<CR>

" ---------------------------------------------------------------------------
" Filetype detection that Vim's runtime misses (lua/config/filetypes.lua)
" ---------------------------------------------------------------------------
augroup cg_filetype
	autocmd!
	autocmd BufNewFile,BufRead .env,*.env.* setfiletype dosini
augroup END

" ---------------------------------------------------------------------------
" Autocmds (portable subset of lua/config/autocmds.lua)
" ---------------------------------------------------------------------------

" Keep splits evenly sized after resizing the terminal.
augroup cg_vim_resized
	autocmd!
	autocmd VimResized * wincmd =
augroup END

" Highlight matches when starting a search.
augroup cg_search_highlight
	autocmd!
	autocmd CmdlineEnter /,? set hlsearch
augroup END

" Open the quickfix window when a command filled the list.
augroup cg_quickfix_open
	autocmd!
	autocmd QuickFixCmdPost [^l]* if !empty(getqflist()) | copen | endif
augroup END

" Do not continue comments on new lines.
augroup cg_no_auto_comment
	autocmd!
	autocmd FileType * if &filetype !=# 'java' | setlocal formatoptions-=c formatoptions-=r formatoptions-=o | endif
augroup END

" Create missing parent directories on save.
augroup cg_create_dirs
	autocmd!
	autocmd BufWritePre * if expand('<afile>') !~# '^\w\+://' | let dir = expand('<afile>:p:h') | if !isdirectory(dir) | call mkdir(dir, 'p') | endif | endif
augroup END

" Jump to the last cursor position when opening a file.
augroup cg_last_cursor_pos
	autocmd!
	autocmd BufReadPost * if line("'\"") >= 1 && line("'\"") < line("$") | execute "normal! g`\"" | endif
augroup END

" Strip trailing whitespace on save (skip special buffers).
augroup cg_whitespace
	autocmd!
	autocmd BufWritePre * if &modifiable && &buftype ==# '' | let view = winsaveview() | keepjumps keeppatterns silent! %s/\s\+$//e | call winrestview(view) | endif
augroup END

" ---------------------------------------------------------------------------
" User commands (portable subset of lua/config/commands.lua)
" ---------------------------------------------------------------------------
command! Setwd cd %:p:h

" ---------------------------------------------------------------------------
" Keymaps (built-ins only; plugin-dependent mappings are left out)
" ---------------------------------------------------------------------------

" --- Window navigation -----------------------------------------------------
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

nnoremap <leader>mh <C-w>H
nnoremap <leader>mj <C-w>J
nnoremap <leader>mk <C-w>K
nnoremap <leader>ml <C-w>L

nnoremap <leader>mx <C-w>x
nnoremap <leader>mr <C-w>r

nnoremap <leader>sv :vsplit<CR>
nnoremap <leader>sh :split<CR>
nnoremap <leader>se <C-w>=
nnoremap <leader>sc :close<CR>
nnoremap <leader>so :only<CR>

nnoremap + :resize +5<CR>
nnoremap _ :resize -5<CR>
nnoremap = :vertical resize +5<CR>
nnoremap - :vertical resize -5<CR>

" --- Command mode ----------------------------------------------------------
nnoremap ; :
xnoremap ; :
onoremap ; :
nnoremap : ;
xnoremap : ;
onoremap : ;

cnoremap <C-a> <Home>
cnoremap <C-e> <End>
cnoremap <C-b> <Left>
cnoremap <C-f> <Right>
cnoremap <C-h> <S-Left>
cnoremap <C-l> <S-Right>
cnoremap <C-o> <C-f>

" --- Search ----------------------------------------------------------------
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
nnoremap <C-f> <C-f>zz
nnoremap <C-b> <C-b>zz

nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap * *zzzv
nnoremap # #zzzv
nnoremap g* g*zzzv
nnoremap g# g#zzzv

nnoremap } }zz
nnoremap { {zz

vnoremap * y/\V<C-r>=escape(@", '/\')<CR><CR>
vnoremap # y?\V<C-r>=escape(@", '/\')<CR><CR>

nnoremap <Esc> :nohlsearch<CR>

nnoremap <leader>ff :find 
nnoremap <leader>fb :ls<CR>:buffer 
nnoremap <leader>sn :edit ~/dotfiles/nvim/**/
nnoremap <leader>ss :edit ~/dev/repos/studies/**/

" --- Quickfix --------------------------------------------------------------
nnoremap <leader>q :<C-u>execute(getqflist({ 'winid': 0 }).winid == 0 ? 'copen' : 'cclose')<CR>
nnoremap ]q :cnext<CR>zz
nnoremap [q :cprev<CR>zz
nnoremap ]Q :clast<CR>
nnoremap [Q :cfirst<CR>
nnoremap <leader>s[ :colder<CR>
nnoremap <leader>s] :cnewer<CR>

nnoremap ]l :lnext<CR>zz
nnoremap [l :lprev<CR>zz
nnoremap ]L :llast<CR>
nnoremap [L :lfirst<CR>

" --- Editing ---------------------------------------------------------------
nnoremap ZK :move .-2<CR>==
nnoremap ZJ :move .+1<CR>==

xnoremap K :<C-u>normal! <Esc><CR>:<C-u>'<,'>move '<-2<CR>gv=gv
xnoremap J :<C-u>normal! <Esc><CR>:<C-u>'<,'>move '>+1<CR>gv=gv

nnoremap zk :t .-1<CR>
nnoremap zj :t .<CR>
xnoremap zk :t '<-1<CR>gv
xnoremap zj :t '>+0<CR>gv

xnoremap < <gv
xnoremap > >gv

nnoremap <leader>= :keepjumps normal! gg=G<CR>
xnoremap <leader>= :<C-u>normal! gv=gv<CR>

nnoremap J mzJ`z
nnoremap S "_cc
nnoremap C "_C
nnoremap c "_c
xnoremap c "_c
nnoremap x "_x
nnoremap X "_X
xnoremap x "_x

xnoremap p P
xnoremap <leader>p p

nnoremap U <C-r>

nnoremap <leader>cw :%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>

nnoremap <leader>cn *``"_cgn
xnoremap <leader>cn y/\V<C-r>=escape(@", '/\')<CR><CR>N"_cgn

nnoremap <expr> <BS> &spell ? "mz[s1z=`z" : "\<BS>"

" --- Insert mode -----------------------------------------------------------
inoremap <C-a> <Home>
inoremap <C-f> <Right>
inoremap <C-b> <Left>
inoremap <C-c> <C-o>zz
inoremap <C-d> <Del>
inoremap <C-u> <C-g>u<C-u>
inoremap <C-w> <C-g>u<C-w>
inoremap <expr> <C-e> pumvisible() ? "\<C-e>" : "<End>"
inoremap <expr> <C-k> col(".") > strlen(getline(".")) ? "<Del>" : "\<C-g>u<C-o>D"

" --- Date / time / filename / UUID insertion -------------------------------
noremap! <C-r><C-n> <C-r>=strftime('%F')<CR>
noremap! <C-r><C-b> <C-r>=strftime('%d/%m/%Y')<CR>
noremap! <C-r><C-t> <C-r>=strftime('%H:%M')<CR>
noremap! <C-r><C-d> <C-r>=strftime('%Y-%m-%dT%H:%M')<CR>
noremap! <C-r><C-c> <C-r>=strftime('%Y%m%d%H%M')<CR>
noremap! <C-r><C-e> <C-r>=expand('%:t:r')<CR>
noremap! <C-r><C-f> <C-r>=expand('%:t')<CR>
noremap! <C-r><C-u> <C-r>=trim(system('uuidgen'))<CR>

" --- Buffers ---------------------------------------------------------------
nnoremap <leader>bn :enew<CR>
nnoremap <leader>bw :write ++p<CR>
nnoremap <leader>bs :noautocmd write<CR>

nnoremap ]b :bnext<CR>
nnoremap [b :bprevious<CR>
nnoremap <leader><Space> <C-^>

" --- Terminal --------------------------------------------------------------
nnoremap <leader>tv :rightbelow vsplit | terminal<CR>
nnoremap <leader>th :botright 15split | terminal<CR>
nnoremap <leader>tt :tabnew | terminal<CR>

tnoremap <C-c> <C-\><C-n>
tnoremap <C-d> <C-\><C-n>:close<CR>

tnoremap <C-h> <C-\><C-n><C-w>h
tnoremap <C-j> <C-\><C-n><C-w>j
tnoremap <C-k> <C-\><C-n><C-w>k
tnoremap <C-l> <C-\><C-n><C-w>l

" --- Marks -----------------------------------------------------------------
nnoremap m m
noremap gm `
noremap gM '

nnoremap dm :<C-u>execute 'delmarks ' . nr2char(getchar())<CR>
nnoremap <leader>dm :silent! delmarks!<CR>

" --- Misc ------------------------------------------------------------------
nnoremap <leader>vw :setlocal wrap!<CR>
nnoremap <leader>vl :setlocal list!<CR>
nnoremap <leader>vs :setlocal spell!<CR>
nnoremap <leader>vc :setlocal cursorline!<CR>

nnoremap <leader>vm :<C-u>let &colorcolumn = &colorcolumn !=# '' ? '' : (&textwidth > 0 ? '+1' : '80')<CR>

nnoremap <leader>vn :<C-u>setlocal number!<CR>:<C-u>let &relativenumber = &number<CR>

nnoremap <leader>zi :e ~/dotfiles/i3/config<CR>
nnoremap <leader>zt :e ~/dotfiles/tmux/tmux.conf<CR>
nnoremap <leader>zk :e ~/dotfiles/kitty/kitty.conf<CR>

nnoremap ZZ :x<CR>
nnoremap ZQ :<C-u>q<CR>
nnoremap ZX :w<CR>

nnoremap <leader>rs :source %<CR>
nnoremap <leader>ru :update<CR>:source %<CR>
