" syntax/prisma.vim - colors of vim-coolor, used only when Vim (or another
" plugin) has no syntax file for this file type (see :help coolor-languages).

if coolor#syntax#fallback('prisma')
  finish
endif

call coolor#code#build('prisma')
let b:current_syntax = 'prisma'
