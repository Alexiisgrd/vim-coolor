" syntax/metal.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('metal')
  finish
endif

call coolor#code#build('metal')
let b:current_syntax = 'metal'
