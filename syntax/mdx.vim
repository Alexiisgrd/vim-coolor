" syntax/mdx.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('mdx')
  finish
endif

call coolor#markup#markdown(1)
let b:current_syntax = 'mdx'
