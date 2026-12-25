" syntax/mediawiki.vim - colors of vim-coolor (see :help coolor)
" When vim-coolor's coloring is off for this file type, Vim's own syntax
" file runs instead.

if coolor#syntax#skip('mediawiki')
  finish
endif

call coolor#markup#mediawiki()
let b:current_syntax = 'mediawiki'
