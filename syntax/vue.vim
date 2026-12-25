" syntax/vue.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('vue')
  finish
endif

call coolor#template#build('vue')
let b:current_syntax = 'vue'
