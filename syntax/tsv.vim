" syntax/tsv.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('tsv')
  finish
endif

call coolor#special#build('tsv')
let b:current_syntax = 'tsv'
