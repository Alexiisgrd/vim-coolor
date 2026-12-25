" coolor.vim - one coloring for JSON, YAML, XML, HTML, TOML, INI and .env
" files, and brackets, quotes and tags closed as you type.
" Requires: Vim 8.0 or later.
" License:  MIT (see LICENSE)

if exists('g:loaded_coolor') || &compatible || v:version < 800
  finish
endif
let g:loaded_coolor = 1

let s:save_cpo = &cpo
set cpo&vim

command! -bar CoolorToggle call coolor#toggle()

augroup coolor
  autocmd!
  autocmd FileType * call coolor#setup()
  " ":highlight clear" in a color scheme removes the default links.
  autocmd ColorScheme * call coolor#syntax#links()
augroup END

" Options shown in vim-tuner (:Tuner). vim-tuner is not needed: this only
" fills a dictionary.
if !exists('g:tuner_registry')
  let g:tuner_registry = {}
endif
let g:tuner_registry['vim-coolor'] = {
      \ 'description': 'One coloring for JSON, YAML, XML, HTML, TOML, INI, .env; closes brackets and tags.',
      \ 'options': [
      \   {'name': 'coolor_syntax', 'type': 'bool', 'default': 1, 'on_change': 'coolor#refresh',
      \    'description': 'Use the common colors of vim-coolor (0: the syntax files of Vim).'},
      \   {'name': 'coolor_pairs', 'type': 'bool', 'default': 1, 'on_change': 'coolor#refresh',
      \    'description': 'Close ( [ { " '' as you type, step over the closing one.'},
      \   {'name': 'coolor_tags', 'type': 'bool', 'default': 1, 'on_change': 'coolor#refresh',
      \    'description': 'XML/HTML/SVG: > adds the closing tag, </ completes it.'},
      \   {'name': 'coolor_detect', 'type': 'bool', 'default': 1,
      \    'description': 'Detect jsonc, json5, toml, .env, .editorconfig (when Vim starts).'},
      \   {'name': 'coolor_skip', 'type': 'expr', 'default': [], 'on_change': 'coolor#refresh',
      \    'description': 'File types left to Vim, e.g. [''html'', ''xml''].'},
      \ ]}

let &cpo = s:save_cpo
unlet s:save_cpo
