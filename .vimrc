set nocompatible
set encoding=utf-8
set number
set relativenumber
set cursorline
set showcmd
set wildmenu
set hidden
set history=200
set updatetime=300
set timeoutlen=500
set backspace=indent,eol,start
set tabstop=4
set softtabstop=4
set shiftwidth=4
set expandtab
set autoindent
set smartindent
set breakindent
set linebreak
set wrap
set scrolloff=5
set sidescrolloff=5
set splitbelow
set splitright
set ignorecase
set smartcase
set incsearch
set hlsearch
set noerrorbells
set visualbell
set t_vb=
set laststatus=2
set ruler
set colorcolumn=100
set list
set listchars=tab:>-,trail:.,extends:>,precedes:<
set undofile
set undodir=~/.vim/undo//
set backupdir=~/.vim/backup//
set directory=~/.vim/swap//
set fileformats=unix,dos
set nobackup
set nowritebackup
set signcolumn=yes
set mouse=a
set clipboard=unnamedplus
set completeopt=menuone,noinsert,noselect
set shortmess+=c
set formatoptions-=cro
set iskeyword+=-
let mapleader = ','
nnoremap <leader>w :write<CR>
nnoremap <leader>q :quit<CR>
nnoremap <leader>h :nohlsearch<CR>
nnoremap <leader>n :set number! relativenumber!<CR>
nnoremap <leader>f :set list!<CR>
function! StripTrailingWhitespace() abort
  let l:save = winsaveview()
  keeppatterns %s/\s\+$//e
  call winrestview(l:save)
endfunction
autocmd BufWritePre * call StripTrailingWhitespace()
autocmd FileType yaml setlocal tabstop=2 softtabstop=2 shiftwidth=2 expandtab
autocmd FileType json setlocal tabstop=2 softtabstop=2 shiftwidth=2 expandtab
autocmd FileType sh setlocal tabstop=4 softtabstop=4 shiftwidth=4 expandtab
if has('termguicolors')
  set termguicolors
endif
syntax enable
filetype plugin indent on
