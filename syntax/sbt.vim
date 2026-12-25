" syntax/sbt.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('sbt')
  finish
endif

call coolor#code#build('sbt')
let b:current_syntax = 'sbt'
