" syntax/dosini.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('dosini')
  finish
endif

call coolor#syntax#ini('dosini')
let b:current_syntax = 'dosini'
