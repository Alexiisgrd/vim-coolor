" autoload/coolor/theme/color.vim - color math in plain Vim script
" License: MIT (see LICENSE)
"
" Colors are '#rrggbb' strings. OKLCH (a perceptual color space) is used to
" change a color: same lightness and chroma look equally bright and vivid
" whatever the hue, which keeps a palette coherent.

let s:save_cpo = &cpo
set cpo&vim

function! coolor#theme#color#valid(hex) abort
  return type(a:hex) == type('') && a:hex =~? '^#\x\{6}$'
endfunction

function! coolor#theme#color#rgb(hex) abort
  return [str2nr(a:hex[1:2], 16), str2nr(a:hex[3:4], 16), str2nr(a:hex[5:6], 16)]
endfunction

function! coolor#theme#color#hex(rgb) abort
  let c = map(copy(a:rgb), 'max([0, min([255, float2nr(round(v:val * 1.0))])])')
  return printf('#%02x%02x%02x', c[0], c[1], c[2])
endfunction

" Mix two colors: {ratio} 0.0 gives {a}, 1.0 gives {b}.
function! coolor#theme#color#blend(a, b, ratio) abort
  let a = coolor#theme#color#rgb(a:a)
  let b = coolor#theme#color#rgb(a:b)
  return coolor#theme#color#hex([a[0] + (b[0] - a[0]) * a:ratio,
        \ a[1] + (b[1] - a[1]) * a:ratio, a[2] + (b[2] - a[2]) * a:ratio])
endfunction

" ---------------------------------------------------------------- terminals

let s:cube = [0, 95, 135, 175, 215, 255]

function! s:dist2(a, b) abort
  return (a:a[0] - a:b[0]) * (a:a[0] - a:b[0]) + (a:a[1] - a:b[1]) * (a:a[1] - a:b[1])
        \ + (a:a[2] - a:b[2]) * (a:a[2] - a:b[2])
endfunction

function! s:cube_index(v) abort
  let best = 0
  for i in range(6)
    if abs(s:cube[i] - a:v) < abs(s:cube[best] - a:v)
      let best = i
    endif
  endfor
  return best
endfunction

" The colors 16-231 of the 256 color palette, in Oklab: [index, lab, chroma].
let s:cube_lab = []

function! s:cube_colors() abort
  if empty(s:cube_lab)
    for i in range(216)
      let hex = coolor#theme#color#hex([s:cube[i / 36], s:cube[(i / 6) % 6], s:cube[i % 6]])
      let lab = coolor#theme#color#oklab(hex)
      call add(s:cube_lab, [16 + i, lab, sqrt(lab[1] * lab[1] + lab[2] * lab[2])])
    endfor
  endif
  return s:cube_lab
endfunction

" The nearest color of the 256 color palette to {hex}, with the hue of
" {tint}, kept between {low} and {high} degrees (Oklch): for a tinted
" background (the diffs), that the nearest color would turn into a grey, or
" into the hue of another one. Never the color number {avoid}, if given.
function! coolor#theme#color#tint256(hex, tint, low, high, ...) abort
  let avoid = a:0 ? a:1 : -1
  let [L, C, h] = coolor#theme#color#oklch(a:hex)
  let hue = coolor#theme#color#oklch(a:tint)[2]
  " A red near 360 is a red near 0.
  let hue = hue > 300 ? hue - 360 : hue
  let hue = hue < a:low ? a:low : hue > a:high ? a:high : hue
  " Among the colors of this hue (20 degrees around it), the nearest in
  " lightness, then in chroma; none: the nearest that has a hue at all.
  let best = -1
  let best_d = 0.0
  for [index, c, chroma] in s:cube_colors()
    if chroma < 0.05
      continue
    endif
    let ch = atan2(c[2], c[1]) * 57.29578
    let diff = abs(ch - hue)
    let diff = diff > 180 ? 360 - diff : diff
    if diff > 20 || index == avoid
      continue
    endif
    let d = abs(c[0] - L) + 0.8 * abs(chroma - (C > 0.08 ? C : 0.08)) + diff / 400.0
    if best < 0 || d < best_d
      let best = index
      let best_d = d
    endif
  endfor
  if best >= 0
    return best
  endif
  let C = C > 0.07 ? C : 0.07
  let lab = [L, C * cos(hue * 0.0174533), C * sin(hue * 0.0174533)]
  for [index, c, chroma] in s:cube_colors()
    if chroma < 0.035 || index == avoid
      continue
    endif
    let d = pow(c[0] - lab[0], 2) + 2 * (pow(c[1] - lab[1], 2) + pow(c[2] - lab[2], 2))
    if best < 0 || d < best_d
      let best = index
      let best_d = d
    endif
  endfor
  return best
endfunction

" The nearest color of the 256 color palette (16-255: the first 16 depend
" on the terminal, so they are not used).
function! coolor#theme#color#to256(hex) abort
  let rgb = coolor#theme#color#rgb(a:hex)
  let idx = map(copy(rgb), 's:cube_index(v:val)')
  let cube = [s:cube[idx[0]], s:cube[idx[1]], s:cube[idx[2]]]
  let avg = (rgb[0] + rgb[1] + rgb[2]) / 3
  let g = max([0, min([23, (avg - 3) / 10])])
  let grey = 8 + g * 10
  if s:dist2(rgb, [grey, grey, grey]) < s:dist2(rgb, cube)
    return 232 + g
  endif
  return 16 + idx[0] * 36 + idx[1] * 6 + idx[2]
endfunction

" The usual colors of the 16 ANSI colors.
let s:ansi = [[0, 0, 0], [205, 0, 0], [0, 205, 0], [205, 205, 0],
      \ [0, 0, 238], [205, 0, 205], [0, 205, 205], [229, 229, 229],
      \ [127, 127, 127], [255, 0, 0], [0, 255, 0], [255, 255, 0],
      \ [92, 92, 255], [255, 0, 255], [0, 255, 255], [255, 255, 255]]

" The nearest of the 16 (or 8) ANSI colors, by hue for vivid colors.
function! coolor#theme#color#to16(hex, count) abort
  let rgb = coolor#theme#color#rgb(a:hex)
  let mx = max(rgb)
  let mn = min(rgb)
  if mx - mn < 40
    " A grey: black, dark grey, light grey or white.
    let i = mx < 50 ? 0 : mx < 150 ? 8 : mx < 220 ? 7 : 15
  else
    " A color: the ANSI color with the same dominant channels.
    let bits = (rgb[0] > mn + (mx - mn) / 2 ? 1 : 0) + (rgb[1] > mn + (mx - mn) / 2 ? 2 : 0)
          \ + (rgb[2] > mn + (mx - mn) / 2 ? 4 : 0)
    let i = bits + (mx > 200 ? 8 : 0)
  endif
  if a:count < 16 && i >= 8
    let i = i == 8 ? 0 : i - 8
  endif
  return i
endfunction

" ------------------------------------------------------------------- OKLab

function! s:to_lin(c) abort
  let c = a:c / 255.0
  return c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
endfunction

function! s:from_lin(c) abort
  let c = a:c <= 0.0 ? 0.0 : a:c >= 1.0 ? 1.0 : a:c
  return 255.0 * (c <= 0.0031308 ? 12.92 * c : 1.055 * pow(c, 1.0 / 2.4) - 0.055)
endfunction

function! s:cbrt(x) abort
  return a:x < 0 ? -pow(-a:x, 1.0 / 3) : pow(a:x, 1.0 / 3)
endfunction

function! coolor#theme#color#oklab(hex) abort
  let [r, g, b] = map(coolor#theme#color#rgb(a:hex), 's:to_lin(v:val)')
  let l = s:cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
  let m = s:cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
  let s = s:cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
  return [0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
        \ 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
        \ 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s]
endfunction

" OKLab -> linear sRGB, unclamped (to test the gamut).
function! s:lab_to_lin(lab) abort
  let [L, a, b] = a:lab
  let l = pow(L + 0.3963377774 * a + 0.2158037573 * b, 3)
  let m = pow(L - 0.1055613458 * a - 0.0638541728 * b, 3)
  let s = pow(L - 0.0894841775 * a - 1.2914855480 * b, 3)
  return [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
        \ -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
        \ -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s]
endfunction

function! s:in_gamut(lin) abort
  return min(map(copy(a:lin), 'v:val >= -0.0001 && v:val <= 1.0001')) == 1
endfunction

" [lightness 0..1, chroma, hue in degrees]
function! coolor#theme#color#oklch(hex) abort
  let [L, a, b] = coolor#theme#color#oklab(a:hex)
  let h = atan2(b, a) * 180.0 / 3.141592653589793
  return [L, sqrt(a * a + b * b), h < 0 ? h + 360.0 : h]
endfunction

" OKLCH -> '#rrggbb'. The chroma is lowered until the color exists in sRGB.
function! coolor#theme#color#from_oklch(L, C, h) abort
  let L = a:L < 0.0 ? 0.0 : a:L > 1.0 ? 1.0 : a:L
  let rad = a:h * 3.141592653589793 / 180.0
  let C = a:C < 0.0 ? 0.0 : a:C
  let lo = 0.0
  let lin = s:lab_to_lin([L, C * cos(rad), C * sin(rad)])
  if !s:in_gamut(lin)
    let hi = C
    for i in range(20)
      let mid = (lo + hi) / 2
      if s:in_gamut(s:lab_to_lin([L, mid * cos(rad), mid * sin(rad)]))
        let lo = mid
      else
        let hi = mid
      endif
    endfor
    let lin = s:lab_to_lin([L, lo * cos(rad), lo * sin(rad)])
  endif
  return coolor#theme#color#hex(map(lin, 's:from_lin(v:val)'))
endfunction

" Change a color: lightness +{dl}, chroma +{dc}, hue +{dh} degrees.
function! coolor#theme#color#adjust(hex, dl, dc, dh) abort
  let [L, C, h] = coolor#theme#color#oklch(a:hex)
  let h = h + a:dh
  let h = h < 0 ? h + 360.0 : h >= 360.0 ? h - 360.0 : h
  return coolor#theme#color#from_oklch(L + a:dl, C + a:dc, h)
endfunction

" ------------------------------------------------------------ readability

function! coolor#theme#color#luminance(hex) abort
  let [r, g, b] = map(coolor#theme#color#rgb(a:hex), 's:to_lin(v:val)')
  return 0.2126 * r + 0.7152 * g + 0.0722 * b
endfunction

" WCAG contrast ratio, from 1.0 (none) to 21.0 (black on white).
function! coolor#theme#color#contrast(a, b) abort
  let la = coolor#theme#color#luminance(a:a)
  let lb = coolor#theme#color#luminance(a:b)
  " (max() and min() do not take floats in Vim 8.0)
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05)
endfunction

" How different two colors look (distance in OKLab; 0.08 or more is easy
" to tell apart).
function! coolor#theme#color#distance(a, b) abort
  let p = coolor#theme#color#oklab(a:a)
  let q = coolor#theme#color#oklab(a:b)
  return sqrt(pow(p[0] - q[0], 2) + pow(p[1] - q[1], 2) + pow(p[2] - q[2], 2))
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
