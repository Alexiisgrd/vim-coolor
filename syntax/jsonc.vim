" syntax/jsonc.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('jsonc')
  finish
endif

call coolor#syntax#json('jsonc')
let b:current_syntax = 'jsonc'
