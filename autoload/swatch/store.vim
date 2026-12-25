" autoload/swatch/store.vim - your themes on disk, and the vimrc block
" License: MIT (see LICENSE)

let s:save_cpo = &cpo
set cpo&vim

" ------------------------------------------------------------ theme files

" The directory of your themes: g:swatch_dir, or 'swatch' in the first
" directory of 'runtimepath' (~/.vim/swatch, or ~/vimfiles/swatch).
function! swatch#store#dir() abort
  if get(g:, 'swatch_dir', '') !=# ''
    return expand(g:swatch_dir)
  endif
  return expand(split(&runtimepath, ',')[0]) . '/swatch'
endfunction

function! swatch#store#file(name) abort
  return swatch#store#dir() . '/' . a:name . '.vim'
endfunction

" Source every theme file: each one calls swatch#define().
function! swatch#store#load() abort
  for file in glob(swatch#store#dir() . '/*.vim', 1, 1)
    try
      execute 'source ' . fnameescape(file)
    catch
      echohl ErrorMsg
      echomsg 'Swatch: error in ' . file . ': ' . v:exception
      echohl None
    endtry
  endfor
endfunction

" Write a theme into its file. Return '' or an error message.
function! swatch#store#save(name, theme) abort
  let dir = swatch#store#dir()
  if !isdirectory(dir)
    try
      call mkdir(dir, 'p')
    catch
      return 'cannot create ' . dir
    endtry
  endif
  let lines = [
        \ '" vim-swatch theme "' . a:name . '", made with :Swatch.',
        \ '" Edit the colors here or with :Swatch, then run :Swatch to reload.',
        \ '" Roles: see :help swatch-roles. Groups: see :help swatch-groups.',
        \ '',
        \ 'call swatch#define(' . string(a:name) . ', {',
        \ '      \ ''base'': ' . string(get(a:theme, 'base', '')) . ',',
        \ '      \ ''background'': ' . string(a:theme.background) . ',',
        \ '      \ ''palette'': {',
        \ ]
  for role in swatch#themes#roles()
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
    call writefile(lines, swatch#store#file(a:name))
  catch
    return 'cannot write ' . swatch#store#file(a:name)
  endtry
  return ''
endfunction

function! swatch#store#delete(name) abort
  return delete(swatch#store#file(a:name)) == 0
endfunction

" ------------------------------------------------------------ vimrc block

let s:begin = '" >>> swatch >>> theme chosen with :Swatch (vim-swatch)'
let s:end = '" <<< swatch <<<'

function! swatch#store#vimrc() abort
  if get(g:, 'swatch_vimrc', '') !=# ''
    return expand(g:swatch_vimrc)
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
function! swatch#store#block() abort
  let block = []
  if exists('g:swatch_theme')
    call add(block, 'let g:swatch_theme = ' . string(g:swatch_theme))
  endif
  if !get(g:, 'swatch_italic', 1)
    call add(block, 'let g:swatch_italic = 0')
  endif
  if get(g:, 'swatch_transparent', 0)
    call add(block, 'let g:swatch_transparent = 1')
  endif
  if exists('g:swatch_theme')
    call add(block, 'silent! colorscheme swatch')
  endif
  return block
endfunction

" Write the block at the end of the vimrc. Return '' or an error message.
function! swatch#store#write_vimrc() abort
  let path = swatch#store#vimrc()
  let lines = filereadable(path) ? readfile(path) : []
  if get(g:, 'swatch_backup', 1) && !exists('s:backup_done') && filereadable(path)
    call writefile(readfile(path, 'b'), path . '.swatch.bak', 'b')
    let s:backup_done = 1
  endif
  let block = swatch#store#block()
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
