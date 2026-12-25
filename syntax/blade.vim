" syntax/blade.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('blade')
  finish
endif

call coolor#template#build('blade')
let b:current_syntax = 'blade'
