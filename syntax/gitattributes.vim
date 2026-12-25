" syntax/gitattributes.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('gitattributes')
  finish
endif

call coolor#special#build('gitattributes')
let b:current_syntax = 'gitattributes'
