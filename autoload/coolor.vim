" autoload/coolor.vim - set up the buffers of the data and markup formats
" License: MIT (see LICENSE)

let s:save_cpo = &cpo
set cpo&vim

let s:tag_types = ['xml', 'svg', 'html', 'xhtml', 'xslt', 'xsd', 'vue', 'svelte', 'astro',
      \ 'handlebars', 'mustache', 'twig', 'jinja', 'ejs', 'blade', 'razor', 'aspx', 'velocity',
      \ 'freemarker']

let s:comments = {'jsonc': '//%s', 'json5': '//%s', 'toml': '#%s', 'dotenv': '#%s',
      \ 'editorconfig': '#%s', 'yaml': '#%s', 'dosini': ';%s', 'cfg': '#%s',
      \ 'jproperties': '#%s'}

" The mappings go through CTRL-R =, not <expr>: CTRL-R makes Vim insert
" the characters typed just before (fast typing, a paste) before it looks at
" the line, so the function sees the text as it really is.
function! s:map(lhs, rhs) abort
  execute 'inoremap <buffer> <silent>' a:lhs '<C-r>=' . a:rhs . '<CR>'
  call add(b:coolor_maps, a:lhs)
endfunction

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
  " Brackets and tags: the data formats, XML, HTML and the templates.
  if index(coolor#syntax#filetypes(), ft) < 0 && index(s:tag_types, ft) < 0
    return
  endif
  " Vim's XML indent only indents lines whose syntax groups have "xml" in
  " lower case in their names, which ours (coolorXml...) do not.
  if &l:indentexpr =~# '^XmlIndentGet(v:lnum,\s*1)$' && get(g:, 'coolor_syntax', 1)
    let &l:indentexpr = 'XmlIndentGet(v:lnum, 0)'
  endif
  call coolor#enable(get(b:, 'coolor_off', 0) ? 0 : 1)
endfunction

" Turn the automatic closing on (1) or off (0) in the current buffer.
function! coolor#enable(on) abort
  call s:unmap()
  if !a:on
    return
  endif
  let b:coolor_maps = []
  if get(g:, 'coolor_pairs', 1)
    call s:map('{', 'coolor#pairs#open("{", "}")')
    call s:map('[', 'coolor#pairs#open("[", "]")')
    call s:map('(', 'coolor#pairs#open("(", ")")')
    call s:map('}', 'coolor#pairs#close("}")')
    call s:map(']', 'coolor#pairs#close("]")')
    call s:map(')', 'coolor#pairs#close(")")')
    call s:map('"', 'coolor#pairs#quote(''"'')')
    call s:map("'", 'coolor#pairs#quote("''")')
    call s:map('<BS>', 'coolor#pairs#bs()')
  endif
  let b:coolor_tags_on = get(g:, 'coolor_tags', 1) && index(s:tag_types, &filetype) >= 0
  if b:coolor_tags_on
    call s:map('>', 'coolor#tags#gt()')
    call s:map('/', 'coolor#tags#slash()')
  endif
  " <CR> too, unless the buffer has its own <CR> mapping already.
  if !empty(b:coolor_maps) && !get(maparg('<CR>', 'i', 0, 1), 'buffer', 0)
    execute 'inoremap <buffer> <silent> <expr> <CR>'
          \ 'pumvisible() ? "\<C-y>" : "\<C-r>=coolor#pairs#cr()\<CR>"'
    call add(b:coolor_maps, '<CR>')
  endif
  let b:coolor_on = !empty(b:coolor_maps)
endfunction

function! s:unmap() abort
  for lhs in get(b:, 'coolor_maps', [])
    execute 'silent! iunmap <buffer>' lhs
  endfor
  let b:coolor_maps = []
  let b:coolor_on = 0
  let b:coolor_tags_on = 0
endfunction

" :CoolorToggle - automatic closing on or off in the current buffer.
function! coolor#toggle() abort
  if index(coolor#syntax#filetypes(), &filetype) < 0 && index(s:tag_types, &filetype) < 0
    echohl WarningMsg
    echo 'Coolor: not a file type of vim-coolor (' . (&filetype ==# '' ? 'none' : &filetype) . ')'
    echohl None
    return
  endif
  let on = !get(b:, 'coolor_on', 0)
  let b:coolor_off = !on
  call coolor#enable(on)
  echo 'Coolor: automatic closing ' . (get(b:, 'coolor_on', 0) ? 'on' : 'off')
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
