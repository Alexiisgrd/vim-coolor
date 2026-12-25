" syntax/terraform.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('terraform')
  finish
endif

call coolor#code#build('terraform')
let b:current_syntax = 'terraform'
