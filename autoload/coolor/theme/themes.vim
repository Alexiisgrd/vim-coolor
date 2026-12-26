" autoload/coolor/theme/themes.vim - the themes that come with vim-coolor
" License: MIT (see LICENSE)
"
" Each theme is a palette: the roles below get a color, and the engine
" (autoload/coolor/theme/engine.vim) turns the roles into highlight groups.
" Every theme passes the readability checks of test/run.vim: text contrast
" of 7:1 or more, syntax colors of 4.5:1 or more, and syntax colors far
" enough from each other to be told apart.
"
"   bg       background          fg       text
"   bg_alt   cursor line, bars   comment  comments
"   bg_sel   selection           line     line numbers, borders
"   keyword func string number type special preproc   syntax
"   accent   search, titles      error warning ok     messages, diffs

let s:save_cpo = &cpo
set cpo&vim

let s:themes = {}

let s:themes['ember'] = {'background': 'dark', 'palette': {
      \ 'bg': '#251a15', 'bg_alt': '#30251f', 'bg_sel': '#4f3320', 'line': '#6b615b',
      \ 'fg': '#eadbd3', 'comment': '#8d786e', 'keyword': '#ed8c84', 'func': '#e7af5c',
      \ 'string': '#92ba66', 'number': '#b9aeff', 'type': '#31c3b5', 'special': '#6dc4ff',
      \ 'preproc': '#dd8cc3', 'accent': '#fb9d59', 'error': '#f07f77', 'warning': '#e6b55d',
      \ 'ok': '#7fc581',
      \ }}
let s:themes['glacier'] = {'background': 'dark', 'palette': {
      \ 'bg': '#0d1c27', 'bg_alt': '#172732', 'bg_sel': '#043f4d', 'line': '#54636d',
      \ 'fg': '#d6e3ee', 'comment': '#657e90', 'keyword': '#73baea', 'func': '#6dd6c9',
      \ 'string': '#d6a866', 'number': '#eda8d5', 'type': '#9cbe7a', 'special': '#c0b6fe',
      \ 'preproc': '#ea9891', 'accent': '#52cff3', 'error': '#f7857d', 'warning': '#edbb64',
      \ 'ok': '#8aca8b',
      \ }}
let s:themes['moss'] = {'background': 'dark', 'palette': {
      \ 'bg': '#172319', 'bg_alt': '#212e24', 'bg_sel': '#334323', 'line': '#5e6960',
      \ 'fg': '#d2dfd4', 'comment': '#728675', 'keyword': '#d3a563', 'func': '#a8cb86',
      \ 'string': '#58c3b6', 'number': '#bcb3fa', 'type': '#70b6e7', 'special': '#f8a49d',
      \ 'preproc': '#d995c2', 'accent': '#a1ca76', 'error': '#f3827a', 'warning': '#e9b860',
      \ 'ok': '#87c788',
      \ }}
let s:themes['dusk'] = {'background': 'dark', 'palette': {
      \ 'bg': '#1e192e', 'bg_alt': '#292439', 'bg_sel': '#433058', 'line': '#646074',
      \ 'fg': '#dfdcea', 'comment': '#7f7993', 'keyword': '#df91c5', 'func': '#e9b364',
      \ 'string': '#40c5b7', 'number': '#76c7ff', 'type': '#96bd6d', 'special': '#ffa098',
      \ 'preproc': '#ada1f2', 'accent': '#cea4ff', 'error': '#f3827a', 'warning': '#e9b860',
      \ 'ok': '#84c886',
      \ }}
let s:themes['abyss'] = {'background': 'dark', 'palette': {
      \ 'bg': '#05101e', 'bg_alt': '#0e1a29', 'bg_sel': '#132c4b', 'line': '#485462',
      \ 'fg': '#dfe9f5', 'comment': '#5c6d83', 'keyword': '#b6aaff', 'func': '#8dd0ff',
      \ 'string': '#9cc86c', 'number': '#f9ba5f', 'type': '#2bd2c2', 'special': '#ffa6e2',
      \ 'preproc': '#ff958d', 'accent': '#9cc7ff', 'error': '#fe8b83', 'warning': '#f7c15f',
      \ 'ok': '#86d489',
      \ }}
let s:themes['graphite'] = {'background': 'dark', 'palette': {
      \ 'bg': '#222222', 'bg_alt': '#2c2c2c', 'bg_sel': '#2c4546', 'line': '#696969',
      \ 'fg': '#dedede', 'comment': '#898183', 'keyword': '#bca1ed', 'func': '#8fc6ff',
      \ 'string': '#8bc27f', 'number': '#e2bb6a', 'type': '#47c7c7', 'special': '#f7a3cb',
      \ 'preproc': '#ee9781', 'accent': '#28d6df', 'error': '#f7857d', 'warning': '#edbb64',
      \ 'ok': '#8aca8b',
      \ }}
let s:themes['espresso'] = {'background': 'dark', 'palette': {
      \ 'bg': '#221811', 'bg_alt': '#2d231b', 'bg_sel': '#493319', 'line': '#685e58',
      \ 'fg': '#e2d5cb', 'comment': '#887769', 'keyword': '#e68990', 'func': '#eaa864',
      \ 'string': '#9eb25c', 'number': '#a9afff', 'type': '#46bfa4', 'special': '#5fc5f3',
      \ 'preproc': '#d18dca', 'accent': '#eba448', 'error': '#ec7b74', 'warning': '#e3b25a',
      \ 'ok': '#7ec180',
      \ }}
let s:themes['nebula'] = {'background': 'dark', 'palette': {
      \ 'bg': '#1d0f27', 'bg_alt': '#281932', 'bg_sel': '#492246', 'line': '#62556c',
      \ 'fg': '#e5deec', 'comment': '#7c6e86', 'keyword': '#a2a8ff', 'func': '#64cfff',
      \ 'string': '#a7bd5d', 'number': '#f8af65', 'type': '#41cbad', 'special': '#efa3e7',
      \ 'preproc': '#f68f97', 'accent': '#f29aea', 'error': '#f7857d', 'warning': '#eebb5e',
      \ 'ok': '#82cd85',
      \ }}
let s:themes['harbor'] = {'background': 'dark', 'palette': {
      \ 'bg': '#042225', 'bg_alt': '#102d30', 'bg_sel': '#004444', 'line': '#51686b',
      \ 'fg': '#d0e2e4', 'comment': '#618589', 'keyword': '#7cb6f1', 'func': '#62d6d6',
      \ 'string': '#d0ac5f', 'number': '#f5a5ca', 'type': '#8dc282', 'special': '#cbb2fb',
      \ 'preproc': '#ec9983', 'accent': '#39d6d7', 'error': '#f7857d', 'warning': '#edbb64',
      \ 'ok': '#8aca8b',
      \ }}
let s:themes['ink'] = {'background': 'dark', 'palette': {
      \ 'bg': '#0a0b0d', 'bg_alt': '#141517', 'bg_sel': '#341f29', 'line': '#4c4d4f',
      \ 'fg': '#e9ebef', 'comment': '#61666f', 'keyword': '#b6aaff', 'func': '#8dd0ff',
      \ 'string': '#98ca61', 'number': '#feb84d', 'type': '#00d3c3', 'special': '#ffa6e2',
      \ 'preproc': '#ff958d', 'accent': '#ffa3cf', 'error': '#ff8a82', 'warning': '#fcbf4d',
      \ 'ok': '#7ed682',
      \ }}
let s:themes['volcano'] = {'background': 'dark', 'palette': {
      \ 'bg': '#240f0e', 'bg_alt': '#2f1a18', 'bg_sel': '#4f251e', 'line': '#6a5553',
      \ 'fg': '#ebd9d7', 'comment': '#8b6c69', 'keyword': '#ee8d74', 'func': '#dfb453',
      \ 'string': '#7fbe71', 'number': '#c7a8ff', 'type': '#0cc3c3', 'special': '#82c0ff',
      \ 'preproc': '#e589b6', 'accent': '#ff9686', 'error': '#f07f77', 'warning': '#e8b458',
      \ 'ok': '#7cc67f',
      \ }}
let s:themes['aurora'] = {'background': 'dark', 'palette': {
      \ 'bg': '#051b25', 'bg_alt': '#0f2630', 'bg_sel': '#0e3f2a', 'line': '#4e616b',
      \ 'fg': '#d5e4ec', 'comment': '#5f7c8b', 'keyword': '#eca760', 'func': '#bdd377',
      \ 'string': '#52d0b3', 'number': '#bcc2ff', 'type': '#59c5f5', 'special': '#ffaeb3',
      \ 'preproc': '#e39bdc', 'accent': '#65e0a5', 'error': '#fe8b83', 'warning': '#f4c26a',
      \ 'ok': '#8bd28d',
      \ }}
let s:themes['slate'] = {'background': 'dark', 'palette': {
      \ 'bg': '#212a33', 'bg_alt': '#2c353e', 'bg_sel': '#2e4b60', 'line': '#6b727b',
      \ 'fg': '#d1dce8', 'comment': '#7f8e9e', 'keyword': '#b5a4ea', 'func': '#89c8fe',
      \ 'string': '#96c07f', 'number': '#e3ba74', 'type': '#59c5bf', 'special': '#f0a7d0',
      \ 'preproc': '#ea998b', 'accent': '#76c7ff', 'error': '#f7857d', 'warning': '#edbb64',
      \ 'ok': '#8aca8b',
      \ }}
let s:themes['midnight'] = {'background': 'dark', 'palette': {
      \ 'bg': '#09122a', 'bg_alt': '#121d36', 'bg_sel': '#1c2e58', 'line': '#4d586f',
      \ 'fg': '#dee5f2', 'comment': '#66728a', 'keyword': '#62c0f3', 'func': '#61dcc7',
      \ 'string': '#e3a75e', 'number': '#f3a8e2', 'type': '#a3c16d', 'special': '#bdbcff',
      \ 'preproc': '#f59696', 'accent': '#a3c0ff', 'error': '#fa8880', 'warning': '#f0be67',
      \ 'ok': '#8ace8c',
      \ }}
let s:themes['canopy'] = {'background': 'dark', 'palette': {
      \ 'bg': '#081d13', 'bg_alt': '#13281d', 'bg_sel': '#193f23', 'line': '#506358',
      \ 'fg': '#d3e2d9', 'comment': '#637f6f', 'keyword': '#ec95be', 'func': '#e6be68',
      \ 'string': '#42cbcb', 'number': '#95c9ff', 'type': '#8cc67f', 'special': '#ffac97',
      \ 'preproc': '#bfa3f3', 'accent': '#7cd992', 'error': '#fa8880', 'warning': '#f0be67',
      \ 'ok': '#8ace8c',
      \ }}
let s:themes['copper'] = {'background': 'dark', 'palette': {
      \ 'bg': '#2b1b13', 'bg_alt': '#37251e', 'bg_sel': '#573222', 'line': '#72625b',
      \ 'fg': '#e7d7d0', 'comment': '#95796d', 'keyword': '#dba15c', 'func': '#adca7a',
      \ 'string': '#4ec5b1', 'number': '#b6b4ff', 'type': '#61b9ea', 'special': '#fda1a0',
      \ 'preproc': '#d993ca', 'accent': '#ff9f72', 'error': '#f3827a', 'warning': '#e9b860',
      \ 'ok': '#87c788',
      \ }}
let s:themes['plum'] = {'background': 'dark', 'palette': {
      \ 'bg': '#271223', 'bg_alt': '#331c2e', 'bg_sel': '#522641', 'line': '#6e5969',
      \ 'fg': '#e7d9e3', 'comment': '#8a7284', 'keyword': '#d594cf', 'func': '#efaf6f',
      \ 'string': '#54c5aa', 'number': '#6bcbf7', 'type': '#a5b866', 'special': '#fca0a7',
      \ 'preproc': '#a0a6f3', 'accent': '#f697ce', 'error': '#f3827a', 'warning': '#e9b860',
      \ 'ok': '#87c788',
      \ }}
let s:themes['storm'] = {'background': 'dark', 'palette': {
      \ 'bg': '#16272d', 'bg_alt': '#213239', 'bg_sel': '#174a52', 'line': '#606f75',
      \ 'fg': '#d1e1e8', 'comment': '#708b96', 'keyword': '#f59696', 'func': '#f4b76e',
      \ 'string': '#a3c16d', 'number': '#bdbcff', 'type': '#4eccb7', 'special': '#7bcfff',
      \ 'preproc': '#e298d1', 'accent': '#24d8f1', 'error': '#fa8880', 'warning': '#f0be67',
      \ 'ok': '#8ace8c',
      \ }}
let s:themes['obsidian'] = {'background': 'dark', 'palette': {
      \ 'bg': '#060606', 'bg_alt': '#0e0e0e', 'bg_sel': '#2a1b11', 'line': '#454545',
      \ 'fg': '#f2f2f2', 'comment': '#635b5d', 'keyword': '#76c7ff', 'func': '#00edda',
      \ 'string': '#f7ad30', 'number': '#ffb1e5', 'type': '#9cd15f', 'special': '#ccc6ff',
      \ 'preproc': '#ffa098', 'accent': '#ffb989', 'error': '#ff958d', 'warning': '#ffc761',
      \ 'ok': '#7fde83',
      \ }}
let s:themes['lagoon'] = {'background': 'dark', 'palette': {
      \ 'bg': '#00201d', 'bg_alt': '#082b28', 'bg_sel': '#004239', 'line': '#4c6763',
      \ 'fg': '#d3e6e3', 'comment': '#60827d', 'keyword': '#c8a5f0', 'func': '#a2caff',
      \ 'string': '#8aca8b', 'number': '#e3c470', 'type': '#4eccd3', 'special': '#ffaacb',
      \ 'preproc': '#f49f81', 'accent': '#49dfc7', 'error': '#fe8b83', 'warning': '#f4c26a',
      \ 'ok': '#90d192',
      \ }}
let s:themes['paper'] = {'background': 'light', 'palette': {
      \ 'bg': '#f8f5ee', 'bg_alt': '#e9e6df', 'bg_sel': '#bdd0e8', 'line': '#a19e99',
      \ 'fg': '#26241f', 'comment': '#7d776a', 'keyword': '#6a57b3', 'func': '#006191',
      \ 'string': '#4d7800', 'number': '#7b5100', 'type': '#007a70', 'special': '#8b3473',
      \ 'preproc': '#ab413e', 'accent': '#005bb4', 'error': '#b24743', 'warning': '#745100',
      \ 'ok': '#1e7729',
      \ }}
let s:themes['linen'] = {'background': 'light', 'palette': {
      \ 'bg': '#f7ede2', 'bg_alt': '#e8ded3', 'bg_sel': '#e1c0aa', 'line': '#9e978f',
      \ 'fg': '#2f271f', 'comment': '#7c6f60', 'keyword': '#a03f3c', 'func': '#744c00',
      \ 'string': '#4a710a', 'number': '#564597', 'type': '#00736a', 'special': '#005b88',
      \ 'preproc': '#92417a', 'accent': '#874300', 'error': '#ab413e', 'warning': '#6d4c00',
      \ 'ok': '#207029',
      \ }}
let s:themes['frost'] = {'background': 'light', 'palette': {
      \ 'bg': '#eef6fd', 'bg_alt': '#dfe7ee', 'bg_sel': '#b3d4e4', 'line': '#999fa4',
      \ 'fg': '#1d2227', 'comment': '#6c7983', 'keyword': '#0070a6', 'func': '#006a61',
      \ 'string': '#8d5e00', 'number': '#8b3473', 'type': '#4d7800', 'special': '#5c48a2',
      \ 'preproc': '#ab413e', 'accent': '#006789', 'error': '#b24743', 'warning': '#745100',
      \ 'ok': '#1e7729',
      \ }}
let s:themes['meadow'] = {'background': 'light', 'palette': {
      \ 'bg': '#ebf5e9', 'bg_alt': '#dce6da', 'bg_sel': '#b7d4b7', 'line': '#969e95',
      \ 'fg': '#212920', 'comment': '#6b7968', 'keyword': '#895b00', 'func': '#406500',
      \ 'string': '#00766d', 'number': '#59479a', 'type': '#006da2', 'special': '#933331',
      \ 'preproc': '#95447d', 'accent': '#006f1a', 'error': '#ae4440', 'warning': '#704e00',
      \ 'ok': '#24732c',
      \ }}
let s:themes['sand'] = {'background': 'light', 'palette': {
      \ 'bg': '#f3e6d2', 'bg_alt': '#e4d7c3', 'bg_sel': '#dbbb97', 'line': '#9a9182',
      \ 'fg': '#312a20', 'comment': '#786a52', 'keyword': '#9d404c', 'func': '#7b4700',
      \ 'string': '#5b6c00', 'number': '#4a4a98', 'type': '#007460', 'special': '#005e7d',
      \ 'preproc': '#8a4585', 'accent': '#7b4c00', 'error': '#ab413e', 'warning': '#6d4c00',
      \ 'ok': '#246f2c',
      \ }}
let s:themes['porcelain'] = {'background': 'light', 'palette': {
      \ 'bg': '#fcfcfc', 'bg_alt': '#ededed', 'bg_sel': '#d7d0e6', 'line': '#a4a4a4',
      \ 'fg': '#161616', 'comment': '#837b7d', 'keyword': '#7044ac', 'func': '#005494',
      \ 'string': '#207400', 'number': '#694e00', 'type': '#006f6f', 'special': '#8d1c5f',
      \ 'preproc': '#a83111', 'accent': '#6731a8', 'error': '#af3433', 'warning': '#694900',
      \ 'ok': '#006f1a',
      \ }}
let s:themes['blossom'] = {'background': 'light', 'palette': {
      \ 'bg': '#fdedf4', 'bg_alt': '#eedee5', 'bg_sel': '#e5becf', 'line': '#a4979d',
      \ 'fg': '#31252a', 'comment': '#836e77', 'keyword': '#953d7c', 'func': '#744c00',
      \ 'string': '#00736a', 'number': '#005b88', 'type': '#497100', 'special': '#932b2a',
      \ 'preproc': '#6451ac', 'accent': '#942464', 'error': '#ab413e', 'warning': '#6d4c00',
      \ 'ok': '#157123',
      \ }}
let s:themes['sky'] = {'background': 'light', 'palette': {
      \ 'bg': '#e1f6ff', 'bg_alt': '#d2e7f0', 'bg_sel': '#a5d3e6', 'line': '#8f9ea5',
      \ 'fg': '#1c292e', 'comment': '#5f7984', 'keyword': '#5b5db4', 'func': '#006485',
      \ 'string': '#607200', 'number': '#824c00', 'type': '#007b66', 'special': '#83397e',
      \ 'preproc': '#a8424f', 'accent': '#006884', 'error': '#b24743', 'warning': '#745100',
      \ 'ok': '#23762c',
      \ }}
let s:themes['parchment'] = {'background': 'light', 'palette': {
      \ 'bg': '#efe3cb', 'bg_alt': '#e0d5bc', 'bg_sel': '#d1bb8e', 'line': '#978e7c',
      \ 'fg': '#322d22', 'comment': '#74674f', 'keyword': '#91406a', 'func': '#694e00',
      \ 'string': '#006f6f', 'number': '#085491', 'type': '#377029', 'special': '#88341f',
      \ 'preproc': '#6b4e9a', 'accent': '#6d5000', 'error': '#a73e3b', 'warning': '#694900',
      \ 'ok': '#256c2c',
      \ }}
let s:themes['chalk'] = {'background': 'light', 'palette': {
      \ 'bg': '#e5e8ed', 'bg_alt': '#d6d9de', 'bg_sel': '#b3c2da', 'line': '#909296',
      \ 'fg': '#2b2e32', 'comment': '#666c77', 'keyword': '#8b3e6d', 'func': '#694900',
      \ 'string': '#006c68', 'number': '#005487', 'type': '#3e6c1d', 'special': '#853025',
      \ 'preproc': '#634d99', 'accent': '#1e4e9e', 'error': '#a43b38', 'warning': '#664700',
      \ 'ok': '#226929',
      \ }}


" The well-known themes, first in the list: their own colors, put on the
" roles of vim-coolor. They keep the choices of their authors, so they are
" not held to the readability checks of the themes above. The palettes
" come from the projects named in "origin" (all under the MIT license).
let s:classics = {}
let s:classic_order = []
let s:classics['tokyonight-night'] = {'background': 'dark',
      \ 'origin': 'Tokyo Night, night (folke/tokyonight.nvim)',
      \ 'palette': {
      \ 'bg': '#1a1b26', 'bg_alt': '#292e42', 'bg_sel': '#283457', 'line': '#3b4261',
      \ 'fg': '#c0caf5', 'comment': '#565f89', 'keyword': '#bb9af7', 'func': '#7aa2f7',
      \ 'string': '#9ece6a', 'number': '#ff9e64', 'type': '#2ac3de', 'special': '#e0af68',
      \ 'preproc': '#7dcfff', 'accent': '#ff9e64', 'error': '#db4b4b', 'warning': '#e0af68',
      \ 'ok': '#73daca'
      \ }}
call add(s:classic_order, 'tokyonight-night')
let s:classics['tokyonight-storm'] = {'background': 'dark',
      \ 'origin': 'Tokyo Night, storm (folke/tokyonight.nvim)',
      \ 'palette': {
      \ 'bg': '#24283b', 'bg_alt': '#292e42', 'bg_sel': '#2e3c64', 'line': '#3b4261',
      \ 'fg': '#c0caf5', 'comment': '#565f89', 'keyword': '#bb9af7', 'func': '#7aa2f7',
      \ 'string': '#9ece6a', 'number': '#ff9e64', 'type': '#2ac3de', 'special': '#e0af68',
      \ 'preproc': '#7dcfff', 'accent': '#ff9e64', 'error': '#db4b4b', 'warning': '#e0af68',
      \ 'ok': '#73daca'
      \ }}
call add(s:classic_order, 'tokyonight-storm')
let s:classics['tokyonight-day'] = {'background': 'light',
      \ 'origin': 'Tokyo Night, day (folke/tokyonight.nvim)',
      \ 'palette': {
      \ 'bg': '#e1e2e7', 'bg_alt': '#c4c8da', 'bg_sel': '#b7c1e3', 'line': '#a8aecb',
      \ 'fg': '#3760bf', 'comment': '#848cb5', 'keyword': '#9854f1', 'func': '#2e7de9',
      \ 'string': '#587539', 'number': '#b15c00', 'type': '#188092', 'special': '#8c6c3e',
      \ 'preproc': '#007197', 'accent': '#b15c00', 'error': '#c64343', 'warning': '#8c6c3e',
      \ 'ok': '#118c74'
      \ }}
call add(s:classic_order, 'tokyonight-day')
let s:classics['catppuccin-mocha'] = {'background': 'dark',
      \ 'origin': 'Catppuccin, mocha (catppuccin)',
      \ 'palette': {
      \ 'bg': '#1e1e2e', 'bg_alt': '#313244', 'bg_sel': '#45475a', 'line': '#585b70',
      \ 'fg': '#cdd6f4', 'comment': '#9399b2', 'keyword': '#cba6f7', 'func': '#89b4fa',
      \ 'string': '#a6e3a1', 'number': '#fab387', 'type': '#f9e2af', 'special': '#94e2d5',
      \ 'preproc': '#f5c2e7', 'accent': '#b4befe', 'error': '#f38ba8', 'warning': '#f9e2af',
      \ 'ok': '#a6e3a1'
      \ }}
call add(s:classic_order, 'catppuccin-mocha')
let s:classics['catppuccin-latte'] = {'background': 'light',
      \ 'origin': 'Catppuccin, latte (catppuccin)',
      \ 'palette': {
      \ 'bg': '#eff1f5', 'bg_alt': '#ccd0da', 'bg_sel': '#bcc0cc', 'line': '#acb0be',
      \ 'fg': '#4c4f69', 'comment': '#7c7f93', 'keyword': '#8839ef', 'func': '#1e66f5',
      \ 'string': '#40a02b', 'number': '#fe640b', 'type': '#df8e1d', 'special': '#179299',
      \ 'preproc': '#ea76cb', 'accent': '#7287fd', 'error': '#d20f39', 'warning': '#df8e1d',
      \ 'ok': '#40a02b'
      \ }}
call add(s:classic_order, 'catppuccin-latte')
let s:classics['gruvbox-dark'] = {'background': 'dark',
      \ 'origin': 'Gruvbox, dark (morhetz/gruvbox)',
      \ 'palette': {
      \ 'bg': '#282828', 'bg_alt': '#3c3836', 'bg_sel': '#504945', 'line': '#7c6f64',
      \ 'fg': '#ebdbb2', 'comment': '#928374', 'keyword': '#fb4934', 'func': '#83a598',
      \ 'string': '#b8bb26', 'number': '#d3869b', 'type': '#fabd2f', 'special': '#fe8019',
      \ 'preproc': '#8ec07c', 'accent': '#fabd2f', 'error': '#fb4934', 'warning': '#fabd2f',
      \ 'ok': '#b8bb26'
      \ }}
call add(s:classic_order, 'gruvbox-dark')
let s:classics['gruvbox-light'] = {'background': 'light',
      \ 'origin': 'Gruvbox, light (morhetz/gruvbox)',
      \ 'palette': {
      \ 'bg': '#fbf1c7', 'bg_alt': '#ebdbb2', 'bg_sel': '#d5c4a1', 'line': '#a89984',
      \ 'fg': '#3c3836', 'comment': '#928374', 'keyword': '#9d0006', 'func': '#076678',
      \ 'string': '#79740e', 'number': '#8f3f71', 'type': '#b57614', 'special': '#af3a03',
      \ 'preproc': '#427b58', 'accent': '#b57614', 'error': '#9d0006', 'warning': '#b57614',
      \ 'ok': '#79740e'
      \ }}
call add(s:classic_order, 'gruvbox-light')
let s:classics['dracula'] = {'background': 'dark',
      \ 'origin': 'Dracula (dracula/vim)',
      \ 'palette': {
      \ 'bg': '#282a36', 'bg_alt': '#343746', 'bg_sel': '#44475a', 'line': '#6272a4',
      \ 'fg': '#f8f8f2', 'comment': '#6272a4', 'keyword': '#ff79c6', 'func': '#50fa7b',
      \ 'string': '#f1fa8c', 'number': '#bd93f9', 'type': '#8be9fd', 'special': '#ffb86c',
      \ 'preproc': '#ff79c6', 'accent': '#bd93f9', 'error': '#ff5555', 'warning': '#ffb86c',
      \ 'ok': '#50fa7b'
      \ }}
call add(s:classic_order, 'dracula')
let s:classics['nord'] = {'background': 'dark',
      \ 'origin': 'Nord (arcticicestudio/nord-vim)',
      \ 'palette': {
      \ 'bg': '#2e3440', 'bg_alt': '#3b4252', 'bg_sel': '#434c5e', 'line': '#4c566a',
      \ 'fg': '#d8dee9', 'comment': '#616e88', 'keyword': '#81a1c1', 'func': '#88c0d0',
      \ 'string': '#a3be8c', 'number': '#b48ead', 'type': '#8fbcbb', 'special': '#ebcb8b',
      \ 'preproc': '#5e81ac', 'accent': '#88c0d0', 'error': '#bf616a', 'warning': '#ebcb8b',
      \ 'ok': '#a3be8c'
      \ }}
call add(s:classic_order, 'nord')
let s:classics['onedark'] = {'background': 'dark',
      \ 'origin': 'One Dark (Atom, joshdick/onedark.vim)',
      \ 'palette': {
      \ 'bg': '#282c34', 'bg_alt': '#2c323c', 'bg_sel': '#3e4452', 'line': '#4b5263',
      \ 'fg': '#abb2bf', 'comment': '#5c6370', 'keyword': '#c678dd', 'func': '#61afef',
      \ 'string': '#98c379', 'number': '#d19a66', 'type': '#e5c07b', 'special': '#56b6c2',
      \ 'preproc': '#e06c75', 'accent': '#61afef', 'error': '#e06c75', 'warning': '#e5c07b',
      \ 'ok': '#98c379'
      \ }}
call add(s:classic_order, 'onedark')
let s:classics['monokai'] = {'background': 'dark',
      \ 'origin': 'Monokai (Wimer Hazenberg)',
      \ 'palette': {
      \ 'bg': '#272822', 'bg_alt': '#3e3d32', 'bg_sel': '#49483e', 'line': '#90908a',
      \ 'fg': '#f8f8f2', 'comment': '#75715e', 'keyword': '#f92672', 'func': '#a6e22e',
      \ 'string': '#e6db74', 'number': '#ae81ff', 'type': '#66d9ef', 'special': '#fd971f',
      \ 'preproc': '#f92672', 'accent': '#e6db74', 'error': '#f92672', 'warning': '#fd971f',
      \ 'ok': '#a6e22e'
      \ }}
call add(s:classic_order, 'monokai')
let s:classics['solarized-dark'] = {'background': 'dark',
      \ 'origin': 'Solarized, dark (Ethan Schoonover)',
      \ 'palette': {
      \ 'bg': '#002b36', 'bg_alt': '#073642', 'bg_sel': '#073642', 'line': '#586e75',
      \ 'fg': '#839496', 'comment': '#586e75', 'keyword': '#859900', 'func': '#268bd2',
      \ 'string': '#2aa198', 'number': '#6c71c4', 'type': '#b58900', 'special': '#dc322f',
      \ 'preproc': '#cb4b16', 'accent': '#b58900', 'error': '#dc322f', 'warning': '#cb4b16',
      \ 'ok': '#859900'
      \ }}
call add(s:classic_order, 'solarized-dark')
let s:classics['solarized-light'] = {'background': 'light',
      \ 'origin': 'Solarized, light (Ethan Schoonover)',
      \ 'palette': {
      \ 'bg': '#fdf6e3', 'bg_alt': '#eee8d5', 'bg_sel': '#eee8d5', 'line': '#93a1a1',
      \ 'fg': '#657b83', 'comment': '#93a1a1', 'keyword': '#859900', 'func': '#268bd2',
      \ 'string': '#2aa198', 'number': '#6c71c4', 'type': '#b58900', 'special': '#dc322f',
      \ 'preproc': '#cb4b16', 'accent': '#b58900', 'error': '#dc322f', 'warning': '#cb4b16',
      \ 'ok': '#859900'
      \ }}
call add(s:classic_order, 'solarized-light')
let s:classics['rose-pine'] = {'background': 'dark',
      \ 'origin': 'Rose Pine (rose-pine)',
      \ 'palette': {
      \ 'bg': '#191724', 'bg_alt': '#21202e', 'bg_sel': '#403d52', 'line': '#6e6a86',
      \ 'fg': '#e0def4', 'comment': '#6e6a86', 'keyword': '#31748f', 'func': '#ebbcba',
      \ 'string': '#f6c177', 'number': '#c4a7e7', 'type': '#9ccfd8', 'special': '#eb6f92',
      \ 'preproc': '#908caa', 'accent': '#c4a7e7', 'error': '#eb6f92', 'warning': '#f6c177',
      \ 'ok': '#9ccfd8'
      \ }}
call add(s:classic_order, 'rose-pine')
let s:classics['rose-pine-dawn'] = {'background': 'light',
      \ 'origin': 'Rose Pine, dawn (rose-pine)',
      \ 'palette': {
      \ 'bg': '#faf4ed', 'bg_alt': '#f4ede8', 'bg_sel': '#dfdad9', 'line': '#9893a5',
      \ 'fg': '#575279', 'comment': '#9893a5', 'keyword': '#286983', 'func': '#d7827e',
      \ 'string': '#ea9d34', 'number': '#907aa9', 'type': '#56949f', 'special': '#b4637a',
      \ 'preproc': '#797593', 'accent': '#907aa9', 'error': '#b4637a', 'warning': '#ea9d34',
      \ 'ok': '#56949f'
      \ }}
call add(s:classic_order, 'rose-pine-dawn')
let s:classics['kanagawa'] = {'background': 'dark',
      \ 'origin': 'Kanagawa, wave (rebelot/kanagawa.nvim)',
      \ 'palette': {
      \ 'bg': '#1f1f28', 'bg_alt': '#2a2a37', 'bg_sel': '#223249', 'line': '#54546d',
      \ 'fg': '#dcd7ba', 'comment': '#727169', 'keyword': '#957fb8', 'func': '#7e9cd8',
      \ 'string': '#98bb6c', 'number': '#d27e99', 'type': '#7aa89f', 'special': '#7fb4ca',
      \ 'preproc': '#e46876', 'accent': '#ff9e3b', 'error': '#e82424', 'warning': '#ff9e3b',
      \ 'ok': '#98bb6c'
      \ }}
call add(s:classic_order, 'kanagawa')
let s:classics['everforest-dark'] = {'background': 'dark',
      \ 'origin': 'Everforest, dark (sainnhe/everforest)',
      \ 'palette': {
      \ 'bg': '#2d353b', 'bg_alt': '#343f44', 'bg_sel': '#543a48', 'line': '#7a8478',
      \ 'fg': '#d3c6aa', 'comment': '#859289', 'keyword': '#e67e80', 'func': '#a7c080',
      \ 'string': '#83c092', 'number': '#d699b6', 'type': '#dbbc7f', 'special': '#e69875',
      \ 'preproc': '#7fbbb3', 'accent': '#a7c080', 'error': '#e67e80', 'warning': '#dbbc7f',
      \ 'ok': '#a7c080'
      \ }}
call add(s:classic_order, 'everforest-dark')
let s:classics['everforest-light'] = {'background': 'light',
      \ 'origin': 'Everforest, light (sainnhe/everforest)',
      \ 'palette': {
      \ 'bg': '#fdf6e3', 'bg_alt': '#f4f0d9', 'bg_sel': '#eaedc8', 'line': '#a6b0a0',
      \ 'fg': '#5c6a72', 'comment': '#939f91', 'keyword': '#f85552', 'func': '#8da101',
      \ 'string': '#35a77c', 'number': '#df69ba', 'type': '#dfa000', 'special': '#f57d26',
      \ 'preproc': '#3a94c5', 'accent': '#8da101', 'error': '#f85552', 'warning': '#dfa000',
      \ 'ok': '#8da101'
      \ }}
call add(s:classic_order, 'everforest-light')

" All the themes that come with vim-coolor: the originals and the classics.
function! coolor#theme#themes#builtin() abort
  return extend(copy(s:themes), s:classics)
endfunction

" The originals of vim-coolor only.
function! coolor#theme#themes#originals() abort
  return s:themes
endfunction

" The well-known themes, in the order of the list.
function! coolor#theme#themes#classics() abort
  return copy(s:classic_order)
endfunction

function! coolor#theme#themes#roles() abort
  return ['bg', 'bg_alt', 'bg_sel', 'line', 'fg', 'comment', 'keyword', 'func', 'string', 'number', 'type', 'special', 'preproc', 'accent', 'error', 'warning', 'ok']
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
