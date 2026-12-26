" ftdetect/coolor.vim - file types of vim-coolor (see :help coolor-detect)
" The names are the ones of recent Vims, so that Vim 8.0 knows the files of
" today (.ts, .rs, .vue, .tf...). "setfiletype" never replaces what Vim
" found; coolor#detect#fix() replaces only a wrong guess of an old Vim
" (.rs is not a Hercules file, .ts not an XML file). Set g:coolor_detect to
" 0 to keep Vim's own detection.

if !get(g:, 'coolor_detect', 1)
  finish
endif

" ------------------------------------------------------- data and markup
autocmd BufNewFile,BufRead *.jsonc,.eslintrc,.jshintrc,.babelrc,.swcrc,tsconfig*.json,jsconfig*.json,.devcontainer.json,devcontainer.json set filetype=jsonc
autocmd BufNewFile,BufRead *.json5 set filetype=json5
autocmd BufNewFile,BufRead *.tfstate,*.tfstate.backup set filetype=json
autocmd BufNewFile,BufRead *.geojson,*.webmanifest,*.ipynb,*.jsonl,*.ndjson,*.avsc,*.arm,.prettierrc,.stylelintrc,composer.lock,flake.lock setfiletype json
autocmd BufNewFile,BufRead *.toml,Cargo.lock,Pipfile,poetry.lock,uv.lock set filetype=toml
autocmd BufNewFile,BufRead .editorconfig set filetype=editorconfig
autocmd BufNewFile,BufRead .env,.env.*,*.env set filetype=dotenv
autocmd BufNewFile,BufRead *.plist,*.xaml,*.wsdl,*.rss,*.atom,*.opml,*.mathml,*.kml,*.gpx,*.dita,*.ditamap,*.xslfo setfiletype xml
autocmd BufNewFile,BufRead *.csproj,*.fsproj,*.vbproj,*.props,*.targets,*.pom,*.jspx,*.xib,*.storyboard,*.entitlements setfiletype xml
autocmd BufNewFile,BufRead *.docbook setfiletype docbk
autocmd BufNewFile,BufRead *.csv setfiletype csv
autocmd BufNewFile,BufRead *.tsv setfiletype tsv
autocmd BufNewFile,BufRead *.thrift setfiletype thrift
autocmd BufNewFile,BufRead *.unity,*.prefab setfiletype yaml
autocmd BufNewFile,BufRead *.asset call coolor#detect#content('asset')
autocmd BufNewFile,BufRead *.map call coolor#detect#content('map')
autocmd BufNewFile,BufRead *.config call coolor#detect#content('config')
autocmd BufNewFile,BufRead *.lock call coolor#detect#content('lock')
autocmd BufNewFile,BufRead *.migration,*.seed call coolor#detect#content('migration')
autocmd BufNewFile,BufRead *.conf setfiletype conf
autocmd BufNewFile,BufRead *.mdx setfiletype mdx
autocmd BufNewFile,BufRead *.org setfiletype org
autocmd BufNewFile,BufRead *.wiki,*.mediawiki setfiletype mediawiki
autocmd BufNewFile,BufRead *.srt setfiletype srt
autocmd BufNewFile,BufRead *.vtt setfiletype webvtt

" ------------------------------------------------------------ styles, web
autocmd BufNewFile,BufRead *.styl,*.stylus setfiletype stylus
autocmd BufNewFile,BufRead *.pcss,*.postcss,*.sss,*.wxss,*.acss setfiletype css
autocmd BufNewFile,BufRead *.mjs,*.cjs setfiletype javascript
autocmd BufNewFile,BufRead *.ts call coolor#detect#fix('typescript', ['xml'], 'ts')
autocmd BufNewFile,BufRead *.mts,*.cts setfiletype typescript
autocmd BufNewFile,BufRead *.tsx call coolor#detect#fix('typescriptreact', ['xml', 'typescript'])
autocmd BufNewFile,BufRead *.vue setfiletype vue
autocmd BufNewFile,BufRead *.svelte setfiletype svelte
autocmd BufNewFile,BufRead *.astro setfiletype astro

" --------------------------------------------------------------- templates
autocmd BufNewFile,BufRead *.hbs,*.handlebars setfiletype handlebars
autocmd BufNewFile,BufRead *.mustache setfiletype mustache
autocmd BufNewFile,BufRead *.twig setfiletype twig
autocmd BufNewFile,BufRead *.njk,*.j2,*.jinja,*.jinja2 setfiletype jinja
autocmd BufNewFile,BufRead *.ejs setfiletype ejs
autocmd BufNewFile,BufRead *.pug,*.jade setfiletype pug
autocmd BufNewFile,BufRead *.slim setfiletype slim
autocmd BufNewFile,BufRead *.blade.php call coolor#detect#fix('blade', ['php'])
autocmd BufNewFile,BufRead *.smarty setfiletype smarty
autocmd BufNewFile,BufRead *.ftl setfiletype freemarker
autocmd BufNewFile,BufRead *.vm setfiletype velocity
autocmd BufNewFile,BufRead *.razor,*.vbhtml setfiletype razor
autocmd BufNewFile,BufRead *.cshtml call coolor#detect#fix('razor', ['html'])
autocmd BufNewFile,BufRead *.aspx,*.ascx,*.asmx,*.master setfiletype aspx
autocmd BufNewFile,BufRead *.epp setfiletype epuppet

" --------------------------------------------- languages of programming
autocmd BufNewFile,BufRead *.pyi setfiletype python
autocmd BufNewFile,BufRead *.pxi setfiletype pyrex
autocmd BufNewFile,BufRead *.rs call coolor#detect#fix('rust', ['hercules'])
autocmd BufNewFile,BufRead *.zig,*.zon setfiletype zig
autocmd BufNewFile,BufRead *.odin setfiletype odin
autocmd BufNewFile,BufRead *.kt,*.kts setfiletype kotlin
autocmd BufNewFile,BufRead *.sc setfiletype scala
autocmd BufNewFile,BufRead *.gvy,Jenkinsfile,Jenkinsfile.*,*.jenkinsfile,*.jenkins setfiletype groovy
autocmd BufNewFile,BufRead *.edn call coolor#detect#fix('clojure', ['edif'], 'edn')
autocmd BufNewFile,BufRead *.csx setfiletype cs
autocmd BufNewFile,BufRead *.fs call coolor#detect#fix('fsharp', ['forth'], 'fs')
autocmd BufNewFile,BufRead *.fsi,*.fsx setfiletype fsharp
autocmd BufNewFile,BufRead *.sln setfiletype solution
autocmd BufNewFile,BufRead *.fish setfiletype fish
autocmd BufNewFile,BufRead *.ps1,*.psm1,*.psd1 setfiletype ps1
autocmd BufNewFile,BufRead *.ex call coolor#detect#fix('elixir', ['euphoria3'], 'ex')
autocmd BufNewFile,BufRead *.exs,mix.lock setfiletype elixir
autocmd BufNewFile,BufRead *.re,*.rei setfiletype reason
autocmd BufNewFile,BufRead *.res,*.resi setfiletype rescript
autocmd BufNewFile,BufRead *.purs setfiletype purescript
autocmd BufNewFile,BufRead *.idr setfiletype idris2
autocmd BufNewFile,BufRead *.agda setfiletype agda
autocmd BufNewFile,BufRead *.lean setfiletype lean
autocmd BufNewFile,BufRead *.elm setfiletype elm
autocmd BufNewFile,BufRead *.dart setfiletype dart
autocmd BufNewFile,BufRead *.swift setfiletype swift
autocmd BufNewFile,BufRead *.xcconfig setfiletype xcconfig
autocmd BufNewFile,BufRead *.wat,*.wast setfiletype wat

" ---------------------------------------------------- games and shaders
autocmd BufNewFile,BufRead *.gd setfiletype gdscript
autocmd BufNewFile,BufRead *.tscn,*.tres setfiletype gdresource
autocmd BufNewFile,BufRead *.gdshader,*.shader setfiletype gdshader
autocmd BufNewFile,BufRead *.hlsl,*.hlsli,*.compute,*.cginc setfiletype hlsl
autocmd BufNewFile,BufRead *.glsl,*.vert,*.frag,*.geom,*.tesc,*.tese,*.comp setfiletype glsl
autocmd BufNewFile,BufRead *.metal setfiletype metal
autocmd BufNewFile,BufRead *.wgsl setfiletype wgsl

" ------------------------------------------------- infrastructure, devops
autocmd BufNewFile,BufRead *.tf call coolor#detect#fix('terraform', ['tf'], 'tf')
autocmd BufNewFile,BufRead *.tofu setfiletype terraform
autocmd BufNewFile,BufRead *.tfvars,*.tofuvars setfiletype terraform-vars
autocmd BufNewFile,BufRead *.hcl,*.nomad,*.consul,.terraformrc,terraform.rc setfiletype hcl
autocmd BufNewFile,BufRead *.nix setfiletype nix
autocmd BufNewFile,BufRead *.dhall setfiletype dhall
autocmd BufNewFile,BufRead *.bicep,*.bicepparam setfiletype bicep
autocmd BufNewFile,BufRead *.cue setfiletype cue
autocmd BufNewFile,BufRead *.jsonnet,*.libsonnet setfiletype jsonnet
autocmd BufNewFile,BufRead *.rego setfiletype rego
autocmd BufNewFile,BufRead *.sentinel setfiletype sentinel
autocmd BufNewFile,BufRead *.pp call coolor#detect#content('pp')
autocmd BufNewFile,BufRead *.dockerfile,*.containerfile,Containerfile,Containerfile.*,Dockerfile.* setfiletype dockerfile
autocmd BufNewFile,BufRead *.service,*.socket,*.timer,*.mount,*.automount,*.swap,*.slice setfiletype systemd
autocmd BufNewFile,BufRead .gitignore,.dockerignore,.helmignore,.npmignore,.prettierignore,.eslintignore,*/.git/info/exclude setfiletype gitignore
autocmd BufNewFile,BufRead .gitattributes,*/.git/info/attributes setfiletype gitattributes

" ------------------------------------------------------------- databases
autocmd BufNewFile,BufRead *.psql,*.pgsql,*.ddl,*.dml setfiletype sql
autocmd BufNewFile,BufRead *.prisma setfiletype prisma
autocmd BufNewFile,BufRead *.graphql,*.graphqls,*.gql setfiletype graphql
autocmd BufNewFile,BufRead *.cql setfiletype cqlang
autocmd BufNewFile,BufRead *.cypher,*.cyp setfiletype cypher
autocmd BufNewFile,BufRead *.dbml setfiletype dbml

" ------------------------------------------------------ build, the rest
autocmd BufNewFile,BufRead *.make setfiletype make
autocmd BufNewFile,BufRead *.bazel,*.bzl,BUILD,WORKSPACE,*.buck,BUCK setfiletype bzl
autocmd BufNewFile,BufRead *.build if expand('<afile>:t') !=? 'meson.build' | setfiletype bzl | endif
autocmd BufNewFile,BufRead meson.build,meson_options.txt,meson.options,*.meson setfiletype meson
autocmd BufNewFile,BufRead *.sbt setfiletype sbt
autocmd BufNewFile,BufRead go.mod,go.work call coolor#detect#fix('gomod', ['modsim3', 'lprolog', 'modula2'])
autocmd BufNewFile,BufRead go.sum,go.work.sum call coolor#detect#fix('gosum', ['hercules'])
autocmd BufNewFile,BufRead *.[1-9] call coolor#detect#content('nroff')
autocmd BufNewFile,BufRead *.vimspec setfiletype vim
autocmd BufNewFile,BufRead *.log,*_log,*.log.[0-9] setfiletype log
autocmd BufNewFile,BufRead *.http,*.rest setfiletype http
