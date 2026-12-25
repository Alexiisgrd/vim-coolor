" syntax/markdown.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('markdown')
  finish
endif

call coolor#markup#markdown(0)
let b:current_syntax = 'markdown'
