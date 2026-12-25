# vim-swatch

**30 original color themes** for Vim, a menu to choose them with a live
preview, and an editor to make **your own theme** from any of them.

Run `:Swatch`: the themes are listed on the right of the screen, your code
stays on the left. Move through the list and your code takes the colors of
the theme under the cursor. Press `<CR>` to keep it, or `e` to edit a copy.

![demo](assets/demo.gif)

- **Made to read code.** Text has a contrast of 7:1 or more with the
  background, syntax colors 4.5:1 or more. The seven syntax colors share
  the same lightness and vividness and differ by their hue, spread around
  the color wheel: none of them shouts, and each one is easy to tell from
  the others. The test suite checks every theme for these rules.
- **20 dark and 10 light themes**, each with its own mood: warm, cold,
  forest, ink, paper...
- **Fully customizable.** A theme is a palette of 17 colors (background,
  text, comments, keywords, strings...), and every highlight group can be
  changed too. Edit in Vim with a live preview, or by hand in a plain file.
- **Your themes are plain files** in `~/.vim/swatch/`, easy to read, to
  change and to share.
- **Its own block in your vimrc**: a few lines, clearly marked, that work
  with or without the other plugins of the series.
- **Works with [vim-tuner](https://github.com/Alexiisgrd/vim-tuner)**: the
  theme and the options show up in `:Tuner`, with the list of every theme.
- Works with **every Vim from 8.0.0000 on**, in the GUI, in 24-bit, 256,
  16 and even 8 color terminals. Tested on Vim 8.0.0000 and on the latest Vim.
- **Plain ASCII** interface: it looks right on any terminal, even an old one.
  In a small terminal the menu gets narrower, so the code stays visible.

## The themes

Dark:

![dark themes](assets/gallery-dark.png)

Light:

![light themes](assets/gallery-light.png)

## Screenshots

| Choosing a theme | Filtering: the light themes |
| --- | --- |
| ![picker](assets/picker.png) | ![filter](assets/filter.png) |

| Editing the colors of a copy | Editing the groups |
| --- | --- |
| ![editor](assets/editor.png) | ![groups](assets/groups.png) |

| Your theme, a plain file | What ends up in the vimrc |
| --- | --- |
| ![theme file](assets/theme-file.png) | ![vimrc](assets/vimrc.png) |

| In vim-tuner | Vim 8.0.0000, 256 colors |
| --- | --- |
| ![tuner](assets/tuner.png) | ![vim 8.0](assets/vim80.png) |

## Installation

The repository follows the standard plugin layout, so any method works.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-swatch.git
```

Then run `:Helptags` once to build the help tags.

### Vim 8 native packages

No plugin manager needed (see `:help packages`):

```sh
mkdir -p ~/.vim/pack/plugins/start
cd ~/.vim/pack/plugins/start
git clone https://github.com/Alexiisgrd/vim-swatch.git
vim -u NONE -c 'helptags vim-swatch/doc' -c q
```

### [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'Alexiisgrd/vim-swatch'
```

Then `:PlugInstall`.

### [Vundle](https://github.com/VundleVim/Vundle.vim)

```vim
Plugin 'Alexiisgrd/vim-swatch'
```

Then `:PluginInstall`.

### [minpac](https://github.com/k-takata/minpac)

```vim
call minpac#add('Alexiisgrd/vim-swatch')
```

Then `:call minpac#update()`.

### [dein.vim](https://github.com/Shougo/dein.vim)

```vim
call dein#add('Alexiisgrd/vim-swatch')
```

Then `:call dein#install()`.

### Manually

Copy `plugin/`, `autoload/`, `colors/` and `doc/` into `~/.vim/` (or
`vimfiles\` on Windows), then run `:helptags ~/.vim/doc`.

## Usage

| Command               | Action                                           |
| --------------------- | ------------------------------------------------ |
| `:Swatch`             | open the menu of the themes                      |
| `:Swatch glacier`     | use a theme directly (`<Tab>` completes)         |
| `:SwatchEdit [name]`  | edit a copy of a theme (default: the one in use) |
| `:colorscheme swatch` | apply the theme of `g:swatch_theme`              |

There is no default key. To choose one:

```vim
nmap <Leader>c <Plug>(swatch)
```

Keys in the list of themes:

| Key                     | Action                                           |
| ----------------------- | ------------------------------------------------ |
| `j` `k` `<Down>` `<Up>` | move, and preview the theme on your code         |
| `/`                     | filter: a part of the name, `dark`, `light`, `mine` |
| `<CR>`                  | use the theme, save it in the vimrc              |
| `e`                     | edit a copy of the theme                         |
| `D`                     | delete one of your themes                        |
| `i` `t`                 | italic comments, transparent background on/off   |
| `q` `<Esc>`             | close and put the previous colors back           |

## Making your own theme

Press `e` on a theme: you edit a copy, the built-in themes stay as they are.
`<Tab>` switches between the two pages of the editor.

**Colors**: the 17 colors of the palette, with their contrast. A contrast too
low to read is shown in red, and for a syntax color the closest other syntax
color is named, with a warning when they get too close to tell apart.

| Key       | Action                            |
| --------- | --------------------------------- |
| `+` `-`   | lighter, darker                   |
| `>` `<`   | turn the hue                      |
| `s` `S`   | more, less vivid                  |
| `<CR>`    | type a color: `#rrggbb`           |
| `r`       | back to the original color        |

The colors change in a perceptual color space (OKLCH): making a color
lighter keeps its hue, turning the hue keeps its lightness, so the palette
stays coherent.

**Groups**: about 85 highlight groups (Comment, String, StatusLine, Pmenu,
DiffAdd...) and the colors of the palette they use.

| Key         | Action                                         |
| ----------- | ---------------------------------------------- |
| `f` `F`     | next, previous color for the text              |
| `b` `B`     | next, previous color for the background        |
| `1` to `4`  | bold, italic, underline, undercurl on/off      |
| `r`         | back to the original group                     |

Then `w` saves the theme under the name you type, in
`~/.vim/swatch/<name>.vim`, and chooses it.

### The theme file

A theme of yours is a small Vim script file that you can also write or change
by hand. Colors and groups that are left out come from the `base` theme:

```vim
call swatch#define('my-glacier', {
      \ 'base': 'glacier',
      \ 'background': 'dark',
      \ 'palette': {
      \   'keyword': '#a7baff',
      \   'string':  '#e0b070',
      \ },
      \ 'groups': {
      \   'Comment': {'fg': 'comment', 'bg': 'NONE', 'attr': 'italic,bold'},
      \ },
      \ })
```

The colors of the palette: `bg`, `bg_alt`, `bg_sel`, `line`, `fg`,
`comment`, `keyword`, `func`, `string`, `number`, `type`, `special`,
`preproc`, `accent`, `error`, `warning`, `ok`. See `:help swatch-roles`
and `:help swatch-groups`.

## What is saved

vim-swatch writes into `$MYVIMRC` (usually `~/.vimrc`), only inside its own
block, at the end of the file:

```vim
" >>> swatch >>> theme chosen with :Swatch (vim-swatch)
let g:swatch_theme = 'glacier'
silent! colorscheme swatch
" <<< swatch <<<
```

The rest of the file is never touched. Before the first change of each Vim
session, the vimrc is copied to `vimrc.swatch.bak`.

## With vim-tuner

vim-swatch does not need [vim-tuner](https://github.com/Alexiisgrd/vim-tuner),
but declares its options for it. In `:Tuner vim-swatch`, `<CR>` on
`swatch_theme` lists every theme (yours included): `<CR>` applies one and
stays in the list, with the code behind in its new colors, so you can try
them one after the other. The theme, italic and transparent options are
saved by vim-swatch in its own block, so both plugins keep working on their
own.

## Terminals

The colors are exact in the GUI and in terminals with 24-bit colors:

```vim
set termguicolors
```

Elsewhere each color becomes the nearest one of the 256 color palette, or of
the 16 or 8 ANSI colors on old terminals and in the Linux console.

## Configuration

```vim
let g:swatch_theme = 'glacier'         " the theme (set by :Swatch)
let g:swatch_italic = 0                " never use italic
let g:swatch_transparent = 1           " keep the terminal's background
let g:swatch_dir = '~/dotfiles/swatch' " where your themes are
let g:swatch_vimrc = '~/.vim/vimrc'    " where to save (default: $MYVIMRC)
let g:swatch_backup = 0                " no vimrc.swatch.bak copy
```

All options and highlight groups are described in `:help swatch`.

## Running the tests

```sh
test/run.sh                 # with the vim in your PATH
test/run.sh /path/to/vim    # with another Vim, e.g. a Vim 8.0.0000 build
```

The tests check the color math, the readability of every built-in theme,
the theme files, the vimrc block and the menu, typed key by key.

## License

MIT, see [LICENSE](LICENSE).
