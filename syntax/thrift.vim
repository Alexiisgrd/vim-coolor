" syntax/thrift.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('thrift')
  finish
endif

call coolor#code#build('thrift')
let b:current_syntax = 'thrift'
