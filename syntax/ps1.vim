" syntax/ps1.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('ps1')
  finish
endif

call coolor#code#build('ps1')
let b:current_syntax = 'ps1'
