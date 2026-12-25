" syntax/gomod.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('gomod')
  finish
endif

call coolor#special#build('gomod')
let b:current_syntax = 'gomod'
