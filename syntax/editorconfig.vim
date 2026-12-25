" syntax/editorconfig.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('editorconfig')
  finish
endif

call coolor#syntax#ini('editorconfig')
let b:current_syntax = 'editorconfig'
