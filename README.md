# vim-coolor

**The best-known color themes** (Tokyo Night, Catppuccin, Gruvbox, Dracula,
Nord...) and **30 original ones**, with a live preview and an editor to make
your own, **one coloring** for data, markup and code files, and **brackets,
quotes and tags closed as you type**. For every Vim from 8.0 on.

![choosing a theme](assets/themes.gif)

- **The themes everybody knows, first in the list**: Tokyo Night,
  Catppuccin, Gruvbox, Dracula, Nord, One Dark, Monokai, Solarized, Rose
  Pine, Kanagawa and Everforest, 18 themes with their dark and light
  variants, in their own colors.
- **30 original themes, made to read code**: 20 dark and 10 light. Text has a
  contrast of 7:1 or more, syntax colors 4.5:1 or more, and the seven syntax
  colors share the same lightness and differ by their hue: none of them
  shouts. Run `:Coolor`, move through the list, and your code takes the
  colors of the theme under the cursor.
- **Your own themes**: copy any theme and change its 17 colors or any
  highlight group, with a live preview. Your themes are plain files in
  `~/.vim/coolor/`.
- **The same colors in every data format.** A key, a string, a number or a
  comment has the same color in JSON, YAML, TOML, INI, .properties and .env
  files; tags, attributes and values the same colors in XML, HTML and SVG.
- **The same colors in every markup language.** A heading, bold text, a
  link or a code block looks the same in Markdown, MDX, reStructuredText,
  AsciiDoc, LaTeX, Org and MediaWiki.
- **More than a hundred extensions of today**: Rust, TypeScript, Kotlin,
  Swift, Vue, Svelte, Terraform, Nix, GraphQL, Prisma, CSV, logs... Vim 8.0
  knows none of them. Where Vim has a syntax file, it is used; where it has
  none, vim-coolor colors the language itself. Files get the right file type
  (`.rs` is Rust, not Hercules; `.ts` is TypeScript, not XML).
- **Brackets and quotes closed**: `(` `[` `{` `"` `'` insert the pair, the
  closing one is stepped over, `<BS>` deletes an empty pair, and `<CR>`
  between `{}` opens an indented line. An apostrophe stays an apostrophe.
- **Tags closed** in XML, HTML, SVG and the HTML templates (Vue, Jinja,
  Handlebars...): `<item>` adds `</item>`, and `</` completes the closing
  tag of the open element.
- **Works with every color scheme**: the colors of the files come from the
  standard groups (`String`, `Number`, `Function`...).
- **Works with [vim-tuner](https://github.com/Alexiisgrd/vim-tuner)**: the
  theme and the options show up in `:Tuner`.
- Works with **every Vim from 8.0.0000 on**, in the GUI and in 24-bit, 256,
  16 and 8 color terminals. Tested on Vim 8.0.0000 and on the latest Vim.
- **Plain ASCII** files and interface: nothing breaks, even on an old
  terminal.

## The themes

The well-known themes, first in `:Coolor`:

![well-known themes](assets/gallery-classics.png)

The originals of vim-coolor, dark:

![dark themes](assets/gallery-dark.png)

Light:

![light themes](assets/gallery-light.png)

| Choosing a theme: `:Coolor` | Filtering: the light themes |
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
| ![tuner](assets/tuner-themes.png) | ![vim 8.0](assets/themes-vim80.png) |

## The files

Each kind of file has its own style: the keys of JSON in yellow, of YAML in
red, of TOML in brown, a Terraform state in purple, the keywords of C in
blue, of Python in gold, the `<% %>` of ERB in dark red... These are the
colors editors give to each kind of file (the file icons, about 700
extensions and file names, then the colors of the languages on GitHub),
adapted to the theme: only the hue is kept, so the text stays easy to read.
Two file types never look alike, even JSON and JavaScript, which editors
show in the same yellow. Strings, numbers and comments keep the colors of
the theme.

![each kind of file in its own color](assets/accents.png)

The same files with Gruvbox in a terminal of 256 colors:

![the same files with gruvbox-dark](assets/accents-256.png)

The same settings in JSON, YAML and TOML: strings, numbers, booleans, dates
and comments in the same colors, keys in the color of each format.

![the same data in JSON, YAML and TOML](assets/same-data.png)

Markdown, reStructuredText and Org: headings, bold, italic, code, links and
lists in the same colors.

![Markdown, rst and Org](assets/markup-languages.png)

Rust and TypeScript on Vim 8.0.0, which has no syntax file for them:

![Rust and TypeScript on Vim 8.0](assets/languages-vim80.png)

Templates: HTML with the code of `{{ }}` and `{% %}` (Vue and Jinja, on Vim
8.0.0):

![Vue and Jinja](assets/templates.png)

CSV with a color per column, Terraform, and logs:

![CSV, Terraform and logs](assets/formats.png)

XML and HTML share their colors, with the CSS and the JavaScript of the page:

![XML and HTML](assets/markup.png)

INI, .env and .properties files:

![INI, .env and .properties](assets/config.png)

With the color schemes that come with Vim (here `desert` and `morning`):

![desert and morning](assets/schemes.png)

Brackets, quotes and tags closed as you type:

![brackets and tags](assets/demo.gif)

## Languages

| Family | File types |
| --- | --- |
| Data | `json` `jsonc` `json5` `jsonl` `yaml` `toml` `dosini` `cfg` `editorconfig` `jproperties` `dotenv` `xml` `xsd` `xslt` `svg` `html` `xhtml` |
| Markup | `markdown` `mdx` `rst` `asciidoc` `tex` `org` `mediawiki` |
| Web, mobile | `typescript` (`.ts` `.mts` `.cts`) `typescriptreact` (`.tsx`) `dart` `swift` `kotlin` `stylus` |
| Systems | `rust` `zig` `odin` `wat` |
| Functional | `elm` `purescript` `idris2` `agda` `lean` `fsharp` `rescript` `reason` `elixir` |
| Templates | `vue` `svelte` `astro` `handlebars` `mustache` `twig` `jinja` `ejs` `blade` `razor` `aspx` `velocity` `freemarker` `epuppet` `pug` `slim` |
| Infrastructure | `terraform` `hcl` `nix` `dhall` `bicep` `cue` `jsonnet` `rego` `sentinel` `puppet` `meson` `sbt` |
| Databases | `graphql` `prisma` `cypher` `cqlang` `dbml` |
| Games, shaders | `gdscript` `gdshader` `gdresource` `glsl` `hlsl` `metal` `wgsl` |
| Shells | `fish` `ps1` |
| Other | `csv` `tsv` `log` `http` `gitignore` `gitattributes` `gomod` `gosum` `srt` `webvtt` `xcconfig` `solution` `thrift` |

The extensions, and the files whose type is chosen by what they hold
(`.lock`, `.config`, `.map`...), are listed in `:help coolor-detect`.
Binary files (`.jar`, `.class`, `.wasm`, `.sqlite`...) are left alone.

## Installation

The repository follows the standard plugin layout, so any method works.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-coolor.git
```

Then run `:Helptags` once to build the help tags.

### Vim 8 native packages

No plugin manager needed (see `:help packages`):

```sh
mkdir -p ~/.vim/pack/plugins/start
cd ~/.vim/pack/plugins/start
git clone https://github.com/Alexiisgrd/vim-coolor.git
vim -u NONE -c 'helptags vim-coolor/doc' -c q
```

### [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'Alexiisgrd/vim-coolor'
```

Then `:PlugInstall`.

### [Vundle](https://github.com/VundleVim/Vundle.vim)

```vim
Plugin 'Alexiisgrd/vim-coolor'
```

Then `:PluginInstall`.

### [minpac](https://github.com/k-takata/minpac)

```vim
call minpac#add('Alexiisgrd/vim-coolor')
```

Then `:call minpac#update()`.

### [dein.vim](https://github.com/Shougo/dein.vim)

```vim
call dein#add('Alexiisgrd/vim-coolor')
```

Then `:call dein#install()`.

### Manually

Copy `plugin/`, `autoload/`, `colors/`, `ftdetect/`, `syntax/` and `doc/`
into `~/.vim/` (or `vimfiles\` on Windows), then run `:helptags ~/.vim/doc`.

Your vimrc needs `syntax on` and `filetype plugin indent on` (most vimrc files
have them already).

## Usage

Open a file: it is colored, and brackets and tags close as you type.

| Command | Action |
| --- | --- |
| `:Coolor` | open the menu of the themes, with a live preview |
| `:Coolor glacier` | use a theme for the file type of the current file (`<Tab>` completes the names) |
| `:Coolor! glacier` | make it the default theme, for every file |
| `:CoolorEdit` | edit a copy of the theme in use |
| `:CoolorToggle` | turn the closing of brackets and tags off or on in the buffer |

By default, every file uses the default theme with the style of its kind of
file. A theme chosen in a file is for its file type only: choose Catppuccin
in a JSON file, and the JSON files use Catppuccin with its own colors while
the others keep the default theme. Colors apply to the whole screen, so the
theme changes as you enter a window of another file type.

The themes you choose are saved in a small block of your vimrc:

```vim
" >>> coolor >>> theme chosen with :Coolor (vim-coolor)
let g:coolor_theme = 'glacier'
let g:coolor_themes = {'json': 'catppuccin-mocha'}
silent! colorscheme coolor
" <<< coolor <<<
```

| Key, in the menu | Action |
| --- | --- |
| `j` `k` | move, and preview the theme |
| `/` | filter: a name, `dark`, `light`, `classic`, `mine` |
| `<CR>` | use the theme for this file type and save it in the vimrc |
| `A` | use the theme for every file (the default theme) |
| `R` | this file type goes back to the default colors |
| `e` | edit a copy of the theme |
| `i` `t` | italic comments, transparent background |
| `q` | close and put the previous colors back |

| Key, in insert mode | Action |
| --- | --- |
| `(` `[` `{` | insert the pair (not before a word) |
| `)` `]` `}` | step over the closing character |
| `"` `'` | insert the pair, or step over the closing quote |
| `<BS>` | in an empty pair, delete both |
| `<CR>` | between `{}` `[]` `()` or `<a></a>`, open a line between them |
| `>` | XML, HTML, templates: close the tag, `<a>` becomes `<a></a>` |
| `</` | XML, HTML, templates: complete the closing tag of the open element |

## Configuration

```vim
let g:coolor_italic = 0          " no italic comments
let g:coolor_transparent = 1     " the background of the terminal shows
let g:coolor_accents = 0         " the same colors for every kind of file
let g:coolor_syntax = 0          " keep Vim's syntax files, only close pairs and tags
let g:coolor_pairs = 0           " do not close brackets and quotes
let g:coolor_tags = 0            " do not close tags
let g:coolor_detect = 0          " leave the detection of file types to Vim
let g:coolor_skip = ['html']     " file types left entirely to Vim
let g:coolor_fenced = ['python', 'sh']  " code blocks of Markdown in their colors
```

To change a color of the files, for every format or for one (put it before
`colorscheme` in your vimrc):

```vim
augroup my_coolor
  autocmd!
  autocmd ColorScheme * highlight coolorKey ctermfg=178 guifg=#d7af00
  autocmd ColorScheme * highlight link coolorYamlBoolean Keyword
augroup END
```

Everything else is in `:help coolor`.

With [vim-tuner](https://github.com/Alexiisgrd/vim-tuner), the options are
in `:Tuner vim-coolor`, and a change applies at once:

![vim-tuner](assets/tuner.png)

## Coming from vim-swatch

The themes were first a plugin of their own, vim-swatch, now part of
vim-coolor: `:Swatch` is `:Coolor`, `colorscheme swatch` is `colorscheme
coolor`, and `g:swatch_*` options still work. The first theme chosen with
`:Coolor` replaces the vimrc block of vim-swatch. Move your own themes from
`~/.vim/swatch/` to `~/.vim/coolor/` (and write `coolor#theme#define(` in
them), then remove vim-swatch. See `:help coolor-swatch`.

## Running the tests

```sh
test/run.sh                 # with the vim in your PATH
test/run.sh /path/to/vim    # with another Vim, e.g. a Vim 8.0.0000 build
```

The tests check the themes (readability of every theme, the menu, the
editor, the vimrc block), the colors of each format and language, the
detection of the file types, and the closing of brackets, quotes and tags,
typed in insert mode.

## License

MIT, see [LICENSE](LICENSE).

The well-known themes use the colors of their projects, all under the MIT
license: [Tokyo Night](https://github.com/folke/tokyonight.nvim),
[Catppuccin](https://github.com/catppuccin/catppuccin),
[Gruvbox](https://github.com/morhetz/gruvbox),
[Dracula](https://github.com/dracula/vim),
[Nord](https://github.com/nordtheme/vim),
[One Dark](https://github.com/joshdick/onedark.vim),
[Monokai](https://monokai.nl) (Wimer Hazenberg),
[Solarized](https://github.com/altercation/solarized) (Ethan Schoonover),
[Rose Pine](https://github.com/rose-pine/neovim),
[Kanagawa](https://github.com/rebelot/kanagawa.nvim) and
[Everforest](https://github.com/sainnhe/everforest). Thanks to their
authors.

The colors of each kind of file come from the file icons of
[nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) (MIT
license, nvim-tree) and from the language colors of
[GitHub Linguist](https://github.com/github-linguist/linguist) (MIT license,
GitHub).
