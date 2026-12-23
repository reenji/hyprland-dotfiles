#!/usr/bin/env bash
. ~/.config/viegphunt/lang.sh

pkill -x rofi

cliphist list | rofi "${rofi_lang[@]}" -dmenu -p "$(t "Clipboard" "Copiados")" | cliphist decode | wl-copy
