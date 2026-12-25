# vim-coolor

**One coloring** for the files that hold data or markup: JSON, YAML, TOML,
INI, .properties, .env, XML, HTML and SVG. Plus **brackets, quotes and tags
closed as you type**.

![demo](assets/demo.gif)

- **The same colors in every format.** A key, a string, a number, a boolean
  or a comment has the same color in JSON, YAML, TOML, INI and .env files.
  Tags, attributes and values have the same colors in XML, HTML and SVG. Go
  from a `package.json` to a `docker-compose.yml` without your eyes having
  to adjust.
- **Works with every color scheme.** The colors come from the standard
  groups (`String`, `Number`, `Function`...) that every scheme defines.
  Each color can also be changed, for every format at once or for just one.
- **The details of each format**: YAML anchors, tags and blocks, TOML dates
  and tables, JSON5 keys without quotes, wrong escapes in JSON, `${VARS}` in
  .env files, CDATA and entities in XML, CSS and JavaScript inside HTML...
- **Mistakes stand out**: a comment or a trailing comma in a plain JSON file,
  a wrong escape like `\q`.
- **Brackets and quotes closed**: `(` `[` `{` `"` `'` insert the pair, the
  closing one is stepped over, `<BS>` deletes an empty pair, and `<CR>`
  between `{}` opens an indented line. An apostrophe stays an apostrophe:
  `don't`.
- **Tags closed** in XML, HTML and SVG: `<item>` adds `</item>`, and `</`
  completes the closing tag of the open element. Void elements (`<br>`,
  `<img>`...), `<br/>`, comments, CSS and JavaScript are left alone.
- **File types Vim 8.0 does not know**: JSON with comments (`tsconfig.json`,
  `.eslintrc`...), JSON5, TOML, `.env`, `.editorconfig`.
- **Works with [vim-tuner](https://github.com/Alexiisgrd/vim-tuner)**: the
  options show up in `:Tuner`.
- Works with **every Vim from 8.0.0000 on**. Tested on Vim 8.0.0000 and on
  the latest Vim.
- **Plain ASCII** files: nothing breaks, even on an old terminal.

## Screenshots

The same settings in JSON, YAML and TOML: keys, strings, numbers, booleans,
dates and comments get the same colors (theme: glacier from
[vim-swatch](https://github.com/Alexiisgrd/vim-swatch)).

![the same data in JSON, YAML and TOML](assets/same-data.png)

XML and HTML share their colors, with the CSS and the JavaScript of the page:

![XML and HTML](assets/markup.png)

INI, .env and .properties files:

![INI, .env and .properties](assets/config.png)

With the color schemes that come with Vim (here `desert` and `morning`):

![desert and morning](assets/schemes.png)

On Vim 8.0.0:

![Vim 8.0.0](assets/vim80.png)

## Formats

| File type      | Files                                                        |
| -------------- | ------------------------------------------------------------ |
| `json`         | `*.json`, `*.geojson`, `*.webmanifest`, `.prettierrc`, `composer.lock`, `*.jsonl` |
| `jsonc`        | `*.jsonc`, `tsconfig*.json`, `jsconfig*.json`, `.eslintrc`, `.babelrc`, `devcontainer.json` |
| `json5`        | `*.json5`                                                    |
| `yaml`         | `*.yaml`, `*.yml`                                            |
| `toml`         | `*.toml`, `Cargo.lock`, `Pipfile`, `poetry.lock`, `uv.lock`  |
| `dosini`, `cfg` | `*.ini`, `*.cfg`, `*.conf`...                               |
| `editorconfig` | `.editorconfig`                                              |
| `jproperties`  | `*.properties`                                               |
| `dotenv`       | `.env`, `.env.*`, `*.env`                                    |
| `xml`          | `*.xml`, `*.plist`, `*.xsd`, `*.rss`, `*.atom`, `*.kml`, `*.gpx`... |
| `svg`          | `*.svg`                                                      |
| `html`, `xhtml` | `*.html`, `*.htm`, `*.xhtml`                                |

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

Copy `plugin/`, `autoload/`, `ftdetect/`, `syntax/` and `doc/` into
`~/.vim/` (or `vimfiles\` on Windows), then run `:helptags ~/.vim/doc`.

Your vimrc needs `syntax on` and `filetype plugin indent on` (most vimrc files
have them already).

## Usage

Nothing to do: open a file of one of the formats.

| Key, in insert mode | Action                                                  |
| ------------------- | ------------------------------------------------------- |
| `(` `[` `{`         | insert the pair (not before a word)                     |
| `)` `]` `}`         | step over the closing character                         |
| `"` `'`             | insert the pair, or step over the closing quote         |
| `<BS>`              | in an empty pair, delete both                           |
| `<CR>`              | between `{}` `[]` `()` or `<a></a>`, open a line between them |
| `>`                 | XML/HTML/SVG: close the tag, `<a>` becomes `<a></a>`    |
| `</`                | XML/HTML/SVG: complete the closing tag of the open element |

`:CoolorToggle` turns the closing of brackets, quotes and tags off (or on
again) in the current buffer.

## Configuration

```vim
let g:coolor_syntax = 0          " keep Vim's syntax files, only close pairs and tags
let g:coolor_pairs = 0           " do not close brackets and quotes
let g:coolor_tags = 0            " do not close tags
let g:coolor_detect = 0          " leave the detection of file types to Vim
let g:coolor_skip = ['html']     " file types left entirely to Vim
```

To change a color, for every format or for one (put it before
`colorscheme` in your vimrc):

```vim
augroup my_coolor
  autocmd!
  autocmd ColorScheme * highlight coolorKey ctermfg=178 guifg=#d7af00
  autocmd ColorScheme * highlight link coolorYamlBoolean Keyword
augroup END
```

The list of the groups and everything else is in `:help coolor`.

With [vim-tuner](https://github.com/Alexiisgrd/vim-tuner), the options are
in `:Tuner vim-coolor`, and a change applies to the open buffers at once:

![vim-tuner](assets/tuner.png)

## Running the tests

```sh
test/run.sh                 # with the vim in your PATH
test/run.sh /path/to/vim    # with another Vim, e.g. a Vim 8.0.0000 build
```

The tests check the colors of each format, the detection of the file types,
and the closing of brackets, quotes and tags, typed in insert mode.

## License

MIT, see [LICENSE](LICENSE).
