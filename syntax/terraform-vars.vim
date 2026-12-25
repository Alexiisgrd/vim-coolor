" syntax/terraform-vars.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('terraform-vars')
  finish
endif

call coolor#code#build('terraform-vars')
let b:current_syntax = 'terraform-vars'
