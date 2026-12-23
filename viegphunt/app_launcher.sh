#!/usr/bin/env bash
. ~/.config/viegphunt/lang.sh

pkill -x rofi

# Os atalhos de applications/ (o mixer de vidro) valem no lugar dos do sistema.
export XDG_DATA_DIRS="$HOME/.config/viegphunt:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"

rofi "${rofi_lang[@]}" -show drun -display-drun "$(t "Open" "Abrir") "
