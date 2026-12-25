" syntax/freemarker.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('freemarker')
  finish
endif

call coolor#template#build('freemarker')
let b:current_syntax = 'freemarker'
