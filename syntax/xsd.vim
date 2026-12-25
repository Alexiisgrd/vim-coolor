" syntax/xsd.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('xsd')
  finish
endif

call coolor#syntax#xml('xml')
let b:current_syntax = 'xsd'
