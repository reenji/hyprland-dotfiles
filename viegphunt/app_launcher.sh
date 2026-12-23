#!/usr/bin/env bash
. ~/.config/viegphunt/lang.sh

pkill -x rofi

# The entries in applications/ (the glass mixer) replace the system ones.
export XDG_DATA_DIRS="$HOME/.config/viegphunt:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"

rofi "${rofi_lang[@]}" -show drun -display-drun "$(t "Open" "Abrir") "
