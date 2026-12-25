" Run the tests from the root of the repository:
"
"   test/run.sh [path/to/vim]
"
" The exit code is 0 when every test passes.

set nocompatible
let s:root = expand('<sfile>:p:h:h')
execute 'set runtimepath^=' . fnameescape(s:root)
syntax on
set t_Co=256
let s:dir = tempname()
let g:swatch_dir = s:dir . '/swatch'
let g:swatch_vimrc = s:dir . '/vimrc'
let g:swatch_backup = 0
call mkdir(s:dir, 'p')
runtime plugin/swatch.vim

let s:results = []
let s:syntax = ['keyword', 'func', 'string', 'number', 'type', 'special', 'preproc']

function! Test_color() abort
  call assert_equal([18, 52, 86], swatch#color#rgb('#123456'))
  call assert_equal('#123456', swatch#color#hex([18, 52, 86]))
  call assert_true(swatch#color#valid('#a1B2c3'))
  call assert_false(swatch#color#valid('a1b2c3'))
  call assert_equal(16, swatch#color#to256('#000000'))
  call assert_equal(231, swatch#color#to256('#ffffff'))
  call assert_equal(196, swatch#color#to256('#ff0000'))
  call assert_equal(244, swatch#color#to256('#808080'))
  call assert_equal(1, swatch#color#to16('#c03030', 16))
  call assert_equal(12, swatch#color#to16('#6080ff', 16))
  call assert_equal(4, swatch#color#to16('#6080ff', 8))
  call assert_equal('21.0', printf('%.1f', swatch#color#contrast('#000000', '#ffffff')))
  call assert_equal('1.0', printf('%.1f', swatch#color#contrast('#777777', '#777777')))
  call assert_equal('#808080', swatch#color#blend('#000000', '#ffffff', 0.5))
  " OKLCH round trip, and changes that keep the other components.
  call assert_equal('#e7af5c', swatch#color#adjust('#e7af5c', 0.0, 0.0, 0.0))
  let [l1, c1, h1] = swatch#color#oklch('#e7af5c')
  let [l2, c2, h2] = swatch#color#oklch(swatch#color#adjust('#e7af5c', 0.05, 0.0, 0.0))
  call assert_true(abs(l2 - l1 - 0.05) < 0.01 && abs(h2 - h1) < 2.0)
  let [l3, c3, h3] = swatch#color#oklch(swatch#color#adjust('#e7af5c', 0.0, 0.0, 40.0))
  call assert_true(abs(l3 - l1) < 0.01 && abs(h3 - h1 - 40.0) < 2.0)
  " Out of the sRGB gamut: the chroma is lowered.
  call assert_true(swatch#color#valid(swatch#color#from_oklch(0.7, 0.5, 145.0)))
endfunction

" Every built-in theme must be easy to read.
function! Test_readability() abort
  let roles = swatch#themes#roles()
  let names = sort(keys(swatch#themes#builtin()))
  call assert_equal(30, len(names))
  for name in names
    let t = swatch#themes#builtin()[name]
    let p = t.palette
    call assert_equal(sort(copy(roles)), sort(keys(p)), name)
    call assert_true(index(['dark', 'light'], t.background) >= 0, name)
    let C = function('swatch#color#contrast')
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
        call assert_true(swatch#color#distance(p[s:syntax[i]], p[s:syntax[j]]) >= 0.075,
              \ name . ': ' . s:syntax[i] . ' too close to ' . s:syntax[j])
      endfor
    endfor
  endfor
endfunction

function! Test_engine() abort
  let theme = swatch#theme('glacier')
  let cmds = swatch#engine#commands(theme, 'gui')
  call assert_true(len(cmds) > 80)
  let normal = filter(copy(cmds), 'v:val =~# "^highlight Normal "')
  call assert_equal(1, len(normal))
  call assert_match('guifg=' . theme.palette.fg . ' ctermfg=\d\+ guibg=' . theme.palette.bg, normal[0])
  " 8 colors: only numbers below 8.
  for cmd in swatch#engine#commands(theme, 8)
    for n in map(split(matchstr(cmd, 'cterm[fb]g=\d\+.*'), ' '), 'matchstr(v:val, "cterm[fb]g=\\zs\\d\\+")')
      call assert_true(n ==# '' || str2nr(n) < 8, cmd)
    endfor
  endfor
  " The groups of a theme win.
  let theme.groups = {'Comment': {'fg': 'accent', 'attr': 'bold'}}
  let cmd = filter(swatch#engine#commands(theme, 'gui'), 'v:val =~# "^highlight Comment "')[0]
  call assert_match('guifg=' . theme.palette.accent . ' .* gui=bold', cmd)
  " Italic can be turned off.
  let g:swatch_italic = 0
  let cmd = filter(swatch#engine#commands(swatch#theme('glacier'), 'gui'), 'v:val =~# "^highlight Comment "')[0]
  call assert_match('gui=NONE', cmd)
  unlet g:swatch_italic
endfunction

function! Test_colorscheme() abort
  for name in swatch#names()
    let g:swatch_theme = name
    let v:errmsg = ''
    colorscheme swatch
    call assert_equal('', v:errmsg, name)
    call assert_equal('swatch', g:colors_name)
    call assert_equal(swatch#theme(name).background, &background, name)
    call assert_equal(swatch#theme(name).palette.keyword,
          \ synIDattr(synIDtrans(hlID('Statement')), 'fg#', 'gui'), name)
    call assert_equal(swatch#theme(name).palette.bg,
          \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'), name)
  endfor
  let g:swatch_theme = 'paper'
  colorscheme swatch
  call assert_equal(swatch#theme('paper').palette.bg,
        \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'))
  call assert_equal(swatch#theme('paper').palette.keyword,
        \ synIDattr(synIDtrans(hlID('Statement')), 'fg#', 'gui'))
  " An unknown theme falls back to ember.
  let g:swatch_theme = 'nope'
  silent! colorscheme swatch
  call assert_equal(swatch#theme('ember').palette.bg,
        \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'))
endfunction

function! Test_user_theme() abort
  " A theme file written by hand: only a few colors, the rest from its base.
  call mkdir(g:swatch_dir, 'p')
  call writefile(['call swatch#define(''mine'', {''base'': ''moss'',',
        \ '      \ ''palette'': {''keyword'': ''#ff8800''},',
        \ '      \ ''groups'': {''Comment'': {''fg'': ''keyword''}}})'],
        \ g:swatch_dir . '/mine.vim')
  call swatch#store#load()
  let t = swatch#theme('mine')
  call assert_equal('#ff8800', t.palette.keyword)
  call assert_equal(swatch#theme('moss').palette.bg, t.palette.bg)
  call assert_equal('dark', t.background)
  call assert_equal(1, t.custom)
  call assert_true(index(swatch#names(), 'mine') >= 0)
  " Saved by Swatch, then read back.
  let t.palette.fg = '#eeeeee'
  call assert_equal('', swatch#store#save('mine2', t))
  call swatch#store#load()
  let t2 = swatch#theme('mine2')
  call assert_equal(t.palette, t2.palette)
  call assert_equal({'Comment': {'fg': 'keyword'}}, t2.groups)
  call assert_equal('moss', t2.base)
  call assert_true(swatch#store#delete('mine2'))
endfunction

function! Test_vimrc() abort
  call writefile(['" my vimrc', 'set number'], g:swatch_vimrc)
  let g:swatch_theme = 'dusk'
  call assert_equal('', swatch#store#write_vimrc())
  call assert_equal(['" my vimrc', 'set number', '',
        \ '" >>> swatch >>> theme chosen with :Swatch (vim-swatch)',
        \ 'let g:swatch_theme = ''dusk''', 'silent! colorscheme swatch',
        \ '" <<< swatch <<<'], readfile(g:swatch_vimrc))
  " Updated in place, other lines kept.
  call writefile(readfile(g:swatch_vimrc) + ['set list'], g:swatch_vimrc)
  let g:swatch_theme = 'sky'
  let g:swatch_transparent = 1
  call swatch#store#write_vimrc()
  call assert_equal(['" my vimrc', 'set number', '',
        \ '" >>> swatch >>> theme chosen with :Swatch (vim-swatch)',
        \ 'let g:swatch_theme = ''sky''', 'let g:swatch_transparent = 1',
        \ 'silent! colorscheme swatch', '" <<< swatch <<<', 'set list'],
        \ readfile(g:swatch_vimrc))
  unlet g:swatch_transparent
  " The tuner registry entry, and its callback.
  let reg = g:tuner_registry['vim-swatch']
  call assert_equal('swatch#names', reg.options[0].choices)
  call assert_equal(swatch#names(), call(reg.options[0].choices, []))
  let g:swatch_theme = 'frost'
  call assert_match('^Saved', swatch#tuner_changed('g:swatch_theme', 'frost'))
  call assert_true(index(readfile(g:swatch_vimrc), 'let g:swatch_theme = ''frost''') >= 0)
  call assert_equal('light', &background)
endfunction

function! Test_commands() abort
  call assert_equal(2, exists(':Swatch'))
  call assert_equal(2, exists(':SwatchEdit'))
  call feedkeys(":Swatch gl\<C-a>\<C-b>\"\<CR>", 'tx')
  call assert_equal('"Swatch glacier', histget(':', -1))
  Swatch harbor
  call assert_equal('harbor', g:swatch_theme)
  call assert_equal('swatch', g:colors_name)
endfunction

function! Test_interactive() abort
  " script(1) may send an end-of-file (CTRL-D) to the terminal: drop it.
  sleep 300m
  while getchar(1)
    call getchar()
  endwhile
  set laststatus=2 showtabline=1
  call setline(1, ['int main(void)', '{', '  return 0;', '}'])
  set filetype=c
  let g:swatch_theme = 'ember'
  colorscheme swatch

  " Moving previews the theme, <Esc> puts the old one back.
  call feedkeys("/glac\<CR>", 't')
  call feedkeys("\<Esc>q", 't')
  Swatch
  call assert_equal('ember', g:swatch_theme)
  call assert_equal(swatch#theme('ember').palette.bg,
        \ synIDattr(synIDtrans(hlID('Normal')), 'bg#', 'gui'))
  call assert_equal(1, tabpagenr('$'))
  call assert_equal(0, bufexists('[Swatch]'))
  call assert_equal([2, 1], [&laststatus, &showtabline])

  " <CR> chooses the theme and saves it in the vimrc.
  call feedkeys("/glac\<CR>\<CR>", 't')
  Swatch
  call assert_equal('glacier', g:swatch_theme)
  call assert_true(index(readfile(g:swatch_vimrc), 'let g:swatch_theme = ''glacier''') >= 0)

  " Edit a copy: lighter keyword, a hand-typed color, then save it.
  call feedkeys("e/keyw\<CR>++\<Esc>/fg\<CR>\<CR>\<C-u>#abcdef\<CR>", 't')
  call feedkeys("w\<C-u>cold\<CR>qq", 't')
  Swatch
  call assert_equal('cold', g:swatch_theme)
  let t = swatch#theme('cold')
  call assert_equal('glacier', t.base)
  call assert_equal('#abcdef', t.palette.fg)
  let base = swatch#theme('glacier').palette.keyword
  call assert_true(swatch#color#oklch(t.palette.keyword)[0]
        \ > swatch#color#oklch(base)[0] + 0.03)
  call assert_true(filereadable(g:swatch_dir . '/cold.vim'))
  call assert_equal('#abcdef', synIDattr(synIDtrans(hlID('Normal')), 'fg#', 'gui'))

  " The groups page: Comment in bold.
  call feedkeys("\<Tab>/Comment\<CR>1w\<CR>q", 't')
  SwatchEdit cold
  call assert_match('bold', swatch#theme('cold').groups.Comment.attr)

  " Changes not saved are forgotten (after a y to confirm).
  call feedkeys("+qy", 't')
  SwatchEdit cold
  call assert_equal(t.palette.bg, swatch#theme('cold').palette.bg)

  " Delete a theme of yours: back to its base.
  call feedkeys("/cold\<CR>Dyq", 't')
  Swatch
  call assert_false(filereadable(g:swatch_dir . '/cold.vim'))
  call assert_equal(-1, index(swatch#names(), 'cold'))
  call assert_equal('glacier', g:swatch_theme)
endfunction

let s:tests = ['Test_color', 'Test_readability', 'Test_engine', 'Test_colorscheme',
      \ 'Test_user_theme', 'Test_vimrc', 'Test_commands', 'Test_interactive']
if $SWATCH_TESTS !=# ''
  let s:tests = split($SWATCH_TESTS)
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
if $SWATCH_TEST_OUT !=# ''
  call writefile(s:results, $SWATCH_TEST_OUT)
else
  for s:line in s:results
    verbose echo s:line . "\n"
  endfor
endif
if s:failed
  cquit!
endif
qall!
