" autoload/coolor.vim - set up the buffers of the data and markup formats
" License: MIT (see LICENSE)

let s:save_cpo = &cpo
set cpo&vim

let s:comments = {'jsonc': '//%s', 'json5': '//%s', 'toml': '#%s', 'dotenv': '#%s',
      \ 'editorconfig': '#%s', 'yaml': '#%s', 'dosini': ';%s', 'cfg': '#%s',
      \ 'jproperties': '#%s'}

" Called for every buffer of a vim-coolor file type (FileType event).
function! coolor#setup() abort
  let ft = &filetype
  if ft ==# '' || index(get(g:, 'coolor_skip', []), ft) >= 0
    return
  endif
  " The 'commentstring' of the languages Vim 8.0 does not know (it puts a
  " C comment by default).
  if &l:commentstring ==# '' || &l:commentstring =~# '^/\*\s*%s\s*\*/$'
    let cms = get(s:comments, ft, '')
    for kind in ['code', 'template', 'special']
      if cms ==# ''
        let cms = coolor#{kind}#commentstring(ft)
      endif
    endfor
    if cms !=# ''
      let &l:commentstring = cms
    endif
  endif
  " Vim's XML indent only indents lines whose syntax groups have "xml" in
  " lower case in their names, which ours (coolorXml...) do not.
  if &l:indentexpr =~# '^XmlIndentGet(v:lnum,\s*1)$' && get(g:, 'coolor_syntax', 1)
    let &l:indentexpr = 'XmlIndentGet(v:lnum, 0)'
  endif
endfunction

" Apply the options again in every buffer (after a change in :Tuner).
function! coolor#refresh(...) abort
  let cur = bufnr('%')
  let view = winsaveview()
  let hidden = &hidden
  set hidden
  try
    for buf in filter(range(1, bufnr('$')), 'bufloaded(v:val)')
      if index(coolor#syntax#all(), getbufvar(buf, '&filetype')) >= 0
        execute 'noautocmd silent keepalt keepjumps buffer' buf
        call coolor#setup()
        let &l:syntax = &l:syntax
      endif
    endfor
  finally
    execute 'noautocmd silent keepalt keepjumps buffer' cur
    call winrestview(view)
    let &hidden = hidden
  endtry
  return ''
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
