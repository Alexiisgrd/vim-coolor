" syntax/json.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('json')
  finish
endif

call coolor#syntax#json('json')
let b:current_syntax = 'json'
