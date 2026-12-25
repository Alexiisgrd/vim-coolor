" syntax/svg.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('svg')
  finish
endif

call coolor#syntax#xml('svg')
let b:current_syntax = 'svg'
