" autoload/coolor/syntax.vim - one coloring for the data and markup formats
" License: MIT (see LICENSE)
"
" Every format gets its own groups (coolorJsonKey, coolorYamlKey...), all
" linked to the same common groups (coolorKey, coolorString...), themselves
" linked to the standard groups of every color scheme. So a key, a string or
" a number has the same color in JSON, YAML, TOML, INI and .env files, and
" tags and attributes have the same colors in XML, HTML and SVG.

let s:save_cpo = &cpo
set cpo&vim

" Common group -> standard group, or "=attributes" for a group with only
" attributes (bold, italic...).
let s:common = [
      \ ['coolorKey', 'Function'],
      \ ['coolorString', 'String'],
      \ ['coolorText', 'String'],
      \ ['coolorEscape', 'SpecialChar'],
      \ ['coolorNumber', 'Number'],
      \ ['coolorBoolean', 'Boolean'],
      \ ['coolorNull', 'Constant'],
      \ ['coolorDate', 'Constant'],
      \ ['coolorPunct', 'Delimiter'],
      \ ['coolorComment', 'Comment'],
      \ ['coolorTodo', 'Todo'],
      \ ['coolorError', 'Error'],
      \ ['coolorSection', 'Title'],
      \ ['coolorTag', 'Statement'],
      \ ['coolorAttr', 'Type'],
      \ ['coolorDirective', 'PreProc'],
      \ ['coolorAnchor', 'Special'],
      \ ['coolorKeyword', 'Statement'],
      \ ['coolorVariable', 'Special'],
      \ ['coolorType', 'Type'],
      \ ['coolorFunction', 'Function'],
      \ ['coolorConstant', 'Constant'],
      \ ['coolorHeading', 'Title'],
      \ ['coolorBold', '=bold'],
      \ ['coolorItalic', '=italic'],
      \ ['coolorBoldItalic', '=bold,italic'],
      \ ['coolorUnderline', '=underline'],
      \ ['coolorLink', 'Underlined'],
      \ ['coolorUrl', 'Comment'],
      \ ['coolorCode', 'String'],
      \ ['coolorList', 'Statement'],
      \ ['coolorQuote', 'Comment'],
      \ ['coolorMath', 'Special'],
      \ ]

" Format group -> common group, filled by each format.
let s:links = {}

function! coolor#syntax#common() abort
  return copy(s:common)
endfunction

" (Re)define the default links. Called by each syntax file, and again when
" the color scheme changes (":highlight clear" removes them in old Vims).
function! coolor#syntax#links() abort
  for [group, target] in s:common
    call s:default(group, target)
  endfor
  for [group, target] in items(s:links)
    call s:default(group, target)
  endfor
endfunction

" Link {group} to {target} (or give it the attributes "=..."), unless it has
" colors of its own. A group that a theme colored and ":highlight clear"
" emptied is "cleared": Vim 8.0 refuses a default link for it.
function! s:default(group, target) abort
  let cleared = hlexists(a:group) && execute('highlight ' . a:group) =~# 'cleared'
  if a:target[0] ==# '='
    let attr = a:target[1:]
    execute 'highlight' (cleared ? '' : 'default') a:group
          \ 'term=' . attr 'cterm=' . attr 'gui=' . attr
  else
    execute 'highlight' (cleared ? '' : 'default') 'link' a:group a:target
  endif
endfunction

function! s:link(dict) abort
  call coolor#syntax#link(a:dict)
endfunction

" Link the groups of a format to the common groups: {group: common group}.
" Used by every builder (autoload/coolor/markup.vim, code.vim...).
function! coolor#syntax#link(dict) abort
  for [group, target] in s:common
    call s:default(group, target)
  endfor
  call extend(s:links, a:dict)
  for [group, target] in items(a:dict)
    call s:default(group, target)
  endfor
endfunction

" The file types colored by vim-coolor.
let s:filetypes = ['json', 'jsonc', 'json5', 'jsonl', 'yaml', 'xml', 'svg', 'html', 'xhtml', 'xslt', 'xsd',
      \ 'toml', 'dosini', 'cfg', 'editorconfig', 'jproperties', 'dotenv']
let s:markup = ['markdown', 'mdx', 'rst', 'asciidoc', 'tex', 'plaintex', 'org', 'mediawiki']

" The markup languages (autoload/coolor/markup.vim), always colored by
" vim-coolor like the data formats.
function! coolor#syntax#markup() abort
  return copy(s:markup)
endfunction

" Every file type vim-coolor colors: its own (data, markup) and the ones it
" colors when Vim cannot (code, templates, special formats).
function! coolor#syntax#all() abort
  return s:filetypes + s:markup + coolor#code#languages() + ['terraform', 'terraform-vars']
        \ + coolor#template#languages() + coolor#special#languages()
endfunction

function! coolor#syntax#filetypes() abort
  return copy(s:filetypes)
endfunction

" For a language that vim-coolor colors only when Vim cannot (Rust, Vue...):
" 1 when the syntax file must step aside, because the coloring is off, {ft}
" is in g:coolor_skip, or Vim or another plugin has a syntax file for {ft}.
function! coolor#syntax#fallback(ft) abort
  if !get(g:, 'coolor_syntax', 1) || exists('b:current_syntax')
        \ || index(get(g:, 'coolor_skip', []), a:ft) >= 0
    return 1
  endif
  let files = globpath(&runtimepath, 'syntax/' . a:ft . '.vim', 0, 1)
  call filter(files, 'v:val !~# ''[/\\]after[/\\]syntax[/\\]''')
  return len(files) > 1
endfunction

" 1 when the syntax file of {ft} must let Vim's own syntax file run: the
" coloring is turned off, {ft} is in g:coolor_skip, or {ft} is included by
" another syntax (php, markdown... keep the syntax they expect).
function! coolor#syntax#skip(ft) abort
  return !get(g:, 'coolor_syntax', 1) || exists('b:current_syntax')
        \ || index(get(g:, 'coolor_skip', []), a:ft) >= 0 || &syntax !=# a:ft
endfunction

function! coolor#syntax#todo() abort
  call s:todo()
endfunction

function! s:todo() abort
  syntax keyword coolorTodo TODO FIXME XXX NOTE HACK contained
endfunction

" The group of the main element ({group}: coolorJsonKey...) in this buffer.
" A file of its own kind (terraform.tfstate is JSON, docker-compose.yml is
" YAML) has a group of its own, linked to {group}: highlight groups are
" shared by all the windows, and each kind has its color (autoload/coolor/
" accent.vim).
function! s:kind(group) abort
  let suffix = coolor#accent#suffix()
  if suffix ==# ''
    return a:group
  endif
  let group = a:group . suffix
  let links = {}
  let links[group] = a:group
  call s:link(links)
  return group
endfunction

" ------------------------------------------------------------------- JSON

" {variant}: 'json', 'jsonc' (comments) or 'json5'.
function! coolor#syntax#json(variant) abort
  let v = a:variant
  let key = s:kind('coolorJsonKey')
  call s:todo()
  syntax match coolorJsonPunct /[{}\[\],:]/
  if v ==# 'json'
    " A comma before } or ] is an error in plain JSON.
    syntax match coolorJsonTrailingComma /,\ze\_s*[\]}]/
  endif
  if v ==# 'json5'
    syntax match coolorJsonNumber /\%(\w\|\.\)\@<![-+]\=\%(0[xX]\x\+\|\%(\d\+\%(\.\d*\)\=\|\.\d\+\)\%([eE][-+]\=\d\+\)\=\|Infinity\|NaN\)\%(\w\|\.\)\@!/
  else
    syntax match coolorJsonNumber /\%(\w\|\.\)\@<!-\=\%(0\|[1-9]\d*\)\%(\.\d\+\)\=\%([eE][-+]\=\d\+\)\=\%(\w\|\.\)\@!/
  endif
  syntax keyword coolorJsonBoolean true false
  syntax keyword coolorJsonNull null
  syntax match coolorJsonBadEscape /\\./ contained
  if v ==# 'json5'
    syntax match coolorJsonEscape /\\\%(["'\\/bfnrtv0]\|u\x\{4}\|x\x\x\)/ contained
  else
    syntax match coolorJsonEscape /\\\%(["\\/bfnrt]\|u\x\{4}\)/ contained
  endif
  syntax region coolorJsonString start=/"/ skip=/\\\\\|\\"/ end=/"/ oneline
        \ contains=coolorJsonEscape,coolorJsonBadEscape
  execute 'syntax match' key '/"\%([^"\\]\|\\.\)*"\ze\s*:/ contains=coolorJsonEscape,coolorJsonBadEscape'
  if v ==# 'json5'
    syntax region coolorJsonString start=/'/ skip=/\\\\\|\\'/ end=/'/ oneline
          \ contains=coolorJsonEscape,coolorJsonBadEscape
    execute 'syntax match' key '/''\%([^''\\]\|\\.\)*''\ze\s*:/ contains=coolorJsonEscape,coolorJsonBadEscape'
    execute 'syntax match' key '/[A-Za-z0-9_$]\@<![A-Za-z_$][A-Za-z0-9_$]*\ze\s*:/'
  endif
  " Comments: allowed in JSONC and JSON5, an error in plain JSON.
  let group = v ==# 'json' ? 'coolorJsonCommentError' : 'coolorJsonComment'
  execute 'syntax match' group '+//.*$+ contains=coolorTodo'
  execute 'syntax region' group 'start=+/\*+ end=+\*/+ contains=coolorTodo'
  syntax sync minlines=100
  call s:link({'coolorJsonKey': 'coolorKey', 'coolorJsonString': 'coolorString',
        \ 'coolorJsonEscape': 'coolorEscape', 'coolorJsonBadEscape': 'coolorError',
        \ 'coolorJsonNumber': 'coolorNumber', 'coolorJsonBoolean': 'coolorBoolean',
        \ 'coolorJsonNull': 'coolorNull', 'coolorJsonPunct': 'coolorPunct',
        \ 'coolorJsonComment': 'coolorComment', 'coolorJsonCommentError': 'coolorError',
        \ 'coolorJsonTrailingComma': 'coolorError'})
endfunction

" ------------------------------------------------------------------- YAML

function! coolor#syntax#yaml() abort
  let key = s:kind('coolorYamlKey')
  call s:todo()
  " A value starts after "key: " or "- " and runs to the end of the line;
  " in an inline collection {...} [...] it starts after { [ , and a comma
  " ends it.
  let contexts = [['', '\%([:-]\s\+\)\@<=', '\ze\s*\%(\s#.*\)\=$'],
        \ [' contained', '\%(:\s\+\|-\s\+\|[\[{,]\s*\)\@<=', '\ze\s*\%([,\]}]\|:\s\|\s#\|$\)']]
  " Plain values are strings (defined first: the other items win over them).
  execute 'syntax match coolorYamlPlain /' . contexts[0][1] . '[^ \t#&*!|>''"%@`{\[]' . '.\{-}' . contexts[0][2] . '/'
  syntax match coolorYamlFlowPlain /[^ \t#&*!|>'"%@`{\[,\]}]\%([^,\]}#]\|\S#\)\{-}\ze\s*\%([,\]}]\|:\s\|\s#\|$\)/ contained
  for [opt, val, end] in contexts
    execute 'syntax match coolorYamlBoolean /' . val
          \ . '\%(true\|True\|TRUE\|false\|False\|FALSE\|yes\|Yes\|YES\|no\|No\|NO\|on\|On\|ON\|off\|Off\|OFF\)' . end . '/' . opt
    execute 'syntax match coolorYamlNull /' . val . '\%(null\|Null\|NULL\|\~\)' . end . '/' . opt
    execute 'syntax match coolorYamlNumber /' . val
          \ . '[-+]\=\%(0x\x\+\|0o\o\+\|\%(\d[0-9_]*\)\=\.\=\d[0-9_]*\%([eE][-+]\=\d\+\)\=\|\.\%(inf\|Inf\|INF\|nan\|NaN\|NAN\)\)' . end . '/' . opt
    execute 'syntax match coolorYamlDate /' . val
          \ . '\d\{4}-\d\d\=-\d\d\=\%(\%([Tt]\|\s\+\)\d\d\=:\d\d:\d\d\%(\.\d*\)\=\%(\s*\%(Z\|[-+]\d\d\=\%(:\d\d\)\=\)\)\=\)\=' . end . '/' . opt
  endfor
  syntax match coolorYamlEscape /\\\%([0abtnvfre "\/\\N_LP\t]\|x\x\x\|u\x\{4}\|U\x\{8}\)/ contained
  syntax region coolorYamlString start=/"/ skip=/\\\\\|\\"/ end=/"/ contains=coolorYamlEscape
  syntax region coolorYamlString start=/'/ skip=/''/ end=/'/
  " Keys: "key:", "- key:", quoted keys, and keys in {...}.
  execute 'syntax match' key '/\%(^\s*\%([-?]\s\+\)*\)\@<=[^ \t#''"&*!|>%@`{}\[\],-]\%([^:#]\|:\S\|\S#\)*\ze\s*:\%(\s\|$\)/'
  execute 'syntax match' key '/\%([{,]\s*\)\@<=[^ \t#''"&*!|>%@`{}\[\],][^:,{}\[\]#]*\ze\s*:\%(\s\|$\)/'
  execute 'syntax match' key '/\%(^\s*\%([-?]\s\+\)*\)\@<=\%("\%([^"\\]\|\\.\)*"\|''\%([^'']\|''''\)*''\)\ze\s*:\%(\s\|$\)/'
        \ 'contains=coolorYamlEscape'
  syntax match coolorYamlMerge /\%(^\s*\%(-\s\+\)*\)\@<=<<\ze\s*:\%(\s\|$\)/
  syntax match coolorYamlPunct /:\ze\%(\s\|$\)/
  syntax match coolorYamlPunct /^\s*\zs[-?]\ze\%(\s\|$\)/
  syntax match coolorYamlPunct /\%([-?]\s\+\)\@<=-\ze\%(\s\|$\)/
  syntax match coolorYamlAnchor /\%(^\|[ \t\[{,]\)\@<=[&*][^ \t,\[\]{}]\+/
  syntax match coolorYamlTag /\%(^\|[ \t\[{,]\)\@<=![^ \t,\[\]{}]*/
  syntax match coolorYamlDocument /^\%(---\|\.\.\.\)\ze\%(\s\|$\)/
  syntax match coolorYamlDirective /^%\%(YAML\|TAG\)\>.*$/
  " Block texts: "key: |" or ">" then the indented lines under it.
  syntax match coolorYamlBlockHeader /\%(^\|\s\)\@<=[|>]\%([1-9][-+]\|[-+]\=[1-9]\=\)\%(\s\+#.*\)\=$/
        \ contains=coolorYamlComment nextgroup=coolorYamlBlock skipnl
  syntax region coolorYamlBlock start=/^\z(\s\+\)/ skip=/^\s*$/ end=/^\%(\z1\)\@!/ contained
  syntax match coolorYamlComment /\%(^\|\s\)\@<=#.*$/ contains=coolorTodo
  " Inline collections {a: 1, b: [x, y]}: a comma ends a value there.
  syntax match coolorYamlFlowKey /[^ \t#'"&*!|>%@`{}\[\],][^:,{}\[\]#]*\ze\s*:\%(\s\|$\)/ contained
  syntax match coolorYamlPunct /,/ contained
  syntax cluster coolorYamlFlowItems contains=coolorYamlFlow,coolorYamlFlowPlain,coolorYamlFlowKey,
        \coolorYamlString,coolorYamlBoolean,coolorYamlNull,coolorYamlNumber,coolorYamlDate,
        \coolorYamlAnchor,coolorYamlTag,coolorYamlComment,coolorYamlPunct
  syntax region coolorYamlFlow matchgroup=coolorYamlPunct start=/{/ end=/}/ contains=@coolorYamlFlowItems
  syntax region coolorYamlFlow matchgroup=coolorYamlPunct start=/\[/ end=/]/ contains=@coolorYamlFlowItems
  syntax sync minlines=100
  call s:link({'coolorYamlKey': 'coolorKey', 'coolorYamlPlain': 'coolorString',
        \ 'coolorYamlString': 'coolorString', 'coolorYamlEscape': 'coolorEscape',
        \ 'coolorYamlBoolean': 'coolorBoolean', 'coolorYamlNull': 'coolorNull',
        \ 'coolorYamlNumber': 'coolorNumber', 'coolorYamlDate': 'coolorDate',
        \ 'coolorYamlMerge': 'coolorAnchor', 'coolorYamlAnchor': 'coolorAnchor',
        \ 'coolorYamlTag': 'coolorDirective', 'coolorYamlDocument': 'coolorDirective',
        \ 'coolorYamlDirective': 'coolorDirective', 'coolorYamlPunct': 'coolorPunct',
        \ 'coolorYamlBlockHeader': 'coolorPunct', 'coolorYamlBlock': 'coolorText',
        \ 'coolorYamlComment': 'coolorComment', 'coolorYamlFlowPlain': 'coolorString',
        \ 'coolorYamlFlowKey': 'coolorKey'})
endfunction

" ------------------------------------------------------------------- TOML

function! coolor#syntax#toml() abort
  let group = s:kind('coolorTomlKey')
  let table = s:kind('coolorTomlTable')
  call s:todo()
  let key = '\%([A-Za-z0-9_-]\+\|"\%([^"\\]\|\\.\)*"\|''[^'']*''\)'
  let keys = key . '\%(\s*\.\s*' . key . '\)*'
  syntax match coolorTomlPunct /[=,\[\]{}]/
  syntax match coolorTomlNumber /\%(\w\|\.\)\@<![-+]\=\%(0x\x[0-9A-Fa-f_]*\|0o\o[0-7_]*\|0b[01][01_]*\|\d[0-9_]*\%(\.\d[0-9_]*\)\=\%([eE][-+]\=\d[0-9_]*\)\=\|inf\|nan\)\%(\w\|\.\)\@!/
  syntax match coolorTomlDate /\d\{4}-\d\d-\d\d\%([Tt ]\d\d:\d\d:\d\d\%(\.\d\+\)\=\%([Zz]\|[-+]\d\d:\d\d\)\=\)\=/
  syntax match coolorTomlDate /\d\@<!\d\d:\d\d:\d\d\%(\.\d\+\)\=/
  syntax keyword coolorTomlBoolean true false
  syntax match coolorTomlBadEscape /\\./ contained
  syntax match coolorTomlEscape /\\\%([btnfr"\\]\|u\x\{4}\|U\x\{8}\)/ contained
  syntax region coolorTomlString start=/"/ skip=/\\\\\|\\"/ end=/"/ oneline
        \ contains=coolorTomlEscape,coolorTomlBadEscape
  syntax region coolorTomlString start=/'/ end=/'/ oneline
  syntax region coolorTomlString start=/"""/ skip=/\\\\\|\\"/ end=/"""/
        \ contains=coolorTomlEscape,coolorTomlBadEscape
  syntax region coolorTomlString start=/'''/ end=/'''/
  execute 'syntax match ' . group . ' /^\s*\zs' . keys . '\ze\s*=/'
  execute 'syntax match ' . group . ' /\%([{,]\s*\)\@<=' . keys . '\ze\s*=/'
  execute 'syntax match' table '/^\s*\[[^\[\]]*\]/'
  execute 'syntax match' table '/^\s*\[\[[^\[\]]*\]\]/'
  syntax match coolorTomlComment /#.*$/ contains=coolorTodo
  syntax sync minlines=100
  call s:link({'coolorTomlKey': 'coolorKey', 'coolorTomlTable': 'coolorSection',
        \ 'coolorTomlString': 'coolorString', 'coolorTomlEscape': 'coolorEscape',
        \ 'coolorTomlBadEscape': 'coolorError', 'coolorTomlNumber': 'coolorNumber',
        \ 'coolorTomlDate': 'coolorDate', 'coolorTomlBoolean': 'coolorBoolean',
        \ 'coolorTomlPunct': 'coolorPunct', 'coolorTomlComment': 'coolorComment'})
endfunction

" ------------------------------------------------- INI, cfg, editorconfig

" {variant}: 'dosini', 'cfg', 'editorconfig' or 'jproperties'.
function! coolor#syntax#ini(variant) abort
  call s:todo()
  let props = a:variant ==# 'jproperties'
  " key, then = or :, then the value
  if props
    syntax match coolorIniKey /^\s*\zs\%([^=: \t\\#!]\|\\.\)\%([^=: \t\\]\|\\.\)*/
          \ nextgroup=coolorIniDelim,coolorIniValue skipwhite
    syntax match coolorIniDelim /[=:]/ contained nextgroup=coolorIniValue skipwhite
    " A backslash at the end of the line continues the value.
    syntax region coolorIniValue start=/\S/ skip=/\\$/ end=/$/ contained
          \ contains=coolorIniEscape
    syntax match coolorIniEscape /\\\%(u\x\{4}\|.\)/ contained
    syntax match coolorIniComment /^\s*[#!].*$/ contains=coolorTodo
    syntax sync minlines=50
  else
    syntax match coolorIniKey /^\s*\zs[^=:;#\[ \t]\%([^=:]*[^=: \t]\)\=\ze\s*[=:]/
          \ nextgroup=coolorIniDelim skipwhite
    syntax match coolorIniDelim /[=:]/ contained
          \ nextgroup=coolorIniValue,coolorIniNumber,coolorIniBoolean skipwhite
    syntax match coolorIniValue /\S.*$/ contained
    syntax match coolorIniNumber /[-+]\=\d\+\%(\.\d\+\)\=\ze\s*$/ contained
    syntax match coolorIniBoolean /\c\%(true\|false\|yes\|no\|on\|off\|unset\)\ze\s*$/ contained
    syntax match coolorIniSection /^\s*\[.*\]/
    syntax match coolorIniComment /^\s*[;#].*$/ contains=coolorTodo
  endif
  call s:link({'coolorIniKey': 'coolorKey', 'coolorIniDelim': 'coolorPunct',
        \ 'coolorIniValue': 'coolorString', 'coolorIniEscape': 'coolorEscape',
        \ 'coolorIniNumber': 'coolorNumber', 'coolorIniBoolean': 'coolorBoolean',
        \ 'coolorIniSection': 'coolorSection', 'coolorIniComment': 'coolorComment'})
endfunction

" ------------------------------------------------------------------- .env

function! coolor#syntax#dotenv() abort
  call s:todo()
  syntax match coolorEnvExport /^\s*\zsexport\ze\s/ nextgroup=coolorEnvExportedKey skipwhite
  syntax match coolorEnvExportedKey /[A-Za-z_][A-Za-z0-9_.-]*\ze\s*=/ contained
        \ nextgroup=coolorEnvDelim skipwhite
  syntax match coolorEnvKey /^\s*\%(export\s\+\)\=\zs[A-Za-z_][A-Za-z0-9_.-]*\ze\s*=/
        \ nextgroup=coolorEnvDelim skipwhite
  syntax match coolorEnvDelim /=/ contained skipwhite
        \ nextgroup=coolorEnvValue,coolorEnvNumber,coolorEnvBoolean,coolorEnvString
  syntax match coolorEnvValue /[^ \t"'#].\{-}\ze\s*\%(\s#.*\)\=$/ contained contains=coolorEnvVar
  syntax match coolorEnvNumber /[-+]\=\d\+\%(\.\d\+\)\=\ze\s*\%(\s#.*\)\=$/ contained
  syntax match coolorEnvBoolean /\%(true\|false\|TRUE\|FALSE\|True\|False\)\ze\s*\%(\s#.*\)\=$/ contained
  syntax region coolorEnvString start=/"/ skip=/\\\\\|\\"/ end=/"/ contained
        \ contains=coolorEnvEscape,coolorEnvVar
  syntax region coolorEnvString start=/'/ end=/'/ contained
  syntax match coolorEnvEscape /\\[\\"$nrt]/ contained
  syntax match coolorEnvVar /\$\%({[^}]*}\|[A-Za-z_][A-Za-z0-9_]*\)/ contained
  syntax match coolorEnvComment /\%(^\|\s\)\@<=#.*$/ contains=coolorTodo
  call s:link({'coolorEnvKey': 'coolorKey', 'coolorEnvExportedKey': 'coolorKey', 'coolorEnvExport': 'coolorKeyword',
        \ 'coolorEnvDelim': 'coolorPunct', 'coolorEnvValue': 'coolorString',
        \ 'coolorEnvString': 'coolorString', 'coolorEnvEscape': 'coolorEscape',
        \ 'coolorEnvVar': 'coolorVariable', 'coolorEnvNumber': 'coolorNumber',
        \ 'coolorEnvBoolean': 'coolorBoolean', 'coolorEnvComment': 'coolorComment'})
endfunction

" ------------------------------------------------------- XML, HTML, SVG

" {kind}: 'xml', 'svg' or 'html' (also used for xhtml).
" The tags, entities and comments of XML and HTML, also used by the HTML in
" Markdown, MediaWiki and the templates. {html}: values without quotes.
" Return the items allowed inside a tag.
function! coolor#syntax#tags(html) abort
  call s:todo()
  syntax match coolorXmlEntity /&\%(#\d\+\|#[xX]\x\+\|[A-Za-z_][A-Za-z0-9._-]*\);/
  " Inside a tag: <name attr="value" ...>
  syntax match coolorXmlAttr /[^ \t\n"'=<>\/]\+/ contained
  syntax match coolorXmlTagName /\%(<\/\=\)\@<=[A-Za-z_:][-A-Za-z0-9._:]*/ contained
  syntax match coolorXmlEqual /=/ contained
  syntax region coolorXmlValue start=/"/ end=/"/ contained contains=coolorXmlEntity
  syntax region coolorXmlValue start=/'/ end=/'/ contained contains=coolorXmlEntity
  let inside = 'coolorXmlAttr,coolorXmlTagName,coolorXmlEqual,coolorXmlValue'
  if a:html
    " HTML allows values without quotes: <input type=text>
    syntax match coolorXmlValue /\%(=\s*\)\@<=[^ \t\n"'=<>`]\+/ contained
  endif
  execute 'syntax region coolorXmlTag matchgroup=coolorXmlTagDelim'
        \ 'start=+</\=\ze[A-Za-z_:]+ end=+/\=>+ contains=' . inside . ',@coolorXmlInTag'
  syntax region coolorXmlComment start=/<!--/ end=/-->/ contains=coolorTodo
  call s:link({'coolorXmlTagName': 'coolorTag', 'coolorXmlTagDelim': 'coolorPunct',
        \ 'coolorXmlAttr': 'coolorAttr', 'coolorXmlEqual': 'coolorPunct',
        \ 'coolorXmlValue': 'coolorString', 'coolorXmlEntity': 'coolorEscape',
        \ 'coolorXmlComment': 'coolorComment'})
  return inside
endfunction

function! coolor#syntax#xml(kind) abort
  let html = a:kind ==# 'html'
  if html
    syntax case ignore
  endif
  call s:todo()
  let inside = coolor#syntax#tags(html)
  syntax region coolorXmlCdata matchgroup=coolorXmlDirective start=/<!\[CDATA\[/ end=/]]>/
  syntax region coolorXmlDecl matchgroup=coolorXmlDirective start=/<?[A-Za-z0-9_:-]*/ end=/?>/
        \ contains=coolorXmlAttr,coolorXmlEqual,coolorXmlValue
  syntax region coolorXmlDoctype matchgroup=coolorXmlDirective
        \ start=/<!\%(DOCTYPE\|ENTITY\|ELEMENT\|ATTLIST\|NOTATION\)\>/ end=/>/
        \ contains=coolorXmlValue,coolorXmlComment,coolorXmlSubset
  syntax region coolorXmlSubset start=/\[/ end=/]/ contained contains=coolorXmlDoctype,coolorXmlComment
  if html
    " <style> and <script>: CSS and JavaScript with their own colors.
    for [lang, group, file] in [['style', 'Css', 'css'], ['script', 'Js', 'javascript']]
      let save = exists('b:current_syntax') ? b:current_syntax : ''
      unlet! b:current_syntax
      execute 'syntax include @coolor' . group 'syntax/' . file . '.vim'
      if save !=# ''
        let b:current_syntax = save
      else
        unlet! b:current_syntax
      endif
      execute 'syntax region coolorHtml' . group . 'Tag matchgroup=coolorXmlTagDelim'
            \ 'start=+<\ze' . lang . '+ end=+>+ contained contains=' . inside
      execute 'syntax region coolorHtml' . group 'keepend'
            \ 'start=+<' . lang . '\>\_[^>]*>+ end=+</' . lang . '\_[^>]*>+me=s-1'
            \ 'contains=@coolor' . group . ',coolorHtml' . group . 'Tag'
    endfor
  endif
  syntax sync minlines=200
  call s:link({'coolorXmlTagName': 'coolorTag', 'coolorXmlTagDelim': 'coolorPunct',
        \ 'coolorXmlAttr': 'coolorAttr', 'coolorXmlEqual': 'coolorPunct',
        \ 'coolorXmlValue': 'coolorString', 'coolorXmlEntity': 'coolorEscape',
        \ 'coolorXmlComment': 'coolorComment', 'coolorXmlCdata': 'coolorText',
        \ 'coolorXmlDirective': 'coolorDirective'})
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
