" autoload/coolor/markup.vim - one coloring for the markup languages
" License: MIT (see LICENSE)
"
" Markdown, MDX, reStructuredText, AsciiDoc, LaTeX, Org and MediaWiki get the
" same common groups (autoload/coolor/syntax.vim): a heading, a link, some
" code or a list has the same color in each of them, and the HTML they hold
" has the colors of HTML files.

let s:save_cpo = &cpo
set cpo&vim

let s:url = '\<\%(https\=\|ftp\)://[^ \t<>"''`()\[\]{}]*[^ \t<>"''`()\[\]{}.,;:!?]'

" Inline emphasis from a marker: {group}, {marker} (a pattern), and the
" characters allowed before and after it.
" Inside, next to the markers, neither a space nor the marker character: so
" that *a* does not end on the first star of **b**.
function! s:emphasis(group, marker, before, after, extra) abort
  let c = substitute(a:marker, '\\', '', 'g')[0]
  let inner = '[^ \t' . (c ==# '/' ? '\/' : escape(c, '^]-\')) . ']'
  execute 'syntax region' a:group 'oneline' a:extra
        \ 'start=/\%(^\|' . a:before . '\)\@<=' . a:marker . '\ze' . inner . '/'
        \ 'end=/\%(' . inner . '\)\@<=' . a:marker . '\ze\%($\|' . a:after . '\)/'
endfunction

" Code blocks in the languages of g:coolor_fenced, with the colors of their
" own syntax: {start} is a pattern with "LANG" for the name of the language,
" {end} the pattern that ends the block.
function! s:fenced(prefix, start, end, delim) abort
  for item in get(g:, 'coolor_fenced', [])
    let [name, ft] = item =~# '=' ? split(item, '=') : [item, item]
    let cluster = '@' . a:prefix . 'Fenced' . substitute(ft, '\W', '_', 'g')
    let save = exists('b:current_syntax') ? b:current_syntax : ''
    unlet! b:current_syntax
    try
      execute 'syntax include' cluster 'syntax/' . ft . '.vim'
    catch
      continue
    finally
      if save !=# ''
        let b:current_syntax = save
      else
        unlet! b:current_syntax
      endif
    endtry
    execute 'syntax region' a:prefix . 'Fenced keepend matchgroup=' . a:delim
          \ 'start=/' . substitute(a:start, 'LANG', '\\%(' . escape(name, '.') . '\\)', '') . '/'
          \ 'end=/' . a:end . '/ contains=' . cluster
  endfor
endfunction

" ---------------------------------------------------------------- Markdown

" {mdx}: MDX, Markdown with JSX: import/export lines, {expressions} and
" components.
function! coolor#markup#markdown(mdx) abort
  syntax case match
  call coolor#syntax#tags(1)
  " Inline items.
  syntax match coolorMdEscape /\\[\\`*_{}\[\]()#+\-.!|<>~]/
  call s:emphasis('coolorMdItalic', '\*', '[^\\*]', '[^*]', 'contains=@coolorMdInline')
  call s:emphasis('coolorMdItalic', '_', '[^\\_[:alnum:]]', '[^_[:alnum:]]', 'contains=@coolorMdInline')
  call s:emphasis('coolorMdBold', '\*\*', '[^\\*]', '[^*]', 'contains=@coolorMdInline')
  call s:emphasis('coolorMdBold', '__', '[^\\_[:alnum:]]', '[^_[:alnum:]]', 'contains=@coolorMdInline')
  call s:emphasis('coolorMdBoldItalic', '\*\*\*', '[^\\*]', '[^*]', '')
  call s:emphasis('coolorMdStrike', '\~\~', '[^\\~]', '[^~]', '')
  syntax region coolorMdCode matchgroup=coolorMdCodeDelim oneline
        \ start=/\%(^\|[^`\\]\)\@<=\z(`\+\)\ze[^`]/ end=/\z1/
  " [text](url "title"), ![alt](src), [text][ref], [^note]
  syntax region coolorMdLinkText matchgroup=coolorMdPunct oneline
        \ start=/!\=\[\%([^\]]*\]\%((\|\[\)\)\@=/ end=/\]/
        \ contains=coolorMdCode,coolorMdBold,coolorMdItalic,coolorMdEscape
        \ nextgroup=coolorMdLinkUrl,coolorMdLinkRef
  syntax region coolorMdLinkUrl matchgroup=coolorMdPunct start=/(/ end=/)/ contained oneline
        \ contains=coolorMdLinkTitle
  syntax region coolorMdLinkTitle start=/\s\zs"/ end=/"/ contained oneline
  syntax region coolorMdLinkRef matchgroup=coolorMdPunct start=/\[/ end=/\]/ contained oneline
  syntax match coolorMdFootnote /\[\^[^\]]\+\]/
  execute 'syntax match coolorMdUrl +' . s:url . '+'
  syntax match coolorMdUrl /<\%(https\=\|ftp\|mailto\):[^ \t>]\+>/
  syntax match coolorMdUrl /<[^ \t@<>]\+@[^ \t@<>]\+\.[^ \t@<>]\+>/
  syntax cluster coolorMdInline contains=coolorMdEscape,coolorMdItalic,coolorMdBold,
        \coolorMdBoldItalic,coolorMdStrike,coolorMdCode,coolorMdLinkText,coolorMdFootnote,
        \coolorMdUrl,coolorXmlTag,coolorXmlEntity,coolorXmlComment

  " Blocks.
  syntax match coolorMdHeading /^\s\{,3}#\{1,6}\%(\s.*\)\=$/ contains=coolorMdCode,coolorMdEscape
  syntax match coolorMdHeading /^\s\{,3}[^ \t>|].*\n\s\{,3}\%(=\+\|-\+\)\s*$/
  syntax match coolorMdRule /^\s\{,3}\([-*_]\)\%(\s*\1\)\{2,}\s*$/
  syntax match coolorMdQuote /^\s\{,3}>.*$/ contains=@coolorMdInline
  syntax match coolorMdList /^\s*\%([-*+]\|\d\{1,9}[.)]\)\ze\s/
  syntax match coolorMdList /\%(^\s*\%([-*+]\|\d\{1,9}[.)]\)\s\+\)\@<=\[[ xX]\]\ze\s/
  syntax match coolorMdRefDef /^\s\{,3}\[[^\]]\+\]:/ nextgroup=coolorMdRefUrl skipwhite
  syntax match coolorMdRefUrl /\S\+/ contained nextgroup=coolorMdLinkTitle skipwhite
  syntax match coolorMdTableRow /^\s*|.*$/ contains=coolorMdPipe,@coolorMdInline
  syntax match coolorMdPipe /|/ contained
  syntax match coolorMdTableSep /^\s*|\=\s*:\=-\+:\=\s*\%(|\s*:\=-\+:\=\s*\)\+|\=\s*$/
  syntax match coolorMdTableSep /^\s*|\s*:\=-\+:\=\s*|\s*$/
  " Code: indented (after an empty line) and fenced.
  syntax region coolorMdCodeBlock start=/^\n\%( \{4,}\|\t\)/ end=/^\ze \{,3}\S.*$/ keepend
  syntax region coolorMdCodeBlock matchgroup=coolorMdCodeDelim keepend
        \ start=/^\s\{,3}\z(`\{3,}\|\~\{3,}\).*$/ end=/^\s\{,3}\z1\s*$/
  call s:fenced('coolorMd', '^\s\{,3}\z(`\{3,}\|\~\{3,}\)\s*{\=\.\=LANG\>.*$',
        \ '^\s\{,3}\z1\s*$', 'coolorMdCodeDelim')
  " Front matter: YAML (---) or TOML (+++) at the top of the file.
  syntax region coolorMdFrontMatter matchgroup=coolorMdRule keepend
        \ start=/\%^---\s*$/ end=/^\%(---\|\.\.\.\)\s*$/
        \ contains=coolorMdMetaKey,coolorMdMetaComment
  syntax region coolorMdFrontMatter matchgroup=coolorMdRule keepend
        \ start=/\%^+++\s*$/ end=/^+++\s*$/ contains=coolorMdMetaKey,coolorMdMetaComment
  syntax match coolorMdMetaKey /^\s*\%(-\s\+\)\=\zs[^:#= \t][^:#=]*\ze\s*\%(:\%(\s\|$\)\|=\)/ contained
  syntax match coolorMdMetaComment /\%(^\|\s\)#.*$/ contained
  if a:mdx
    syntax region coolorMdxEsm start=/^\%(import\|export\)\>/ end=/$/ keepend
          \ contains=coolorMdxKeyword,coolorMdxString
    syntax keyword coolorMdxKeyword import export from as default const let function contained
    syntax region coolorMdxString start=/"/ skip=/\\"/ end=/"/ contained oneline
    syntax region coolorMdxString start=/'/ skip=/\\'/ end=/'/ contained oneline
    syntax region coolorMdxExpr matchgroup=coolorMdPunct start=/{/ end=/}/
          \ contains=coolorMdxExpr,coolorMdxString
    syntax cluster coolorXmlInTag add=coolorMdxExpr
    syntax cluster coolorMdInline add=coolorMdxExpr
  endif
  syntax sync minlines=100
  call coolor#syntax#link({'coolorMdHeading': 'coolorHeading', 'coolorMdBold': 'coolorBold',
        \ 'coolorMdItalic': 'coolorItalic', 'coolorMdBoldItalic': 'coolorBoldItalic',
        \ 'coolorMdStrike': 'coolorComment', 'coolorMdCode': 'coolorCode',
        \ 'coolorMdCodeBlock': 'coolorCode', 'coolorMdCodeDelim': 'coolorPunct',
        \ 'coolorMdLinkText': 'coolorLink', 'coolorMdLinkUrl': 'coolorUrl',
        \ 'coolorMdLinkTitle': 'coolorString', 'coolorMdLinkRef': 'coolorUrl',
        \ 'coolorMdFootnote': 'coolorLink', 'coolorMdUrl': 'coolorUrl',
        \ 'coolorMdRefDef': 'coolorLink', 'coolorMdRefUrl': 'coolorUrl',
        \ 'coolorMdPunct': 'coolorPunct', 'coolorMdEscape': 'coolorEscape',
        \ 'coolorMdRule': 'coolorPunct', 'coolorMdQuote': 'coolorQuote',
        \ 'coolorMdList': 'coolorList', 'coolorMdPipe': 'coolorPunct',
        \ 'coolorMdTableSep': 'coolorPunct', 'coolorMdFrontMatter': 'coolorString',
        \ 'coolorMdMetaKey': 'coolorKey', 'coolorMdMetaComment': 'coolorComment',
        \ 'coolorMdxKeyword': 'coolorKeyword', 'coolorMdxString': 'coolorString',
        \ 'coolorMdxExpr': 'coolorVariable'})
endfunction

" -------------------------------------------------------- reStructuredText

function! coolor#markup#rst() abort
  syntax case match
  call coolor#syntax#todo()
  let before = '[[:space:]''"(\[{<\/:-]'
  let after = '[[:space:]''")\]}>\/:.,;!?\\-]'
  " Inline items.
  syntax match coolorRstEscape /\\./
  call s:emphasis('coolorRstItalic', '\*', before, after, '')
  call s:emphasis('coolorRstBold', '\*\*', before, after, '')
  call s:emphasis('coolorRstCode', '``', before, after, '')
  " `text`, `text <url>`_, `ref`_, :role:`text`
  syntax region coolorRstInterpreted oneline contains=coolorRstLinkUrl
        \ start=/\%(^\|[^`[:alnum:]\\]\)\@<=`\ze[^` ]/ end=/\%([^ ]\)\@<=`_\{0,2}/
  syntax match coolorRstLinkUrl /<[^>]\+>\ze`/ contained
  syntax match coolorRstRole /:[A-Za-z0-9_.+-]\+:\ze`/
  syntax match coolorRstRef /\<[A-Za-z0-9][-A-Za-z0-9.]*__\=\%(\w\)\@!/
  syntax match coolorRstRef /\[\%(\d\+\|#[-A-Za-z0-9_.]*\|\*\|[A-Za-z][-A-Za-z0-9_.]*\)\]_/
  syntax match coolorRstSubst /|[^| \t][^|]*|_\{0,2}/
  execute 'syntax match coolorRstUrl +' . s:url . '+'
  " Section titles: the title, and the lines of = - ~ ... over or under it.
  syntax match coolorRstHeading /^\([=\-`:'"~^_*+#<>.]\)\1\{2,}\s*$/
  syntax match coolorRstHeading /^\S.*\n\([=\-`:'"~^_*+#<>.]\)\1\{2,}\s*$/
  " Lists, fields, tables.
  syntax match coolorRstList /^\s*[-*+]\ze\s/
  syntax match coolorRstList /^\s*\%(\d\+\|[A-Za-z]\|#\)[.)]\ze\s/
  syntax match coolorRstList /^\s*(\%(\d\+\|[A-Za-z]\|#\))\ze\s/
  syntax match coolorRstField /^\s*:[^: \t][^:]*:\ze\%(\s\|$\)/
  syntax match coolorRstTable /^\s*+\%([-=]\++\)\+\s*$/
  syntax match coolorRstTable /^\s*=\+\%(\s\+=\+\)\+\s*$/
  syntax match coolorRstLineBlock /^\s*|\ze\s/
  syntax match coolorRstDoctest /^\s*>>>.*$/
  " Explicit markup: comments, directives, targets, footnotes.
  syntax region coolorRstComment contains=coolorTodo
        \ start=/^\z(\s*\)\.\.\%(\s\+\%(\[\|_\|[A-Za-z0-9][-A-Za-z0-9_.+:]*::\||\)\)\@!\%(\s\|$\)/
        \ skip=/^\s*$/ end=/^\%(\z1\s\)\@!/
  syntax match coolorRstDirective /^\s*\.\.\s\+[A-Za-z0-9][-A-Za-z0-9_.+:]*::/
  syntax match coolorRstCodeDirective nextgroup=coolorRstLiteral skipnl skipempty
        \ /^\s*\.\.\s\+\%(code-block\|code\|sourcecode\|highlight\|literalinclude\)::.*$/
  syntax match coolorRstTarget /^\s*\.\.\s\+_\%(\\:\|[^:]\)*:/ nextgroup=coolorRstTargetUrl skipwhite
  syntax match coolorRstTargetUrl /\S.*$/ contained
  syntax match coolorRstRef /^\s*\.\.\s\+\[[^\]]\+\]/
  syntax match coolorRstSubst /^\s*\.\.\s\+|[^|]\+|/ nextgroup=coolorRstDirective2 skipwhite
  syntax match coolorRstDirective2 /[A-Za-z0-9][-A-Za-z0-9_.+]*::/ contained
  " Literal blocks: after "::" at the end of a paragraph, the indented lines.
  syntax match coolorRstLiteralMark /::\ze\s*$/ nextgroup=coolorRstLiteral skipnl skipempty
  syntax region coolorRstLiteral start=/^\z(\s\+\)/ skip=/^\s*$/ end=/^\%(\z1\)\@!/ contained
  syntax sync minlines=100
  call coolor#syntax#link({'coolorRstHeading': 'coolorHeading', 'coolorRstBold': 'coolorBold',
        \ 'coolorRstItalic': 'coolorItalic', 'coolorRstCode': 'coolorCode',
        \ 'coolorRstInterpreted': 'coolorLink', 'coolorRstLinkUrl': 'coolorUrl',
        \ 'coolorRstRole': 'coolorDirective', 'coolorRstRef': 'coolorLink',
        \ 'coolorRstSubst': 'coolorVariable', 'coolorRstUrl': 'coolorUrl',
        \ 'coolorRstEscape': 'coolorEscape', 'coolorRstList': 'coolorList',
        \ 'coolorRstField': 'coolorAttr', 'coolorRstTable': 'coolorPunct',
        \ 'coolorRstLineBlock': 'coolorPunct', 'coolorRstDoctest': 'coolorCode',
        \ 'coolorRstComment': 'coolorComment', 'coolorRstDirective': 'coolorDirective',
        \ 'coolorRstDirective2': 'coolorDirective', 'coolorRstCodeDirective': 'coolorDirective',
        \ 'coolorRstTarget': 'coolorDirective', 'coolorRstTargetUrl': 'coolorUrl',
        \ 'coolorRstLiteralMark': 'coolorPunct', 'coolorRstLiteral': 'coolorCode'})
endfunction

" ---------------------------------------------------------------- AsciiDoc

function! coolor#markup#asciidoc() abort
  syntax case match
  call coolor#syntax#todo()
  let before = '[^[:alnum:]\\;:}]'
  let after = '[^[:alnum:]]'
  " Inline items.
  call s:emphasis('coolorAdocBold', '\*', before . '\&[^*]', after . '\&[^*]', 'contains=coolorAdocAttrRef')
  call s:emphasis('coolorAdocBold', '\*\*', '.', '.', 'contains=coolorAdocAttrRef')
  call s:emphasis('coolorAdocItalic', '_', before . '\&[^_]', after . '\&[^_]', 'contains=coolorAdocAttrRef')
  call s:emphasis('coolorAdocItalic', '__', '.', '.', 'contains=coolorAdocAttrRef')
  call s:emphasis('coolorAdocCode', '`', before . '\&[^`]', after . '\&[^`]', '')
  call s:emphasis('coolorAdocCode', '``', '.', '.', '')
  call s:emphasis('coolorAdocCode', '+', before . '\&[^+]', after . '\&[^+]', '')
  syntax match coolorAdocAttrRef /{[A-Za-z0-9_][-A-Za-z0-9_]*}/
  syntax match coolorAdocMacro nextgroup=coolorAdocTarget
        \ /\<\%(link\|xref\|image\|include\|footnote\|kbd\|btn\|menu\|pass\|stem\|latexmath\|asciimath\|video\|audio\|icon\|anchor\|toc\|ifdef\|ifndef\|ifeval\|endif\|mailto\)::\=/
  syntax match coolorAdocTarget /[^ \t\[]*/ contained nextgroup=coolorAdocMacroText
  syntax region coolorAdocMacroText matchgroup=coolorAdocPunct start=/\[/ end=/\]/
        \ contained oneline contains=coolorAdocAttrRef
  execute 'syntax match coolorAdocUrl +' . s:url . '+ nextgroup=coolorAdocMacroText'
  syntax match coolorAdocXref /<<[^<>]\+>>/
  syntax match coolorAdocXref /\[\[[^\]]\+\]\]/
  " Blocks.
  syntax match coolorAdocHeading /^\%(=\{1,6}\|#\{1,6}\)\s\+\S.*$/
  syntax match coolorAdocBlockTitle /^\.[^ \t.].*$/
  syntax match coolorAdocAttr /^:!\=[A-Za-z0-9_][-A-Za-z0-9_]*!\=:/ nextgroup=coolorAdocAttrValue skipwhite
  syntax match coolorAdocAttrValue /.*$/ contained contains=coolorAdocAttrRef
  syntax match coolorAdocBlockAttr /^\[[^\[\]].*\]\s*$/
  syntax match coolorAdocComment /^\/\/\%([^/].*\)\=$/ contains=coolorTodo
  syntax match coolorAdocList /^\s*\%(\*\+\|\.\+\|-\|\d\+\.\|[a-z]\.\)\ze\s/
  syntax match coolorAdocList /\%(^\s*\%(\*\+\|-\)\s\+\)\@<=\[[ xX*]\]\ze\s/
  syntax match coolorAdocTerm /^\s*\S.\{-}\ze\%(:::\=\|;;\)\%(\s\|$\)/
  syntax match coolorAdocAdmonition /^\%(NOTE\|TIP\|IMPORTANT\|WARNING\|CAUTION\):\ze\s/
  syntax match coolorAdocRule /^\%('''\|<<<\)\s*$/
  syntax match coolorAdocRule /^+\s*$/
  " Delimited blocks: comment, listing, literal, passthrough, quote.
  syntax region coolorAdocComment start=/^\z(\/\{4,}\)\s*$/ end=/^\z1\s*$/ contains=coolorTodo
  syntax region coolorAdocCodeBlock matchgroup=coolorAdocPunct start=/^\z(-\{4,}\|\.\{4,}\|+\{4,}\)\s*$/ end=/^\z1\s*$/
  syntax region coolorAdocCodeBlock matchgroup=coolorAdocPunct start=/^\z(`\{3,}\).*$/ end=/^\z1\s*$/
  call s:fenced('coolorAdoc', '^\[source,\s*LANG\>[^\]]*\]\s*\n\z(-\{4,}\)\s*$', '^\z1\s*$', 'coolorAdocPunct')
  syntax region coolorAdocQuote matchgroup=coolorAdocPunct start=/^\z(_\{4,}\)\s*$/ end=/^\z1\s*$/
  syntax match coolorAdocPunct /^\%(\*\{4,}\|=\{4,}\|--\)\s*$/
  syntax region coolorAdocTable matchgroup=coolorAdocPunct start=/^[|,:!]===\s*$/ end=/^[|,:!]===\s*$/
        \ contains=coolorAdocCell,coolorAdocBold,coolorAdocItalic,coolorAdocCode,coolorAdocUrl,
        \coolorAdocMacro,coolorAdocAttrRef,coolorAdocXref
  syntax match coolorAdocCell /[|!]/ contained
  syntax sync minlines=100
  call coolor#syntax#link({'coolorAdocHeading': 'coolorHeading', 'coolorAdocBold': 'coolorBold',
        \ 'coolorAdocItalic': 'coolorItalic', 'coolorAdocCode': 'coolorCode',
        \ 'coolorAdocCodeBlock': 'coolorCode', 'coolorAdocAttrRef': 'coolorVariable',
        \ 'coolorAdocMacro': 'coolorDirective', 'coolorAdocTarget': 'coolorUrl',
        \ 'coolorAdocMacroText': 'coolorLink', 'coolorAdocUrl': 'coolorUrl',
        \ 'coolorAdocXref': 'coolorLink', 'coolorAdocBlockTitle': 'coolorAttr',
        \ 'coolorAdocAttr': 'coolorKey', 'coolorAdocAttrValue': 'coolorString',
        \ 'coolorAdocBlockAttr': 'coolorDirective', 'coolorAdocComment': 'coolorComment',
        \ 'coolorAdocList': 'coolorList', 'coolorAdocTerm': 'coolorKey',
        \ 'coolorAdocAdmonition': 'coolorKeyword', 'coolorAdocRule': 'coolorPunct',
        \ 'coolorAdocQuote': 'coolorQuote', 'coolorAdocPunct': 'coolorPunct',
        \ 'coolorAdocCell': 'coolorPunct'})
endfunction

" ------------------------------------------------------------------- LaTeX

function! coolor#markup#tex() abort
  syntax case match
  call coolor#syntax#todo()
  syntax region coolorTexGroup matchgroup=coolorTexPunct start=/{/ skip=/\\[{}]/ end=/}/
        \ transparent contains=TOP
  syntax match coolorTexCommand /\\\%([A-Za-z@]\+\*\=\|.\)/
  syntax match coolorTexEscape /\\[%$&#_{}~^ ,;:!|]/
  syntax match coolorTexPunct /\\\\\|&\|\~/
  syntax match coolorTexItem /\\item\>/
  " \section{Title}
  syntax match coolorTexSection nextgroup=coolorTexSectionOpt,coolorTexSectionTitle skipwhite
        \ /\\\%(part\|chapter\|section\|subsection\|subsubsection\|paragraph\|subparagraph\|title\)\*\=\ze\_s*[\[{]/
  syntax region coolorTexSectionOpt matchgroup=coolorTexPunct start=/\[/ end=/\]/ contained
        \ nextgroup=coolorTexSectionTitle skipwhite
  syntax region coolorTexSectionTitle matchgroup=coolorTexPunct start=/{/ skip=/\\[{}]/ end=/}/
        \ contained contains=coolorTexCommand,coolorTexSectionGroup,coolorTexMath
  syntax region coolorTexSectionGroup start=/{/ skip=/\\[{}]/ end=/}/ contained
        \ contains=coolorTexCommand,coolorTexSectionGroup
  " \begin{name} \end{name}
  syntax match coolorTexBegin /\\\%(begin\|end\)\ze\s*{/ nextgroup=coolorTexEnv skipwhite
  syntax region coolorTexEnv matchgroup=coolorTexPunct start=/{/ end=/}/ contained oneline
  " Text styles, references, links.
  for [cmds, group] in [['textbf\|mathbf\|bm', 'Bold'], ['textit\|emph\|textsl\|mathit', 'Italic'],
        \ ['texttt\|path\|mintinline\|lstinline', 'Code'],
        \ ['ref\|eqref\|pageref\|cref\|Cref\|autoref\|nameref\|label\|cite[A-Za-z]*\|nocite\|footnote', 'Ref'],
        \ ['url\|href', 'Url'],
        \ ['usepackage\|RequirePackage\|documentclass\|input\|include\|includegraphics\|bibliography\|addbibresource', 'File']]
    execute 'syntax match coolorTexCmd' . group '/\\\%(' . cmds . '\)\*\=\ze\s*[\[{]/'
          \ 'nextgroup=coolorTexOpt' . group . ',coolorTexArg' . group 'skipwhite'
    execute 'syntax region coolorTexOpt' . group 'matchgroup=coolorTexPunct start=/\[/ end=/\]/'
          \ 'contained nextgroup=coolorTexArg' . group 'skipwhite'
    execute 'syntax region coolorTexArg' . group 'matchgroup=coolorTexPunct start=/{/'
          \ 'skip=/\\[{}]/ end=/}/ contained contains=coolorTexCommand,coolorTexGroup'
  endfor
  syntax region coolorTexArgCode matchgroup=coolorTexCmdCode start=/\\verb\*\=\z([^A-Za-z \t*]\)/ end=/\z1/ oneline
  " Math: $...$, $$...$$, \(...\), \[...\], and the math environments.
  syntax region coolorTexMath matchgroup=coolorTexMathDelim start=/\\\@<!\$/ skip=/\\\$/ end=/\$/
        \ contains=coolorTexCommand,coolorTexGroup,coolorTexComment
  syntax region coolorTexMath matchgroup=coolorTexMathDelim start=/\\\@<!\$\$/ skip=/\\\$/ end=/\$\$/
        \ contains=coolorTexCommand,coolorTexGroup,coolorTexComment
  syntax region coolorTexMath matchgroup=coolorTexMathDelim start=/\\(/ end=/\\)/
        \ contains=coolorTexCommand,coolorTexGroup,coolorTexComment
  syntax region coolorTexMath matchgroup=coolorTexMathDelim start=/\\\[/ end=/\\]/
        \ contains=coolorTexCommand,coolorTexGroup,coolorTexComment
  syntax region coolorTexMath matchgroup=coolorTexMathDelim keepend
        \ start=/\\begin\s*{\z(equation\|align\|gather\|multline\|flalign\|alignat\|eqnarray\|math\|displaymath\)\*\=}/
        \ end=/\\end\s*{\z1\*\=}/ contains=coolorTexCommand,coolorTexGroup,coolorTexComment
  " Verbatim text and comments.
  syntax region coolorTexVerbatim matchgroup=coolorTexBegin keepend
        \ start=/\\begin\s*{\z(verbatim\|Verbatim\|lstlisting\|minted\|BVerbatim\|alltt\)\*\=}.*$/
        \ end=/\\end\s*{\z1\*\=}/
  syntax region coolorTexComment start=/\\begin\s*{comment}/ end=/\\end\s*{comment}/ keepend contains=coolorTodo
  syntax match coolorTexComment /\\\@<!%.*$/ contains=coolorTodo
  syntax sync minlines=100
  call coolor#syntax#link({'coolorTexCommand': 'coolorKeyword', 'coolorTexEscape': 'coolorEscape',
        \ 'coolorTexPunct': 'coolorPunct', 'coolorTexItem': 'coolorList',
        \ 'coolorTexSection': 'coolorHeading', 'coolorTexSectionTitle': 'coolorHeading',
        \ 'coolorTexSectionGroup': 'coolorHeading', 'coolorTexSectionOpt': 'coolorHeading',
        \ 'coolorTexBegin': 'coolorKeyword', 'coolorTexEnv': 'coolorType',
        \ 'coolorTexCmdBold': 'coolorKeyword', 'coolorTexArgBold': 'coolorBold',
        \ 'coolorTexCmdItalic': 'coolorKeyword', 'coolorTexArgItalic': 'coolorItalic',
        \ 'coolorTexCmdCode': 'coolorKeyword', 'coolorTexArgCode': 'coolorCode',
        \ 'coolorTexCmdRef': 'coolorKeyword', 'coolorTexArgRef': 'coolorLink',
        \ 'coolorTexCmdUrl': 'coolorKeyword', 'coolorTexArgUrl': 'coolorUrl',
        \ 'coolorTexCmdFile': 'coolorDirective', 'coolorTexArgFile': 'coolorString',
        \ 'coolorTexOptBold': 'coolorAttr', 'coolorTexOptItalic': 'coolorAttr',
        \ 'coolorTexOptCode': 'coolorAttr', 'coolorTexOptRef': 'coolorAttr',
        \ 'coolorTexOptUrl': 'coolorAttr', 'coolorTexOptFile': 'coolorAttr',
        \ 'coolorTexMath': 'coolorMath', 'coolorTexMathDelim': 'coolorMath',
        \ 'coolorTexVerbatim': 'coolorCode', 'coolorTexComment': 'coolorComment'})
endfunction

" --------------------------------------------------------------------- Org

function! coolor#markup#org() abort
  syntax case match
  call coolor#syntax#todo()
  let before = '[[:space:](''"{-]'
  let after = '[[:space:]-.,:!?;''")}\[]'
  " Inline items.
  for [group, marker] in [['Bold', '\*'], ['Italic', '\/'], ['Underline', '_'],
        \ ['Code', '='], ['Code', '\~'], ['Strike', '+']]
    call s:emphasis('coolorOrg' . group, marker, before, after, '')
  endfor
  syntax match coolorOrgLink /\[\[[^\]]*\]\%(\[[^\]]*\]\)\=\]/ contains=coolorOrgLinkUrl,coolorOrgLinkText
  syntax match coolorOrgLinkUrl /\%(\[\[\)\@<=[^\]]*/ contained
  syntax match coolorOrgLinkText /\%(\]\[\)\@<=[^\]]*/ contained
  execute 'syntax match coolorOrgUrl +' . s:url . '+'
  syntax match coolorOrgFootnote /\[fn:[^\]]*\]/
  syntax match coolorOrgDate /[<\[]\d\{4}-\d\d-\d\d\%( [^>\]]*\)\=[>\]]/
  syntax match coolorOrgMacro /{{{[^}]*}}}/
  " Headlines: * TODO [#A] Title :tags:
  syntax match coolorOrgHeading /^\*\+\s.*$/
        \ contains=coolorOrgTodo,coolorOrgDone,coolorOrgPriority,coolorOrgTags,coolorOrgLink
  syntax match coolorOrgTodo /\%(^\*\+\s\+\)\@<=\%(TODO\|NEXT\|WAIT\|WAITING\|HOLD\|STARTED\)\>/ contained
  syntax match coolorOrgDone /\%(^\*\+\s\+\)\@<=\%(DONE\|CANCELED\|CANCELLED\)\>/ contained
  syntax match coolorOrgPriority /\[#[A-Z0-9]\]/ contained
  syntax match coolorOrgTags /\s\zs:\%([[:alnum:]_@#%]\+:\)\+\s*$/ contained
  " Keywords, drawers, planning.
  syntax match coolorOrgKeyword /^\s*#+[A-Za-z_]\+:/ nextgroup=coolorOrgKeywordValue skipwhite
  syntax match coolorOrgKeywordValue /.*$/ contained
  syntax match coolorOrgProperty /^\s*:[A-Za-z0-9_-]\++\=:\ze\s/
  syntax match coolorOrgDrawer /^\s*:[A-Za-z0-9_-]\+:\s*$/
  syntax match coolorOrgPlanning /\<\%(SCHEDULED\|DEADLINE\|CLOSED\):/
  " Lists, tables, rules.
  syntax match coolorOrgList /^\s*\%([-+]\|\s\*\|\d\+[.)]\)\ze\s/
  syntax match coolorOrgList /\%(^\s*\%([-+]\|\d\+[.)]\)\s\+\)\@<=\[[ X-]\]\ze\s/
  syntax match coolorOrgTableRow /^\s*|.*$/ contains=coolorOrgPipe,coolorOrgBold,coolorOrgItalic,coolorOrgCode,coolorOrgLink
  syntax match coolorOrgPipe /|/ contained
  syntax match coolorOrgTableRow /^\s*|[-+|]\+\s*$/
  syntax match coolorOrgRule /^\s*-\{5,}\s*$/
  " Blocks and comments.
  syntax match coolorOrgComment /^\s*#\%(\s.*\)\=$/ contains=coolorTodo
  syntax region coolorOrgBlock matchgroup=coolorOrgKeyword keepend
        \ start=/^\s*#+\c\%(begin_\)\z(\w\+\).*$/ end=/^\s*#+\c\%(end_\)\z1\s*$/
  syntax region coolorOrgQuote matchgroup=coolorOrgKeyword keepend
        \ start=/^\s*#+\c\%(begin_\)\z(quote\|verse\|center\)\>.*$/ end=/^\s*#+\c\%(end_\)\z1\s*$/
        \ contains=coolorOrgBold,coolorOrgItalic,coolorOrgCode,coolorOrgLink,coolorOrgUrl
  syntax region coolorOrgComment matchgroup=coolorOrgKeyword keepend
        \ start=/^\s*#+\cbegin_comment\>.*$/ end=/^\s*#+\cend_comment\s*$/
  call s:fenced('coolorOrg', '^\s*#+\cbegin_src\s\+LANG\>.*$', '^\s*#+\cend_src\s*$', 'coolorOrgKeyword')
  syntax sync minlines=100
  call coolor#syntax#link({'coolorOrgHeading': 'coolorHeading', 'coolorOrgBold': 'coolorBold',
        \ 'coolorOrgItalic': 'coolorItalic', 'coolorOrgUnderline': 'coolorUnderline',
        \ 'coolorOrgCode': 'coolorCode', 'coolorOrgStrike': 'coolorComment',
        \ 'coolorOrgLink': 'coolorPunct', 'coolorOrgLinkUrl': 'coolorUrl',
        \ 'coolorOrgLinkText': 'coolorLink', 'coolorOrgUrl': 'coolorUrl',
        \ 'coolorOrgFootnote': 'coolorLink', 'coolorOrgDate': 'coolorDate',
        \ 'coolorOrgMacro': 'coolorVariable', 'coolorOrgTodo': 'coolorTodo',
        \ 'coolorOrgDone': 'coolorComment', 'coolorOrgPriority': 'coolorDirective',
        \ 'coolorOrgTags': 'coolorTag', 'coolorOrgKeyword': 'coolorDirective',
        \ 'coolorOrgKeywordValue': 'coolorString', 'coolorOrgProperty': 'coolorKey',
        \ 'coolorOrgDrawer': 'coolorDirective', 'coolorOrgPlanning': 'coolorKeyword',
        \ 'coolorOrgList': 'coolorList', 'coolorOrgPipe': 'coolorPunct',
        \ 'coolorOrgRule': 'coolorPunct', 'coolorOrgComment': 'coolorComment',
        \ 'coolorOrgBlock': 'coolorCode', 'coolorOrgQuote': 'coolorQuote'})
endfunction

" --------------------------------------------------------------- MediaWiki

function! coolor#markup#mediawiki() abort
  syntax case match
  call coolor#syntax#tags(1)
  " Inline items.
  syntax region coolorWikiItalic start=/''/ end=/''\|$/ oneline contains=@coolorWikiInline
  syntax region coolorWikiBold start=/'''/ end=/'''\|$/ oneline contains=@coolorWikiInline
  syntax region coolorWikiBoldItalic start=/'''''/ end=/'''''\|$/ oneline
  syntax region coolorWikiLink matchgroup=coolorWikiPunct start=/\[\[/ end=/\]\]/ oneline
        \ contains=coolorWikiLinkTarget
  syntax match coolorWikiLinkTarget /\%(\[\[\)\@<=[^|\]]*|/ contained
  syntax region coolorWikiExtLink matchgroup=coolorWikiPunct oneline
        \ start=/\[\ze\%(https\=:\|ftp:\|mailto:\|\/\/\)/ end=/\]/ contains=coolorWikiExtUrl
  syntax match coolorWikiExtUrl /\%(\[\)\@<=[^ \t\]]*/ contained
  execute 'syntax match coolorWikiUrl +' . s:url . '+'
  syntax region coolorWikiTemplate matchgroup=coolorWikiTemplateDelim start=/{{\%({\)\@!/ end=/}}/
        \ contains=coolorWikiTemplate,coolorWikiParam,coolorWikiLink,coolorWikiTemplateKey,coolorWikiPunct
  syntax region coolorWikiParam start=/{{{/ end=/}}}/
  syntax match coolorWikiPunct /|/ contained
  syntax match coolorWikiTemplateKey /|\s*[^|=}{]\+\ze=/ contained contains=coolorWikiPunct
  syntax match coolorWikiMagic /__[A-Z]\+__\|\~\{3,5}/
  syntax match coolorWikiMagic /^#\cREDIRECT\>/
  syntax cluster coolorWikiInline contains=coolorWikiLink,coolorWikiExtLink,coolorWikiUrl,
        \coolorWikiTemplate,coolorXmlTag,coolorXmlEntity
  " Blocks.
  syntax match coolorWikiHeading /^\(=\{1,6}\).\{-}\1\s*$/
  syntax match coolorWikiList /^[*#:;]\+/
  syntax match coolorWikiRule /^-\{4,}/
  syntax match coolorWikiTable /^\s*\%({|\||}\||-\||+\|[|!]\).*/ contains=coolorWikiTableCell,@coolorWikiInline
  syntax match coolorWikiTableCell /^\s*\%({|\||}\||-\||+\|[|!]\)\|||\|!!/ contained
  syntax match coolorWikiPre /^ \S.*$/
  syntax region coolorWikiCode matchgroup=coolorWikiCodeTag keepend
        \ start=/<\z(nowiki\|pre\|code\|source\|syntaxhighlight\|math\|tt\)\>[^>]*>/ end=/<\/\z1>/
  syntax sync minlines=100
  call coolor#syntax#link({'coolorWikiHeading': 'coolorHeading', 'coolorWikiBold': 'coolorBold',
        \ 'coolorWikiItalic': 'coolorItalic', 'coolorWikiBoldItalic': 'coolorBoldItalic',
        \ 'coolorWikiLink': 'coolorLink', 'coolorWikiLinkTarget': 'coolorUrl',
        \ 'coolorWikiExtLink': 'coolorLink', 'coolorWikiExtUrl': 'coolorUrl',
        \ 'coolorWikiUrl': 'coolorUrl', 'coolorWikiPunct': 'coolorPunct',
        \ 'coolorWikiTemplate': 'coolorDirective', 'coolorWikiTemplateDelim': 'coolorDirective',
        \ 'coolorWikiTemplateKey': 'coolorKey', 'coolorWikiParam': 'coolorVariable',
        \ 'coolorWikiMagic': 'coolorDirective', 'coolorWikiList': 'coolorList',
        \ 'coolorWikiRule': 'coolorPunct', 'coolorWikiTableCell': 'coolorPunct',
        \ 'coolorWikiPre': 'coolorCode', 'coolorWikiCode': 'coolorCode',
        \ 'coolorWikiCodeTag': 'coolorTag'})
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
