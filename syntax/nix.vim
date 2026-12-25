" syntax/nix.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('nix')
  finish
endif

call coolor#code#build('nix')
let b:current_syntax = 'nix'
