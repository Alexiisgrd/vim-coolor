" syntax/xcconfig.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('xcconfig')
  finish
endif

call coolor#special#build('xcconfig')
let b:current_syntax = 'xcconfig'
