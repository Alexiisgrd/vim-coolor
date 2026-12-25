" syntax/meson.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('meson')
  finish
endif

call coolor#code#build('meson')
let b:current_syntax = 'meson'
