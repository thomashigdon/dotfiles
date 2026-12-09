set nocompatible              " be iMproved, required
let mapleader = ","

" Plugins load only if vim-plug is installed:
"   curl -fLo ~/.vim/autoload/plug.vim --create-dirs https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
" then run :PlugInstall.
let s:have_plug = filereadable(expand('~/.vim/autoload/plug.vim'))
if s:have_plug
  call plug#begin('~/.vim/plugged')
  Plug 'altercation/vim-colors-solarized'
  Plug 'scrooloose/nerdtree'
  Plug 'vim-airline/vim-airline'
  Plug 'vim-airline/vim-airline-themes'
  Plug 'tpope/vim-obsession'
  Plug 'kana/vim-altr'
  Plug 'dense-analysis/ale'
  Plug 'christoomey/vim-tmux-navigator'
  Plug 'tpope/vim-fugitive'
  Plug 'junegunn/fzf'
  Plug 'junegunn/fzf.vim', { 'do': { -> fzf#install() } }
  Plug 'elzr/vim-json'
  Plug 'tpope/vim-jdaddy'
  Plug 'yssl/QFEnter'
  call plug#end()
endif

nmap <leader>n :NERDTreeToggle<CR>
nmap <leader>m :NERDTreeFind<CR>
let g:vim_json_syntax_conceal = 0

au FileType python setl shiftwidth=4 tabstop=4
  " tab stuff (tabs are spaces, tabs are two spaces)
  set ts=2
  set expandtab
  set shiftwidth=2
  set autoindent

" Highlight search patterns
set hlsearch
set incsearch
set showmatch

" Folding stuff
set foldmethod=indent
set nofoldenable
set foldlevel=1

" Insert enter when enter is pressed in command mode
map <S-Enter> O<ESC>
map <Enter> o<ESC>

set scroll=4

" Sensible backspace behavior in insert mode
set bs=2

set nocp

" Set windows to not automatically equalize when opening a new one
set noequalalways

" Set working directory to the current buffer
"autocmd BufEnter * lcd %:p:h
"set autochdir

autocmd ColorScheme * highlight ExtraWhitespace ctermbg=red guibg=red

syntax enable
filetype off
filetype plugin indent on
set nocompatible

"set t_Co=256
"set background=dark
"let g:solarized_degrade=1
"let g:solarized_termcolors=16
let g:solarized_termtrans = 1
"let g:solarized_contrast="high"
let g:solarized_termcolors=16 " color depth
let g:solarized_termtrans=0 " 1|0 background transparent
let g:solarized_bold=1 " 1|0 show bold fonts
let g:solarized_italic=1 " 1|0 show italic fonts
let g:solarized_underline=1 " 1|0 show underlines
let g:solarized_contrast="high" " normal|high|low contrast
let g:solarized_visibility="normal " " normal|high|low effect on whitespace characters
set background=dark

autocmd Syntax * syn match ExtraWhitespace /\s\+$/

set shellslash
set grepprg=grep\ -nH\ $*

" ignores case unless a capital letter is used in the pattern
set ignorecase
set scs

" Vim will search for the file named 'tags', starting with the
" current directory and then going to the parent directory and then
" recursively to the directory one level above, till it either
" locates the 'tags' file or reaches the root '/' directory.
set tags=tags;/

" mouse scroll wheel stuff (works in screen, yay)
set mouse=a
if ! has('nvim-0.1.5')
  silent! set ttymouse=xterm2
endif
:map <M-Esc>[62~ <MouseDown>
:map! <M-Esc>[62~ <MouseDown>
:map <M-Esc>[63~ <MouseUp>
:map! <M-Esc>[63~ <MouseUp>
:map <M-Esc>[64~ <S-MouseDown>
:map! <M-Esc>[64~ <S-MouseDown>
:map <M-Esc>[65~ <S-MouseUp>
:map! <M-Esc>[65~ <S-MouseUp>

" Set number of lines to scroll with C-d and C-u to a smaller value
set scroll=8

" Set the status line to always be displayed
set laststatus=2

" Format the status line
set statusline=%<%F%h%m%r%h%w\ lin:%l\,%L\ col:%c%V\ pos:%o\ %P

" N<C-D> and N<C-U> idiotically change the scroll setting
function! s:Saving_scroll(cmd)
  let save_scroll = &scroll

  execute "normal" a:cmd
  let &scroll = save_scroll
endfunction

" move and scroll
"nmap <C-J>      :call <SID>Saving_scroll("1<C-V><C-D>")<CR>
"vmap <C-J> <Esc>:call <SID>Saving_scroll("gv1<C-V><C-D>")<CR>
"nmap <C-K>      :call <SID>Saving_scroll("1<C-V><C-U>")<CR>
"vmap <C-K> <Esc>:call <SID>Saving_scroll("gv1<C-V><C-U>")<CR>

" set list listchars=trail:_
" highlight SpecialKey ctermfg=DarkGray ctermbg=yellow

" To use vim as a man pager
"let $PAGER=''

let Tlist_Inc_Winwidth=0


" configure tags - add additional tags here or comment out not-used ones
set tags+=~/.vim/tags/cpp

" " build tags of your own project with Ctrl-F12
 map <C-F12> :!ctags -R --sort=yes --c++-kinds=+p --fields=+iaS --extra=+q .<CR>

" man pages
runtime ftplugin/man.vim

" Toggle mode allowing x-style pastes in a terminal.
silent! set pastetoggle=<F2>

set encoding=utf-8
" Have the search results not be at the top or bottom of the screen.
set scrolloff=3
set showmode
set showcmd
set hidden
set wildmenu
set wildmode=list:longest
set visualbell
set cursorline
set ttyfast
set ruler
set backspace=indent,eol,start
set laststatus=2
set number
set undofile

nnoremap / /\v
vnoremap / /\v

" Use g in replacements by default
set gdefault

nnoremap <leader><space> :noh<cr>

set wrap
set textwidth=73
set formatoptions=qrn1
set colorcolumn=73

nnoremap ; :

"au FocusLost * :wa

"" set jj to be escape
inoremap jj <ESC>

map <leader>rp :VimuxPromptCommand<CR>
map <leader>rl :VimuxRunLastCommand<CR>
map <leader>rq :VimuxCloseRunner<CR>

let g:signify_vcs_list = [ 'hg', 'git' ]
let g:signify_line_highlight = 0



" We need this for plugins like Syntastic and vim-gitgutter which put symbols
" in the sign column.
hi clear SignColumn

" ----- scrooloose/syntastic settings -----
let g:syntastic_error_symbol = '✘'
let g:syntastic_warning_symbol = "▲"
augroup mySyntastic
  au!
  au FileType tex let b:syntastic_mode = "passive"
augroup END
set statusline+=%#warningmsg#
set statusline+=%*

let g:syntastic_always_populate_loc_list = 1
let g:syntastic_auto_loc_list = 1
let g:syntastic_check_on_open = 1
let g:syntastic_check_on_wq = 0

" Finally, uncomment the next line
let g:airline_powerline_fonts = 1

" Show PASTE if in paste mode
let g:airline_detect_paste=1

" Show airline for tabs too
let g:airline#extensions#tabline#enabled = 1

" Use the solarized theme for the Airline status bar
let g:airline_theme='solarized'

omap ic <plug>(signify-motion-inner-pending)
xmap ic <plug>(signify-motion-inner-visual)
omap ac <plug>(signify-motion-outer-pending)
xmap ac <plug>(signify-motion-outer-visual)

"au BufReadPost quickfix map <buffer> <Enter> :.cc<CR>
nnoremap K :grep! "\b<C-R><C-W>\b"<CR>:cw<CR>
" bind \ (backward slash) to grep shortcut
command! -nargs=+ -complete=file -bar Ag silent! grep! <args>|cwindow|redraw!
nnoremap \ :Ag<SPACE>

" tabs/buffers experiment
set hidden
" Shortcut for moving through tabs
map <S-h> :bprevious<CR>
map <S-l> :bnext<CR>

" Skip quickfix for bnext bprevious
augroup qf
    autocmd!
    autocmd FileType qf set nobuflisted
augroup END
nmap <leader>b :Buffers<cr>
nmap <leader>h :History<cr>

" copy to attached terminal using the yank(1) script:
noremap <silent> <Leader>y y:call system('yank', @0)<Return>

" altr plugin (for alternate buffers)
nmap <leader>a <Plug>(altr-forward)
nmap <leader>s <Plug>(altr-back)
if s:have_plug
  silent! call altr#define('%.h', '%.hh', '%.c', '%.cpp', '%.cc', '%-inl.h', '%-inl.hpp', '%-defs.h', '%.hpp')
  silent! call altr#define('src/%.cpp', 'include/%.h')
endif
silent! colorscheme solarized

silent! call mkdir(expand('~/.vim/.undo'), 'p')
silent! call mkdir(expand('~/.vim/.backup'), 'p')
silent! call mkdir(expand('~/.vim/.swp'), 'p')
set undodir=~/.vim/.undo//
set backupdir=~/.vim/.backup//
set directory=~/.vim/.swp//

" As root, don't leave copies of edited files (e.g. under /etc) behind in
" undo or backup files. Swap files stay so crash recovery still works.
if trim(system('id -u')) ==# '0'
  set noundofile nobackup nowritebackup
endif

let g:ale_lint_on_enter = 1

" Per-machine overrides, tracked in machines/<name>/vimrc (see install.sh)
if filereadable(expand('~/.config/dotfiles/machine-dir/vimrc'))
  source ~/.config/dotfiles/machine-dir/vimrc
endif
