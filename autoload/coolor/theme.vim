" autoload/coolor/theme.vim - pick, customize and create color themes
" License: MIT (see LICENSE)
"
" Only features available in Vim 8.0.0000 are used here. Vim 8.0 has no
" popup window: the menu is drawn with ASCII characters in a temporary tab
" page, on the right of a copy of the current window (with its syntax), so
" that the code shows the theme while you choose it.

let s:save_cpo = &cpo
set cpo&vim

let s:bufname = '[Coolor]'
let s:user = {}
let s:st = {}
let s:loaded = 0
let s:applying = 0
let s:shown = ''      " the name of the theme on the screen

" ----------------------------------------------------------------- themes

" Called by the files of your themes (see :help coolor-files).
function! coolor#theme#define(name, spec) abort
  let s:user[a:name] = a:spec
endfunction

function! s:load_user(force) abort
  if a:force || !s:loaded
    let s:user = {}
    call coolor#theme#store#load()
    let s:loaded = 1
  endif
endfunction

function! s:is_builtin(name) abort
  return has_key(coolor#theme#themes#builtin(), a:name)
endfunction

" A theme ready to apply: {'name', 'base', 'background', 'palette',
" 'groups', 'custom'}, or {} when there is no such theme. A theme of yours
" takes the colors it does not give from its base theme.
function! coolor#theme#theme(name) abort
  call s:load_user(0)
  let builtin = coolor#theme#themes#builtin()
  if has_key(s:user, a:name)
    let spec = s:user[a:name]
    let base = get(spec, 'base', '')
    let from = has_key(builtin, base) ? builtin[base] : get(s:user, base, {})
    if base ==# a:name
      let from = {}
    endif
    let palette = extend(copy(get(from, 'palette', builtin.ember.palette)),
          \ get(spec, 'palette', {}))
    return {'name': a:name, 'base': base, 'custom': 1,
          \ 'background': get(spec, 'background', get(from, 'background', 'dark')),
          \ 'palette': palette,
          \ 'groups': extend(copy(get(from, 'groups', {})), get(spec, 'groups', {}))}
  elseif has_key(builtin, a:name)
    let t = builtin[a:name]
    return {'name': a:name, 'base': '', 'custom': 0, 'background': t.background,
          \ 'palette': copy(t.palette), 'groups': {}, 'origin': get(t, 'origin', '')}
  endif
  return {}
endfunction

" The names of all the themes: the well-known ones first (Tokyo Night,
" Catppuccin, Gruvbox...), then the originals of vim-coolor, then yours.
function! coolor#theme#names() abort
  call s:load_user(0)
  return coolor#theme#themes#classics()
        \ + sort(keys(coolor#theme#themes#originals()))
        \ + sort(filter(keys(s:user), '!s:is_builtin(v:val)'))
endfunction

" The theme of buffer {buf} (default: the current one): the theme chosen for
" its file type (g:coolor_themes), else the default theme (g:coolor_theme).
function! coolor#theme#for_buffer(...) abort
  let buf = a:0 ? a:1 : bufnr('%')
  return coolor#theme#has_own(buf) ? g:coolor_themes[getbufvar(buf, '&filetype')]
        \ : get(g:, 'coolor_theme', 'ember')
endfunction

" Does the file type of buffer {buf} have a theme of its own?
function! coolor#theme#has_own(buf) abort
  let ft = getbufvar(a:buf, '&filetype')
  let themes = get(g:, 'coolor_themes', {})
  return ft !=# '' && type(themes) == type({}) && has_key(themes, ft)
        \ && !empty(coolor#theme#theme(themes[ft]))
endfunction

" Entering a window: colors apply to the whole screen, so when its file
" type has another theme than the one shown, show that theme.
function! coolor#theme#follow() abort
  if s:applying || get(g:, 'colors_name', '') !=# 'coolor' || &buftype !=# ''
        \ || (has_key(s:st, 'bufnr') && bufexists(s:st.bufnr))
    return
  endif
  if coolor#theme#for_buffer() !=# s:shown
    colorscheme coolor
  endif
endfunction

" Called by colors/coolor.vim: apply the theme of the current buffer.
function! coolor#theme#load_current() abort
  if s:applying
    return
  endif
  let name = coolor#theme#for_buffer()
  let theme = coolor#theme#theme(name)
  if empty(theme)
    echohl WarningMsg
    echomsg 'Coolor: unknown theme "' . name . '", using "ember"'
    echohl None
    let theme = coolor#theme#theme('ember')
    let name = 'ember'
  endif
  let s:shown = name
  call s:apply(theme)
endfunction

function! s:apply(theme) abort
  let s:applying = 1
  try
    call coolor#theme#engine#apply(a:theme)
  finally
    let s:applying = 0
  endtry
  " In the picker, no ':colorscheme', so no ColorScheme event: put back the
  " links of the formats and the style of the file being edited.
  if has_key(s:st, 'orig_win') && has_key(s:st, 'bufnr') && bufexists(s:st.bufnr)
    call coolor#syntax#links()
    let info = getwininfo(s:st.orig_win)
    if !empty(info)
      call coolor#accent#preview(a:theme, info[0].bufnr, s:st.orig_ft !=# '')
    endif
  endif
endfunction

" Use a theme: apply it, and save it in the vimrc when {save} is set.
" Optional {filetype}: the theme of that file type only (g:coolor_themes);
" without it, the default theme of every file (g:coolor_theme).
function! coolor#theme#use(name, save, ...) abort
  if empty(coolor#theme#theme(a:name))
    echohl ErrorMsg | echomsg 'Coolor: unknown theme "' . a:name . '"' | echohl None
    return ''
  endif
  let ft = a:0 ? a:1 : ''
  if ft ==# ''
    let g:coolor_theme = a:name
  else
    if type(get(g:, 'coolor_themes', 0)) != type({})
      let g:coolor_themes = {}
    endif
    let g:coolor_themes[ft] = a:name
  endif
  colorscheme coolor
  return a:save ? coolor#theme#store#write_vimrc() : ''
endfunction

" File type {filetype} goes back to the default colors: the default theme,
" and the style of its kind of file.
function! coolor#theme#reset(ft, save) abort
  if type(get(g:, 'coolor_themes', 0)) == type({}) && has_key(g:coolor_themes, a:ft)
    call remove(g:coolor_themes, a:ft)
  endif
  colorscheme coolor
  return a:save ? coolor#theme#store#write_vimrc() : ''
endfunction

" Called by vim-tuner when it changes an option of Coolor (see the
" g:tuner_registry entry in plugin/coolor.vim).
function! coolor#theme#tuner_changed(key, value) abort
  if exists('g:coolor_theme') || a:key ==# 'g:coolor_theme'
    colorscheme coolor
  endif
  let err = coolor#theme#store#write_vimrc()
  return err ==# '' ? 'Saved in the vim-coolor block of the vimrc' : 'Error: ' . err
endfunction

" -------------------------------------------------------- roles and preview

let s:role_doc = {
      \ 'bg': 'Background of the text.',
      \ 'bg_alt': 'Cursor line, status lines, menus, folds.',
      \ 'bg_sel': 'Visual selection, current status line.',
      \ 'line': 'Line numbers, borders, ~ after the end of the buffer.',
      \ 'fg': 'The text, variables, operators.',
      \ 'comment': 'Comments.',
      \ 'keyword': 'Keywords: if, for, return, function...',
      \ 'func': 'Function names, directories, links.',
      \ 'string': 'Strings and characters.',
      \ 'number': 'Numbers, booleans and constants.',
      \ 'type': 'Types: int, char, struct...',
      \ 'special': 'Special characters (\n), special comments.',
      \ 'preproc': 'Preprocessor: #include, #define, imports.',
      \ 'accent': 'Search, titles, TODO, current line number.',
      \ 'error': 'Errors, spelling mistakes, deleted lines.',
      \ 'warning': 'Warnings, incremental search, changed lines.',
      \ 'ok': 'Messages, questions, added lines.',
      \ }
let s:syntax_roles = ['keyword', 'func', 'string', 'number', 'type', 'special', 'preproc']

" The code shown at the bottom of the menu: [[text, group], ...] per line.
let s:preview = [
      \ [['/* Preview of the theme */', 'Comment']],
      \ [['#include', 'PreProc'], [' ', ''], ['"users.h"', 'String']],
      \ [['int', 'Type'], [' ', ''], ['greet', 'Function'], ['(', ''], ['char', 'Type'], [' *name) {', '']],
      \ [['    ', ''], ['if', 'Statement'], [' (count > ', ''], ['42', 'Number'], [' && ', ''], ['ok', 'Search'], [')', '']],
      \ [['        ', ''], ['return', 'Statement'], [' ', ''], ['puts', 'Function'], ['(', ''], ['"hi', 'String'], ['\n', 'Special'], ['"', 'String'], [');', '']],
      \ [['    ', ''], ['return', 'Statement'], [' ', ''], ['FALSE', 'Constant'], ['; ', ''], ['// ', 'Comment'], ['TODO', 'Todo']],
      \ [['}', '']],
      \ [[' error ', 'ErrorMsg'], [' ', ''], [' warning ', 'WarningMsg'], [' ', ''], [' visual ', 'Visual'], [' ', ''], [' diff + ', 'DiffAdd'], [' ', ''], [' diff - ', 'DiffDelete']],
      \ ]

" ------------------------------------------------------------ text helpers

function! s:split_at(str, n) abort
  if a:str !~# '[^\x20-\x7e]'
    return [strpart(a:str, 0, a:n), strpart(a:str, a:n)]
  endif
  let head = ''
  let width = 0
  let chars = split(a:str, '\zs')
  let i = 0
  while i < len(chars)
    let cw = strdisplaywidth(chars[i], width)
    if width + cw > a:n
      break
    endif
    let head .= chars[i]
    let width += cw
    let i += 1
  endwhile
  let tail = join(chars[i :], '')
  if width < a:n && i < len(chars)
    let cw = strdisplaywidth(chars[i], width)
    let tail = repeat(' ', width + cw - a:n) . join(chars[i + 1 :], '')
  endif
  return [head, tail]
endfunction

function! s:fit(str, n) abort
  let head = s:split_at(a:str, a:n)[0]
  return head . repeat(' ', a:n - strdisplaywidth(head))
endfunction

function! s:cut(str, n) abort
  if strdisplaywidth(a:str) <= a:n
    return a:str
  endif
  return s:split_at(a:str, a:n - 2)[0] . '..'
endfunction

function! s:border(left, right, w) abort
  let left = a:left
  let right = a:right
  if strlen(left) + strlen(right) > a:w - 4
    let right = ''
  endif
  if strlen(left) > a:w - 4
    let left = strpart(left, 0, a:w - 4)
  endif
  return '+-' . left . repeat('-', a:w - 4 - strlen(left) - strlen(right))
        \ . right . '-+'
endfunction

function! s:hl(group, positions, priority) abort
  let pos = filter(copy(a:positions), 'len(v:val) == 1 || v:val[2] > 0')
  let i = 0
  while i < len(pos)
    call matchaddpos(a:group, pos[i : i + 7], a:priority)
    let i += 8
  endwhile
endfunction

" ------------------------------------------------------------------ window

function! s:highlights() abort
  highlight default link CoolorMenuBorder   LineNr
  highlight default link CoolorMenuTitle    Title
  highlight default link CoolorMenuLevel    Search
  highlight default link CoolorMenuFilter   Question
  highlight default link CoolorMenuSelected Visual
  highlight default link CoolorMenuDetail   Comment
  highlight default link CoolorMenuMessage  WarningMsg
  highlight default link CoolorMenuHint     Comment
  highlight default link CoolorMenuMark     Title
  highlight default link CoolorMenuWarn     ErrorMsg
  highlight default link CoolorMenuDim      Comment
  highlight default CoolorMenuCursor term=reverse cterm=reverse gui=reverse
  " The inside of the box hides the syntax of the code under it.
  let cmd = 'highlight CoolorMenuBox'
  for [mode, key] in [['gui', 'guifg'], ['gui', 'guibg'], ['cterm', 'ctermfg'], ['cterm', 'ctermbg']]
    let v = synIDattr(synIDtrans(hlID('Normal')), key =~# 'fg$' ? 'fg#' : 'bg#', mode)
    let cmd .= ' ' . key . '=' . (v ==# '' || v ==# '-1' ? 'NONE' : v)
  endfor
  execute cmd . ' gui=NONE cterm=NONE term=NONE'
endfunction

" A highlight group that shows {hex} as a background color.
function! s:chip(hex) abort
  let name = 'CoolorMenuChip' . a:hex[1 :]
  if !hlexists(name) || synIDattr(hlID(name), 'bg#', 'gui') ==# ''
    execute 'highlight ' . name . ' guibg=' . a:hex . ' ctermbg=' . coolor#theme#engine#cterm(a:hex)
  endif
  return name
endfunction

let s:saved_options = ['showtabline', 'laststatus', 'ruler', 'showcmd']

function! s:open_window() abort
  let st = s:st
  let st.options = {}
  for name in s:saved_options
    let st.options[name] = eval('&' . name)
  endfor
  let syn = &syntax
  noautocmd keepalt tabnew
  set showtabline=0 laststatus=0 noruler noshowcmd
  if !has('gui_running')
    let st.t_ve = &t_ve
    let &t_ve = ''
  endif
  setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted
  setlocal nowrap nonumber nolist nospell nofoldenable
  setlocal nocursorline nocursorcolumn foldcolumn=0 nomodifiable
  if exists('+relativenumber')
    setlocal norelativenumber
  endif
  if exists('+colorcolumn')
    setlocal colorcolumn=
  endif
  if exists('+signcolumn')
    setlocal signcolumn=no
  endif
  if exists('+conceallevel')
    setlocal conceallevel=0
  endif
  silent! execute 'file ' . fnameescape(s:bufname)
  " The copy of the code keeps its syntax: it shows the theme.
  if syn !=# '' && exists('g:syntax_on')
    let &l:syntax = syn
  endif
  let st.bufnr = bufnr('%')
endfunction

function! s:close_window() abort
  let st = s:st
  if has_key(st, 'bufnr') && bufexists(st.bufnr)
    execute 'noautocmd silent! bwipeout! ' . st.bufnr
  endif
  call win_gotoid(st.orig_win)
  " Back in the window of the file, with no autocommand: its style.
  call coolor#accent#refresh()
  for [name, value] in items(get(st, 'options', {}))
    execute 'let &' . name . ' = value'
  endfor
  if has_key(st, 't_ve')
    let &t_ve = st.t_ve
  endif
  silent! execute st.winrest
  redraw
  echo ''
endfunction

function! s:geometry() abort
  let sl = &lines - &cmdheight
  let cols = &columns
  " The box stays on the right, so that the code on the left shows the
  " colors of the theme, even in a small terminal.
  let w = cols < 60 ? cols : cols >= 100 ? min([70, max([60, cols * 45 / 100])])
        \ : max([40, cols / 2])
  let preview = sl >= 26 ? len(s:preview) : 0
  let rows = max([3, sl - 7 - (preview ? preview + 1 : 0)])
  let top = 0
  if w == cols
    " Too narrow for code beside the box: the box takes the bottom half.
    let preview = 0
    let rows = max([3, sl / 2 - 7])
    let top = max([0, sl - rows - 7])
  endif
  return {'sl': sl, 'w': w, 'rows': rows, 'preview': preview,
        \ 'top': top, 'left': cols - w}
endfunction

" ------------------------------------------------------------------ items

function! s:refresh_items() abort
  let st = s:st
  if st.page ==# 'themes'
    let all = map(coolor#theme#names(), '{"name": v:val}')
  elseif st.page ==# 'colors'
    let all = map(copy(coolor#theme#themes#roles()), '{"role": v:val}')
  else
    let all = map(coolor#theme#engine#group_names(), '{"group": v:val}')
  endif
  if st.filter !=# ''
    let f = tolower(st.filter)
    call filter(all, 'stridx(tolower(s:item_words(v:val)), f) >= 0')
  endif
  let st.items = all
  let st.sel = max([0, min([st.sel, len(st.items) - 1])])
endfunction

function! s:item_words(item) abort
  if has_key(a:item, 'name')
    let t = coolor#theme#theme(a:item.name)
    return a:item.name . ' ' . t.background . (t.custom ? ' mine' : '')
          \ . (get(t, 'origin', '') !=# '' ? ' classic ' . t.origin : '')
  endif
  return has_key(a:item, 'role') ? a:item.role : a:item.group
endfunction

function! s:group_spec(name) abort
  let spec = copy(get(coolor#theme#engine#groups(), a:name, {'fg': 'NONE', 'bg': 'NONE', 'attr': ''}))
  return extend(spec, get(s:st.draft.groups, a:name, {}))
endfunction

" One row of the list: [text, [[group, byte start, byte len], ...]]
function! s:row(item, width) abort
  let st = s:st
  if has_key(a:item, 'name')
    let t = coolor#theme#theme(a:item.name)
    let current = get(g:, 'coolor_theme', '') ==# a:item.name
    let hls = [['CoolorMenuMark', 0, current ? 1 : 0]]
    if a:width >= 56
      let text = (current ? '= ' : '  ') . s:fit(s:cut(a:item.name, 16), 16) . ' '
            \ . s:fit(t.background, 6) . s:fit(t.custom ? 'mine' : '', 5)
      call add(hls, ['CoolorMenuDim', 19, 11])
      let roles = ['bg', 'fg'] + s:syntax_roles
    else
      " Narrow: the name, then the background and the syntax colors.
      let text = (current ? '= ' : '  ') . s:fit(s:cut(a:item.name, 11), 11) . ' '
      let roles = ['bg'] + s:syntax_roles
    endif
    for role in roles
      if strlen(text) + 3 > a:width
        break
      endif
      call add(hls, [s:chip(t.palette[role]), strlen(text), 2])
      let text .= '   '
    endfor
    return [text, hls]
  elseif has_key(a:item, 'role')
    let role = a:item.role
    let hex = st.draft.palette[role]
    let base = coolor#theme#theme(st.draft.from)
    let changed = !empty(base) && get(base.palette, role, '') !=# hex
    let text = (changed ? '* ' : '  ') . s:fit(role, 10) . '    ' . hex
    let hls = [['CoolorMenuMark', 0, changed ? 1 : 0], [s:chip(hex), 13, 2]]
    let info = s:contrast_info(role)
    if info[0] !=# ''
      let hls += [[info[1] ? 'CoolorMenuWarn' : 'CoolorMenuDim', strlen(text) + 2, strlen(info[0])]]
      let text .= '  ' . info[0]
    endif
    return [text, hls]
  endif
  let spec = s:group_spec(a:item.group)
  let changed = has_key(st.draft.groups, a:item.group)
  if a:width >= 56
    let text = (changed ? '* ' : '  ') . s:fit(a:item.group, 15) . ' '
          \ . s:fit('fg ' . spec.fg, 13) . s:fit('bg ' . spec.bg, 13) . spec.attr
  else
    let text = (changed ? '* ' : '  ') . s:fit(a:item.group, 13) . ' '
          \ . s:fit(spec.fg, 8) . ' ' . s:fit(spec.bg, 8) . ' ' . spec.attr
  endif
  return [text, [['CoolorMenuMark', 0, changed ? 1 : 0], [a:item.group, 2, strlen(a:item.group)]]]
endfunction

" ['7.1:1', too low] for a role of the palette being edited.
function! s:contrast_info(role) abort
  let p = s:st.draft.palette
  if index(['bg', 'bg_alt'], a:role) >= 0
    return ['', 0]
  elseif a:role ==# 'bg_sel'
    let c = coolor#theme#color#contrast(p.fg, p.bg_sel)
    return [printf('%.1f:1 with fg', c), c < 4.5]
  endif
  let c = coolor#theme#color#contrast(p[a:role], p.bg)
  let need = a:role ==# 'fg' ? 7.0 : a:role ==# 'comment' ? 3.0 : a:role ==# 'line' ? 2.0 : 4.5
  return [printf('%.1f:1', c), c < need]
endfunction

" The two lines of details about the selected item.
function! s:details(width) abort
  let st = s:st
  if empty(st.items)
    return [st.filter ==# '' ? '' : 'Nothing matches "' . st.filter . '".', '']
  endif
  let item = st.items[st.sel]
  if has_key(item, 'name')
    let t = coolor#theme#theme(item.name)
    let p = t.palette
    let worst = 21.0
    for role in s:syntax_roles
      let c = coolor#theme#color#contrast(p[role], p.bg)
      let worst = c < worst ? c : worst
    endfor
    let from = t.custom ? 'yours' . (t.base !=# '' ? ', based on ' . t.base : '')
          \ . ' (' . fnamemodify(coolor#theme#store#file(t.name), ':~') . ')'
          \ : get(t, 'origin', '') !=# '' ? 'the colors of ' . t.origin : 'comes with vim-coolor'
    return [s:cut(toupper(t.background[0]) . t.background[1 :] . ' theme, ' . from, a:width),
          \ printf('Contrast: text %.1f:1, syntax %.1f:1 or more', coolor#theme#color#contrast(p.fg, p.bg), worst)]
  elseif has_key(item, 'role')
    let role = item.role
    let line2 = ''
    if index(s:syntax_roles, role) >= 0
      let near = ''
      let best = 9.0
      for other in s:syntax_roles
        if other !=# role
          let d = coolor#theme#color#distance(st.draft.palette[role], st.draft.palette[other])
          if d < best
            let best = d
            let near = other
          endif
        endif
      endfor
      let line2 = printf('Closest syntax color: %s (%.3f%s)', near, best,
            \ best < 0.075 ? ', too close: hard to tell apart' : ', easy to tell apart')
    endif
    return [s:cut(role . ': ' . s:role_doc[role], a:width), s:cut(line2, a:width)]
  endif
  let spec = s:group_spec(item.group)
  return [s:cut(item.group . ': fg ' . spec.fg . ', bg ' . spec.bg
        \ . (spec.attr ==# '' ? '' : ', ' . spec.attr), a:width),
        \ s:cut(a:width >= 50 ? 'f/F fg  b/B bg  1 bold 2 italic 3 underline 4 curl'
        \ : 'f/F fg  b/B bg  1-4 style', a:width)]
endfunction

function! s:hints(...) abort
  if a:0 && a:1
    return s:st.filtering ? ' <CR> done ' : s:st.page !=# 'themes' ? ' w save  <Tab> page  q quit '
          \ : s:st.orig_ft ==# '' ? ' <CR> use  e edit  q quit '
          \ : ' <CR> ' . s:st.orig_ft . '  A all  R default  q quit '
  endif
  if s:st.filtering
    return ' <CR> done  <Esc> clear '
  elseif s:st.page ==# 'themes'
    return s:st.orig_ft ==# '' ? ' <CR> use  e edit a copy  / filter  q cancel '
          \ : ' <CR> ' . s:st.orig_ft . '  A all files  R default  e edit  / filter  q cancel '
  elseif s:st.page ==# 'colors'
    return ' +/- light  </> hue  s/S vivid  <CR> type  w save  <Tab> groups '
  endif
  return ' f/b colors  1-4 style  r reset  w save  <Tab> colors '
endfunction

" ----------------------------------------------------------------- render

function! s:render() abort
  let st = s:st
  call s:highlights()
  let g = s:geometry()
  let inner = g.w - 4
  if st.sel < st.offset
    let st.offset = st.sel
  elseif st.sel >= st.offset + g.rows
    let st.offset = st.sel - g.rows + 1
  endif
  let st.offset = max([0, min([st.offset, len(st.items) - g.rows])])

  if st.page ==# 'themes'
    let title = ' Coolor '
    let level = ' THEMES '
  else
    let title = ' Coolor: ' . st.draft.name . (st.modified ? ' (modified)' : '') . ' '
    let level = st.page ==# 'colors' ? ' COLORS ' : ' GROUPS '
  endif
  let box = [s:border(title, level, g.w)]
  let hls = [['CoolorMenuTitle', 0, 2, strlen(title)],
        \ ['CoolorMenuLevel', 0, g.w - 2 - strlen(level), strlen(level)]]
  if st.filtering || st.filter !=# ''
    call add(box, '| ' . s:fit('/ ' . st.filter, inner) . ' |')
    call add(hls, ['CoolorMenuFilter', 1, 2, 1])
  else
    call add(box, '| ' . s:fit('/ to filter', inner) . ' |')
    call add(hls, ['CoolorMenuHint', 1, 2, 11])
  endif
  call add(box, '+' . repeat('-', g.w - 2) . '+')
  for i in range(g.rows)
    let idx = st.offset + i
    let text = ''
    if idx < len(st.items)
      let [text, parts] = s:row(st.items[idx], inner)
      let text = s:fit(text, inner)
      if idx == st.sel
        call add(hls, ['CoolorMenuSelected', len(box), 1, strlen(text) + 2])
      endif
      for [group, start, len] in parts
        " On the selected row only the color chips keep their own colors.
        if idx != st.sel || group =~# '^CoolorMenuChip'
          call add(hls, [group, len(box), 2 + start, min([len, strlen(text) - start])])
        endif
      endfor
    endif
    call add(box, '| ' . text . ' |')
  endfor
  call add(box, '+' . repeat('-', g.w - 2) . '+')
  for line in s:details(inner)
    call add(hls, ['CoolorMenuDetail', len(box), 2, strlen(s:fit(line, inner))])
    call add(box, '| ' . s:fit(line, inner) . ' |')
  endfor
  if g.preview
    call add(box, '+' . repeat('-', g.w - 2) . '+')
    let lnum = 0
    for parts in s:preview
      let lnum += 1
      let text = printf('%2d ', lnum)
      let row = len(box)
      call add(hls, [lnum == 4 ? 'CursorLineNr' : 'LineNr', row, 2, 3])
      for [str, group] in parts
        if group !=# ''
          call add(hls, [group, row, 2 + strlen(text), strlen(str)])
        endif
        let text .= str
      endfor
      if lnum == 4
        call add(hls, ['CursorLine', row, 5, inner - 3])
      endif
      call add(box, '| ' . s:fit(text, inner) . ' |')
    endfor
  endif
  if st.message !=# ''
    let left = ' ' . s:cut(st.message, g.w - 8) . ' '
    call add(box, s:border(left, '', g.w))
    call add(hls, ['CoolorMenuMessage', len(box) - 1, 2, strlen(left)])
  else
    let left = ' ' . (empty(st.items) ? 0 : st.sel + 1) . '/' . len(st.items) . ' '
    let hints = s:hints()
    if strlen(left) + strlen(hints) + 4 > g.w
      let hints = s:hints(1)
    endif
    if strlen(left) + strlen(hints) + 4 > g.w
      let hints = ' q quit '
    endif
    call add(box, s:border(left, hints, g.w))
  endif

  " Draw the box over the copy of the code.
  let lines = st.bg[0 : g.sl - 1]
  while len(lines) < g.sl
    call add(lines, '')
  endwhile
  let cols = []
  for i in range(len(box))
    let row = g.top + i
    if row >= g.sl
      break
    endif
    let [head, tail] = s:split_at(lines[row], g.left + g.w)
    let left = s:fit(head, g.left)
    let lines[row] = left . box[i] . s:split_at(tail, 0)[1]
    call add(cols, strlen(left) + 1)
  endfor
  setlocal modifiable
  call setline(1, lines)
  if line('$') > len(lines)
    silent execute (len(lines) + 1) . ',$delete _'
  endif
  setlocal nomodifiable

  call clearmatches()
  let border = []
  let inside = []
  for i in range(len(cols))
    let lnum = g.top + i + 1
    call add(inside, [lnum, cols[i], strlen(box[i])])
    if box[i] =~# '^+'
      call add(border, [lnum, cols[i], strlen(box[i])])
    else
      call add(border, [lnum, cols[i], 1])
      call add(border, [lnum, cols[i] + strlen(box[i]) - 1, 1])
    endif
  endfor
  call s:hl('CoolorMenuBox', inside, 10)
  call s:hl('CoolorMenuBorder', border, 11)
  for [group, i, col, len] in hls
    if i < len(cols)
      let prio = group ==# 'CursorLine' ? 11 : group ==# 'CoolorMenuSelected' ? 13
            \ : group =~# '^CoolorMenuChip' ? 14 : 12
      call s:hl(group, [[g.top + i + 1, cols[i] + col, len]], prio)
    endif
  endfor
  if st.filtering && len(cols) > 1
    let col = cols[1] + 4 + strlen(st.filter)
    call s:hl('CoolorMenuCursor', [[g.top + 2, col, 1]], 14)
    call cursor(g.top + 2, col)
  elseif len(cols) > 3 + st.sel - st.offset
    call cursor(g.top + 4 + st.sel - st.offset, cols[0] + 2)
  endif
  redraw
endfunction

" ---------------------------------------------------------------- actions

function! s:preview_selected() abort
  let st = s:st
  if st.page ==# 'themes' && !empty(st.items)
    call s:apply(coolor#theme#theme(st.items[st.sel].name))
  elseif st.page !=# 'themes'
    call s:apply(st.draft)
  endif
endfunction

function! s:confirm(question) abort
  let s:st.message = a:question . ' (y/n)'
  call s:render()
  let c = getchar()
  let s:st.message = ''
  return type(c) == type(0) && nr2char(c) ==? 'y'
endfunction

" Ask a question on the command line, with the real cursor visible.
function! s:ask(prompt, text) abort
  if has_key(s:st, 't_ve')
    let &t_ve = s:st.t_ve
  endif
  try
    return inputdialog(a:prompt, a:text, "\n")
  finally
    if has_key(s:st, 't_ve')
      let &t_ve = ''
    endif
  endtry
endfunction

" Start editing a copy of the theme {name}.
function! s:edit(name) abort
  let st = s:st
  let t = coolor#theme#theme(a:name)
  let st.draft = {'name': t.custom ? t.name : 'my-' . t.name,
        \ 'from': t.name, 'base': t.custom && t.base !=# '' ? t.base : t.name,
        \ 'custom': t.custom, 'background': t.background,
        \ 'palette': copy(t.palette), 'groups': deepcopy(t.groups)}
  let st.modified = 0
  let st.theme_sel = st.sel
  let st.theme_filter = st.filter
  let st.page = 'colors'
  let st.filter = ''
  let st.sel = 0
  let st.offset = 0
  call s:refresh_items()
  call s:apply(st.draft)
endfunction

function! s:leave_editor() abort
  let st = s:st
  if st.modified && !s:confirm('Forget the changes made to ' . st.draft.name . '?')
    return
  endif
  let st.page = 'themes'
  let st.filter = get(st, 'theme_filter', '')
  let st.sel = get(st, 'theme_sel', 0)
  call s:refresh_items()
  call s:preview_selected()
endfunction

function! s:set_color(role, hex) abort
  let st = s:st
  let st.draft.palette[a:role] = a:hex
  let st.modified = 1
  call s:apply(st.draft)
endfunction

function! s:adjust(role, dl, dc, dh) abort
  call s:set_color(a:role, coolor#theme#color#adjust(s:st.draft.palette[a:role], a:dl, a:dc, a:dh))
endfunction

function! s:type_color(role) abort
  let answer = s:ask(a:role . ' (#rrggbb): ', s:st.draft.palette[a:role])
  if answer ==# "\n"
    return
  endif
  let answer = substitute(answer, '^\s*#\=\(\x\{6}\)\s*$', '#\1', '')
  if !coolor#theme#color#valid(answer)
    let s:st.message = 'Error: "' . answer . '" is not a color like #1a2b3c'
    return
  endif
  call s:set_color(a:role, tolower(answer))
endfunction

let s:attrs = {'1': 'bold', '2': 'italic', '3': 'underline', '4': 'undercurl'}

" Change a highlight group: {what} is 'fg', 'bg' or an attribute.
function! s:change_group(name, what, delta) abort
  let st = s:st
  let spec = s:group_spec(a:name)
  if a:what ==# 'fg' || a:what ==# 'bg'
    let choices = ['NONE'] + coolor#theme#themes#roles()
    let i = index(choices, spec[a:what])
    let spec[a:what] = choices[(i + a:delta + len(choices)) % len(choices)]
  else
    let attrs = filter(split(spec.attr, ','), 'v:val !=# ""')
    let i = index(attrs, a:what)
    if i >= 0
      call remove(attrs, i)
    else
      call add(attrs, a:what)
    endif
    let spec.attr = join(attrs, ',')
  endif
  let st.draft.groups[a:name] = spec
  let st.modified = 1
  call s:apply(st.draft)
endfunction

function! s:reset_item(item) abort
  let st = s:st
  let base = coolor#theme#theme(st.draft.from)
  if has_key(a:item, 'role')
    call s:set_color(a:item.role, base.palette[a:item.role])
  elseif has_key(st.draft.groups, a:item.group)
    call remove(st.draft.groups, a:item.group)
    if has_key(base.groups, a:item.group)
      let st.draft.groups[a:item.group] = copy(base.groups[a:item.group])
    endif
    let st.modified = 1
    call s:apply(st.draft)
  endif
endfunction

" Save the theme being edited, under a name to choose.
function! s:save_draft() abort
  let st = s:st
  let name = s:ask('Save the theme as: ', st.draft.name)
  if name ==# "\n" || name ==# ''
    return
  endif
  let name = substitute(name, '^\s\+\|\s\+$', '', 'g')
  if name !~# '^[A-Za-z0-9_-]\+$'
    let st.message = 'Error: use only letters, digits, - and _ in the name'
    return
  endif
  if s:is_builtin(name)
    let st.message = 'Error: "' . name . '" comes with vim-coolor: choose another name'
    return
  endif
  if has_key(s:user, name) && name !=# st.draft.from
        \ && !s:confirm('Replace your theme ' . name . '?')
    return
  endif
  let theme = {'base': st.draft.base ==# name ? '' : st.draft.base,
        \ 'background': st.draft.background,
        \ 'palette': st.draft.palette, 'groups': st.draft.groups}
  let err = coolor#theme#store#save(name, theme)
  if err !=# ''
    let st.message = 'Error: ' . err
    return
  endif
  call coolor#theme#define(name, deepcopy(theme))
  let st.draft.name = name
  let st.draft.from = name
  let st.draft.custom = 1
  let st.modified = 0
  let g:coolor_theme = name
  let st.chosen = name
  let err = coolor#theme#store#write_vimrc()
  let st.message = err ==# '' ? 'Saved ' . fnamemodify(coolor#theme#store#file(name), ':~')
        \ . ' and chose it' : 'Error: ' . err
endfunction

function! s:delete_theme(name) abort
  let st = s:st
  if !s:confirm('Delete your theme ' . a:name . '?')
    return
  endif
  let base = get(coolor#theme#theme(a:name), 'base', '')
  if !coolor#theme#store#delete(a:name)
    let st.message = 'Error: cannot delete ' . coolor#theme#store#file(a:name)
    return
  endif
  call remove(s:user, a:name)
  if get(g:, 'coolor_theme', '') ==# a:name
    let g:coolor_theme = s:is_builtin(base) ? base : 'ember'
    let st.chosen = g:coolor_theme
    call coolor#theme#store#write_vimrc()
  endif
  let st.message = 'Deleted ' . a:name
  call s:refresh_items()
  call s:preview_selected()
endfunction

function! s:toggle_option(name) abort
  let g:{a:name} = !get(g:, a:name, a:name ==# 'coolor_italic' ? 1 : 0)
  call s:preview_selected()
  let err = coolor#theme#store#write_vimrc()
  let s:st.message = err !=# '' ? 'Error: ' . err
        \ : substitute(a:name, 'coolor_', '', '') . ': ' . (g:{a:name} ? 'on' : 'off') . ' (saved)'
endfunction

" -------------------------------------------------------------- main loop

let s:down = {"j": 1, "\<Down>": 1, "\<C-n>": 1, "\<C-j>": 1}
let s:up = {"k": 1, "\<Up>": 1, "\<C-p>": 1, "\<C-k>": 1}

" Read keys until a theme is chosen ('use') or the menu is cancelled ('').
function! s:loop() abort
  let st = s:st
  while 1
    call s:render()
    try
      let c = getchar()
    catch /^Vim:Interrupt$/
      return ''
    endtry
    let key = type(c) == type(0) ? nr2char(c) : c
    let st.message = ''
    let item = empty(st.items) ? {} : st.items[st.sel]
    let old_sel = st.sel

    if st.filtering
      if key ==# "\<CR>"
        let st.filtering = 0
      elseif key ==# "\<Esc>" || key ==# "\<C-c>"
        let st.filtering = 0
        let st.filter = ''
      elseif key ==# "\<BS>" || key ==# "\<C-h>"
        let st.filter = substitute(st.filter, '.$', '', '')
      elseif key ==# "\<C-u>"
        let st.filter = ''
      elseif type(c) == type(0) && c >= 32 && c != 127
        let st.filter .= key
      endif
      let st.sel = 0
      call s:refresh_items()
      if st.page ==# 'themes'
        call s:preview_selected()
      endif
      continue
    endif

    if has_key(s:down, key)
      let st.sel = min([st.sel + 1, len(st.items) - 1])
    elseif has_key(s:up, key)
      let st.sel = max([st.sel - 1, 0])
    elseif key ==# 'g' || key ==# "\<Home>"
      let st.sel = 0
    elseif key ==# 'G' || key ==# "\<End>"
      let st.sel = max([0, len(st.items) - 1])
    elseif key ==# "\<C-d>" || key ==# "\<PageDown>"
      let st.sel = min([st.sel + s:geometry().rows, len(st.items) - 1])
    elseif key ==# "\<C-u>" || key ==# "\<PageUp>"
      let st.sel = max([st.sel - s:geometry().rows, 0])
    elseif key ==# '/'
      let st.filtering = 1
    elseif st.page ==# 'themes'
      if key ==# 'q' || key ==# "\<Esc>" || key ==# "\<C-c>"
        if key ==# "\<Esc>" && st.filter !=# ''
          let st.filter = ''
          call s:refresh_items()
          call s:preview_selected()
        else
          return ''
        endif
      elseif empty(item)
        continue
      elseif key ==# "\<CR>"
        let st.chosen = item.name
        return 'use'
      elseif key ==# 'A'
        let st.chosen = item.name
        return 'all'
      elseif key ==# 'R' && st.orig_ft !=# ''
        return 'reset'
      elseif key ==# 'e' || key ==# 'n' || key ==# "\<Tab>"
        call s:edit(item.name)
      elseif key ==# 'D'
        if coolor#theme#theme(item.name).custom
          call s:delete_theme(item.name)
        else
          let st.message = item.name . ' comes with vim-coolor and cannot be deleted'
        endif
      elseif key ==# 'i'
        call s:toggle_option('coolor_italic')
      elseif key ==# 't'
        call s:toggle_option('coolor_transparent')
      endif
    else
      if key ==# 'q' || key ==# "\<Esc>" || key ==# "\<C-c>"
        if key ==# "\<Esc>" && st.filter !=# ''
          let st.filter = ''
          call s:refresh_items()
        else
          call s:leave_editor()
          " Opened with :CoolorEdit: leaving the editor closes the menu.
          if st.page ==# 'themes' && get(st, 'direct', 0)
            return ''
          endif
        endif
      elseif key ==# "\<Tab>"
        let st.page = st.page ==# 'colors' ? 'groups' : 'colors'
        let st.filter = ''
        let st.sel = 0
        let st.offset = 0
        call s:refresh_items()
      elseif key ==# 'w'
        call s:save_draft()
      elseif empty(item)
        continue
      elseif key ==# 'r'
        call s:reset_item(item)
      elseif st.page ==# 'colors'
        let role = item.role
        if key ==# '+' || key ==# '='
          call s:adjust(role, 0.02, 0.0, 0.0)
        elseif key ==# '-'
          call s:adjust(role, -0.02, 0.0, 0.0)
        elseif key ==# '>' || key ==# '.'
          call s:adjust(role, 0.0, 0.0, 8.0)
        elseif key ==# '<' || key ==# ','
          call s:adjust(role, 0.0, 0.0, -8.0)
        elseif key ==# 's'
          call s:adjust(role, 0.0, 0.01, 0.0)
        elseif key ==# 'S'
          call s:adjust(role, 0.0, -0.01, 0.0)
        elseif key ==# "\<CR>"
          call s:type_color(role)
        endif
      else
        if key ==# 'f' || key ==# 'F'
          call s:change_group(item.group, 'fg', key ==# 'f' ? 1 : -1)
        elseif key ==# 'b' || key ==# 'B'
          call s:change_group(item.group, 'bg', key ==# 'b' ? 1 : -1)
        elseif has_key(s:attrs, key)
          call s:change_group(item.group, s:attrs[key], 0)
        endif
      endif
    endif
    if st.page ==# 'themes' && st.sel != old_sel
      call s:preview_selected()
    endif
  endwhile
endfunction

" ------------------------------------------------------------------- open

" Open the menu. With {name}, edit a copy of that theme directly.
function! coolor#theme#open(name, edit, ...) abort
  " The file type the choice is for: none with :Coolor! (every file).
  let ft = (a:0 && a:1) || &buftype !=# '' ? '' : &filetype
  if getcmdwintype() !=# ''
    echohl ErrorMsg | echo 'Coolor: not available in the command-line window' | echohl None
    return
  endif
  call s:load_user(1)
  if a:name !=# '' && empty(coolor#theme#theme(a:name))
    echohl ErrorMsg | echo 'Coolor: unknown theme "' . a:name . '"' | echohl None
    return
  endif
  if a:name !=# '' && !a:edit
    call coolor#theme#use(a:name, 1, ft)
    return
  endif
  let s:st = {'page': 'themes', 'filter': '', 'filtering': 0, 'message': '',
        \ 'sel': 0, 'offset': 0, 'items': [], 'modified': 0, 'chosen': '',
        \ 'orig_win': win_getid(), 'winrest': winrestcmd(), 'orig_ft': ft,
        \ 'orig_colors': (exists('g:colors_name') ? g:colors_name : ''), 'orig_bg': &background}
  let first = line('w0')
  let ts = repeat(' ', &tabstop)
  let s:st.bg = map(getline(first, first + &lines), 'substitute(v:val, "\t", ts, "g")')
  call s:refresh_items()
  let current = index(coolor#theme#names(), coolor#theme#for_buffer())
  let s:st.sel = current < 0 ? 0 : current

  let result = ''
  call s:open_window()
  try
    if a:name !=# ''
      call s:edit(a:name)
      let s:st.direct = 1
    endif
    let result = s:loop()
  finally
    call s:close_window()
  endtry

  let st = s:st
  if result ==# 'use' || result ==# 'all'
    let err = coolor#theme#use(st.chosen, 1, result ==# 'all' ? '' : st.orig_ft)
    if err !=# ''
      echohl ErrorMsg | echomsg 'Coolor: ' . err | echohl None
    endif
  elseif result ==# 'reset'
    let err = coolor#theme#reset(st.orig_ft, 1)
    if err !=# ''
      echohl ErrorMsg | echomsg 'Coolor: ' . err | echohl None
    endif
  elseif st.chosen !=# ''
    " A theme was saved in the editor: keep it, like <CR>.
    call coolor#theme#use(st.chosen, 0, st.orig_ft)
  elseif st.orig_colors ==# 'coolor'
    colorscheme coolor
  elseif st.orig_colors !=# ''
    execute 'silent! colorscheme ' . fnameescape(st.orig_colors)
  else
    unlet! g:colors_name
    let &background = st.orig_bg
    highlight clear
    if exists('g:syntax_on')
      syntax reset
    endif
  endif
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
