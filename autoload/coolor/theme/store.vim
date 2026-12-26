" autoload/coolor/theme/store.vim - your themes on disk, and the vimrc block
" License: MIT (see LICENSE)

let s:save_cpo = &cpo
set cpo&vim

" ------------------------------------------------------------ theme files

" The directory of your themes: g:coolor_dir, or 'coolor' in the first
" directory of 'runtimepath' (~/.vim/coolor, or ~/vimfiles/coolor).
function! coolor#theme#store#dir() abort
  if get(g:, 'coolor_dir', '') !=# ''
    return expand(g:coolor_dir)
  endif
  return expand(split(&runtimepath, ',')[0]) . '/coolor'
endfunction

function! coolor#theme#store#file(name) abort
  return coolor#theme#store#dir() . '/' . a:name . '.vim'
endfunction

" Source every theme file: each one calls coolor#theme#define().
function! coolor#theme#store#load() abort
  for file in glob(coolor#theme#store#dir() . '/*.vim', 1, 1)
    try
      execute 'source ' . fnameescape(file)
    catch
      echohl ErrorMsg
      echomsg 'Coolor: error in ' . file . ': ' . v:exception
      echohl None
    endtry
  endfor
endfunction

" Write a theme into its file. Return '' or an error message.
function! coolor#theme#store#save(name, theme) abort
  let dir = coolor#theme#store#dir()
  if !isdirectory(dir)
    try
      call mkdir(dir, 'p')
    catch
      return 'cannot create ' . dir
    endtry
  endif
  let lines = [
        \ '" vim-coolor theme "' . a:name . '", made with :Coolor.',
        \ '" Edit the colors here or with :Coolor, then run :Coolor to reload.',
        \ '" Roles: see :help coolor-roles. Groups: see :help coolor-theme-groups.',
        \ '',
        \ 'call coolor#theme#define(' . string(a:name) . ', {',
        \ '      \ ''base'': ' . string(get(a:theme, 'base', '')) . ',',
        \ '      \ ''background'': ' . string(a:theme.background) . ',',
        \ '      \ ''palette'': {',
        \ ]
  for role in coolor#theme#themes#roles()
    if has_key(a:theme.palette, role)
      call add(lines, printf('      \   %-10s %s,', string(role) . ':', string(a:theme.palette[role])))
    endif
  endfor
  call add(lines, '      \ },')
  call add(lines, '      \ ''groups'': {')
  for name in sort(keys(get(a:theme, 'groups', {})))
    call add(lines, '      \   ' . string(name) . ': ' . string(a:theme.groups[name]) . ',')
  endfor
  call extend(lines, ['      \ },', '      \ })'])
  try
    call writefile(lines, coolor#theme#store#file(a:name))
  catch
    return 'cannot write ' . coolor#theme#store#file(a:name)
  endtry
  return ''
endfunction

function! coolor#theme#store#delete(name) abort
  return delete(coolor#theme#store#file(a:name)) == 0
endfunction

" ------------------------------------------------------------ vimrc block

let s:begin = '" >>> coolor >>> theme chosen with :Coolor (vim-coolor)'
let s:end = '" <<< coolor <<<'
let s:old_begin = '" >>> swatch >>> theme chosen with :Swatch (vim-swatch)'
let s:old_end = '" <<< swatch <<<'

function! coolor#theme#store#vimrc() abort
  if get(g:, 'coolor_vimrc', '') !=# ''
    return expand(g:coolor_vimrc)
  endif
  if $MYVIMRC !=# ''
    return $MYVIMRC
  endif
  return expand(has('win32') ? '~/_vimrc' : '~/.vimrc')
endfunction

function! s:find(lines) abort
  let first = index(a:lines, s:begin)
  if first < 0
    return [-1, -1]
  endif
  let last = index(a:lines, s:end, first)
  return last < 0 ? [-1, -1] : [first, last]
endfunction

" The lines of the block, for the current settings.
function! coolor#theme#store#block() abort
  let block = []
  if exists('g:coolor_theme')
    call add(block, 'let g:coolor_theme = ' . string(g:coolor_theme))
  endif
  let themes = get(g:, 'coolor_themes', {})
  if type(themes) == type({}) && !empty(themes)
    " One theme per file type, in a stable order.
    let items = map(sort(keys(themes)), 'string(v:val) . '': '' . string(themes[v:val])')
    call add(block, 'let g:coolor_themes = {' . join(items, ', ') . '}')
  endif
  if !get(g:, 'coolor_italic', 1)
    call add(block, 'let g:coolor_italic = 0')
  endif
  if get(g:, 'coolor_transparent', 0)
    call add(block, 'let g:coolor_transparent = 1')
  endif
  if exists('g:coolor_theme') || (type(themes) == type({}) && !empty(themes))
    call add(block, 'silent! colorscheme coolor')
  endif
  return block
endfunction

" Write the block at the end of the vimrc. Return '' or an error message.
function! coolor#theme#store#write_vimrc() abort
  let path = coolor#theme#store#vimrc()
  let lines = filereadable(path) ? readfile(path) : []
  if get(g:, 'coolor_backup', 1) && !exists('s:backup_done') && filereadable(path)
    call writefile(readfile(path, 'b'), path . '.coolor.bak', 'b')
    let s:backup_done = 1
  endif
  let block = coolor#theme#store#block()
  " The block of vim-swatch, the former name of these themes, goes away.
  let old = index(lines, s:old_begin)
  let old_end = old < 0 ? -1 : index(lines, s:old_end, old)
  if old_end >= 0
    call remove(lines, old, old_end)
  endif
  let [first, last] = s:find(lines)
  if first >= 0
    call remove(lines, first, last)
    if empty(block) && first > 0 && lines[first - 1] ==# ''
          \ && (first == len(lines) || lines[first] ==# '')
      call remove(lines, first - 1)
    endif
  else
    let first = len(lines)
    if !empty(block) && first > 0 && lines[-1] !=# ''
      call add(lines, '')
      let first += 1
    endif
  endif
  if !empty(block)
    call extend(lines, [s:begin] + block + [s:end], first)
  endif
  try
    call writefile(lines, path)
  catch
    return 'cannot write ' . path
  endtry
  return ''
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
