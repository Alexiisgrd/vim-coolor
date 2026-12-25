" syntax/log.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('log')
  finish
endif

call coolor#special#build('log')
let b:current_syntax = 'log'
