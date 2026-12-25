" syntax/json5.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('json5')
  finish
endif

call coolor#syntax#json('json5')
let b:current_syntax = 'json5'
