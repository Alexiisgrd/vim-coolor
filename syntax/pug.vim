" syntax/pug.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('pug')
  finish
endif

call coolor#template#build('pug')
let b:current_syntax = 'pug'
