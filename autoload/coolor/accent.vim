" autoload/coolor/accent.vim - each kind of file has its own style
" License: MIT (see LICENSE)
"
" With the themes of vim-coolor, the main element of each format takes the
" color editors give to its kind of file (autoload/coolor/accent/colors.vim):
" the keys of JSON in yellow, of YAML in red, the keywords of C in blue, the
" <% %> of ERB in dark red... The color keeps only its hue: its lightness
" and vividness are the theme's, so that it stays easy to read, and it is
" turned a little when it is too close to the strings, the numbers or the
" comments of the theme.
"
" The main element: the groups of the syntax of the buffer that are keys,
" sections, headings, tags or keywords; for a template with none of them
" (ERB), its delimiters. Highlight groups are shared by all the windows:
" two formats that use the same groups (XML and HTML) take the style of the
" window you are in.

let s:save_cpo = &cpo
set cpo&vim

" What a file type is called in the tables, when its name is not an
" extension.
let s:ft_ext = {'python': 'py', 'ruby': 'rb', 'eruby': 'erb', 'javascript': 'js',
      \ 'javascriptreact': 'jsx', 'typescript': 'ts', 'typescriptreact': 'tsx',
      \ 'rust': 'rs', 'markdown': 'md', 'perl': 'pl', 'haskell': 'hs', 'dosini': 'ini',
      \ 'jproperties': 'properties', 'dotenv': 'env', 'kotlin': 'kt', 'elixir': 'ex',
      \ 'fsharp': 'fs', 'csharp': 'cs', 'cs': 'cs', 'terraform': 'tf',
      \ 'terraform-vars': 'tfvars', 'asciidoc': 'adoc', 'mediawiki': 'wiki',
      \ 'plaintex': 'tex', 'make': 'makefile', 'dockerfile': 'dockerfile',
      \ 'handlebars': 'hbs', 'jinja': 'jinja', 'purescript': 'purs', 'idris2': 'idr',
      \ 'gdscript': 'gd', 'gdresource': 'tscn', 'cqlang': 'cql', 'solution': 'sln',
      \ 'ps1': 'ps1', 'sh': 'sh', 'zsh': 'zsh', 'objc': 'm', 'cpp': 'cpp', 'go': 'go',
      \ 'gomod': 'go.mod', 'gosum': 'go.sum', 'gitignore': '.gitignore',
      \ 'gitattributes': '.gitattributes', 'editorconfig': '.editorconfig'}

" The name of a file type in the colors of GitHub, when it is not the
" same.
let s:ft_lang = {'sh': 'shell', 'bash': 'shell', 'zsh': 'shell', 'csh': 'shell', 'tcsh': 'shell', 'dosini': 'ini',
      \ 'jproperties': 'javaproperties', 'dosbatch': 'batchfile', 'vb': 'visualbasic.net',
      \ 'aspvbs': 'classicasp', 'aspx': 'asp.net', 'cs': 'c#', 'fsharp': 'f#',
      \ 'eruby': 'htmlerb', 'htmldjango': 'htmldjango', 'jinja': 'jinja', 'velocity': 'velocitytemplatelanguage',
      \ 'smarty': 'smarty', 'freemarker': 'freemarker', 'jsp': 'javaserverpages',
      \ 'idris2': 'idris', 'cqlang': 'cql', 'gdshader': 'gdshader', 'docbk': 'docbook',
      \ 'systemd': 'systemd', 'rst': 'restructuredtext', 'mediawiki': 'wikitext',
      \ 'webvtt': 'webvtt', 'proto': 'protocolbuffer', 'progress': 'openedgeabl',
      \ 'man': 'roff', 'nroff': 'roff', 'meson': 'meson', 'ninja': 'ninja', 'wat': 'webassembly',
      \ 'xhtml': 'html', 'xsd': 'xml', 'dtd': 'dtd', 'jsonnet': 'jsonnet', 'rego': 'openpolicyagent',
      \ 'sentinel': 'sentinel', 'mysql': 'sql', 'dbml': 'dbml', 'xcconfig': 'xcconfig'}

" Kinds the icons leave gray, given the color they are known by.
let s:extra = {'md': '#083fa1', 'markdown': '#083fa1', 'mdx': '#083fa1',
      \ 'tfstate': '#5f43e9', 'tfstate.backup': '#5f43e9', 'go.mod': '#519aba',
      \ 'go.sum': '#519aba', 'go.work': '#519aba'}

" The common groups that make the main element.
let s:main = ['coolorKey', 'coolorSection', 'coolorHeading', 'coolorTag', 'coolorKeyword',
      \ 'Statement', 'Conditional', 'Repeat', 'Keyword', 'Exception', 'Label', 'Title']
let s:fallback = ['PreProc', 'Include', 'Define', 'Macro', 'PreCondit']

let s:orig = {}       " group -> the group it linked to before vim-coolor colored it
let s:done = ''

function! s:enabled() abort
  return get(g:, 'coolor_accents', 1) && get(g:, 'colors_name', '') ==# 'coolor'
        \ && (has('gui_running') || (exists('+termguicolors') && &termguicolors) || &t_Co >= 256)
endfunction

" The color of the kind of file of the current buffer, or ''. Optional:
" the file name and the file type, for another file.
function! coolor#accent#source(...) abort
  return call('s:kind', a:000)[1]
endfunction

" The suffix of the groups of the main element of the current buffer: ''
" when the file has the color of its file type, else the name of its kind
" ('Tfstate' for terraform.tfstate, a JSON file). Used by the builders of
" autoload/coolor/syntax.vim.
function! coolor#accent#suffix() abort
  let [key, color] = s:kind()
  if color ==# '' || color ==# s:kind('', &filetype)[1]
    return ''
  endif
  let name = substitute(key, '[^A-Za-z0-9]', '', 'g')
  return toupper(name[0]) . name[1:]
endfunction

" [the name of the kind of file, its color], or ['', ''].
function! s:kind(...) abort
  let name = tolower(a:0 ? a:1 : expand('%:t'))
  let ft = a:0 > 1 ? a:2 : &filetype
  " The name, then its extensions: Dockerfile, show.html.erb, html.erb, erb.
  let keys = name ==# '' ? [] : [name]
  let parts = split(name, '\.', 1)
  for i in range(1, len(parts) - 1)
    call add(keys, join(parts[i :], '.'))
  endfor
  let fts = ft ==# '' ? [] : [get(s:ft_ext, ft, ft), ft]
  " 1. The file icons: the name, its extensions, the file type.
  for key in keys + fts
    for table in [s:extra, coolor#accent#colors#by_name(), coolor#accent#colors#by_extension()]
      if has_key(table, key) && !s:gray(table[key])
        return [key, table[key]]
      endif
    endfor
  endfor
  " 2. The colors of GitHub: the file type as a language, then the
  " extensions.
  let langs = coolor#accent#colors#by_language()
  for key in ft ==# '' ? [] : [get(s:ft_lang, ft, ft), ft]
    if has_key(langs, key) && !s:gray(langs[key])
      return [ft, langs[key]]
    endif
  endfor
  let exts = coolor#accent#colors#by_language_extension()
  for key in keys[1:]
    if has_key(exts, key) && !s:gray(exts[key])
      return [key, exts[key]]
    endif
  endfor
  " 3. Else a hue of its own, from the name of the file type: a format
  " with no color, or a gray one, still looks like no other.
  if ft !=# '' && index(['text', 'help', 'qf', 'netrw'], ft) < 0
    let n = 0
    for c in split(ft, '\zs')
      let n = (n * 31 + char2nr(c)) % 3600
    endfor
    return [ft, coolor#theme#color#from_oklch(0.68, 0.14, n / 10.0)]
  endif
  return ['', '']
endfunction

" Is {hex} a gray, with no hue to give?
function! s:gray(hex) abort
  return coolor#theme#color#oklch(a:hex)[1] < 0.04
endfunction

" The best-known kinds, given their colors first and in this order: each
" one apart from the ones before it. The other kinds stay apart from all of
" them.
let s:known = ['json', 'yaml', 'toml', 'terraform', 'c', 'cpp', 'python', 'javascript',
      \ 'typescript', 'rust', 'go', 'ruby', 'eruby', 'html', 'xml', 'css', 'markdown', 'java',
      \ 'sh', 'php', 'vue', 'lua', 'sql', 'dockerfile', 'kotlin', 'swift', 'cs', 'scss']
let s:assigned = {}   " palette -> {file type: color} of the known kinds

" The color of {source} for the palette {p}: a color of the theme with the
" same hue and vividness, else the hue of {source} with the lightness of the
" theme; readable on the background, apart from the strings, numbers,
" comments and text, and apart from the colors of the best-known kinds: two
" file types never look alike, even when editors give them the same color
" (JSON and JavaScript). Optional: the file type of the file ({source} is
" then the color of its kind). '' when {source} is gray.
function! coolor#accent#adapt(source, p, background, ...) abort
  let id = string(a:p)
  if !has_key(s:assigned, id)
    let s:assigned[id] = {}
    let done = s:assigned[id]
    for ft in s:known
      let src = s:kind('', ft)[1]
      if src !=# ''
        let done[ft] = s:pick(tolower(src), a:p, a:background, done)
      endif
    endfor
  endif
  let done = s:assigned[id]
  let src = tolower(a:source)
  let ft = a:0 ? a:1 : ''
  if ft ==# ''
    " No file type: the first known kind of this color.
    for known in s:known
      if has_key(done, known) && tolower(s:kind('', known)[1]) ==# src
        return done[known]
      endif
    endfor
  else
    " A file of a known file type: its color, or one close to it for a
    " variant of the same kind (.mjs and .js), apart from the others.
    if has_key(done, ft)
      let own = tolower(s:kind('', ft)[1])
      if own ==# src
        return done[ft]
      endif
      if coolor#theme#color#distance(own, src) < 0.08
        let taken = copy(done)
        call remove(taken, ft)
        return s:pick(src, a:p, a:background, taken)
      endif
    endif
  endif
  return s:pick(src, a:p, a:background, done)
endfunction

" Is {hex} apart enough from the colors of the theme and from {taken}?
function! s:apart(hex, p, src, taken) abort
  for other in [a:p.string, a:p.number, a:p.comment, a:p.fg]
    if coolor#theme#color#distance(a:hex, other) < 0.06
      return 0
    endif
  endfor
  for hex in values(a:taken)
    if hex !=# '' && coolor#theme#color#distance(a:hex, hex) < 0.05
      return 0
    endif
  endfor
  return 1
endfunction

function! s:pick(source, p, background, taken) abort
  let [l0, c0, hue] = coolor#theme#color#oklch(a:source)
  if c0 < 0.04
    return ''
  endif
  " A color of the theme with the same hue: the most faithful choice.
  let best = ['', 12.0]
  let near = ['keyword', 360.0]
  for role in ['keyword', 'func', 'type', 'special', 'preproc', 'accent', 'warning', 'error', 'ok']
    let [l, c, h] = coolor#theme#color#oklch(a:p[role])
    let d = abs(h - hue)
    let d = d > 180.0 ? 360.0 - d : d
    if c >= 0.05 && d < near[1]
      let near = [role, d]
    endif
    if c >= 0.05 && d < best[1] && c / c0 >= 0.75 && c / c0 <= 1.25
          \ && coolor#theme#color#contrast(a:p[role], a:p.bg) >= 3.0
          \ && s:apart(a:p[role], a:p, a:source, a:taken)
      let best = [a:p[role], d]
    endif
  endfor
  if best[0] !=# ''
    return best[0]
  endif
  " Else the hue of {source}, with the lightness of the color of the theme
  " closest in hue (a yellow is lighter than a blue) moved a little as the
  " lightness of {source} (ERB's dark red stays darker than YAML's red),
  " and the vividness of {source} scaled to the one of the theme (a muted
  " brown stays apart from a vivid red).
  let L = coolor#theme#color#oklch(a:p[near[0]])[0] + (l0 - 0.65) * 0.3
  let C = c0 * coolor#theme#color#oklch(a:p.keyword)[1] / 0.16
  let C = C < 0.05 ? 0.05 : C > 0.25 ? 0.25 : C
  let step = a:background ==# 'light' ? -0.03 : 0.03
  let best = ['', -1.0]
  " Turn the hue a little, or change the lightness, until it is apart.
  for [turn, dl] in [[0, 0.0], [0, 0.07], [0, -0.07], [12, 0.0], [-12, 0.0], [12, 0.07],
        \ [-12, 0.07], [12, -0.07], [-12, -0.07], [24, 0.0], [-24, 0.0], [0, 0.14], [0, -0.14],
        \ [24, 0.07], [-24, 0.07], [24, -0.07], [-24, -0.07], [36, 0.0], [-36, 0.0],
        \ [36, 0.07], [-36, 0.07], [36, -0.07], [-36, -0.07], [48, 0.0], [-48, 0.0],
        \ [72, 0.0], [-72, 0.0]]
    let l = L + dl
    " Not too close to white or black: a color, not a shade of gray.
    let l = a:background ==# 'light' ? (l < 0.35 ? 0.35 : l) : (l > 0.86 ? 0.86 : l)
    let hex = coolor#theme#color#from_oklch(l, C, hue + turn)
    let n = 0
    while coolor#theme#color#contrast(hex, a:p.bg) < 4.5 && n < 20
      let l += step
      let n += 1
      let hex = coolor#theme#color#from_oklch(l, C, hue + turn)
    endwhile
    if s:apart(hex, a:p, a:source, a:taken)
      return hex
    endif
    " No room: keep the one farthest from the colors already given.
    let d = 1.0
    for other in values(a:taken) + [a:p.string, a:p.number, a:p.comment, a:p.fg]
      if other !=# ''
        let e = coolor#theme#color#distance(hex, other)
        let d = e < d ? e : d
      endif
    endfor
    if d > best[1]
      let best = [hex, d]
    endif
  endfor
  return best[0]
endfunction

" The groups {group} links to, one after the other.
function! s:chain(group) abort
  let res = []
  let g = a:group
  for i in range(6)
    let next = has_key(s:orig, g) ? s:orig[g]
          \ : matchstr(execute('highlight ' . g), 'links to \zs\S\+')
    if next ==# ''
      break
    endif
    call add(res, next)
    let g = next
  endfor
  return res
endfunction

" The groups of the main element of the syntax of the current buffer.
function! s:find_targets() abort
  let syn = &syntax
  " Two buffers of the same syntax may have different groups (see
  " coolor#accent#suffix()): remember them in the buffer.
  let key = syn . ' ' . expand('%:t')
  if get(b:, 'coolor_accent_targets', [''])[0] ==# key
    return b:coolor_accent_targets[1]
  endif
  let own = []
  let ours = []
  let prefix = '^' . escape(syn, '.\') . '\u'
  let found = []
  for line in split(execute('syntax list'), "\n")
    call add(found, matchstr(line, '^\w\+\ze\s\+xxx'))
    " The delimiters of a region (<% %>) are only named by matchgroup=.
    let pos = 0
    while 1
      let m = matchstrpos(line, 'matchgroup=\zs\w\+', pos)
      if m[1] < 0
        break
      endif
      call add(found, m[0])
      let pos = m[2]
    endwhile
  endfor
  for name in found
    if name =~# prefix && index(own, name) < 0
      call add(own, name)
    elseif name =~# '^coolor\u' && index(ours, name) < 0
      call add(ours, name)
    endif
  endfor
  " The groups of the syntax itself first (the <% %> of ERB before the tags
  " of the HTML it includes), then the groups of vim-coolor.
  let res = []
  for [names, set] in [[own, s:main], [own, s:fallback], [ours, s:main], [ours, s:fallback]]
    for name in names
      let chain = s:chain(name)
      if !empty(filter(copy(chain), 'index(set, v:val) >= 0'))
        call add(res, name)
      endif
    endfor
    if !empty(res)
      break
    endif
  endfor
  let b:coolor_accent_targets = [key, res]
  return res
endfunction

" Put the groups back as they were.
function! s:restore() abort
  for [group, target] in items(s:orig)
    execute 'highlight clear' group
    execute 'highlight! link' group target
  endfor
  let s:orig = {}
  let s:done = ''
endfunction

" Give the main element of the current buffer the color of its kind.
function! coolor#accent#apply() abort
  call s:apply(bufnr('%'), {})
endfunction

" Apply the style of the kind of file of buffer {buf} with {theme} (a theme
" of vim-coolor; {} for g:coolor_theme). Another buffer than the current
" one needs the groups found when it was entered (b:coolor_accent_targets).
function! s:apply(buf, theme) abort
  let syn = getbufvar(a:buf, '&syntax')
  if !s:enabled() || syn ==# ''
    if !empty(s:orig)
      call s:restore()
    endif
    return
  endif
  let theme = empty(a:theme) ? coolor#theme#theme(coolor#theme#for_buffer(a:buf)) : a:theme
  let name = fnamemodify(bufname(a:buf), ':t')
  let ft = getbufvar(a:buf, '&filetype')
  let key = syn . ' ' . name . ' ' . ft . ' ' . coolor#theme#has_own(a:buf) . ' '
        \ . string(get(theme, 'palette', {}))
  if key ==# s:done
    return
  endif
  if a:buf == bufnr('%')
    let targets = s:find_targets()
  else
    let cached = getbufvar(a:buf, 'coolor_accent_targets', ['', []])
    if type(cached) != type([]) || cached[0] !=# syn . ' ' . name
      return
    endif
    let targets = cached[1]
  endif
  let s:done = key
  " Help, quickfix, terminal...: no kind of file.
  " A file type with a theme of its own: the colors of that theme.
  let source = getbufvar(a:buf, '&buftype') !=# '' || coolor#theme#has_own(a:buf) ? ''
        \ : coolor#accent#source(name, ft)
  let hex = source ==# '' || empty(theme) ? ''
        \ : coolor#accent#adapt(source, theme.palette, theme.background, ft)
  for group in targets
    let chain = s:chain(group)
    if empty(chain)
      continue
    endif
    if hex ==# ''
      if has_key(s:orig, group)
        execute 'highlight clear' group
        execute 'highlight! link' group s:orig[group]
        call remove(s:orig, group)
      endif
      continue
    endif
    let id = synIDtrans(hlID(chain[-1]))
    let attrs = filter(['bold', 'italic', 'underline'], 'synIDattr(id, v:val) ==# "1"')
    let attr = empty(attrs) ? 'NONE' : join(attrs, ',')
    if !has_key(s:orig, group)
      let s:orig[group] = chain[0]
    endif
    execute 'highlight' group 'guifg=' . hex 'ctermfg=' . coolor#theme#engine#cterm(hex)
          \ 'gui=' . attr 'cterm=' . attr
  endfor
endfunction

" After a change of color scheme or of g:coolor_accents.
function! coolor#accent#refresh(...) abort
  " The scheme cleared the colors of the groups: link them again.
  call s:restore()
  call coolor#accent#apply()
endfunction

" The theme picker shows {theme} without ':colorscheme' (no ColorScheme
" event): give buffer {buf}, the one being edited, its style with it.
function! coolor#accent#preview(theme, buf, ...) abort
  call s:restore()
  " {pure}: the theme is being chosen for the file type, with its own colors.
  if !(a:0 && a:1)
    call s:apply(a:buf, a:theme)
  endif
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
