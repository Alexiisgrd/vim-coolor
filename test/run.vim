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
set t_Co=256
let s:dir = tempname()
let g:coolor_dir = s:dir . '/coolor'
let g:coolor_vimrc = s:dir . '/vimrc'
let g:coolor_backup = 0
call mkdir(s:dir, 'p')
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

function! Test_markup() abort
  call s:buffer('markdown', ['---', 'title: x', '---', '# Title', '',
        \ 'a **b** *c* ***d*** `e` [f](https://g.io) <https://h.io> snake_case 2 * 3',
        \ '- item', '> quote', '', '```', 'code', '```', '<b class="x">t</b>', 'Next', '----'])
  call s:check('markdown', [[2, 'title', 'coolorMdMetaKey'], [4, 'Title', 'coolorMdHeading'],
        \ [6, 'b**', 'coolorMdBold'], [6, 'c*', 'coolorMdItalic'], [6, 'd*', 'coolorMdBoldItalic'],
        \ [6, 'e`', 'coolorMdCode'], [6, 'f]', 'coolorMdLinkText'], [6, 'https://g', 'coolorMdLinkUrl'],
        \ [6, '<https://h', 'coolorMdUrl'], [6, 'snake', ''], [6, '2 *', ''],
        \ [7, '-', 'coolorMdList'], [8, 'quote', 'coolorMdQuote'], [11, 'code', 'coolorMdCodeBlock'],
        \ [13, 'class', 'coolorXmlAttr'], [14, 'Next', 'coolorMdHeading']])
  call assert_equal('coolorHeading', s:common('coolorMdHeading'))
  call s:buffer('mdx', ['import X from "./x"', '<X value={1} />', 'Text {name}'])
  call s:check('mdx', [[1, 'import', 'coolorMdxKeyword'], [1, '"./x"', 'coolorMdxString'],
        \ [2, 'X', 'coolorXmlTagName'], [2, '1', 'coolorMdxExpr'], [3, 'name', 'coolorMdxExpr']])
  call s:buffer('rst', ['Title', '=====', '', '**b** *i* ``c`` `l <https://x.io>`_ |s|', '',
        \ '.. note:: n', '', 'Ex::', '', '    lit', '', '.. a comment', ':f: v'])
  call s:check('rst', [[1, 'Title', 'coolorRstHeading'], [4, 'b**', 'coolorRstBold'],
        \ [4, 'i*', 'coolorRstItalic'], [4, 'c``', 'coolorRstCode'], [4, 'https', 'coolorRstLinkUrl'],
        \ [4, '|s|', 'coolorRstSubst'], [6, 'note', 'coolorRstDirective'], [10, 'lit', 'coolorRstLiteral'],
        \ [12, 'comment', 'coolorRstComment'], [13, ':f:', 'coolorRstField']])
  call s:buffer('asciidoc', ['= Title', ':a: v', '*b* _i_ `c` link:https://x.io[t] {a}', 'NOTE: n',
        \ '* item', '----', 'code', '----', '// c'])
  call s:check('asciidoc', [[1, 'Title', 'coolorAdocHeading'], [2, ':a:', 'coolorAdocAttr'],
        \ [3, 'b*', 'coolorAdocBold'], [3, 'i_', 'coolorAdocItalic'], [3, 'c`', 'coolorAdocCode'],
        \ [3, 'link', 'coolorAdocMacro'], [3, 'https', 'coolorAdocTarget'], [3, 't]', 'coolorAdocMacroText'],
        \ [3, '{a}', 'coolorAdocAttrRef'], [4, 'NOTE', 'coolorAdocAdmonition'], [5, '*', 'coolorAdocList'],
        \ [7, 'code', 'coolorAdocCodeBlock'], [9, '//', 'coolorAdocComment']])
  call s:buffer('tex', ['\section{Intro}', '\textbf{b} \emph{i} $x^2$ % c', '\begin{itemize}',
        \ '\item one \% two', '\end{itemize}'])
  call s:check('tex', [[1, 'Intro', 'coolorTexSectionTitle'], [2, 'b}', 'coolorTexArgBold'],
        \ [2, 'i}', 'coolorTexArgItalic'], [2, 'x^', 'coolorTexMath'], [2, '% c', 'coolorTexComment'],
        \ [3, 'itemize', 'coolorTexEnv'], [4, '\item', 'coolorTexItem'], [4, '\%', 'coolorTexEscape'],
        \ [4, 'two', '']])
  call s:buffer('org', ['#+TITLE: T', '* TODO Task :tag:', '*b* /i/ ~c~ [[https://x.io][l]]', '- item',
        \ '#+BEGIN_SRC sh', 'ls', '#+END_SRC', '# c'])
  call s:check('org', [[1, '#+TITLE', 'coolorOrgKeyword'], [2, 'TODO', 'coolorOrgTodo'],
        \ [2, 'Task', 'coolorOrgHeading'], [2, ':tag:', 'coolorOrgTags'], [3, 'b*', 'coolorOrgBold'],
        \ [3, 'i/', 'coolorOrgItalic'], [3, 'c~', 'coolorOrgCode'], [3, 'https', 'coolorOrgLinkUrl'],
        \ [3, 'l]', 'coolorOrgLinkText'], [4, '-', 'coolorOrgList'], [6, 'ls', 'coolorOrgBlock'],
        \ [8, '#', 'coolorOrgComment']])
  call s:buffer('mediawiki', ['== H ==', "'''b''' ''i'' [[P|t]] {{T|k=v|{{{1}}}}}", '* item', ' pre'])
  call s:check('mediawiki', [[1, 'H', 'coolorWikiHeading'], [2, "b'", 'coolorWikiBold'],
        \ [2, "i'", 'coolorWikiItalic'], [2, 't]', 'coolorWikiLink'], [2, 'k=', 'coolorWikiTemplateKey'],
        \ [2, '1', 'coolorWikiParam'], [3, '*', 'coolorWikiList'], [4, 'pre', 'coolorWikiPre']])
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
" The languages Vim may not know are colored by vim-coolor only when Vim has
" no syntax file: build them directly to test them in every Vim.
function! s:build(kind, ft, lines) abort
  enew!
  call setline(1, a:lines)
  syntax clear
  unlet! b:current_syntax
  call coolor#{a:kind}#build(a:ft)
endfunction

" 1 when Vim (not vim-coolor) has a {dir}/{ft}.vim file.
function! s:vim_has(dir, ft) abort
  return !empty(filter(globpath(&runtimepath, a:dir . '/' . a:ft . '.vim', 0, 1),
        \ 'stridx(fnamemodify(v:val, ":p"), s:root) != 0'))
endfunction

function! Test_code() abort
  " Every language builds without an error.
  for ft in coolor#code#languages()
    call s:build('code', ft, ['x'])
  endfor
  call s:build('code', 'rust', ['// c TODO', '#[derive(Debug)]', 'pub fn main() -> u32 {',
        \ "  let s = \"a\\n\"; let r = r#\"x \"y\"\"#; let c = 'a';", '  println!("{}", 0xff + 1.5e3);',
        \ "  let x: &'a str = None; /* b /* n */ c */ 1"])
  call s:check('rust', [[1, '// c', 'coolorCodeComment'], [1, 'TODO', 'coolorTodo'],
        \ [2, '#[', 'coolorCodePre'], [3, 'pub', 'coolorCodeKeyword'], [3, 'main', 'coolorCodeFunction'],
        \ [3, 'u32', 'coolorCodeType'], [4, '"a', 'coolorCodeString'], [4, '\n', 'coolorCodeEscape'],
        \ [4, 'r#', 'coolorCodeString'], [4, 'y"', 'coolorCodeString'], [4, "'a'", 'coolorCodeString'],
        \ [5, 'println!', 'coolorCodePre'], [5, '0xff', 'coolorCodeNumber'], [5, '1.5e3', 'coolorCodeNumber'],
        \ [6, "'a str", 'coolorCodeVar'], [6, 'None', 'coolorCodeConstant'], [6, 'c */', 'coolorCodeComment'],
        \ [6, ' 1', '']])
  call assert_equal('coolorKeyword', s:common('coolorCodeKeyword'))
  call s:build('code', 'typescript', ['import { x } from "./x";', '@Component({})',
        \ 'export class Foo<T> { private n: number = 42; s = `a ${b} c`; }'])
  call s:check('typescript', [[1, 'import', 'coolorCodeKeyword'], [1, '"./x"', 'coolorCodeString'],
        \ [2, '@Component', 'coolorCodePre'], [3, 'Foo', 'coolorCodeType'], [3, 'number', 'coolorCodeType'],
        \ [3, '42', 'coolorCodeNumber'], [3, '`a', 'coolorCodeString'], [3, '${b}', 'coolorCodeInterp']])
  call s:build('code', 'typescriptreact', ['const a = b < c;',
        \ 'return <div className="x" onClick={() => go(1)}>Hi</div>;'])
  call s:check('typescriptreact', [[1, '< c', ''], [2, 'div', 'coolorXmlTagName'],
        \ [2, 'className', 'coolorXmlAttr'], [2, '"x"', 'coolorXmlValue'], [2, 'go', 'coolorCodeFunction'],
        \ [2, '1)', 'coolorCodeNumber'], [2, 'div>;', 'coolorXmlTagName']])
  call s:build('code', 'terraform', ['# c', 'resource "aws" "web" {', '  ami = "a-${var.id}"',
        \ '  n = 2', '}'])
  call s:check('terraform', [[1, '#', 'coolorCodeComment'], [2, 'resource', 'coolorCodeSection'],
        \ [2, '"aws"', 'coolorCodeString'], [3, 'ami', 'coolorCodeKey'], [3, '${', 'coolorCodeInterp'],
        \ [4, '2', 'coolorCodeNumber']])
  call s:build('code', 'nix', ['{ pkgs ? import <nixpkgs> {} }:', "let name = \"x\"; in { s = '' m ''; } # c"])
  call s:check('nix', [[1, 'import', 'coolorCodeKeyword'], [1, '<nixpkgs>', 'coolorCodeVar'],
        \ [2, 'name', 'coolorCodeKey'], [2, "'' m", 'coolorCodeString'], [2, '# c', 'coolorCodeComment']])
  call s:build('code', 'ps1', ['function Get-X([string]$Name) { if ($Name -eq "a$Name") { $true } } # c'])
  call s:check('ps1', [[1, 'function', 'coolorCodeKeyword'], [1, 'Get-X', 'coolorCodeFunc'],
        \ [1, '[string]', 'coolorCodeType'], [1, '$Name)', 'coolorCodeVar'], [1, '-eq', 'coolorCodeKeyword'],
        \ [1, '"a', 'coolorCodeString'], [1, '$Name"', 'coolorCodeInterp'], [1, '$true', 'coolorCodeConst'],
        \ [1, '# c', 'coolorCodeComment']])
  call s:build('code', 'cypher', ['MATCH (n:Person) WHERE n.x CONTAINS $v RETURN n // c'])
  call s:check('cypher', [[1, 'MATCH', 'coolorCodeKeyword'], [1, ':Person', 'coolorCodeType'],
        \ [1, 'CONTAINS', 'coolorCodeKeyword'], [1, '$v', 'coolorCodeVar'], [1, '//', 'coolorCodeComment']])
  call s:build('code', 'elixir', ['def run(x), do: {:ok, "v#{x}", key: nil} # c'])
  call s:check('elixir', [[1, 'def', 'coolorCodeKeyword'], [1, ':ok', 'coolorCodeConst'],
        \ [1, '#{x}', 'coolorCodeInterp'], [1, 'key:', 'coolorCodeKey'], [1, 'nil', 'coolorCodeConstant'],
        \ [1, '# c', 'coolorCodeComment']])
  call assert_equal('// %s', coolor#code#commentstring('rust'))
  call assert_equal('# %s', coolor#code#commentstring('terraform'))
  call assert_equal(';; %s', coolor#code#commentstring('wat'))
endfunction

function! Test_templates() abort
  for ft in coolor#template#languages()
    call s:build('template', ft, ['x'])
  endfor
  call s:build('template', 'handlebars', ['<ul>{{#each items}}<li class="{{cls}}">{{name}}</li>{{/each}}{{! n }}</ul>'])
  call s:check('handlebars', [[1, 'ul', 'coolorXmlTagName'], [1, '{{#', 'coolorTplDelim'],
        \ [1, '#each', 'coolorTplKeyword'], [1, 'cls', 'coolorTplBlock'], [1, '{{!', 'coolorTplComment'],
        \ [1, '/each', 'coolorTplKeyword']])
  call s:build('template', 'jinja', ['<p>{% if user %}{{ user.name | upper }}{% endif %}</p>{# c #}'])
  call s:check('jinja', [[1, 'if', 'coolorTplKeyword'], [1, 'upper', 'coolorTplFunc'],
        \ [1, 'endif', 'coolorTplKeyword'], [1, '{# c', 'coolorTplComment'], [1, 'p>', 'coolorXmlTagName']])
  call s:build('template', 'blade', ['@if($a) {{ $b }} @endif {{-- c --}}'])
  call s:check('blade', [[1, '@if', 'coolorTplKeyword'], [1, '$a', 'coolorTplVar'],
        \ [1, '$b', 'coolorTplVar'], [1, '{{--', 'coolorTplComment']])
  call s:build('template', 'pug', ['//- c', 'div.box#main(title="x") Hi #{name}', '  p= user.name',
        \ '  +mixin'])
  call s:check('pug', [[1, '//-', 'coolorTplComment'], [2, 'div', 'coolorTplTag'], [2, '.box', 'coolorTplClass'],
        \ [2, 'title', 'coolorTplAttr'], [2, '"x"', 'coolorTplString'], [2, 'Hi', ''], [2, '#{', 'coolorTplInterp'],
        \ [3, '= user', 'coolorTplCodeAfter'], [4, '+mixin', 'coolorTplFunc']])
  call assert_equal('{{!-- %s --}}', coolor#template#commentstring('handlebars'))
  call assert_equal('<!-- %s -->', coolor#template#commentstring('vue'))
endfunction

function! Test_special() abort
  for ft in coolor#special#languages()
    call s:build('special', ft, ['x'])
  endfor
  call s:build('special', 'csv', ['a,"b, c",d', '1,2,3'])
  call s:check('csv', [[1, 'a', 'coolorSpCol0'], [1, '"b', 'coolorSpCol1'], [1, 'd', 'coolorSpCol2'],
        \ [1, ',d', 'coolorSpSep1'], [2, '3', 'coolorSpCol2']])
  call s:build('special', 'log', ['2026-03-14T10:20:30Z ERROR [main] k=v "m" 10.0.0.1 https://x.io/a',
        \ 'Mar 14 10:20:30 WARN x', '    at Foo.bar(Foo.java:1)'])
  call s:check('log', [[1, '2026', 'coolorSpDate'], [1, 'ERROR', 'coolorSpError'], [1, '[main]', 'coolorSpAttr'],
        \ [1, 'k=', 'coolorSpKey'], [1, '"m"', 'coolorSpString'], [1, '10.0', 'coolorSpConst'],
        \ [1, 'https', 'coolorSpUrl'], [2, 'Mar', 'coolorSpDate'], [2, 'WARN', 'coolorSpWarn'],
        \ [3, 'at', 'coolorSpDebug']])
  call s:build('special', 'gomod', ['module example.com/m // c', 'go 1.22', 'require golang.org/x/text v0.14.0'])
  call s:check('gomod', [[1, 'module', 'coolorSpKeyword'], [1, 'example', 'coolorSpString'],
        \ [1, '//', 'coolorSpComment'], [2, '1.22', 'coolorSpNumber'], [3, 'v0', 'coolorSpNumber']])
  call s:build('special', 'http', ['### R', 'GET https://x.io/{{id}} HTTP/1.1', 'Accept: a'])
  call s:check('http', [[1, '###', 'coolorSpHeading'], [2, 'GET', 'coolorSpKeyword'],
        \ [2, 'https', 'coolorSpUrl'], [2, '{{id}}', 'coolorSpVar'], [2, 'HTTP/', 'coolorSpConst'],
        \ [3, 'Accept', 'coolorSpKey']])
  call s:build('special', 'gitignore', ['# c', '!keep', '*.o'])
  call s:check('gitignore', [[1, '#', 'coolorSpComment'], [2, '!', 'coolorSpKeyword'], [3, '*', 'coolorSpVar']])
endfunction

" Vim's own syntax file wins; vim-coolor's runs only when Vim has none.
function! Test_fallback() abort
  for [ft, line, text, group] in [['typescript', 'let x = 1', 'let', 'coolorCodeKeyword'],
        \ ['rust', 'fn x() {}', 'fn', 'coolorCodeKeyword'],
        \ ['gosum', 'golang.org/x/text v0.14.0 h1:abc=', 'golang', 'coolorSpString']]
    call s:buffer(ft, [line])
    call assert_equal(s:vim_has('syntax', ft) ? '' : group,
          \ s:at(1, text) =~# '^coolor' ? s:at(1, text) : '', ft)
  endfor
  let g:coolor_skip = ['gosum']
  call s:buffer('gosum', ['golang.org/x/text v0.14.0 h1:abc='])
  call assert_equal('', s:at(1, 'golang') =~# '^coolor' ? s:at(1, 'golang') : '')
  unlet g:coolor_skip
endfunction

" The names of today, in every Vim (Vim 8.0 takes .rs for Hercules, .ts for
" XML, .tf for TinyFugue...).
function! Test_detect_languages() abort
  for [name, ft, text] in [['a.rs', 'rust', []], ['a.ts', 'typescript', ['let x = 1']],
        \ ['tr.ts', 'xml', ['<?xml version="1.0"?>']], ['a.tsx', 'typescriptreact', []],
        \ ['a.kt', 'kotlin', []], ['a.swift', 'swift', []], ['a.dart', 'dart', []], ['a.zig', 'zig', []],
        \ ['main.tf', 'terraform', ['resource "a" "b" {}']], ['a.tfvars', 'terraform-vars', []], ['terraform.tfstate', 'json', []], ['a.build', 'bzl', []], ['meson.build', 'meson', []],
        \ ['1.migration', 'sql', ['CREATE TABLE a (id int);']], ['2.migration', 'ruby', ['class A < ActiveRecord::Migration[7.0]']],
        \ ['u.seed', 'javascript', ['exports.seed = async function(knex) {}']],
        \ ['a.nix', 'nix', []], ['a.ex', 'elixir', ['defmodule A do']], ['a.exs', 'elixir', []],
        \ ['a.fs', 'fsharp', ['let x = 1']], ['a.edn', 'clojure', ['{:a 1}']], ['a.vue', 'vue', []],
        \ ['a.svelte', 'svelte', []], ['a.astro', 'astro', []], ['a.hbs', 'handlebars', []],
        \ ['a.j2', 'jinja', []], ['a.twig', 'twig', []], ['a.pug', 'pug', []], ['a.ejs', 'ejs', []],
        \ ['a.blade.php', 'blade', []], ['a.cshtml', 'razor', []], ['a.ps1', 'ps1', []],
        \ ['a.fish', 'fish', []], ['a.graphql', 'graphql', []], ['a.prisma', 'prisma', []],
        \ ['a.csv', 'csv', []], ['a.tsv', 'tsv', []], ['a.log', 'log', []], ['a.http', 'http', []],
        \ ['go.mod', 'gomod', []], ['go.sum', 'gosum', []], ['.gitignore', 'gitignore', []],
        \ ['.dockerignore', 'gitignore', []], ['.gitattributes', 'gitattributes', []],
        \ ['a.vtt', 'webvtt', []], ['a.srt', 'srt', []], ['a.gd', 'gdscript', []], ['a.glsl', 'glsl', []],
        \ ['a.hlsl', 'hlsl', []], ['a.wgsl', 'wgsl', []], ['a.mdx', 'mdx', []], ['a.org', 'org', []],
        \ ['a.wiki', 'mediawiki', []], ['a.sln', 'solution', []], ['a.csproj', 'xml', []],
        \ ['a.map', 'json', ['{"version":3}']], ['web.config', 'xml', ['<configuration/>']],
        \ ['yarn.lock', 'yaml', ['# yarn lockfile v1']], ['a.lock', 'json', ['{']],
        \ ['site.pp', 'puppet', ['class foo {']], ['a.unity', 'yaml', []], ['Containerfile', 'dockerfile', []],
        \ ['app.service', 'systemd', []], ['meson.build', 'meson', []], ['a.mjs', 'javascript', []]]
    execute 'silent noautocmd enew!'
    call setline(1, text)
    execute 'silent file' fnameescape(tempname() . '/' . name)
    filetype detect
    call assert_equal(ft, &filetype, name)
    setlocal nomodified
  endfor
  enew!
endfunction

" The 'commentstring' of the languages: vim-coolor's when Vim has no
" file type plugin that sets one.
function! Test_commentstring() abort
  for [ft, cms] in [['rust', '// %s'], ['terraform', '# %s'], ['handlebars', '{{!-- %s --}}'],
        \ ['gomod', '// %s'], ['csv', '#%s'], ['jsonc', '//%s']]
    call s:buffer(ft, [''])
    if s:vim_has('ftplugin', ft)
      call assert_notequal('/*%s*/', &l:commentstring, ft)
    else
      call assert_equal(cms, &l:commentstring, ft)
    endif
  endfor
endfunction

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
  " The templates are HTML: their tags close too.
  call assert_equal(['<p>Hi<br>{{ name }}</p>'], s:type('vue', '<p>Hi<br>{{ name }}</'))
  call assert_equal(['<li class="{{c}}"></li>'], s:type('handlebars', '<li class="{{c}}">'))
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
  call assert_equal(['coolor_theme', 'coolor_italic', 'coolor_transparent', 'coolor_accents',
        \ 'coolor_syntax', 'coolor_pairs', 'coolor_tags', 'coolor_detect', 'coolor_skip', 'coolor_fenced'],
        \ map(copy(reg.options), 'v:val.name'))
  call assert_equal('', coolor#refresh())
endfunction

function! Test_ascii_links() abort
  " Every format group is linked to a common group.
  for ft in coolor#syntax#filetypes()
    call s:buffer(ft, [''])
  endfor
  for kind in ['code', 'template', 'special']
    for ft in coolor#{kind}#languages()
      call s:build(kind, ft, [''])
    endfor
  endfor
  let common = map(coolor#syntax#common(), 'v:val[0]')
  " Regions that only hold other items have no color of their own.
  let containers = ['coolorYamlFlow', 'coolorXmlTag', 'coolorXmlDecl', 'coolorXmlSubset',
        \ 'coolorXmlDoctype', 'coolorHtmlCssTag', 'coolorHtmlCss', 'coolorHtmlJsTag', 'coolorHtmlJs',
        \ 'coolorMdTableRow', 'coolorMdxEsm', 'coolorAdocTable', 'coolorTexGroup', 'coolorOrgTableRow',
        \ 'coolorWikiTable', 'coolorCodeJsxExpr', 'coolorTplBlock', 'coolorTplFrontMatter',
        \ 'coolorTplAttrs', 'coolorSpRow']
  for line in split(execute('highlight'), "\n")
    let group = matchstr(line, '^coolor\w\+')
    if group !=# '' && index(common, group) < 0 && index(containers, group) < 0
      let target = s:common(group)
      " A file of its own kind (coolorJsonKeyTfstate) links to its format group.
      if target =~# '^coolor\w\+Key$\|^coolor\w\+Table$' && group =~# '^' . target . '\u'
        let target = s:common(target)
      endif
      call assert_true(index(common, target) >= 0, group . ' -> ' . target)
    endif
  endfor
endfunction

" ------------------------------------------------------------- themes

let s:syntax = ['keyword', 'func', 'string', 'number', 'type', 'special', 'preproc']

function! Test_theme_color() abort
  call assert_equal([18, 52, 86], coolor#theme#color#rgb('#123456'))
  call assert_equal('#123456', coolor#theme#color#hex([18, 52, 86]))
  call assert_true(coolor#theme#color#valid('#a1B2c3'))
  call assert_false(coolor#theme#color#valid('a1b2c3'))
  call assert_equal(16, coolor#theme#color#to256('#000000'))
  call assert_equal(231, coolor#theme#color#to256('#ffffff'))
  call assert_equal(196, coolor#theme#color#to256('#ff0000'))
  call assert_equal(244, coolor#theme#color#to256('#808080'))
  call assert_equal(1, coolor#theme#color#to16('#c03030', 16))
  call assert_equal(12, coolor#theme#color#to16('#6080ff', 16))
  call assert_equal(4, coolor#theme#color#to16('#6080ff', 8))
  call assert_equal('21.0', printf('%.1f', coolor#theme#color#contrast('#000000', '#ffffff')))
  call assert_equal('1.0', printf('%.1f', coolor#theme#color#contrast('#777777', '#777777')))
  call assert_equal('#808080', coolor#theme#color#blend('#000000', '#ffffff', 0.5))
  " OKLCH round trip, and changes that keep the other components.
  call assert_equal('#e7af5c', coolor#theme#color#adjust('#e7af5c', 0.0, 0.0, 0.0))
  let [l1, c1, h1] = coolor#theme#color#oklch('#e7af5c')
  let [l2, c2, h2] = coolor#theme#color#oklch(coolor#theme#color#adjust('#e7af5c', 0.05, 0.0, 0.0))
  call assert_true(abs(l2 - l1 - 0.05) < 0.01 && abs(h2 - h1) < 2.0)
  let [l3, c3, h3] = coolor#theme#color#oklch(coolor#theme#color#adjust('#e7af5c', 0.0, 0.0, 40.0))
  call assert_true(abs(l3 - l1) < 0.01 && abs(h3 - h1 - 40.0) < 2.0)
  " Out of the sRGB gamut: the chroma is lowered.
  call assert_true(coolor#theme#color#valid(coolor#theme#color#from_oklch(0.7, 0.5, 145.0)))
endfunction

" Every built-in theme must be easy to read.
function! Test_theme_readability() abort
  let roles = coolor#theme#themes#roles()
  let names = sort(keys(coolor#theme#themes#originals()))
  call assert_equal(30, len(names))
  for name in names
    let t = coolor#theme#themes#originals()[name]
    let p = t.palette
    call assert_equal(sort(copy(roles)), sort(keys(p)), name)
    call assert_true(index(['dark', 'light'], t.background) >= 0, name)
    let C = function('coolor#theme#color#contrast')
    call assert_true(C(p.fg, p.bg) >= 7.0, name . ': fg on bg')
    call assert_true(C(p.fg, p.bg_sel) >= 4.5, name . ': fg on bg_sel')
    call assert_true(C(p.comment, p.bg) >= 3.0, name . ': comment')
    for role in s:syntax + ['accent', 'error', 'warning', 'ok']
      call assert_true(C(p[role], p.bg) >= 4.5, name . ': ' . role . ' on bg')
      call assert_true(C(p[role], p.bg_alt) >= 4.0, name . ': ' . role . ' on bg_alt')
    endfor
    " The syntax colors can be told apart.
    for i in range(len(s:syntax))
      for j in range(i + 1, len(s:syntax) - 1)
        call assert_true(coolor#theme#color#distance(p[s:syntax[i]], p[s:syntax[j]]) >= 0.075,
              \ name . ': ' . s:syntax[i] . ' too close to ' . s:syntax[j])
      endfor
    endfor
  endfor
endfunction

" The well-known themes keep their own colors, come first in the list, and
" say where their colors come from.
function! Test_theme_classics() abort
  let classics = coolor#theme#themes#classics()
  call assert_equal(18, len(classics))
  call assert_equal('tokyonight-night', classics[0])
  call assert_equal(classics, coolor#theme#names()[: len(classics) - 1])
  call assert_equal('abyss', coolor#theme#names()[len(classics)])
  let roles = sort(copy(coolor#theme#themes#roles()))
  for name in classics
    let t = coolor#theme#theme(name)
    call assert_false(empty(t), name)
    call assert_equal(roles, sort(keys(t.palette)), name)
    call assert_true(t.origin !=# '', name)
    call assert_true(index(['dark', 'light'], t.background) >= 0, name)
    for hex in values(t.palette)
      call assert_true(coolor#theme#color#valid(hex), name . ': ' . hex)
    endfor
    " Solarized light, the lowest, is 4.1:1 by design.
    call assert_true(coolor#theme#color#contrast(t.palette.fg, t.palette.bg) >= 4.0, name . ': fg on bg')
  endfor
  " Keys, strings, numbers, keywords and types never share a color: a JSON
  " or YAML file must not look all the same.
  for name in classics
    let p = coolor#theme#theme(name).palette
    let core = ['keyword', 'func', 'string', 'number', 'type']
    for i in range(len(core))
      for j in range(i + 1, len(core) - 1)
        call assert_true(coolor#theme#color#distance(p[core[i]], p[core[j]]) >= 0.025,
              \ name . ': ' . core[i] . ' too close to ' . core[j])
      endfor
    endfor
  endfor
  " A classic can be used and copied like any theme.
  execute 'Coolor gruvbox-dark'
  call assert_equal('gruvbox-dark', g:colors_name ==# 'coolor' ? g:coolor_theme : '')
  call assert_match('guibg=#282828', execute('highlight Normal'))
endfunction

function! Test_theme_engine() abort
  let theme = coolor#theme#theme('glacier')
  let cmds = coolor#theme#engine#commands(theme, 'gui')
  call assert_true(len(cmds) > 80)
  let normal = filter(copy(cmds), 'v:val =~# "^highlight Normal "')
  call assert_equal(1, len(normal))
  call assert_match('guifg=' . theme.palette.fg . ' ctermfg=\d\+ guibg=' . theme.palette.bg, normal[0])
  " 8 colors: only numbers below 8.
  for cmd in coolor#theme#engine#commands(theme, 8)
    for n in map(split(matchstr(cmd, 'cterm[fb]g=\d\+.*'), ' '), 'matchstr(v:val, "cterm[fb]g=\\zs\\d\\+")')
      call assert_true(n ==# '' || str2nr(n) < 8, cmd)
    endfor
  endfor
  " The groups of a theme win.
  let theme.groups = {'Comment': {'fg': 'accent', 'attr': 'bold'}}
  let cmd = filter(coolor#theme#engine#commands(theme, 'gui'), 'v:val =~# "^highlight Comment "')[0]
  call assert_match('guifg=' . theme.palette.accent . ' .* gui=bold', cmd)
  " Italic can be turned off.
  let g:coolor_italic = 0
  let cmd = filter(coolor#theme#engine#commands(coolor#theme#theme('glacier'), 'gui'), 'v:val =~# "^highlight Comment "')[0]
  call assert_match('gui=NONE', cmd)
  unlet g:coolor_italic
endfunction

function! Test_theme_colorscheme() abort
  for name in coolor#theme#names()
    let g:coolor_theme = name
    let v:errmsg = ''
    colorscheme coolor
    call assert_equal('', v:errmsg, name)
    call assert_equal('coolor', g:colors_name)
    call assert_equal(coolor#theme#theme(name).background, &background, name)
    call assert_equal(coolor#theme#theme(name).palette.keyword,
          \ synIDattr(synIDtrans(hlID('Statement')), 'fg#', 'gui'), name)
    call assert_equal(coolor#theme#theme(name).palette.bg,
          \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'), name)
  endfor
  let g:coolor_theme = 'paper'
  colorscheme coolor
  call assert_equal(coolor#theme#theme('paper').palette.bg,
        \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'))
  call assert_equal(coolor#theme#theme('paper').palette.keyword,
        \ synIDattr(synIDtrans(hlID('Statement')), 'fg#', 'gui'))
  " An unknown theme falls back to ember.
  let g:coolor_theme = 'nope'
  silent! colorscheme coolor
  call assert_equal(coolor#theme#theme('ember').palette.bg,
        \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'))
endfunction

function! Test_theme_user_theme() abort
  " A theme file written by hand: only a few colors, the rest from its base.
  call mkdir(g:coolor_dir, 'p')
  call writefile(['call coolor#theme#define(''mine'', {''base'': ''moss'',',
        \ '      \ ''palette'': {''keyword'': ''#ff8800''},',
        \ '      \ ''groups'': {''Comment'': {''fg'': ''keyword''}}})'],
        \ g:coolor_dir . '/mine.vim')
  call coolor#theme#store#load()
  let t = coolor#theme#theme('mine')
  call assert_equal('#ff8800', t.palette.keyword)
  call assert_equal(coolor#theme#theme('moss').palette.bg, t.palette.bg)
  call assert_equal('dark', t.background)
  call assert_equal(1, t.custom)
  call assert_true(index(coolor#theme#names(), 'mine') >= 0)
  " Saved by Coolor, then read back.
  let t.palette.fg = '#eeeeee'
  call assert_equal('', coolor#theme#store#save('mine2', t))
  call coolor#theme#store#load()
  let t2 = coolor#theme#theme('mine2')
  call assert_equal(t.palette, t2.palette)
  call assert_equal({'Comment': {'fg': 'keyword'}}, t2.groups)
  call assert_equal('moss', t2.base)
  call assert_true(coolor#theme#store#delete('mine2'))
endfunction

function! Test_theme_vimrc() abort
  call writefile(['" my vimrc', 'set number'], g:coolor_vimrc)
  let g:coolor_theme = 'dusk'
  call assert_equal('', coolor#theme#store#write_vimrc())
  call assert_equal(['" my vimrc', 'set number', '',
        \ '" >>> coolor >>> theme chosen with :Coolor (vim-coolor)',
        \ 'let g:coolor_theme = ''dusk''', 'silent! colorscheme coolor',
        \ '" <<< coolor <<<'], readfile(g:coolor_vimrc))
  " Updated in place, other lines kept.
  call writefile(readfile(g:coolor_vimrc) + ['set list'], g:coolor_vimrc)
  let g:coolor_theme = 'sky'
  let g:coolor_transparent = 1
  call coolor#theme#store#write_vimrc()
  call assert_equal(['" my vimrc', 'set number', '',
        \ '" >>> coolor >>> theme chosen with :Coolor (vim-coolor)',
        \ 'let g:coolor_theme = ''sky''', 'let g:coolor_transparent = 1',
        \ 'silent! colorscheme coolor', '" <<< coolor <<<', 'set list'],
        \ readfile(g:coolor_vimrc))
  unlet g:coolor_transparent
  " The tuner registry entry, and its callback.
  let reg = g:tuner_registry['vim-coolor']
  call assert_equal('coolor#theme#names', reg.options[0].choices)
  call assert_equal(coolor#theme#names(), call(reg.options[0].choices, []))
  let g:coolor_theme = 'frost'
  call assert_match('^Saved', coolor#theme#tuner_changed('g:coolor_theme', 'frost'))
  call assert_true(index(readfile(g:coolor_vimrc), 'let g:coolor_theme = ''frost''') >= 0)
  call assert_equal('light', &background)
endfunction

function! Test_theme_commands() abort
  call assert_equal(2, exists(':Coolor'))
  call assert_equal(2, exists(':CoolorEdit'))
  call feedkeys(":Coolor gl\<C-a>\<C-b>\"\<CR>", 'tx')
  call assert_equal('"Coolor glacier', histget(':', -1))
  Coolor harbor
  call assert_equal('harbor', g:coolor_theme)
  call assert_equal('coolor', g:colors_name)
endfunction

function! Test_theme_interactive() abort
  " script(1) may send an end-of-file (CTRL-D) to the terminal: drop it.
  sleep 300m
  while getchar(1)
    call getchar()
  endwhile
  set laststatus=2 showtabline=1
  call setline(1, ['int main(void)', '{', '  return 0;', '}'])
  set filetype=c
  let g:coolor_theme = 'ember'
  colorscheme coolor

  " Moving previews the theme, <Esc> puts the old one back.
  call feedkeys("/glac\<CR>", 't')
  call feedkeys("\<Esc>q", 't')
  Coolor
  call assert_equal('ember', g:coolor_theme)
  call assert_equal(coolor#theme#theme('ember').palette.bg,
        \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'))
  call assert_equal(1, tabpagenr('$'))
  call assert_equal(0, bufexists('[Coolor]'))
  call assert_equal([2, 1], [&laststatus, &showtabline])

  " <CR> chooses the theme of this file type only, and saves it in the vimrc.
  call feedkeys("/glac\<CR>\<CR>", 't')
  Coolor
  call assert_equal('ember', g:coolor_theme)
  call assert_equal({'c': 'glacier'}, g:coolor_themes)
  call assert_equal('glacier', coolor#theme#for_buffer())
  call assert_equal(coolor#theme#theme('glacier').palette.bg,
        \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'))
  call assert_true(index(readfile(g:coolor_vimrc), 'let g:coolor_themes = {''c'': ''glacier''}') >= 0)
  " Another file type shows the default theme, and back.
  new
  setfiletype json
  call assert_equal(coolor#theme#theme('ember').palette.bg,
        \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'))
  " The links of the formats survive the change of theme.
  call assert_equal('coolorString', s:common('coolorJsonString'))
  call assert_equal('String', s:common('coolorString'))
  wincmd p
  call assert_equal(coolor#theme#theme('glacier').palette.bg,
        \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'))
  " R: back to the default colors; A: the default theme of every file.
  call feedkeys("R", 't')
  Coolor
  call assert_equal({}, g:coolor_themes)
  call assert_equal(coolor#theme#theme('ember').palette.bg,
        \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'))
  call feedkeys("/glac\<CR>A", 't')
  Coolor
  call assert_equal('glacier', g:coolor_theme)
  call assert_equal({}, g:coolor_themes)
  call assert_true(index(readfile(g:coolor_vimrc), 'let g:coolor_theme = ''glacier''') >= 0)
  wincmd p
  close

  " Edit a copy: lighter keyword, a hand-typed color, then save it.
  call feedkeys("e/keyw\<CR>++\<Esc>/fg\<CR>\<CR>\<C-u>#abcdef\<CR>", 't')
  call feedkeys("w\<C-u>cold\<CR>qq", 't')
  Coolor
  call assert_equal('cold', g:coolor_themes.c)
  let t = coolor#theme#theme('cold')
  call assert_equal('glacier', t.base)
  call assert_equal('#abcdef', t.palette.fg)
  let base = coolor#theme#theme('glacier').palette.keyword
  call assert_true(coolor#theme#color#oklch(t.palette.keyword)[0]
        \ > coolor#theme#color#oklch(base)[0] + 0.03)
  call assert_true(filereadable(g:coolor_dir . '/cold.vim'))
  call assert_equal('#abcdef', synIDattr(synIDtrans(hlID('Normal')), 'fg#', 'gui'))

  " The groups page: Comment in bold.
  call feedkeys("\<Tab>/Comment\<CR>1w\<CR>q", 't')
  CoolorEdit cold
  call assert_match('bold', coolor#theme#theme('cold').groups.Comment.attr)

  " Changes not saved are forgotten (after a y to confirm).
  call feedkeys("+qy", 't')
  CoolorEdit cold
  call assert_equal(t.palette.bg, coolor#theme#theme('cold').palette.bg)

  " Delete a theme of yours: back to its base.
  call feedkeys("/cold\<CR>Dyq", 't')
  Coolor
  call assert_false(filereadable(g:coolor_dir . '/cold.vim'))
  call assert_equal(-1, index(coolor#theme#names(), 'cold'))
  call assert_equal('glacier', g:coolor_theme)
endfunction

" The block of vim-swatch, the former name, is replaced by the one of
" vim-coolor.
function! Test_theme_from_swatch() abort
  let saved = get(g:, 'coolor_theme', '')
  call writefile(['set number', '', '" >>> swatch >>> theme chosen with :Swatch (vim-swatch)',
        \ "let g:swatch_theme = 'canopy'", 'silent! colorscheme swatch', '" <<< swatch <<<'],
        \ g:coolor_vimrc)
  let g:coolor_theme = 'canopy'
  call assert_equal('', coolor#theme#store#write_vimrc())
  let lines = readfile(g:coolor_vimrc)
  call assert_equal(-1, match(lines, 'swatch'))
  call assert_equal(1, count(lines, "let g:coolor_theme = 'canopy'"))
  call assert_equal('set number', lines[0])
  let g:coolor_theme = saved
  call delete(g:coolor_vimrc)
endfunction

" The color of the main element of the buffer, as set by vim-coolor.
function! s:fg(group) abort
  return synIDattr(synIDtrans(hlID(a:group)), 'fg#')
endfunction

function! Test_accents() abort
  let save = [&termguicolors, get(g:, 'coolor_theme', '')]
  set termguicolors
  let g:coolor_theme = 'gruvbox-dark'
  colorscheme coolor
  " The table: the colors editors give to each kind of file.
  call assert_equal('#cbcb41', coolor#accent#source('data.json', 'json'))
  call assert_equal('#599eff', coolor#accent#source('main.c', 'c'))
  call assert_equal('#701516', coolor#accent#source('show.html.erb', 'eruby'))
  call assert_equal('#5f43e9', coolor#accent#source('terraform.tfstate', 'json'))
  call assert_equal('#458ee6', coolor#accent#source('Dockerfile', 'dockerfile'))
  call assert_equal('#599eff', coolor#accent#source('', 'c'))
  " No icon color: the colors of GitHub (Jinja, AsciiDoc), else a hue of
  " its own (reStructuredText is black for GitHub, systemd has no color).
  call assert_equal('#a52a22', coolor#accent#source('a.j2', 'jinja'))
  call assert_equal('#73a0c5', coolor#accent#source('a.adoc', 'asciidoc'))
  for [name, ft] in [['a.rst', 'rst'], ['a.service', 'systemd'], ['a.proto', 'proto'],
        \ ['a.dbml', 'dbml'], ['a.ninja', 'ninja'], ['a.ini', 'dosini'], ['a.log', 'log']]
    call assert_true(coolor#theme#color#valid(coolor#accent#source(name, ft)), name)
  endfor
  " Every theme: readable, apart from the strings, numbers and comments, and
  " the formats do not all look alike.
  let sources = ['#cbcb41', '#d70000', '#9c4221', '#599eff', '#5f43e9', '#ffbc03', '#e37933']
  for name in coolor#theme#names()
    let t = coolor#theme#theme(name)
    let p = t.palette
    let seen = {}
    for src in sources
      let hex = coolor#accent#adapt(src, p, t.background)
      call assert_true(coolor#theme#color#valid(hex), name . ' ' . src)
      call assert_true(coolor#theme#color#contrast(hex, p.bg) >= 3.0, name . ' ' . src . ' ' . hex)
      for role in ['string', 'number', 'comment']
        call assert_true(coolor#theme#color#distance(hex, p[role]) >= 0.02, name . ' ' . src . ' ' . role)
      endfor
      let seen[hex] = 1
    endfor
    call assert_true(len(seen) >= 4, name . ': ' . string(keys(seen)))
  endfor
  call assert_equal('', coolor#accent#adapt('#dddddd', coolor#theme#theme('ember').palette, 'dark'))
  " Two file types never look alike, even with the same color in editors:
  " JSON and JavaScript, Ruby and ERB.
  for name in coolor#theme#names()
    let t = coolor#theme#theme(name)
    let pairs = [['json', 'javascript'], ['ruby', 'eruby'], ['yaml', 'toml'], ['json', 'python']]
    for [a, b] in pairs
      let ca = coolor#accent#adapt(coolor#accent#source('', a), t.palette, t.background, a)
      let cb = coolor#accent#adapt(coolor#accent#source('', b), t.palette, t.background, b)
      call assert_true(coolor#theme#color#distance(ca, cb) >= 0.03, name . ' ' . a . '/' . b . ' ' . ca . ' ' . cb)
    endfor
  endfor
  " Applied to the buffers: JSON keys, the keywords of C, the <% %> of ERB.
  let files = []
  for [name, lines, group] in [['t.json', ['{"a": 1}'], 'coolorJsonKey'],
        \ ['t.yaml', ['a: 1'], 'coolorYamlKey'],
        \ ['t.c', ['int main(void) { if (1) return 0; }'], 'cConditional'],
        \ ['t.erb', ['<% if x %>'], 'erubyDelimiter']]
    let file = s:dir . '/' . name
    call writefile(lines, file)
    execute 'edit!' fnameescape(file)
    doautocmd BufEnter
    call add(files, [name, group, s:fg(group)])
  endfor
  let p = coolor#theme#theme('gruvbox-dark').palette
  call assert_equal(coolor#accent#adapt('#cbcb41', p, 'dark', 'json'), files[0][2])
  call assert_equal(coolor#accent#adapt('#d70000', p, 'dark', 'yaml'), files[1][2])
  call assert_equal(coolor#accent#adapt('#599eff', p, 'dark', 'c'), files[2][2])
  call assert_equal(coolor#accent#adapt('#701516', p, 'dark', 'eruby'), files[3][2])
  let colors = {}
  for f in files
    let colors[f[2]] = 1
  endfor
  call assert_equal(4, len(colors), string(files))
  " The same syntax, another kind: groups of its own, so that a JSON file
  " and a tfstate file keep their colors side by side.
  let file = s:dir . '/terraform.tfstate'
  call writefile(['{"version": 4}'], file)
  execute 'edit!' fnameescape(file)
  doautocmd BufEnter
  call assert_equal('json', &filetype)
  call assert_equal('coolorJsonKeyTfstate', s:at(1, '"version"'))
  call assert_equal(coolor#accent#adapt('#5f43e9', p, 'dark', 'json'), s:fg('coolorJsonKeyTfstate'))
  call assert_equal(files[0][2], s:fg('coolorJsonKey'))
  call assert_equal('Tfstate', coolor#accent#suffix())
  let file = s:dir . '/docker-compose.yml'
  call writefile(['services:'], file)
  execute 'edit!' fnameescape(file)
  call assert_equal('coolorYamlKeyDockercomposeyml', s:at(1, 'services'))
  " Off: the groups take the colors of the theme again.
  let g:coolor_accents = 0
  call coolor#accent#refresh()
  call assert_equal(p.func, s:fg('coolorJsonKey'))
  call assert_equal('coolorKey', s:common('coolorJsonKey'))
  unlet g:coolor_accents
  " A new theme: its own colors.
  let g:coolor_theme = 'tokyonight-day'
  colorscheme coolor
  execute 'buffer' bufnr(s:dir . '/t.erb')
  doautocmd BufEnter
  call assert_equal(coolor#accent#adapt('#701516', coolor#theme#theme('tokyonight-day').palette, 'light', 'eruby'),
        \ s:fg('erubyDelimiter'))
  enew!
  let &termguicolors = save[0]
  let g:coolor_theme = save[1]
endfunction

let s:tests = ['Test_json', 'Test_yaml', 'Test_toml_ini_env', 'Test_xml_html', 'Test_markup',
      \ 'Test_code', 'Test_templates', 'Test_special', 'Test_fallback', 'Test_detect',
      \ 'Test_detect_languages', 'Test_commentstring', 'Test_pairs', 'Test_tags', 'Test_options', 'Test_ascii_links']
      \ + ['Test_theme_color', 'Test_theme_readability', 'Test_theme_classics', 'Test_accents', 'Test_theme_engine', 'Test_theme_colorscheme', 'Test_theme_user_theme', 'Test_theme_vimrc', 'Test_theme_commands', 'Test_theme_interactive', 'Test_theme_from_swatch']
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

call delete(s:dir, 'rf')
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
