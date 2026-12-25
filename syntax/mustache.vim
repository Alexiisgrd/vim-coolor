" syntax/mustache.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('mustache')
  finish
endif

call coolor#template#build('mustache')
let b:current_syntax = 'mustache'
