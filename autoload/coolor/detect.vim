" autoload/coolor/detect.vim - the file types that need a look (ftdetect)
" License: MIT (see LICENSE)

let s:save_cpo = &cpo
set cpo&vim

" 1 when Vim's own detection has the function dist#ft#{name}() (recent Vims
" look inside the file to choose between two file types).
function! s:vim_checks(name) abort
  if !exists('s:dist')
    let file = $VIMRUNTIME . '/autoload/dist/ft.vim'
    let s:dist = filereadable(file) ? join(readfile(file), "\n") : ''
  endif
  return s:dist =~# '\<\%(def\|func\%[tion]!\=\)\s\+\%(dist#ft#\)\=' . a:name . '\>'
endfunction

" The first lines of the file, without the empty ones.
function! s:head(n) abort
  return filter(getline(1, a:n), 'v:val =~# ''\S''')
endfunction

" Set {ft} when Vim found nothing or one of the file types {wrong}: what an
" old Vim gives to a file of today. {check} is a name of a choice that
" recent Vims make by looking in the file: when Vim makes it, Vim is right.
function! coolor#detect#fix(ft, wrong, ...) abort
  let check = a:0 ? a:1 : ''
  if &filetype !=# '' && index(a:wrong, &filetype) < 0
    return
  endif
  let lines = s:head(50)
  if check ==# 'ts'
    " Qt translations are XML files too.
    if !empty(lines) && lines[0] =~# '^\s*<\%(?xml\|!DOCTYPE TS\|TS\>\)'
      return
    endif
  elseif check ==# 'fs'
    if exists('g:filetype_fs')
      execute 'setlocal filetype=' . g:filetype_fs
      return
    elseif s:vim_checks('FTfs') && &filetype !=# ''
      return
    endif
    " Forth: ": word ... ;" definitions and "\ " comments.
    if !empty(filter(copy(lines), 'v:val =~# ''^\s*\%(:\s\+\S\+\s\|\\\s\|\\$\)'''))
      setlocal filetype=forth
      return
    endif
  elseif check ==# 'ex'
    if exists('g:filetype_euphoria') || (s:vim_checks('ExCheck') && &filetype !=# '')
      return
    endif
    " Euphoria: "include file.e", "global procedure", "--" comments.
    if !empty(filter(copy(lines), 'v:val =~# ''^\s*\%(include\s\+\S\+\.e\%[xuw]\>\|global\s\+\%(procedure\|function\)\|--\)'''))
      return
    endif
  elseif check ==# 'tf'
    if s:vim_checks('FTtf') && &filetype !=# ''
      return
    endif
    " TinyFugue: lines of /commands and ; comments.
    if !empty(lines) && empty(filter(copy(lines), 'v:val !~# ''^\s*[/;]'''))
      return
    endif
  elseif check ==# 'edn'
    if s:vim_checks('FTedn') && &filetype !=# ''
      return
    endif
    if !empty(lines) && lines[0] =~# '^\s*(edif\>'
      return
    endif
  endif
  if &filetype !=# a:ft
    execute 'setlocal filetype=' . a:ft
  endif
endfunction

" Files whose extension says little: look at what they hold.
function! coolor#detect#content(kind) abort
  " Vim takes every .map file for MapServer, and old Vims every .pp file
  " for Pascal: look again.
  let again = (a:kind ==# 'map' && &filetype ==# 'map')
        \ || (a:kind ==# 'pp' && &filetype ==# 'pascal' && !s:vim_checks('FTpp'))
  if did_filetype() && !again
    return
  endif
  let lines = s:head(20)
  let first = empty(lines) ? '' : lines[0]
  if a:kind ==# 'map'
    " Source maps are JSON.
    if first =~# '^\s*{'
      setlocal filetype=json
    endif
  elseif a:kind ==# 'config'
    if first =~# '^\s*<'
      setfiletype xml
    elseif first !=# ''
      setfiletype conf
    endif
  elseif a:kind ==# 'lock'
    if first =~# '^\s*[{\[]\s*$' || first =~# '^\s*{'
      setfiletype json
    elseif first =~# '^\s*\[\|^\s*\%(version\|requires-python\)\s*='
      setfiletype toml
    elseif first =~# '^# yarn\|^\s*\%(lockfileVersion\|__metadata\)\s*:\|^\S.*:\s*$'
      setfiletype yaml
    endif
  elseif a:kind ==# 'asset'
    if first =~# '^%YAML'
      setfiletype yaml
    endif
  elseif a:kind ==# 'pp'
    " Puppet, or Pascal (Vim's choice when the file does not look like Puppet).
    if !empty(filter(copy(lines), 'v:val =~# ''^\s*\%(class\|define\|node\|include\)\s\+[a-z:]\|^\s*\$\h\w*\s*=\|=>'''))
      setlocal filetype=puppet
    elseif empty(lines) && &filetype ==# ''
      setfiletype puppet
    endif
  elseif a:kind ==# 'migration'
    " Database migrations and seeds: SQL, or the code of a framework.
    let text = join(lines, "\n")
    if text =~# '<?php'
      setfiletype php
    elseif text =~# '\<ActiveRecord\>\|^\s*def \%(up\|down\|change\)\>\|^\s*class \u\w* <'
      setfiletype ruby
    elseif text =~# '\<\%(exports\.\%(up\|down\|seed\)\|module\.exports\|export \%(async \)\=function\)\>'
      setfiletype javascript
    elseif text =~? '^\s*\%(create\|alter\|drop\|insert\|update\|delete\|select\|begin\|--\)\>'
      setfiletype sql
    endif
  elseif a:kind ==# 'nroff'
    " Manual pages: .TH, .SH...
    if first =~# '^\.\%(TH\|SH\|Dd\|\\"\)\|^''\\"'
      setfiletype nroff
    endif
  endif
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
