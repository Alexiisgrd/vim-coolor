" syntax/plaintex.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('plaintex')
  finish
endif

call coolor#markup#tex()
let b:current_syntax = 'plaintex'
