" syntax/handlebars.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('handlebars')
  finish
endif

call coolor#template#build('handlebars')
let b:current_syntax = 'handlebars'
