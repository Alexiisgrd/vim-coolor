" syntax/gdscript.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('gdscript')
  finish
endif

call coolor#code#build('gdscript')
let b:current_syntax = 'gdscript'
