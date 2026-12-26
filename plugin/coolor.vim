" coolor.vim - color themes, one coloring for data, markup and code, and
" brackets, quotes and tags closed as you type.
" Run :Coolor to choose a theme, e to edit a copy of it.
" Requires: Vim 8.0 or later.
" License:  MIT (see LICENSE)

if exists('g:loaded_coolor') || &compatible || v:version < 800
  finish
endif
let g:loaded_coolor = 1

let s:save_cpo = &cpo
set cpo&vim

command! -bar CoolorToggle call coolor#toggle()
command! -bang -nargs=? -complete=customlist,s:complete Coolor
      \ call coolor#theme#open(<q-args>, 0, <bang>0)
command! -nargs=? -complete=customlist,s:complete CoolorEdit
      \ call coolor#theme#open(<q-args> ==# '' ? get(g:, 'coolor_theme', 'ember') : <q-args>, 1)

function! s:complete(lead, line, pos) abort
  return filter(coolor#theme#names(), 'stridx(v:val, a:lead) == 0')
endfunction

nnoremap <silent> <Plug>(coolor) :<C-u>call coolor#theme#open('', 0)<CR>

" Coming from vim-swatch: its settings still work.
for s:opt in ['theme', 'italic', 'transparent', 'dir', 'vimrc', 'backup']
  if exists('g:swatch_' . s:opt) && !exists('g:coolor_' . s:opt)
    let g:coolor_{s:opt} = g:swatch_{s:opt}
  endif
endfor
unlet s:opt

augroup coolor
  autocmd!
  autocmd FileType * call coolor#setup()
  " ":highlight clear" in a color scheme removes the default links.
  autocmd ColorScheme * call coolor#syntax#links() | call coolor#accent#refresh()
  " Each kind of file has its own style (g:coolor_accents).
  autocmd BufEnter,WinEnter,Syntax * call coolor#accent#apply()
  " Each file type may have its own theme (g:coolor_themes).
  " nested: the ColorScheme event of the new theme must run (links, styles).
  autocmd BufEnter,WinEnter,FileType * nested call coolor#theme#follow()
augroup END

" When the vimrc sets g:coolor_theme but ':colorscheme coolor' could not run
" yet (e.g. with Vim packages, loaded after the vimrc), apply it now.
if exists('g:coolor_theme') && (exists('g:colors_name') ? g:colors_name : '') !=# 'coolor'
  silent! colorscheme coolor
endif

" Options shown in vim-tuner (:Tuner). vim-tuner is not needed: this only
" fills a dictionary. The theme options ('save': 0) are saved by vim-coolor
" itself, in its own block of the vimrc.
if !exists('g:tuner_registry')
  let g:tuner_registry = {}
endif
let g:tuner_registry['vim-coolor'] = {
      \ 'description': 'Color themes (:Coolor), one coloring for data, markup and code, closes brackets and tags.',
      \ 'options': [
      \   {'name': 'coolor_theme', 'type': 'choice', 'choices': 'coolor#theme#names',
      \    'default': 'ember', 'save': 0, 'on_change': 'coolor#theme#tuner_changed', 'preview': 1,
      \    'description': 'The color theme. :Coolor shows them all with a preview.'},
      \   {'name': 'coolor_italic', 'type': 'bool', 'default': 1,
      \    'save': 0, 'on_change': 'coolor#theme#tuner_changed',
      \    'description': 'Use italic for comments (in the terminal, only if it supports italic).'},
      \   {'name': 'coolor_transparent', 'type': 'bool', 'default': 0,
      \    'save': 0, 'on_change': 'coolor#theme#tuner_changed',
      \    'description': 'No background color in the terminal: its own background shows.'},
      \   {'name': 'coolor_accents', 'type': 'bool', 'default': 1, 'on_change': 'coolor#accent#refresh',
      \    'description': 'Each kind of file has its own style: JSON keys yellow, C keywords blue...'},
      \   {'name': 'coolor_syntax', 'type': 'bool', 'default': 1, 'on_change': 'coolor#refresh',
      \    'description': 'Use the common colors of vim-coolor (0: the syntax files of Vim).'},
      \   {'name': 'coolor_pairs', 'type': 'bool', 'default': 1, 'on_change': 'coolor#refresh',
      \    'description': 'Close ( [ { " '' as you type, step over the closing one.'},
      \   {'name': 'coolor_tags', 'type': 'bool', 'default': 1, 'on_change': 'coolor#refresh',
      \    'description': 'XML/HTML/SVG and templates: > adds the closing tag, </ completes it.'},
      \   {'name': 'coolor_detect', 'type': 'bool', 'default': 1,
      \    'description': 'Give the files of today their file type: .ts, .rs, .vue, .tf... (when Vim starts).'},
      \   {'name': 'coolor_skip', 'type': 'expr', 'default': [], 'on_change': 'coolor#refresh',
      \    'description': 'File types left to Vim, e.g. [''html'', ''xml''].'},
      \   {'name': 'coolor_fenced', 'type': 'expr', 'default': [], 'on_change': 'coolor#refresh',
      \    'description': 'Languages colored in the code blocks of markup, e.g. [''python'', ''js=javascript''].'},
      \ ]}

let &cpo = s:save_cpo
unlet s:save_cpo
