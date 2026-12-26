" Complete vimrc: standalone (Vim 7+)

" ---- Encoding & terminal ----
set encoding=utf-8
set fileencoding=utf-8
if exists('+termbidi') | set termbidi | endif
set mouse=a
if has('mouse_sgr') | set ttymouse=sgr | endif
if has('unnamedplus') | set clipboard=unnamedplus | endif

" Cursor shape: insert, replace, normal
let &t_SI = "\<Esc>[5 q"
let &t_SR = "\<Esc>[3 q"
let &t_EI = "\<Esc>[2 q"

" ---- UI ----
syntax enable
filetype plugin indent on
set number relativenumber
set cursorline showmatch
set ruler laststatus=2
set title titlestring=%F titleold=Terminal
set statusline=%F%m%r%h%w%=(%{&ff}/%Y)\ (line\ %l\/%L,\ col\ %c)\ 
set wildmenu wildmode=longest,list,full
set hlsearch
set splitright
set noswapfile

" ---- Indentation ----
set tabstop=4 shiftwidth=4 softtabstop=4
set expandtab autoindent

" ---- Colors & transparency ----
function! s:Transparent() abort
  for l:group in ['Normal', 'NonText', 'EndOfBuffer']
    silent! execute 'highlight' l:group 'guibg=NONE ctermbg=NONE'
  endfor
endfunction

set t_Co=256
set background=dark
if has('termguicolors') | set termguicolors | endif

augroup transparency
  autocmd!
  autocmd ColorScheme * call s:Transparent()
augroup END
silent! colorscheme desert

" ---- Filetypes ----
augroup filetypes
  autocmd!
  autocmd FileType yaml setlocal ts=2 sts=2 sw=2
  autocmd FileType markdown,text,gitcommit,mail setlocal spell
  autocmd FileType c,cpp if executable('clang-format')
        \ | setlocal equalprg=clang-format | endif
augroup END
let g:rustfmt_autosave = executable('rustfmt')

" ---- Comment (,cc) and uncomment (,cu) ----
augroup comments
  autocmd!
  autocmd FileType c,cpp,java,scala,rust let b:comment_leader = '// '
  autocmd FileType sh,ruby,python,conf,fstab,yaml let b:comment_leader = '# '
  autocmd FileType tex let b:comment_leader = '% '
  autocmd FileType mail let b:comment_leader = '> '
  autocmd FileType vim let b:comment_leader = '" '
augroup END
noremap <silent> ,cc :s/^/<C-R>=escape(get(b:,'comment_leader','# '),'\/')<CR>/<CR>:nohlsearch<CR>
noremap <silent> ,cu :s/^\V<C-R>=escape(get(b:,'comment_leader','# '),'\/')<CR>//e<CR>:nohlsearch<CR>

" ---- Keys ----
" Zoom a split / restore
nnoremap zi <C-w>_<C-w>\|
nnoremap zo <C-w>=
" Format whole file
nnoremap <C-y> gg=G
" Save and quit from insert mode
inoremap ZZ <Esc>ZZ
" Run current file (rust_run is your own command)
nnoremap <F9>  :w<CR>:!python3 %:S<CR>
nnoremap <F10> :w<CR>:!rust_run %:S<CR>

" Terminal below (Ctrl-t) or beside (Ctrl-d)
if has('terminal')
  nnoremap <C-t> :belowright terminal<CR>
  nnoremap <C-d> :vertical terminal<CR>
  " Ctrl-u clears the half-typed line before exit
  tnoremap <C-t> <C-u>exit<CR>
endif

" ---- netrw file explorer (a: cycle hidden files) ----
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_browse_split = 4
let g:netrw_altv = 1
let g:netrw_winsize = 25
let g:netrw_keepdir = 0
let g:netrw_preview = 1
let g:netrw_list_hide = '^\..*'
let g:netrw_hide = 1

" ---- Plugins (used only if installed) ----
" ALE: F8 toggles linting; fixers run on save
let g:ale_enabled = 0
let g:ale_fix_on_save = 1
let g:ale_completion_enabled = 1
let g:ale_lint_on_text_changed = 'never'
let g:ale_linters = {
      \ 'python': ['ruff'],
      \ 'sh': ['shellcheck'],
      \ 'xml': ['xmllint'],
      \ 'yaml': ['yamllint'],
      \ }
let s:tidy = ['remove_trailing_lines', 'trim_whitespace']
let g:ale_fixers = {
      \ 'python': ['ruff_format'] + s:tidy,
      \ 'c': ['clang-format'] + s:tidy,
      \ 'cpp': ['clang-format'] + s:tidy,
      \ 'sh': ['shfmt'] + s:tidy,
      \ 'yaml': ['yamlfix'] + s:tidy,
      \ '*': s:tidy,
      \ }
nnoremap <F8> :ALEToggle<CR>

let g:vimspector_enable_mappings = 'HUMAN'
