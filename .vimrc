" Minimal vimrc: line numbers, sane indentation, quick search.
set nocompatible
set encoding=utf-8
set history=200
set undolevels=500

set number
set relativenumber
set ruler
set showcmd
set wildmenu
set scrolloff=4
set backspace=indent,eol,start

set tabstop=2
set shiftwidth=2
set softtabstop=2
set expandtab
set autoindent
set smartindent
set breakindent
set linebreak
set wrap
set list
set listchars=tab:>-,trail:-,extends:>,precedes:<

set ignorecase
set smartcase
set incsearch
set hlsearch
set noerrorbells
set visualbell

set backup
set swapfile
set backupdir=~/.vim/backup//
set directory=~/.vim/swap//
set undodir=~/.vim/undo//
silent! call mkdir(expand('~/.vim/backup'), 'p')
silent! call mkdir(expand('~/.vim/swap'), 'p')
silent! call mkdir(expand('~/.vim/undo'), 'p')

let mapleader = ','
nnoremap <leader>w :write<CR>
nnoremap <leader>q :quit<CR>
nnoremap <leader>h :nohlsearch<CR>

function! StripTrailingWhitespace() abort
  let l:view = winsaveview()
  keeppatterns %s/\s\+$//e
  call winrestview(l:view)
endfunction

augroup vim_basics
  autocmd!
  autocmd BufWritePre * call StripTrailingWhitespace()
  autocmd FileType python setlocal tabstop=4 shiftwidth=4 softtabstop=4 expandtab
  autocmd FileType go setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=4
  autocmd FileType yaml,json,html,css,javascript,typescript setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab
augroup END

syntax enable
filetype plugin indent on
