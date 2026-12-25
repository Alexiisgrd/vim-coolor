" syntax/elm.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('elm')
  finish
endif

call coolor#code#build('elm')
let b:current_syntax = 'elm'
