" syntax/yaml.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('yaml')
  finish
endif

call coolor#syntax#yaml()
let b:current_syntax = 'yaml'
