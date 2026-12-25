" ftdetect/coolor.vim - file types Vim 8.0 does not know (vim-coolor)
" The names are the ones of recent Vims. Set g:coolor_detect to 0 to keep
" Vim's own detection.

if !get(g:, 'coolor_detect', 1)
  finish
endif

autocmd BufNewFile,BufRead *.jsonc,.eslintrc,.jshintrc,.babelrc,.swcrc,tsconfig*.json,jsconfig*.json,.devcontainer.json,devcontainer.json set filetype=jsonc
autocmd BufNewFile,BufRead *.json5 set filetype=json5
autocmd BufNewFile,BufRead *.geojson,*.webmanifest,.prettierrc,.stylelintrc,composer.lock,*.jsonl setfiletype json
autocmd BufNewFile,BufRead *.toml,Cargo.lock,Pipfile,poetry.lock,uv.lock set filetype=toml
autocmd BufNewFile,BufRead .editorconfig set filetype=editorconfig
autocmd BufNewFile,BufRead .env,.env.*,*.env set filetype=dotenv
autocmd BufNewFile,BufRead *.plist,*.xaml,*.xsd,*.wsdl,*.rss,*.atom,*.kml,*.gpx setfiletype xml
