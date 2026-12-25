" syntax/asciidoc.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('asciidoc')
  finish
endif

call coolor#markup#asciidoc()
let b:current_syntax = 'asciidoc'
