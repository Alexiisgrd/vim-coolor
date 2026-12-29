" autoload/coolor/theme/engine.vim - turn a palette into highlight groups
" License: MIT (see LICENSE)

let s:save_cpo = &cpo
set cpo&vim

" Group: [foreground role, background role, attributes]
" The coolor* groups are the markup groups of vim-coolor (headings, links,
" code...); html* are used by the Markdown and HTML syntax files of Vim.
" Roles are the palette entries, plus the computed diff_* backgrounds.
" 'NONE' means no color (the Normal background shows through).
let s:groups = [
      \ ['Normal', 'fg', 'bg', ''],
      \ ['Comment', 'comment', 'NONE', 'italic'],
      \ ['Constant', 'number', 'NONE', ''],
      \ ['String', 'string', 'NONE', ''],
      \ ['Character', 'string', 'NONE', ''],
      \ ['Number', 'number', 'NONE', ''],
      \ ['Boolean', 'number', 'NONE', ''],
      \ ['Float', 'number', 'NONE', ''],
      \ ['Identifier', 'fg', 'NONE', ''],
      \ ['Function', 'func', 'NONE', ''],
      \ ['Statement', 'keyword', 'NONE', ''],
      \ ['Conditional', 'keyword', 'NONE', ''],
      \ ['Repeat', 'keyword', 'NONE', ''],
      \ ['Label', 'keyword', 'NONE', ''],
      \ ['Operator', 'fg', 'NONE', ''],
      \ ['Keyword', 'keyword', 'NONE', ''],
      \ ['Exception', 'keyword', 'NONE', ''],
      \ ['PreProc', 'preproc', 'NONE', ''],
      \ ['Include', 'preproc', 'NONE', ''],
      \ ['Define', 'preproc', 'NONE', ''],
      \ ['Macro', 'preproc', 'NONE', ''],
      \ ['PreCondit', 'preproc', 'NONE', ''],
      \ ['Type', 'type', 'NONE', ''],
      \ ['StorageClass', 'type', 'NONE', ''],
      \ ['Structure', 'type', 'NONE', ''],
      \ ['Typedef', 'type', 'NONE', ''],
      \ ['Special', 'special', 'NONE', ''],
      \ ['SpecialChar', 'special', 'NONE', ''],
      \ ['Tag', 'func', 'NONE', ''],
      \ ['Delimiter', 'fg', 'NONE', ''],
      \ ['SpecialComment', 'special', 'NONE', ''],
      \ ['Debug', 'warning', 'NONE', ''],
      \ ['Underlined', 'func', 'NONE', 'underline'],
      \ ['Ignore', 'line', 'NONE', ''],
      \ ['Error', 'error', 'NONE', 'bold'],
      \ ['Todo', 'accent', 'NONE', 'bold'],
      \ ['LineNr', 'line', 'NONE', ''],
      \ ['CursorLineNr', 'accent', 'bg_alt', 'bold'],
      \ ['CursorLine', 'NONE', 'bg_alt', ''],
      \ ['CursorColumn', 'NONE', 'bg_alt', ''],
      \ ['ColorColumn', 'NONE', 'bg_alt', ''],
      \ ['SignColumn', 'line', 'NONE', ''],
      \ ['FoldColumn', 'line', 'NONE', ''],
      \ ['Folded', 'comment', 'bg_alt', ''],
      \ ['NonText', 'line', 'NONE', ''],
      \ ['EndOfBuffer', 'line', 'NONE', ''],
      \ ['SpecialKey', 'line', 'NONE', ''],
      \ ['Conceal', 'comment', 'NONE', ''],
      \ ['VertSplit', 'line', 'NONE', ''],
      \ ['StatusLine', 'fg', 'bg_sel', 'bold'],
      \ ['StatusLineNC', 'comment', 'bg_alt', ''],
      \ ['TabLine', 'comment', 'bg_alt', ''],
      \ ['TabLineFill', 'NONE', 'bg_alt', ''],
      \ ['TabLineSel', 'fg', 'bg', 'bold'],
      \ ['Pmenu', 'fg', 'bg_alt', ''],
      \ ['PmenuSel', 'bg', 'accent', 'bold'],
      \ ['PmenuSbar', 'NONE', 'bg_sel', ''],
      \ ['PmenuThumb', 'NONE', 'line', ''],
      \ ['WildMenu', 'bg', 'accent', 'bold'],
      \ ['Visual', 'NONE', 'bg_sel', ''],
      \ ['VisualNOS', 'NONE', 'bg_sel', ''],
      \ ['Search', 'bg', 'accent', ''],
      \ ['IncSearch', 'bg', 'warning', 'bold'],
      \ ['MatchParen', 'accent', 'bg_sel', 'bold'],
      \ ['QuickFixLine', 'NONE', 'bg_sel', 'bold'],
      \ ['Title', 'accent', 'NONE', 'bold'],
      \ ['Directory', 'func', 'NONE', ''],
      \ ['ErrorMsg', 'error', 'NONE', 'bold'],
      \ ['WarningMsg', 'warning', 'NONE', ''],
      \ ['MoreMsg', 'ok', 'NONE', 'bold'],
      \ ['ModeMsg', 'fg', 'NONE', 'bold'],
      \ ['Question', 'ok', 'NONE', ''],
      \ ['SpellBad', 'error', 'NONE', 'undercurl'],
      \ ['SpellCap', 'warning', 'NONE', 'undercurl'],
      \ ['SpellRare', 'special', 'NONE', 'undercurl'],
      \ ['SpellLocal', 'type', 'NONE', 'undercurl'],
      \ ['DiffAdd', 'NONE', 'diff_add', ''],
      \ ['DiffChange', 'NONE', 'diff_change', ''],
      \ ['DiffDelete', 'error', 'diff_delete', ''],
      \ ['DiffText', 'NONE', 'diff_text', 'bold,underline'],
      \ ['diffAdded', 'ok', 'NONE', ''],
      \ ['diffRemoved', 'error', 'NONE', ''],
      \ ['diffChanged', 'warning', 'NONE', ''],
      \ ['Cursor', 'bg', 'fg', ''],
      \ ['lCursor', 'bg', 'fg', ''],
      \ ['coolorHeading', 'accent', 'NONE', 'bold'],
      \ ['coolorBold', 'fg', 'NONE', 'bold'],
      \ ['coolorItalic', 'fg', 'NONE', 'italic'],
      \ ['coolorBoldItalic', 'fg', 'NONE', 'bold,italic'],
      \ ['coolorUnderline', 'fg', 'NONE', 'underline'],
      \ ['coolorLink', 'func', 'NONE', 'underline'],
      \ ['coolorUrl', 'comment', 'NONE', ''],
      \ ['coolorCode', 'string', 'NONE', ''],
      \ ['coolorList', 'keyword', 'NONE', ''],
      \ ['coolorQuote', 'comment', 'NONE', 'italic'],
      \ ['coolorMath', 'special', 'NONE', ''],
      \ ['htmlBold', 'fg', 'NONE', 'bold'],
      \ ['htmlItalic', 'fg', 'NONE', 'italic'],
      \ ['htmlBoldItalic', 'fg', 'NONE', 'bold,italic'],
      \ ['htmlUnderline', 'fg', 'NONE', 'underline'],
      \ ]

let s:links = [['StatusLineTerm', 'StatusLine'], ['StatusLineTermNC', 'StatusLineNC'],
      \ ['CursorIM', 'Cursor'], ['ToolbarLine', 'TabLineFill'], ['ToolbarButton', 'TabLineSel']]

" Default groups: {name: {'fg': role, 'bg': role, 'attr': attributes}}
function! coolor#theme#engine#groups() abort
  let res = {}
  for [name, fg, bg, attr] in s:groups
    let res[name] = {'fg': fg, 'bg': bg, 'attr': attr}
  endfor
  return res
endfunction

function! coolor#theme#engine#group_names() abort
  return map(copy(s:groups), 'v:val[0]')
endfunction

" The palette plus the computed colors. The diffs: a background tinted
" enough to be seen, the text keeping the colors of the code (Vim keeps
" them in a diff); the changed text: a stronger tint, bold and underlined.
function! coolor#theme#engine#colors(palette) abort
  let p = copy(a:palette)
  let p.diff_add = coolor#theme#color#blend(p.bg, p.ok, 0.30)
  let p.diff_change = coolor#theme#color#blend(p.bg, p.warning, 0.22)
  let p.diff_delete = coolor#theme#color#blend(p.bg, p.error, 0.30)
  let p.diff_text = coolor#theme#color#blend(p.bg, p.warning, 0.50)
  return p
endfunction

" In 256 colors, these backgrounds keep their hue: the nearest color would
" often be a grey, the same as the background.
" Role: [the color of its hue, the range of the hue]: green, yellow,
" red, so that the three are never alike.
let s:tinted = {'diff_add': ['ok', 135, 150], 'diff_change': ['warning', 70, 105],
      \ 'diff_delete': ['error', 15, 35], 'diff_text': ['warning', 55, 90]}

" How many colors the terminal has: 'gui' (24 bits), 256, 16 or 8.
" In 16 and 8 colors, the nearest color of a tint is a grey: the diffs take
" the colors of the terminal instead (dark, or the bright ones on a light
" background).
let s:basic = {'diff_add': [2, 10], 'diff_change': [3, 11], 'diff_delete': [1, 9],
      \ 'diff_text': [5, 13]}

function! s:mode() abort
  if has('gui_running') || (exists('+termguicolors') && &termguicolors)
    return 'gui'
  endif
  return &t_Co >= 256 ? 256 : &t_Co >= 16 ? 16 : 8
endfunction

function! s:cterm(hex, mode) abort
  return a:mode ==# 'gui' || a:mode == 256 ? coolor#theme#color#to256(a:hex)
        \ : coolor#theme#color#to16(a:hex, a:mode)
endfunction

" The terminal color number for {hex}, in the current color mode.
function! coolor#theme#engine#cterm(hex) abort
  return s:cterm(a:hex, s:mode())
endfunction

" The 256 color number of a diff background. The changed text never takes
" the color of its changed line.
function! s:tint(role, colors) abort
  let [tint, low, high] = s:tinted[a:role]
  let avoid = a:role ==# 'diff_text' ? s:tint('diff_change', a:colors) : -1
  return coolor#theme#color#tint256(a:colors[a:role], a:colors[tint], low, high, avoid)
endfunction

" The ':highlight' command of one group.
function! s:hi_command(name, spec, colors, mode, opts) abort
  let cmd = 'highlight ' . a:name
  for [key, role] in [['fg', a:spec.fg], ['bg', a:spec.bg]]
    let hex = get(a:colors, role, '')
    let tinted = key ==# 'bg' && has_key(s:tinted, role)
          \ && (a:mode ==# 'gui' || a:mode == 256)
    " Transparent: no background in the terminal for Normal and alike.
    if key ==# 'bg' && a:opts.transparent && (role ==# 'bg' || a:name ==# 'Normal')
          \ && a:mode !=# 'gui'
      let hex = ''
    endif
    if hex ==# ''
      let cmd .= ' gui' . key . '=NONE cterm' . key . '=NONE'
    else
      if tinted
        let nr = s:tint(role, a:colors)
      elseif key ==# 'bg' && has_key(s:basic, role)
        let light = a:mode == 16 && coolor#theme#color#luminance(a:colors.bg) > 0.4
        let nr = s:basic[role][light ? 1 : 0]
      else
        let nr = s:cterm(hex, a:mode)
      endif
      let cmd .= ' gui' . key . '=' . hex . ' cterm' . key . '=' . nr
    endif
  endfor
  let attrs = filter(split(a:spec.attr, ','), 'v:val !=# ""')
  if !a:opts.italic
    call filter(attrs, 'v:val !=# "italic"')
  endif
  let gui = empty(attrs) ? 'NONE' : join(attrs, ',')
  let term = map(copy(attrs), 'v:val ==# "undercurl" ? "underline" : v:val')
  if !a:opts.cterm_italic
    call filter(term, 'v:val !=# "italic"')
  endif
  let term = empty(term) ? 'NONE' : join(uniq(sort(term)), ',')
  let cmd .= ' gui=' . gui . ' cterm=' . term . ' term=' . term
  if a:spec.attr =~# 'undercurl'
    let cmd .= ' guisp=' . get(a:colors, a:spec.fg, 'NONE')
  endif
  return cmd
endfunction

" All the ':highlight' commands of a theme.
function! coolor#theme#engine#commands(theme, ...) abort
  let mode = a:0 ? a:1 : s:mode()
  let colors = coolor#theme#engine#colors(a:theme.palette)
  let groups = coolor#theme#engine#groups()
  for [name, spec] in items(get(a:theme, 'groups', {}))
    let groups[name] = extend(get(groups, name, {'fg': 'NONE', 'bg': 'NONE', 'attr': ''}),
          \ spec)
  endfor
  let opts = {'italic': get(g:, 'coolor_italic', 1),
        \ 'transparent': get(g:, 'coolor_transparent', 0)}
  " Some old terminals show italic as reverse video: only use it when the
  " terminal says it knows italic.
  let opts.cterm_italic = opts.italic && exists('&t_ZH') && &t_ZH !=# ''
  let res = []
  for name in sort(keys(groups))
    call add(res, s:hi_command(name, groups[name], colors, mode, opts))
  endfor
  for [from, to] in s:links
    call add(res, 'highlight! link ' . from . ' ' . to)
  endfor
  return res
endfunction

" Apply a theme: {'background': 'dark'|'light', 'palette': {...}, 'groups': {...}}
function! coolor#theme#engine#apply(theme) abort
  " Without g:colors_name, setting 'background' does not reload a scheme.
  unlet! g:colors_name
  if &background !=# a:theme.background
    let &background = a:theme.background
  endif
  highlight clear
  if exists('g:syntax_on')
    syntax reset
  endif
  let cmds = coolor#theme#engine#commands(a:theme)
  let normal = filter(copy(cmds), 'v:val =~# "^highlight Normal "')
  " Old Vims change 'background' when the Normal background is set, and
  " guess wrong for colors 16-255: put it back before the other groups,
  " because setting it also restores the default colors.
  for cmd in normal
    execute cmd
  endfor
  if &background !=# a:theme.background
    let &background = a:theme.background
  endif
  for cmd in cmds
    if cmd !~# '^highlight Normal '
      execute cmd
    endif
  endfor
  let g:colors_name = 'coolor'
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
