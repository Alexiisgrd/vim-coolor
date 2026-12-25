" syntax/typescript.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('typescript')
  finish
endif

call coolor#code#build('typescript')
let b:current_syntax = 'typescript'
