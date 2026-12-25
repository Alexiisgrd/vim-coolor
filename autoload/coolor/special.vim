" autoload/coolor/special.vim - colors of the formats that are neither code
" nor markup: CSV, logs, HTTP requests, .gitignore, subtitles, go.mod...
" License: MIT (see LICENSE)

let s:save_cpo = &cpo
set cpo&vim

let s:formats = {'csv': '#%s', 'tsv': '#%s', 'log': '# %s', 'http': '# %s', 'gitignore': '# %s',
      \ 'gitattributes': '# %s', 'srt': '', 'webvtt': 'NOTE %s', 'gomod': '// %s',
      \ 'gosum': '', 'xcconfig': '// %s'}

function! coolor#special#languages() abort
  return sort(keys(s:formats))
endfunction

function! coolor#special#commentstring(ft) abort
  return get(s:formats, a:ft, '')
endfunction

let s:url = '\<\%(https\=\|ftp\|wss\=\)://[^ \t<>"''`()\[\]{}]*[^ \t<>"''`()\[\]{}.,;:!?]'

function! coolor#special#build(ft) abort
  syntax case match
  call coolor#syntax#todo()
  call s:{a:ft}()
  call coolor#syntax#link({'coolorSpKey': 'coolorKey', 'coolorSpString': 'coolorString',
        \ 'coolorSpNumber': 'coolorNumber', 'coolorSpDate': 'coolorDate',
        \ 'coolorSpComment': 'coolorComment', 'coolorSpPunct': 'coolorPunct',
        \ 'coolorSpKeyword': 'coolorKeyword', 'coolorSpConst': 'coolorConstant',
        \ 'coolorSpVar': 'coolorVariable', 'coolorSpUrl': 'coolorUrl',
        \ 'coolorSpError': 'coolorError', 'coolorSpWarn': 'coolorTodo',
        \ 'coolorSpInfo': 'coolorFunction', 'coolorSpDebug': 'coolorComment',
        \ 'coolorSpAttr': 'coolorAttr', 'coolorSpDirective': 'coolorDirective',
        \ 'coolorSpEscape': 'coolorEscape', 'coolorSpHeading': 'coolorHeading',
        \ 'coolorSpCol0': 'coolorKey', 'coolorSpCol1': 'coolorString',
        \ 'coolorSpCol2': 'coolorType', 'coolorSpCol3': 'coolorNumber',
        \ 'coolorSpCol4': 'coolorAttr', 'coolorSpCol5': 'coolorAnchor'})
endfunction

" ----------------------------------------------------------------- CSV, TSV

" Each column has its own color, six colors in turn, so that a column is
" easy to follow down the file.
function! s:columns(sep) abort
  let n = 6
  for i in range(n)
    let next = (i + 1) % n
    let cell = '\%("\%([^"]\|""\)*"\|[^"' . a:sep . ']*\)'
    execute 'syntax match coolorSpCol' . i '/' . cell . '/ contained'
          \ 'nextgroup=coolorSpSep' . i
    execute 'syntax match coolorSpSep' . i '/' . a:sep . '/ contained nextgroup=coolorSpCol' . next
    execute 'highlight default link coolorSpSep' . i 'coolorPunct'
  endfor
  execute 'syntax match coolorSpRow /^/ nextgroup=coolorSpCol0'
endfunction

function! s:csv() abort
  call s:columns(',')
endfunction

function! s:tsv() abort
  call s:columns('\t')
endfunction

" -------------------------------------------------------------------- logs

function! s:log() abort
  syntax match coolorSpNumber /\<\d\+\%(\.\d\+\)\=\>/
  syntax match coolorSpConst /\<\%(0x\x\+\|\x\{8}-\%(\x\{4}-\)\{3}\x\{12}\|\x\{32,}\)\>/
  syntax match coolorSpConst /\<\d\{1,3}\%(\.\d\{1,3}\)\{3}\%(:\d\+\)\=\>/
  syntax region coolorSpString start=/"/ skip=/\\"/ end=/"/ oneline
  syntax match coolorSpKey /\<[A-Za-z_][A-Za-z0-9_.-]*\ze=/
  syntax match coolorSpAttr /\[[^\]]\{1,40}\]/
  execute 'syntax match coolorSpUrl +' . s:url . '+'
  " Dates and times: 2026-03-14T10:20:30.123Z, 14/Mar/2026:10:20:30, Mar 14 10:20:30
  syntax match coolorSpDate /\<\d\{4}-\d\d-\d\d\%([T ]\d\d:\d\d\%(:\d\d\%([.,]\d\+\)\=\)\=\%(Z\|\s\=[-+]\d\d:\=\d\d\)\=\)\=/
  syntax match coolorSpDate /\<\d\d\/\a\{3}\/\d\{4}:\d\d:\d\d:\d\d\%(\s[-+]\d\{4}\)\=/
  syntax match coolorSpDate /\<\a\{3}\s\+\d\{1,2}\s\d\d:\d\d:\d\d\>/
  syntax match coolorSpDate /\<\d\d:\d\d:\d\d\%([.,]\d\+\)\=\>/
  " Levels.
  syntax match coolorSpError /\<\%(ERROR\|ERR\|FATAL\|CRITICAL\|CRIT\|EMERG\|ALERT\|SEVERE\|PANIC\|FAILED\|FAILURE\|FAIL\)\>/
  syntax match coolorSpError /\c\<\%(error\|fatal\|critical\|panic\)\>:\@=/
  syntax match coolorSpError /\<\h\w*\%(Exception\|Error\)\>/
  syntax match coolorSpWarn /\<\%(WARNING\|WARN\|W\)\>/
  syntax match coolorSpWarn /\c\<warn\%(ing\)\=\>:\@=/
  syntax match coolorSpInfo /\<\%(INFO\|NOTICE\|I\)\>/
  syntax match coolorSpDebug /\<\%(DEBUG\|TRACE\|VERBOSE\|FINE\|FINER\|FINEST\|D\|T\)\>/
  syntax match coolorSpDebug /^\s\+at\s.*$/
endfunction

" ----------------------------------------------------- HTTP requests (.http)

function! s:http() abort
  syntax match coolorSpComment /^\s*\%(#\|\/\/\).*$/ contains=coolorTodo
  syntax match coolorSpHeading /^###.*$/
  syntax match coolorSpKeyword /^\s*\%(GET\|POST\|PUT\|PATCH\|DELETE\|HEAD\|OPTIONS\|CONNECT\|TRACE\)\>/
        \ nextgroup=coolorSpUrl skipwhite
  syntax match coolorSpUrl /\S\+/ contained contains=coolorSpVar nextgroup=coolorSpConst skipwhite
  syntax match coolorSpConst /HTTP\/[0-9.]\+/
  syntax match coolorSpKey /^[A-Za-z0-9-]\+\ze:/
  syntax match coolorSpVar /{{[^}]*}}/
  syntax match coolorSpVar /^@\h[-A-Za-z0-9_]*\ze\s*=/
  syntax region coolorSpString start=/"/ skip=/\\"/ end=/"/ oneline contains=coolorSpVar
  syntax match coolorSpNumber /\<-\=\d\+\%(\.\d\+\)\=\>/
  syntax keyword coolorSpConst true false null
endfunction

" ------------------------------------------- .gitignore, .gitattributes

function! s:gitignore() abort
  syntax match coolorSpComment /^#.*$/ contains=coolorTodo
  syntax match coolorSpKeyword /^!/
  syntax match coolorSpEscape /\\./
  syntax match coolorSpVar /\*\*\=\|?\|\[[^\]]*\]/
  syntax match coolorSpPunct /\//
endfunction

function! s:gitattributes() abort
  syntax match coolorSpComment /^\s*#.*$/ contains=coolorTodo
  syntax match coolorSpDirective /^\s*\[attr\]\S\+/
  syntax match coolorSpAttr /\s\zs[-!]\=[A-Za-z0-9_.][-A-Za-z0-9_.]*\%(=\S\+\)\=/ contains=coolorSpKeyword,coolorSpString
  syntax match coolorSpKeyword /\%(\s\)\@<=[-!]/ contained
  syntax match coolorSpString /=\zs\S\+/ contained
  syntax match coolorSpVar /\*\*\=\|?\|\[[^\]]*\]/
endfunction

" ------------------------------------------------------- subtitles

function! s:srt() abort
  call coolor#syntax#tags(1)
  syntax match coolorSpNumber /^\d\+\s*$/
  syntax match coolorSpDate /\<\d\d:\d\d:\d\d[,.]\d\d\d\>/
  syntax match coolorSpPunct /-->/
  syntax match coolorSpDirective /{\\[^}]*}/
endfunction

function! s:webvtt() abort
  call coolor#syntax#tags(1)
  syntax match coolorSpKeyword /\%^WEBVTT\>/
  syntax match coolorSpKeyword /^\%(STYLE\|REGION\)\s*$/
  syntax region coolorSpComment start=/^NOTE\>/ end=/^\s*$/ contains=coolorTodo
  syntax match coolorSpDate /\<\%(\d\+:\)\=\d\d:\d\d\.\d\d\d\>/
  syntax match coolorSpPunct /-->/
  syntax match coolorSpAttr /\<\%(align\|line\|position\|size\|vertical\|region\):\S\+/
endfunction

" ----------------------------------------------------------- go.mod, go.sum

function! s:gomod() abort
  syntax match coolorSpComment /\/\/.*$/ contains=coolorTodo
  syntax keyword coolorSpKeyword module go toolchain require replace exclude retract godebug tool
  syntax match coolorSpNumber /\<v\d\+\.\d\+\.\d\+[-+.0-9A-Za-z]*/
  syntax match coolorSpNumber /\%(^\s*\%(go\|toolchain\)\s\+\)\@<=\S\+/
  syntax match coolorSpString /\<[a-z0-9.-]\+\.[a-z]\{2,}\/\S*/
  syntax region coolorSpString start=/"/ skip=/\\"/ end=/"/ oneline
  syntax match coolorSpPunct /=>\|[()]/
endfunction

function! s:gosum() abort
  syntax match coolorSpString /^\S\+/ nextgroup=coolorSpNumber skipwhite
  syntax match coolorSpNumber /\S\+/ contained nextgroup=coolorSpComment skipwhite
  syntax match coolorSpComment /h1:\S\+/ contained
endfunction

" -------------------------------------------------------- Xcode .xcconfig

function! s:xcconfig() abort
  syntax match coolorSpComment /\/\/.*$/ contains=coolorTodo
  syntax match coolorSpDirective /^\s*#include?\=/
  syntax match coolorSpKey /^\s*\h\w*\%(\[[^\]]*\]\)*\ze\s*=/
  syntax match coolorSpVar /\$[({]\h\w*[)}]/
  syntax region coolorSpString start=/"/ skip=/\\"/ end=/"/ oneline contains=coolorSpVar
  syntax keyword coolorSpConst YES NO
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
