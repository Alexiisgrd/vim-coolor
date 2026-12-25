" Run the tests from the root of the repository:
"
"   test/run.sh [path/to/vim]
"
" The exit code is 0 when every test passes.

set nocompatible
let s:root = expand('<sfile>:p:h:h')
execute 'set runtimepath^=' . fnameescape(s:root)
filetype plugin indent on
syntax on
runtime plugin/coolor.vim

let s:results = []

" A new buffer of file type {ft} with {lines}.
function! s:buffer(ft, lines) abort
  enew!
  call setline(1, a:lines)
  execute 'setfiletype' a:ft
endfunction

" The innermost syntax group at line {lnum}, column {col}.
function! s:group(lnum, col) abort
  let stack = synstack(a:lnum, a:col)
  return empty(stack) ? '' : synIDattr(stack[-1], 'name')
endfunction

" The group of the first character of {text} on line {lnum}.
function! s:at(lnum, text) abort
  let col = stridx(getline(a:lnum), a:text) + 1
  return col ? s:group(a:lnum, col) : '(not found: ' . a:text . ')'
endfunction

" The common group a format group is linked to.
function! s:common(group) abort
  return matchstr(execute('highlight ' . a:group), 'links to \zs\S\+')
endfunction

" Check [lnum, text, expected group] items.
function! s:check(ft, items) abort
  for [lnum, text, expected] in a:items
  call assert_equal(expected, s:at(lnum, text), a:ft . ' line ' . lnum . ': ' . text)
  endfor
endfunction

function! Test_json() abort
  call s:buffer('json', ['{', '  "name": "app", "n": -1.5e3, "ok": true, "x": null,',
        \ '  "esc": "a\nb\qc", "list": [1, 2,]', '}', '// no comments in JSON'])
  call s:check('json', [[2, '"name"', 'coolorJsonKey'], [2, '"app"', 'coolorJsonString'],
        \ [2, '-1.5e3', 'coolorJsonNumber'], [2, 'true', 'coolorJsonBoolean'],
        \ [2, 'null', 'coolorJsonNull'], [2, ':', 'coolorJsonPunct'],
        \ [3, '\n', 'coolorJsonEscape'], [3, '\q', 'coolorJsonBadEscape'],
        \ [3, ',]', 'coolorJsonTrailingComma'], [5, '//', 'coolorJsonCommentError']])
  call assert_equal('coolorKey', s:common('coolorJsonKey'))
  call assert_equal('Function', s:common('coolorKey'))
  call s:buffer('jsonc', ['{', '  // a comment', '  "a": 1, /* TODO */', '}'])
  call s:check('jsonc', [[2, '//', 'coolorJsonComment'], [3, 'TODO', 'coolorTodo']])
  call s:buffer('json5', ['{name: ''x'', hex: 0xFF, half: .5, max: +Infinity}'])
  call s:check('json5', [[1, 'name', 'coolorJsonKey'], [1, '''x''', 'coolorJsonString'],
        \ [1, '0xFF', 'coolorJsonNumber'], [1, '.5', 'coolorJsonNumber'],
        \ [1, '+Infinity', 'coolorJsonNumber']])
endfunction

function! Test_yaml() abort
  call s:buffer('yaml', [
        \ '# comment',
        \ 'name: my app  # inline',
        \ 'count: 3',
        \ 'on: yes',
        \ 'none: ~',
        \ 'when: 2024-05-01',
        \ 'quoted: "a\tb"',
        \ 'list:',
        \ '  - first',
        \ '  - key: value',
        \ 'base: &b {tier: back, n: 2}',
        \ 'copy: *b',
        \ 'tag: !!str 12',
        \ '- <<: *b',
        \ 'text: |',
        \ '  line one: not a key',
        \ '',
        \ '  # not a comment',
        \ 'after: 1, 2',
        \ '---'])
  call s:check('yaml', [[1, '#', 'coolorYamlComment'], [2, 'name', 'coolorYamlKey'],
        \ [2, 'my app', 'coolorYamlPlain'], [2, '# inline', 'coolorYamlComment'],
        \ [3, '3', 'coolorYamlNumber'], [4, 'yes', 'coolorYamlBoolean'],
        \ [5, '~', 'coolorYamlNull'], [6, '2024', 'coolorYamlDate'],
        \ [7, '\t', 'coolorYamlEscape'], [9, '-', 'coolorYamlPunct'],
        \ [9, 'first', 'coolorYamlPlain'], [10, 'key', 'coolorYamlKey'],
        \ [11, '&b', 'coolorYamlAnchor'], [11, 'tier', 'coolorYamlFlowKey'],
        \ [11, 'back', 'coolorYamlFlowPlain'], [11, '2', 'coolorYamlNumber'],
        \ [12, '*b', 'coolorYamlAnchor'], [13, '!!str', 'coolorYamlTag'], [14, '<<', 'coolorYamlMerge'],
        \ [15, '|', 'coolorYamlBlockHeader'], [16, 'line', 'coolorYamlBlock'],
        \ [18, '#', 'coolorYamlBlock'], [19, 'after', 'coolorYamlKey'],
        \ [19, '1, 2', 'coolorYamlPlain'], [20, '---', 'coolorYamlDocument']])
endfunction

function! Test_toml_ini_env() abort
  call s:buffer('toml', ['# c', '[server]', 'host = "x\ty"', 'port = 8_080',
        \ 'a.b = true', 'when = 1979-05-27T07:32:00Z', 'dep = { version = "1" }',
        \ '[[bin]]', 'raw = ''C:\x'''])
  call s:check('toml', [[1, '#', 'coolorTomlComment'], [2, '[server]', 'coolorTomlTable'],
        \ [3, 'host', 'coolorTomlKey'], [3, '\t', 'coolorTomlEscape'],
        \ [4, '8_080', 'coolorTomlNumber'], [5, 'a.b', 'coolorTomlKey'],
        \ [5, 'true', 'coolorTomlBoolean'], [6, '1979', 'coolorTomlDate'],
        \ [7, 'version', 'coolorTomlKey'], [8, '[[bin]]', 'coolorTomlTable'],
        \ [9, '''C', 'coolorTomlString']])
  call s:buffer('dosini', ['; c', '[main]', 'port = 80', 'debug = false', 'name: x y'])
  call s:check('dosini', [[1, ';', 'coolorIniComment'], [2, '[main]', 'coolorIniSection'],
        \ [3, 'port', 'coolorIniKey'], [3, '=', 'coolorIniDelim'], [3, '80', 'coolorIniNumber'],
        \ [4, 'false', 'coolorIniBoolean'], [5, 'x y', 'coolorIniValue']])
  call s:buffer('jproperties', ['# c', 'app.name = Coolor \', '  next', 'u = caf\u00e9'])
  call s:check('jproperties', [[2, 'app.name', 'coolorIniKey'], [2, 'Coolor', 'coolorIniValue'],
        \ [3, 'next', 'coolorIniValue'], [4, '\u00e9', 'coolorIniEscape']])
  call s:buffer('dotenv', ['# c', 'export A=1', 'B="x ${C} y"', 'D=plain # c', 'E=''$lit'''])
  call s:check('dotenv', [[1, '#', 'coolorEnvComment'], [2, 'export', 'coolorEnvExport'],
        \ [2, 'A', 'coolorEnvExportedKey'], [2, '1', 'coolorEnvNumber'],
        \ [3, 'B', 'coolorEnvKey'], [3, '${C}', 'coolorEnvVar'], [3, 'x', 'coolorEnvString'],
        \ [4, 'plain', 'coolorEnvValue'], [4, '# c', 'coolorEnvComment'],
        \ [5, '$lit', 'coolorEnvString']])
endfunction

function! Test_xml_html() abort
  call s:buffer('xml', ['<?xml version="1.0"?>', '<!-- note -->',
        \ '<root a="1" b=''2''>Tom &amp; Jerry<![CDATA[<raw>]]></root>'])
  call s:check('xml', [[1, '<?xml', 'coolorXmlDirective'], [1, 'version', 'coolorXmlAttr'],
        \ [2, 'note', 'coolorXmlComment'], [3, '<', 'coolorXmlTagDelim'],
        \ [3, 'root', 'coolorXmlTagName'], [3, 'a=', 'coolorXmlAttr'],
        \ [3, '"1"', 'coolorXmlValue'], [3, '&amp;', 'coolorXmlEntity'],
        \ [3, '<raw>', 'coolorXmlCdata'], [3, 'Tom', '']])
  call s:buffer('html', ['<!DOCTYPE html>', '<p class=main>Hi</p>',
        \ '<style>', 'body { color: red; }', '</style>',
        \ '<script>', 'var x = "s";', '</script>'])
  call s:check('html', [[1, '<!DOCTYPE', 'coolorXmlDirective'],
        \ [2, 'class', 'coolorXmlAttr'], [2, 'main', 'coolorXmlValue']])
  call assert_match('css', s:at(4, 'color'))
  call assert_match('\c\%(javascript\|js\)', s:at(7, 'var'))
  call assert_equal('coolorXmlTagName', s:at(8, 'script'))
endfunction

function! Test_detect() abort
  for [name, ft] in [['a.jsonc', 'jsonc'], ['tsconfig.json', 'jsonc'], ['a.json5', 'json5'],
        \ ['Cargo.toml', 'toml'], ['Cargo.lock', 'toml'], ['.editorconfig', 'editorconfig'],
        \ ['.env', 'dotenv'], ['.env.local', 'dotenv'], ['a.plist', 'xml'],
        \ ['a.geojson', 'json'], ['a.yml', 'yaml'], ['a.json', 'json']]
    execute 'silent noautocmd enew!'
    execute 'silent file' fnameescape(tempname() . '/' . name)
    filetype detect
  call assert_equal(ft, &filetype, name)
  call assert_equal(ft, get(b:, 'current_syntax', ''), name)
  endfor
  enew!
endfunction

" Type {keys} in insert mode in a new buffer of file type {ft}. The keys
" come all at once, as when typing fast or pasting in a terminal.
function! s:type(ft, keys) abort
  enew!
  execute 'setfiletype' a:ft
  call feedkeys('i' . a:keys . "\<Esc>", 'xt')
  return getline(1, '$')
endfunction

function! Test_pairs() abort
  call assert_equal(['{"a": [1, 2], "b": "x"}'], s:type('json', '{"a": [1, 2], "b": "x"}'))
  call assert_equal(['{', "\t\"k\": 1", '}'], s:type('json', "{\<CR>\"k\": 1"))
  call assert_equal([''], s:type('json', "{\<BS>"))
  call assert_equal(['["x"]'], s:type('json', '["x"]'))
  call assert_equal(['a: don''t'], s:type('yaml', 'a: don''t'))
  call assert_equal(['key = (word)'], s:type('toml', 'key = (word'))
  " Not before a word.
  enew!
  setfiletype json
  call setline(1, 'word')
  call feedkeys("0i(\<Esc>", 'xt')
  call assert_equal('(word', getline(1))
endfunction

function! Test_tags() abort
  call assert_equal(['<root a="1"></root>'], s:type('xml', '<root a="1">'))
  call assert_equal(['<root>', "\t<item/>", '</root>'], s:type('xml', "<root>\<CR><item/>"))
  call assert_equal(['<a><b>t</b></a>'], s:type('xml', '<a><b>t</'))
  call assert_equal(['<p>Hi<br>there</p>'], s:type('html', '<p>Hi<br>there</'))
  call assert_equal(['<script>if (a<b && c>d) {}</script>'],
          \ s:type('html', '<script>if (a<b && c>d) {'))
  call assert_equal(['<a x=">"'], s:type('xml', '<a x=">'))
  call assert_equal(['<!-- <b> -->'], s:type('xml', '<!-- <b> -->'))
  " "</" completes the innermost open tag, over several lines.
  call s:buffer('xml', ['<root>', '  <list>', '    <item>x</item>', '  '])
  setlocal shiftwidth=2 expandtab
  call feedkeys("GA</\<Esc>", 'xt')
  call assert_equal('  </list>', getline(4))
  call setline(4, '      ')
  call feedkeys("GA</\<Esc>", 'xt')
  call assert_equal('  </list>', getline(4))
  " An existing closing tag is not doubled.
  call s:buffer('html', ['<b></b>'])
  call feedkeys("03li</\<Esc>", 'xt')
  call assert_equal('<b></b>', getline(1))
endfunction

function! Test_options() abort
  " :CoolorToggle in a buffer.
  call s:type('json', '')
  call assert_equal(1, b:coolor_on)
  CoolorToggle
  call assert_equal(0, b:coolor_on)
  call feedkeys("i{\<Esc>", 'xt')
  call assert_equal('{', getline(1))
  CoolorToggle
  call assert_equal(1, b:coolor_on)
  " g:coolor_pairs = 0: only the tags.
  let g:coolor_pairs = 0
  call assert_equal(['{<a></a>'], s:type('xml', '{<a>'))
  let g:coolor_tags = 0
  call assert_equal(['<a>'], s:type('xml', '<a>'))
  unlet g:coolor_pairs g:coolor_tags
  " g:coolor_skip: Vim's own syntax file and no mappings.
  let g:coolor_skip = ['json']
  call s:buffer('json', ['{"a": 1}'])
  call assert_notmatch('^coolor', s:at(1, '"a"'))
  call assert_equal([], get(b:, 'coolor_maps', []))
  unlet g:coolor_skip
  " g:coolor_syntax = 0: Vim's syntax files, mappings kept.
  let g:coolor_syntax = 0
  call s:buffer('yaml', ['a: 1'])
  call assert_notmatch('^coolor', s:at(1, 'a'))
  call assert_true(len(b:coolor_maps) > 0)
  unlet g:coolor_syntax
  " The links come back after a color scheme with ":highlight clear".
  highlight clear
  doautocmd ColorScheme
  call assert_equal('Function', s:common('coolorKey'))
  " vim-tuner sees the options.
  let reg = g:tuner_registry['vim-coolor']
  call assert_equal(['coolor_syntax', 'coolor_pairs', 'coolor_tags', 'coolor_detect', 'coolor_skip'],
        \ map(copy(reg.options), 'v:val.name'))
  call assert_equal('', coolor#refresh())
endfunction

function! Test_ascii_links() abort
  " Every format group is linked to a common group.
  for ft in coolor#syntax#filetypes()
    call s:buffer(ft, [''])
  endfor
  let common = map(coolor#syntax#common(), 'v:val[0]')
  " Regions that only hold other items have no color of their own.
  let containers = ['coolorYamlFlow', 'coolorXmlTag', 'coolorXmlDecl', 'coolorXmlSubset',
        \ 'coolorXmlDoctype', 'coolorHtmlCssTag', 'coolorHtmlCss', 'coolorHtmlJsTag', 'coolorHtmlJs']
  for line in split(execute('highlight'), "\n")
    let group = matchstr(line, '^coolor\w\+')
    if group !=# '' && index(common, group) < 0 && index(containers, group) < 0
      call assert_true(index(common, s:common(group)) >= 0, group . ' -> ' . s:common(group))
    endif
  endfor
endfunction

let s:tests = ['Test_json', 'Test_yaml', 'Test_toml_ini_env', 'Test_xml_html', 'Test_detect',
      \ 'Test_pairs', 'Test_tags', 'Test_options', 'Test_ascii_links']
if $COOLOR_TESTS !=# ''
  let s:tests = split($COOLOR_TESTS)
endif
let s:failed = 0
for s:name in s:tests
  let v:errors = []
  try
    call call(s:name, [])
  catch
    call add(v:errors, v:exception . ' @ ' . v:throwpoint)
  endtry
  if empty(v:errors)
    call add(s:results, 'ok   ' . s:name)
  else
    let s:failed += 1
    call add(s:results, 'FAIL ' . s:name)
    call extend(s:results, map(copy(v:errors), '"     " . v:val'))
  endif
endfor

function! s:patch_level() abort
  let n = 0
  while has('patch' . (n + 1))
    let n += 1
  endwhile
  return n
endfunction

call add(s:results, printf('%s -- Vim %d.%d.%d', s:failed ? 'FAILED' : 'PASSED',
      \ v:version / 100, v:version % 100, s:patch_level()))

if $COOLOR_TEST_OUT !=# ''
  call writefile(s:results, $COOLOR_TEST_OUT)
else
  for s:line in s:results
    verbose echo s:line . "\n"
  endfor
endif
if s:failed
  cquit!
endif
qall!
