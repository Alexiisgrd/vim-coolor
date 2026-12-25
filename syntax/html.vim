" syntax/html.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('html')
  finish
endif

call coolor#syntax#xml('html')
let b:current_syntax = 'html'
