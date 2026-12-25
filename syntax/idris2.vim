" syntax/idris2.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('idris2')
  finish
endif

call coolor#code#build('idris2')
let b:current_syntax = 'idris2'
