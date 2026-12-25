" autoload/coolor/template.vim - colors of the template languages
" License: MIT (see LICENSE)
"
" A template is HTML (with the colors of vim-coolor's HTML) with tags of
" code in it: {{ }}, {% %}, <% %>, @... The code in the tags gets keywords,
" strings, numbers and variables; it can be anywhere, even in a value of an
" attribute. Used when Vim has no syntax file for the language.

let s:save_cpo = &cpo
set cpo&vim

let s:jinja_kw = 'if elif else endif for endfor in not and or is block endblock extends include'
      \ . ' import from as with endwith macro endmacro call endcall filter endfilter set endset raw'
      \ . ' endraw autoescape endautoescape trans endtrans pluralize do continue break recursive'
      \ . ' scoped ignore missing context without'
let s:cs_kw = 'if else for foreach in while do switch case default break continue return var new'
      \ . ' using namespace class public private protected static void int string bool true false'
      \ . ' null this await async try catch finally throw typeof is as model inject section'
      \ . ' layout page code functions inherits implements'

" A template: {
"   'base':    'html' (default) or 'text'
"   'code':    [[start, end], ...] the tags of code (patterns)
"   'comment': [[start, end], ...] the comments
"   'kw':      words of the code     'const': constants
"   'include': a syntax file for the code in the tags (javascript...)
"   'top':     [[group, pattern], ...] items outside the tags (@if...)
" }
let s:templates = {
      \ 'handlebars': {'code': [['{{{', '}}}'], ['{{\~\=', '\~\=}}']],
      \   'comment': [['{{!--', '--}}'], ['{{!', '}}']],
      \   'kw': 'if unless each with else as lookup log this', 'const': 'true false null undefined',
      \   'inner': [['Keyword', '\%({{\~\=\)\@<=\s*[#/^>&]\s*[-A-Za-z0-9_.]\+'], ['Var', '@\h\w*']]},
      \ 'mustache': {'code': [['{{{', '}}}'], ['{{', '}}']], 'comment': [['{{!', '}}']],
      \   'inner': [['Keyword', '\%({{\)\@<=\s*[#/^>&]\s*[-A-Za-z0-9_.]\+']]},
      \ 'twig': {'code': [['{{-\=', '-\=}}'], ['{%-\=', '-\=%}']], 'comment': [['{#', '#}']],
      \   'kw': s:jinja_kw . ' elseif embed endembed use apply endapply verbatim endverbatim'
      \     . ' sandbox endsandbox deprecated guard flush',
      \   'const': 'true false null none', 'inner': [['Func', '|\s*\zs\h\w*']]},
      \ 'jinja': {'code': [['{{-\=', '-\=}}'], ['{%-\=', '-\=%}']], 'comment': [['{#', '#}']],
      \   'kw': s:jinja_kw, 'const': 'true false none True False None',
      \   'inner': [['Func', '|\s*\zs\h\w*']]},
      \ 'ejs': {'code': [['<%[=\-_]\=', '[-_]\=%>']], 'comment': [['<%#', '%>']], 'include': 'javascript'},
      \ 'blade': {'code': [['{!!', '!!}'], ['{{', '}}']], 'comment': [['{{--', '--}}']],
      \   'inner': [['Var', '\$\h\w*']],
      \   'top': [['Keyword', '@\h\w*'], ['Var', '\$\h\w*']]},
      \ 'razor': {'code': [['@{', '}'], ['@(', ')']], 'comment': [['@\*', '\*@']], 'kw': s:cs_kw,
      \   'top': [['Keyword', '@\%(if\|else\|foreach\|for\|while\|switch\|using\|model\|inject\|page\|layout\|section\|code\|functions\|inherits\|implements\|namespace\|addTagHelper\|await\)\>'],
      \     ['Var', '@\h[A-Za-z0-9_.]*\%(([^)]*)\)\=']]},
      \ 'aspx': {'code': [['<%[=:#$@]\=', '%>']], 'comment': [['<%--', '--%>']], 'kw': s:cs_kw},
      \ 'velocity': {'code': [], 'comment': [['#\*', '\*#']],
      \   'top': [['Keyword', '#{\=\%(if\|elseif\|else\|end\|foreach\|set\|macro\|parse\|include\|break\|stop\|define\|evaluate\)\>}\='],
      \     ['Var', '\$!\={\=\h[A-Za-z0-9_.]*\%(([^)]*)\)\=}\='], ['Comment', '##.*$']]},
      \ 'freemarker': {'code': [['<#', '>'], ['</#', '>'], ['<@', '/\=>'], ['${', '}']],
      \   'comment': [['<#--', '-->']],
      \   'kw': 'if elseif else list items sep break assign global local include import macro'
      \     . ' nested return function attempt recover switch case default on as using',
      \   'const': 'true false', 'inner': [['Func', '?\h\w*']]},
      \ 'epuppet': {'base': 'text', 'code': [['<%[=\-]\=', '-\=%>']], 'comment': [['<%#', '%>']],
      \   'kw': 'if elsif else unless each end', 'inner': [['Var', '\$\h[A-Za-z0-9_:]*']]},
      \ 'vue': {'code': [['{{', '}}']], 'include': 'javascript', 'html_only': 1},
      \ 'svelte': {'code': [['{', '}']], 'include': 'javascript', 'html_only': 1,
      \   'inner': [['Keyword', '\%({\)\@<=[#:/@]\%(if\|else\|each\|await\|then\|catch\|key\|snippet\|render\|html\|debug\|const\)\>']]},
      \ 'astro': {'code': [['{', '}']], 'include': 'javascript', 'frontmatter': 1, 'html_only': 1},
      \ }

function! coolor#template#languages() abort
  return sort(keys(s:templates) + ['pug', 'slim'])
endfunction

function! coolor#template#commentstring(ft) abort
  let T = get(s:templates, a:ft, {})
  if a:ft ==# 'pug' || a:ft ==# 'slim'
    return a:ft ==# 'pug' ? '//- %s' : '/ %s'
  elseif !empty(get(T, 'comment', []))
    let [open, close] = T.comment[0]
    return substitute(open, '\\', '', 'g') . ' %s ' . substitute(close, '\\', '', 'g')
  elseif has_key(s:templates, a:ft) && get(T, 'base', 'html') ==# 'html'
    return '<!-- %s -->'
  endif
  return ''
endfunction

function! s:include(cluster, file) abort
  let save = exists('b:current_syntax') ? b:current_syntax : ''
  unlet! b:current_syntax
  try
    execute 'syntax include' a:cluster 'syntax/' . a:file . '.vim'
  catch
  finally
    if save !=# ''
      let b:current_syntax = save
    else
      unlet! b:current_syntax
    endif
  endtry
endfunction

function! coolor#template#build(ft) abort
  if a:ft ==# 'pug' || a:ft ==# 'slim'
    return s:indented(a:ft)
  endif
  let T = s:templates[a:ft]
  if get(T, 'base', 'html') ==# 'html'
    call coolor#syntax#xml('html')
  else
    call coolor#syntax#todo()
  endif
  " The code in the tags.
  let inner = ['coolorTplString', 'coolorTplNumber']
  syntax region coolorTplString start=/"/ skip=/\\\\\|\\"/ end=/"/ contained oneline
  syntax region coolorTplString start=/'/ skip=/\\\\\|\\'/ end=/'/ contained oneline
  syntax match coolorTplNumber /\<\d\+\%(\.\d\+\)\=\>/ contained
  if get(T, 'kw', '') !=# ''
    execute 'syntax keyword coolorTplKeyword contained' T.kw
    call add(inner, 'coolorTplKeyword')
  endif
  if get(T, 'const', '') !=# ''
    execute 'syntax keyword coolorTplConst contained' T.const
    call add(inner, 'coolorTplConst')
  endif
  for [group, pat] in get(T, 'inner', [])
    execute 'syntax match coolorTpl' . group '+' . pat . '+ contained'
    call add(inner, 'coolorTpl' . group)
  endfor
  let contains = join(inner, ',')
  if has_key(T, 'include')
    call s:include('@coolorTplCode', T.include)
    let contains .= ',@coolorTplCode'
  endif
  " The tags can be anywhere: in the text, in a tag, in a value, in a script.
  let not_in = 'ALLBUT,coolorTplBlock,coolorTplComment,' . join(inner, ',')
  if get(T, 'html_only', 0)
    " { } is also JavaScript: only in the text and the tags of the HTML.
    let not_in = 'coolorXmlTag,coolorXmlValue'
  endif
  for [start, end] in get(T, 'code', [])
    execute 'syntax region coolorTplBlock matchgroup=coolorTplDelim keepend'
          \ 'start=+' . start . '+ end=+' . end . '+ contains=' . contains
          \ 'containedin=' . not_in
  endfor
  for [start, end] in get(T, 'comment', [])
    execute 'syntax region coolorTplComment keepend start=+' . start . '+ end=+' . end . '+'
          \ 'contains=coolorTodo containedin=' . not_in
  endfor
  for [group, pat] in get(T, 'top', [])
    execute 'syntax match coolorTpl' . group '+' . pat . '+ containedin=' . not_in
  endfor
  if get(T, 'frontmatter', 0)
    " Astro: the code of the component between two --- at the top.
    syntax region coolorTplFrontMatter matchgroup=coolorTplDelim keepend
          \ start=/\%^---\s*$/ end=/^---\s*$/ contains=@coolorTplCode
  endif
  syntax sync minlines=200
  call coolor#syntax#link({'coolorTplDelim': 'coolorDirective', 'coolorTplComment': 'coolorComment',
        \ 'coolorTplString': 'coolorString', 'coolorTplNumber': 'coolorNumber',
        \ 'coolorTplKeyword': 'coolorKeyword', 'coolorTplConst': 'coolorConstant',
        \ 'coolorTplVar': 'coolorVariable', 'coolorTplFunc': 'coolorFunction'})
endfunction

" Pug (Jade) and Slim: HTML written with indentation.
"   div.box#main(title="x") Text      (Pug)
"   div.box#main title="x" Text       (Slim)
function! s:indented(ft) abort
  syntax case match
  call coolor#syntax#todo()
  let pug = a:ft ==# 'pug'
  let after = 'nextgroup=coolorTplClass,coolorTplAttrs,coolorTplCodeAfter'
  execute 'syntax match coolorTplTag /^\s*\zs[A-Za-z][-A-Za-z0-9:]*/' after
  execute 'syntax match coolorTplClass /[.#][-A-Za-z0-9_]\+/ contained' after
  execute 'syntax match coolorTplClass /^\s*\zs[.#][-A-Za-z0-9_]\+/' after
  " p= user.name, a!= html: the rest of the line is code.
  syntax match coolorTplCodeAfter /!\==\s.*$/ contained contains=coolorTplString
  if pug
    syntax region coolorTplAttrs matchgroup=coolorTplPunct start=/(/ end=/)/ contained
          \ contains=coolorTplAttr,coolorTplString,coolorTplPunct
          \ nextgroup=coolorTplClass,coolorTplCodeAfter
  else
    syntax region coolorTplAttrs matchgroup=coolorTplPunct start=/[(\[{]/ end=/[)\]}]/ contained
          \ contains=coolorTplAttr,coolorTplString
    syntax match coolorTplAttr /\%(\s\)\@<=[A-Za-z_:@][-A-Za-z0-9_:.@]*\ze=/
  endif
  syntax match coolorTplAttr /[A-Za-z_:@][-A-Za-z0-9_:.@]*\ze\s*!\==/ contained
  syntax match coolorTplPunct /[=,]/ contained
  syntax region coolorTplString start=/"/ skip=/\\\\\|\\"/ end=/"/ oneline contains=coolorTplInterp
  syntax region coolorTplString start=/'/ skip=/\\\\\|\\'/ end=/'/ oneline contains=coolorTplInterp
  syntax match coolorTplInterp /[#!]{[^}]*}/
  " Text and code at the start of a line.
  syntax match coolorTplPunct /^\s*\zs|/
  syntax match coolorTplCode /^\s*\zs\%(-\|!\==\|==\|=\)\s.*$/ contains=coolorTplString,coolorTplKeyword
  execute 'syntax keyword coolorTplKeyword' (pug
        \ ? 'if else unless each for in while case when default include extends block mixin append prepend yield doctype'
        \ : 'if else elsif unless each do end case when doctype')
  syntax match coolorTplFunc /^\s*\zs+\h[-A-Za-z0-9_]*/
  " Comments: the line and the lines indented under it.
  let mark = pug ? '\/\/-\=' : '\/!\='
  execute 'syntax region coolorTplComment start=/^\z(\s*\)' . mark . '/'
        \ 'skip=/^\s*$/ end=/^\%(\z1\s\)\@!/ contains=coolorTodo'
  syntax sync minlines=100
  call coolor#syntax#link({'coolorTplTag': 'coolorTag', 'coolorTplClass': 'coolorAttr',
        \ 'coolorTplAttr': 'coolorAttr', 'coolorTplPunct': 'coolorPunct',
        \ 'coolorTplString': 'coolorString', 'coolorTplInterp': 'coolorVariable',
        \ 'coolorTplCode': 'coolorDirective', 'coolorTplCodeAfter': 'coolorDirective',
        \ 'coolorTplKeyword': 'coolorKeyword',
        \ 'coolorTplFunc': 'coolorFunction', 'coolorTplComment': 'coolorComment'})
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
