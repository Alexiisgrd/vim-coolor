# vim-coolor

[English](README.md) | Francais

**Les themes de couleurs les plus connus** (Tokyo Night, Catppuccin, Gruvbox,
Dracula, Nord...) et **30 themes originaux**, avec un apercu immediat et un
editeur pour faire les votres, et **une meme coloration** pour les fichiers de
donnees, de balisage et de code. Pour tous les Vim depuis 8.0.

![choisir un theme](assets/themes.gif)

- **Les themes que tout le monde connait, en premier dans la liste** : Tokyo
  Night, Catppuccin, Gruvbox, Dracula, Nord, One Dark, Monokai, Solarized, Rose
  Pine, Kanagawa et Everforest, 18 themes avec leurs variantes sombres et
  claires, dans leurs propres couleurs.
- **30 themes originaux, faits pour lire du code** : 20 sombres et 10 clairs.
  Le texte a un contraste de 7:1 ou plus, les couleurs de syntaxe 4.5:1 ou
  plus, et les sept couleurs de syntaxe ont la meme clarte et different par
  leur teinte : aucune ne crie. Lancez `:Coolor`, parcourez la liste, et votre
  code prend les couleurs du theme sous le curseur.
- **Vos propres themes** : copiez n'importe quel theme et changez ses 17
  couleurs ou n'importe quel groupe de coloration, avec un apercu immediat. Vos
  themes sont de simples fichiers dans `~/.vim/coolor/`.
- **Les memes couleurs dans tous les formats de donnees.** Une cle, un texte,
  un nombre ou un commentaire a la meme couleur dans les fichiers JSON, YAML,
  TOML, INI, .properties et .env ; les balises, les attributs et les valeurs
  ont les memes couleurs en XML, HTML et SVG.
- **Les memes couleurs dans tous les langages de balisage.** Un titre, du gras,
  un lien ou un bloc de code se ressemblent en Markdown, MDX, reStructuredText,
  AsciiDoc, LaTeX, Org et MediaWiki.
- **Plus de cent extensions d'aujourd'hui** : Rust, TypeScript, Kotlin, Swift,
  Vue, Svelte, Terraform, Nix, GraphQL, Prisma, CSV, journaux... Vim 8.0 n'en
  connait aucune. La ou Vim a un fichier de syntaxe, il est utilise ; la ou il
  n'en a pas, vim-coolor colore lui-meme le langage. Les fichiers recoivent le
  bon type (`.rs` est du Rust, pas de l'Hercules ; `.ts` est du TypeScript, pas
  du XML).
- **Marche avec tous les themes** : les couleurs des fichiers viennent des
  groupes standard (`String`, `Number`, `Function`...).
- **Marche avec [vim-tuner](https://github.com/Alexiisgrd/vim-tuner)** : le
  theme et les options sont dans `:Tuner`.
- Marche avec **tous les Vim depuis 8.0.0000**, dans l'interface graphique et
  dans les terminaux 24 bits, 256, 16 et 8 couleurs. Teste sur Vim 8.0.0000 et
  sur le dernier Vim.
- Fichiers et interface en **ASCII simple** : rien ne casse, meme sur un vieux
  terminal.

## Les themes

Les themes connus, en premier dans `:Coolor` :

![themes connus](assets/gallery-classics.png)

Les originaux de vim-coolor, sombres :

![themes sombres](assets/gallery-dark.png)

Clairs :

![themes clairs](assets/gallery-light.png)

| Choisir un theme : `:Coolor` | Filtrer : les themes clairs |
| --- | --- |
| ![menu](assets/picker.png) | ![filtre](assets/filter.png) |

| Modifier les couleurs d'une copie | Modifier les groupes |
| --- | --- |
| ![editeur](assets/editor.png) | ![groupes](assets/groups.png) |

| Votre theme, un simple fichier | Ce qui arrive dans le vimrc |
| --- | --- |
| ![fichier du theme](assets/theme-file.png) | ![vimrc](assets/vimrc.png) |

| Dans vim-tuner | Vim 8.0.0000, 256 couleurs |
| --- | --- |
| ![tuner](assets/tuner-themes.png) | ![vim 8.0](assets/themes-vim80.png) |

## Les fichiers

Chaque genre de fichier a son propre style : les cles de JSON en jaune, de YAML
en rouge, de TOML en brun, un etat Terraform en violet, les mots-cles de C en
bleu, de Python en or, les `<% %>` d'ERB en rouge sombre... Ce sont les
couleurs que les editeurs donnent a chaque genre de fichier (les icones,
environ 700 extensions et noms de fichiers, puis les couleurs des langages sur
GitHub), adaptees au theme : seule la teinte est gardee, le texte reste donc
facile a lire. Deux types de fichiers ne se ressemblent jamais, meme JSON et
JavaScript, que les editeurs montrent dans le meme jaune. Les textes, les
nombres et les commentaires gardent les couleurs du theme.

![chaque genre de fichier dans sa couleur](assets/accents.png)

Les memes fichiers avec Gruvbox dans un terminal de 256 couleurs :

![les memes fichiers avec gruvbox-dark](assets/accents-256.png)

Les memes reglages en JSON, YAML et TOML : textes, nombres, booleens, dates et
commentaires dans les memes couleurs, les cles dans la couleur de chaque
format.

![les memes donnees en JSON, YAML et TOML](assets/same-data.png)

Markdown, reStructuredText et Org : titres, gras, italique, code, liens et
listes dans les memes couleurs.

![Markdown, rst et Org](assets/markup-languages.png)

Rust et TypeScript sur Vim 8.0.0, qui n'a pas de fichier de syntaxe pour eux :

![Rust et TypeScript sur Vim 8.0](assets/languages-vim80.png)

Les modeles : du HTML avec le code de `{{ }}` et `{% %}` (Vue et Jinja, sur Vim
8.0.0) :

![Vue et Jinja](assets/templates.png)

CSV avec une couleur par colonne, Terraform, et des journaux :

![CSV, Terraform et journaux](assets/formats.png)

XML et HTML partagent leurs couleurs, avec le CSS et le JavaScript de la page :

![XML et HTML](assets/markup.png)

Des fichiers INI, .env et .properties :

![INI, .env et .properties](assets/config.png)

Avec les themes fournis avec Vim (ici `desert` et `morning`) :

![desert et morning](assets/schemes.png)

## Langages

| Famille | Types de fichiers |
| --- | --- |
| Donnees | `json` `jsonc` `json5` `jsonl` `yaml` `toml` `dosini` `cfg` `editorconfig` `jproperties` `dotenv` `xml` `xsd` `xslt` `svg` `html` `xhtml` |
| Balisage | `markdown` `mdx` `rst` `asciidoc` `tex` `org` `mediawiki` |
| Web, mobile | `typescript` (`.ts` `.mts` `.cts`) `typescriptreact` (`.tsx`) `dart` `swift` `kotlin` `stylus` |
| Systemes | `rust` `zig` `odin` `wat` |
| Fonctionnels | `elm` `purescript` `idris2` `agda` `lean` `fsharp` `rescript` `reason` `elixir` |
| Modeles | `vue` `svelte` `astro` `handlebars` `mustache` `twig` `jinja` `ejs` `blade` `razor` `aspx` `velocity` `freemarker` `epuppet` `pug` `slim` |
| Infrastructure | `terraform` `hcl` `nix` `dhall` `bicep` `cue` `jsonnet` `rego` `sentinel` `puppet` `meson` `sbt` |
| Bases de donnees | `graphql` `prisma` `cypher` `cqlang` `dbml` |
| Jeux, shaders | `gdscript` `gdshader` `gdresource` `glsl` `hlsl` `metal` `wgsl` |
| Shells | `fish` `ps1` |
| Autres | `csv` `tsv` `log` `http` `gitignore` `gitattributes` `gomod` `gosum` `srt` `webvtt` `xcconfig` `solution` `thrift` |

Les extensions, et les fichiers dont le type est choisi d'apres leur contenu
(`.lock`, `.config`, `.map`...), sont listes dans `:help coolor-detect@fr`. Les
fichiers binaires (`.jar`, `.class`, `.wasm`, `.sqlite`...) sont laisses
tranquilles.

## Installation

Le depot suit l'organisation habituelle des plugins : toutes les methodes
conviennent.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-coolor.git
```

Lancez ensuite `:Helptags` une fois pour creer les index de l'aide.

### Paquets natifs de Vim 8

Aucun gestionnaire de plugins n'est necessaire (voir `:help packages`) :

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

Puis `:PlugInstall`.

### [Vundle](https://github.com/VundleVim/Vundle.vim)

```vim
Plugin 'Alexiisgrd/vim-coolor'
```

Puis `:PluginInstall`.

### [minpac](https://github.com/k-takata/minpac)

```vim
call minpac#add('Alexiisgrd/vim-coolor')
```

Puis `:call minpac#update()`.

### [dein.vim](https://github.com/Shougo/dein.vim)

```vim
call dein#add('Alexiisgrd/vim-coolor')
```

Puis `:call dein#install()`.

### A la main

Copiez `plugin/`, `autoload/`, `colors/`, `ftdetect/`, `syntax/` et `doc/` dans
`~/.vim/` (ou `vimfiles\` sous Windows), puis lancez `:helptags ~/.vim/doc`.

Votre vimrc a besoin de `syntax on` et de `filetype plugin indent on` (la
plupart les ont deja).

## Utilisation

Ouvrez un fichier : il est colore.

| Commande | Action |
| --- | --- |
| `:Coolor` | ouvrir le menu des themes, avec un apercu immediat |
| `:Coolor glacier` | utiliser un theme pour le type du fichier courant (`<Tab>` complete les noms) |
| `:Coolor! glacier` | en faire le theme par defaut, pour tous les fichiers |
| `:CoolorEdit` | modifier une copie du theme utilise |

Par defaut, tous les fichiers utilisent le theme par defaut avec le style de
leur genre. Un theme choisi dans un fichier ne vaut que pour son type :
choisissez Catppuccin dans un fichier JSON, et les fichiers JSON utilisent
Catppuccin avec ses propres couleurs pendant que les autres gardent le theme
par defaut. Les couleurs valent pour tout l'ecran : le theme change donc quand
vous entrez dans une fenetre d'un autre type de fichier.

Les themes que vous choisissez sont enregistres dans un petit bloc de votre
vimrc :

```vim
" >>> coolor >>> theme chosen with :Coolor (vim-coolor)
let g:coolor_theme = 'glacier'
let g:coolor_themes = {'json': 'catppuccin-mocha'}
silent! colorscheme coolor
" <<< coolor <<<
```

| Touche, dans le menu | Action |
| --- | --- |
| `j` `k` | bouger, et voir le theme |
| `/` | filtrer : un nom, `dark`, `light`, `classic`, `mine` |
| `<CR>` | utiliser le theme pour ce type de fichier et l'enregistrer dans le vimrc |
| `A` | utiliser le theme pour tous les fichiers (le theme par defaut) |
| `R` | ce type de fichier reprend les couleurs par defaut |
| `e` | modifier une copie du theme |
| `i` `t` | commentaires en italique, fond transparent |
| `q` | fermer et remettre les couleurs d'avant |

## Configuration

```vim
let g:coolor_italic = 0          " pas de commentaires en italique
let g:coolor_transparent = 1     " laisser voir le fond du terminal
let g:coolor_accents = 0         " les memes couleurs pour tous les genres
let g:coolor_syntax = 0          " garder les fichiers de syntaxe de Vim
let g:coolor_detect = 0          " laisser a Vim la detection des types
let g:coolor_skip = ['html']     " types de fichiers laisses a Vim
let g:coolor_fenced = ['python', 'sh']  " blocs de code de Markdown en couleurs
```

Pour changer une couleur des fichiers, dans tous les formats ou dans un seul (a
mettre avant `colorscheme` dans votre vimrc) :

```vim
augroup my_coolor
  autocmd!
  autocmd ColorScheme * highlight coolorKey ctermfg=178 guifg=#d7af00
  autocmd ColorScheme * highlight link coolorYamlBoolean Keyword
augroup END
```

Tout le reste est dans `:help coolor@fr`.

Avec [vim-tuner](https://github.com/Alexiisgrd/vim-tuner), les options sont
dans `:Tuner vim-coolor`, et un changement s'applique tout de suite :

![vim-tuner](assets/tuner.png)

## Parentheses et balises

vim-coolor fermait aussi les parentheses, les guillemets et les balises pendant
la saisie. C'est maintenant un plugin a part,
[vim-pair-pressure](https://github.com/Alexiisgrd/vim-pair-pressure) : vos
reglages `g:coolor_pairs` et `g:coolor_tags` marchent toujours avec lui.

## Venir de vim-swatch

Les themes etaient d'abord un plugin a part, vim-swatch, qui fait maintenant
partie de vim-coolor : `:Swatch` est `:Coolor`, `colorscheme swatch` est
`colorscheme coolor`, et les options `g:swatch_*` marchent toujours. Le premier
theme choisi avec `:Coolor` remplace le bloc vimrc de vim-swatch. Deplacez vos
propres themes de `~/.vim/swatch/` dans `~/.vim/coolor/` (et ecrivez-y
`coolor#theme#define(`), puis enlevez vim-swatch. Voir `:help
coolor-swatch@fr`.

## Lancer les tests

```sh
test/run.sh                 # avec le vim de votre PATH
test/run.sh /path/to/vim    # avec un autre Vim, par exemple un Vim 8.0.0000
```

Les tests verifient les themes (lisibilite de chaque theme, menu, editeur, bloc
du vimrc), les couleurs de chaque format et langage, et la detection des types
de fichiers.

## Licence

MIT, voir [LICENSE](LICENSE).

Les themes connus utilisent les couleurs de leurs projets, tous sous licence
MIT : [Tokyo Night](https://github.com/folke/tokyonight.nvim),
[Catppuccin](https://github.com/catppuccin/catppuccin),
[Gruvbox](https://github.com/morhetz/gruvbox),
[Dracula](https://github.com/dracula/vim),
[Nord](https://github.com/nordtheme/vim), [One
Dark](https://github.com/joshdick/onedark.vim), [Monokai](https://monokai.nl)
(Wimer Hazenberg), [Solarized](https://github.com/altercation/solarized) (Ethan
Schoonover), [Rose Pine](https://github.com/rose-pine/neovim),
[Kanagawa](https://github.com/rebelot/kanagawa.nvim) et
[Everforest](https://github.com/sainnhe/everforest). Merci a leurs auteurs.

Les couleurs de chaque genre de fichier viennent des icones de
[nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) (licence
MIT, nvim-tree) et des couleurs des langages de [GitHub
Linguist](https://github.com/github-linguist/linguist) (licence MIT, GitHub).
