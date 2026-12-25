" syntax/wgsl.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('wgsl')
  finish
endif

call coolor#code#build('wgsl')
let b:current_syntax = 'wgsl'
