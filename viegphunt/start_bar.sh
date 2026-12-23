#!/usr/bin/env bash
# Abre a barra no idioma escolhido. Ela importa estes dois arquivos do cache.
. ~/.config/viegphunt/lang.sh
mkdir -p ~/.cache
ln -sfn ~/.config/waybar/"lang-$ui_lang.json" ~/.cache/waybar-lang.json
touch ~/.cache/glass.css
exec waybar
