# vim-coolor

[English](README.md) | Français

**Les thèmes de couleurs les plus connus** (Tokyo Night, Catppuccin, Gruvbox,
Dracula, Nord...) et **30 thèmes originaux**, avec un aperçu immédiat et un
éditeur pour faire les vôtres, et **une même coloration** pour les fichiers de
données, de balisage et de code. Pour tous les Vim depuis 8.0.

![choisir un thème](assets/themes.gif)

- **Les thèmes que tout le monde connaît, en premier dans la liste** : Tokyo
  Night, Catppuccin, Gruvbox, Dracula, Nord, One Dark, Monokai, Solarized, Rose
  Pine, Kanagawa et Everforest, 18 thèmes avec leurs variantes sombres et
  claires, dans leurs propres couleurs.
- **30 thèmes originaux, faits pour lire du code** : 20 sombres et 10 clairs.
  Le texte a un contraste de 7:1 ou plus, les couleurs de syntaxe 4.5:1 ou
  plus, et les sept couleurs de syntaxe ont la même clarté et diffèrent par
  leur teinte : aucune ne crie. Lancez `:Coolor`, parcourez la liste, et votre
  code prend les couleurs du thème sous le curseur.
- **Vos propres thèmes** : copiez n'importe quel thème et changez ses 17
  couleurs ou n'importe quel groupe de coloration, avec un aperçu immédiat. Vos
  thèmes sont de simples fichiers dans `~/.vim/coolor/`.
- **Les mêmes couleurs dans tous les formats de données.** Une clé, un texte,
  un nombre ou un commentaire a la même couleur dans les fichiers JSON, YAML,
  TOML, INI, .properties et .env ; les balises, les attributs et les valeurs
  ont les mêmes couleurs en XML, HTML et SVG.
- **Les mêmes couleurs dans tous les langages de balisage.** Un titre, du gras,
  un lien ou un bloc de code se ressemblent en Markdown, MDX, reStructuredText,
  AsciiDoc, LaTeX, Org et MediaWiki.
- **Plus de cent extensions d'aujourd'hui** : Rust, TypeScript, Kotlin, Swift,
  Vue, Svelte, Terraform, Nix, GraphQL, Prisma, CSV, journaux... Vim 8.0 n'en
  connaît aucune. Là où Vim a un fichier de syntaxe, il est utilisé ; là où il
  n'en a pas, vim-coolor colore lui-même le langage. Les fichiers reçoivent le
  bon type (`.rs` est du Rust, pas de l'Hercules ; `.ts` est du TypeScript, pas
  du XML).
- **Marche avec tous les thèmes** : les couleurs des fichiers viennent des
  groupes standard (`String`, `Number`, `Function`...).
- **Marche avec [vim-tuner](https://github.com/Alexiisgrd/vim-tuner)** : le
  thème et les options sont dans `:Tuner`.
- Marche avec **tous les Vim depuis 8.0.0000**, dans l'interface graphique et
  dans les terminaux 24 bits, 256, 16 et 8 couleurs. Testé sur Vim 8.0.0000 et
  sur le dernier Vim.
- Fichiers et interface en **ASCII simple** : rien ne casse, même sur un vieux
  terminal.

## Les thèmes

Les thèmes connus, en premier dans `:Coolor` :

![thèmes connus](assets/gallery-classics.png)

Les originaux de vim-coolor, sombres :

![thèmes sombres](assets/gallery-dark.png)

Clairs :

![thèmes clairs](assets/gallery-light.png)

| Choisir un thème : `:Coolor` | Filtrer : les thèmes clairs |
| --- | --- |
| ![menu](assets/picker.png) | ![filtre](assets/filter.png) |

| Modifier les couleurs d'une copie | Modifier les groupes |
| --- | --- |
| ![éditeur](assets/editor.png) | ![groupes](assets/groups.png) |

| Votre thème, un simple fichier | Ce qui arrive dans le vimrc |
| --- | --- |
| ![fichier du thème](assets/theme-file.png) | ![vimrc](assets/vimrc.png) |

| Dans vim-tuner | Vim 8.0.0000, 256 couleurs |
| --- | --- |
| ![tuner](assets/tuner-themes.png) | ![vim 8.0](assets/themes-vim80.png) |

## Les fichiers

Chaque genre de fichier a son propre style : les clés de JSON en jaune, de YAML
en rouge, de TOML en brun, un état Terraform en violet, les mots-clés de C en
bleu, de Python en or, les `<% %>` d'ERB en rouge sombre... Ce sont les
couleurs que les éditeurs donnent à chaque genre de fichier (les icônes,
environ 700 extensions et noms de fichiers, puis les couleurs des langages sur
GitHub), adaptées au thème : seule la teinte est gardée, le texte reste donc
facile à lire. Deux types de fichiers ne se ressemblent jamais, même JSON et
JavaScript, que les éditeurs montrent dans le même jaune. Les textes, les
nombres et les commentaires gardent les couleurs du thème.

![chaque genre de fichier dans sa couleur](assets/accents.png)

Les mêmes fichiers avec Gruvbox dans un terminal de 256 couleurs :

![les mêmes fichiers avec gruvbox-dark](assets/accents-256.png)

Les mêmes réglages en JSON, YAML et TOML : textes, nombres, booléens, dates et
commentaires dans les mêmes couleurs, les clés dans la couleur de chaque
format.

![les mêmes données en JSON, YAML et TOML](assets/same-data.png)

Markdown, reStructuredText et Org : titres, gras, italique, code, liens et
listes dans les mêmes couleurs.

![Markdown, rst et Org](assets/markup-languages.png)

Rust et TypeScript sur Vim 8.0.0, qui n'a pas de fichier de syntaxe pour eux :

![Rust et TypeScript sur Vim 8.0](assets/languages-vim80.png)

Les modèles : du HTML avec le code de `{{ }}` et `{% %}` (Vue et Jinja, sur Vim
8.0.0) :

![Vue et Jinja](assets/templates.png)

CSV avec une couleur par colonne, Terraform, et des journaux :

![CSV, Terraform et journaux](assets/formats.png)

XML et HTML partagent leurs couleurs, avec le CSS et le JavaScript de la page :

![XML et HTML](assets/markup.png)

Des fichiers INI, .env et .properties :

![INI, .env et .properties](assets/config.png)

Avec les thèmes fournis avec Vim (ici `desert` et `morning`) :

![desert et morning](assets/schemes.png)

## Langages

| Famille | Types de fichiers |
| --- | --- |
| Données | `json` `jsonc` `json5` `jsonl` `yaml` `toml` `dosini` `cfg` `editorconfig` `jproperties` `dotenv` `xml` `xsd` `xslt` `svg` `html` `xhtml` |
| Balisage | `markdown` `mdx` `rst` `asciidoc` `tex` `org` `mediawiki` |
| Web, mobile | `typescript` (`.ts` `.mts` `.cts`) `typescriptreact` (`.tsx`) `dart` `swift` `kotlin` `stylus` |
| Systèmes | `rust` `zig` `odin` `wat` |
| Fonctionnels | `elm` `purescript` `idris2` `agda` `lean` `fsharp` `rescript` `reason` `elixir` |
| Modèles | `vue` `svelte` `astro` `handlebars` `mustache` `twig` `jinja` `ejs` `blade` `razor` `aspx` `velocity` `freemarker` `epuppet` `pug` `slim` |
| Infrastructure | `terraform` `hcl` `nix` `dhall` `bicep` `cue` `jsonnet` `rego` `sentinel` `puppet` `meson` `sbt` |
| Bases de données | `graphql` `prisma` `cypher` `cqlang` `dbml` |
| Jeux, shaders | `gdscript` `gdshader` `gdresource` `glsl` `hlsl` `metal` `wgsl` |
| Shells | `fish` `ps1` |
| Autres | `csv` `tsv` `log` `http` `gitignore` `gitattributes` `gomod` `gosum` `srt` `webvtt` `xcconfig` `solution` `thrift` |

Les extensions, et les fichiers dont le type est choisi d'après leur contenu
(`.lock`, `.config`, `.map`...), sont listés dans `:help coolor-detect@fr`. Les
fichiers binaires (`.jar`, `.class`, `.wasm`, `.sqlite`...) sont laissés
tranquilles.

## Installation

Le dépôt suit l'organisation habituelle des plugins : toutes les méthodes
conviennent.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-coolor.git
```

Lancez ensuite `:Helptags` une fois pour créer les index de l'aide.

### Paquets natifs de Vim 8

Aucun gestionnaire de plugins n'est nécessaire (voir `:help packages`) :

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

### À la main

Copiez `plugin/`, `autoload/`, `colors/`, `ftdetect/`, `syntax/` et `doc/` dans
`~/.vim/` (ou `vimfiles\` sous Windows), puis lancez `:helptags ~/.vim/doc`.

Votre vimrc a besoin de `syntax on` et de `filetype plugin indent on` (la
plupart les ont déjà).

## Utilisation

Ouvrez un fichier : il est coloré.

| Commande | Action |
| --- | --- |
| `:Coolor` | ouvrir le menu des thèmes, avec un aperçu immédiat |
| `:Coolor glacier` | utiliser un thème pour le type du fichier courant (`<Tab>` complète les noms) |
| `:Coolor! glacier` | en faire le thème par défaut, pour tous les fichiers |
| `:CoolorEdit` | modifier une copie du thème utilisé |

Par défaut, tous les fichiers utilisent le thème par défaut avec le style de
leur genre. Un thème choisi dans un fichier ne vaut que pour son type :
choisissez Catppuccin dans un fichier JSON, et les fichiers JSON utilisent
Catppuccin avec ses propres couleurs pendant que les autres gardent le thème
par défaut. Les couleurs valent pour tout l'écran : le thème change donc quand
vous entrez dans une fenêtre d'un autre type de fichier.

Les thèmes que vous choisissez sont enregistrés dans un petit bloc de votre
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
| `j` `k` | bouger, et voir le thème |
| `/` | filtrer : un nom, `dark`, `light`, `classic`, `mine` |
| `<CR>` | utiliser le thème pour ce type de fichier et l'enregistrer dans le vimrc |
| `A` | utiliser le thème pour tous les fichiers (le thème par défaut) |
| `R` | ce type de fichier reprend les couleurs par défaut |
| `e` | modifier une copie du thème |
| `i` `t` | commentaires en italique, fond transparent |
| `q` | fermer et remettre les couleurs d'avant |

## Configuration

```vim
let g:coolor_italic = 0          " pas de commentaires en italique
let g:coolor_transparent = 1     " laisser voir le fond du terminal
let g:coolor_accents = 0         " les mêmes couleurs pour tous les genres
let g:coolor_syntax = 0          " garder les fichiers de syntaxe de Vim
let g:coolor_detect = 0          " laisser à Vim la détection des types
let g:coolor_skip = ['html']     " types de fichiers laissés à Vim
let g:coolor_fenced = ['python', 'sh']  " blocs de code de Markdown en couleurs
```

Pour changer une couleur des fichiers, dans tous les formats ou dans un seul (à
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

## Parenthèses et balises

vim-coolor fermait aussi les parenthèses, les guillemets et les balises pendant
la saisie. C'est maintenant un plugin à part,
[vim-pair-pressure](https://github.com/Alexiisgrd/vim-pair-pressure) : vos
réglages `g:coolor_pairs` et `g:coolor_tags` marchent toujours avec lui.

## Venir de vim-swatch

Les thèmes étaient d'abord un plugin à part, vim-swatch, qui fait maintenant
partie de vim-coolor : `:Swatch` est `:Coolor`, `colorscheme swatch` est
`colorscheme coolor`, et les options `g:swatch_*` marchent toujours. Le premier
thème choisi avec `:Coolor` remplace le bloc vimrc de vim-swatch. Déplacez vos
propres thèmes de `~/.vim/swatch/` dans `~/.vim/coolor/` (et écrivez-y
`coolor#theme#define(`), puis enlevez vim-swatch. Voir `:help
coolor-swatch@fr`.

## Lancer les tests

```sh
test/run.sh                 # avec le vim de votre PATH
test/run.sh /path/to/vim    # avec un autre Vim, par exemple un Vim 8.0.0000
```

Les tests vérifient les thèmes (lisibilité de chaque thème, menu, éditeur, bloc
du vimrc), les couleurs de chaque format et langage, et la détection des types
de fichiers.

## Licence

MIT, voir [LICENSE](LICENSE).

Les thèmes connus utilisent les couleurs de leurs projets, tous sous licence
MIT : [Tokyo Night](https://github.com/folke/tokyonight.nvim),
[Catppuccin](https://github.com/catppuccin/catppuccin),
[Gruvbox](https://github.com/morhetz/gruvbox),
[Dracula](https://github.com/dracula/vim),
[Nord](https://github.com/nordtheme/vim), [One
Dark](https://github.com/joshdick/onedark.vim), [Monokai](https://monokai.nl)
(Wimer Hazenberg), [Solarized](https://github.com/altercation/solarized) (Ethan
Schoonover), [Rose Pine](https://github.com/rose-pine/neovim),
[Kanagawa](https://github.com/rebelot/kanagawa.nvim) et
[Everforest](https://github.com/sainnhe/everforest). Merci à leurs auteurs.

Les couleurs de chaque genre de fichier viennent des icônes de
[nvim-web-devicons](https://github.com/nvim-tree/nvim-web-devicons) (licence
MIT, nvim-tree) et des couleurs des langages de [GitHub
Linguist](https://github.com/github-linguist/linguist) (licence MIT, GitHub).
