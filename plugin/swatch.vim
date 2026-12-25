" swatch.vim - pick, customize and create color themes
" Run :Swatch to choose a theme, e to edit a copy of it.
" Requires: Vim 8.0 or later.
" License:  MIT (see LICENSE)

if exists('g:loaded_swatch') || &compatible || v:version < 800
  finish
endif
let g:loaded_swatch = 1

let s:save_cpo = &cpo
set cpo&vim

command! -nargs=? -complete=customlist,s:complete Swatch call swatch#open(<q-args>, 0)
command! -nargs=? -complete=customlist,s:complete SwatchEdit
      \ call swatch#open(<q-args> ==# '' ? get(g:, 'swatch_theme', 'ember') : <q-args>, 1)

function! s:complete(lead, line, pos) abort
  return filter(swatch#names(), 'stridx(v:val, a:lead) == 0')
endfunction

nnoremap <silent> <Plug>(swatch) :<C-u>call swatch#open('', 0)<CR>

" When the vimrc sets g:swatch_theme but ':colorscheme swatch' could not run
" yet (e.g. with Vim packages, loaded after the vimrc), apply it now.
if exists('g:swatch_theme') && (exists('g:colors_name') ? g:colors_name : '') !=# 'swatch'
  silent! colorscheme swatch
endif

" Options shown in vim-tuner (:Tuner). vim-tuner is not needed: this only
" fills a dictionary. Changes made in :Tuner are saved by vim-swatch itself,
" in its own block of the vimrc.
if !exists('g:tuner_registry')
  let g:tuner_registry = {}
endif
let g:tuner_registry['vim-swatch'] = {
      \ 'description': 'Pick, customize and create color themes (:Swatch).',
      \ 'options': [
      \   {'name': 'swatch_theme', 'type': 'choice', 'choices': 'swatch#names',
      \    'default': 'ember', 'save': 0, 'on_change': 'swatch#tuner_changed', 'preview': 1,
      \    'description': 'The color theme. :Swatch shows them all with a preview.'},
      \   {'name': 'swatch_italic', 'type': 'bool', 'default': 1,
      \    'save': 0, 'on_change': 'swatch#tuner_changed',
      \    'description': 'Use italic for comments (in the terminal, only if it supports italic).'},
      \   {'name': 'swatch_transparent', 'type': 'bool', 'default': 0,
      \    'save': 0, 'on_change': 'swatch#tuner_changed',
      \    'description': 'No background color in the terminal: its own background shows.'},
      \ ]}

let &cpo = s:save_cpo
unlet s:save_cpo
