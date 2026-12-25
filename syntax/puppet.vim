" syntax/puppet.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('puppet')
  finish
endif

call coolor#code#build('puppet')
let b:current_syntax = 'puppet'
