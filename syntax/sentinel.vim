" syntax/sentinel.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('sentinel')
  finish
endif

call coolor#code#build('sentinel')
let b:current_syntax = 'sentinel'
