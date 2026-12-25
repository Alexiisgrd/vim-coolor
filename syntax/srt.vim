" syntax/srt.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('srt')
  finish
endif

call coolor#special#build('srt')
let b:current_syntax = 'srt'
