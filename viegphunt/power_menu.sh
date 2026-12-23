#!/usr/bin/env bash
# Menu de sair, desligar etc. O wlogout só aceita margens, então o painel é
# centralizado a partir do tamanho do monitor em foco.
. ~/.config/viegphunt/lang.sh
pkill -x wlogout && exit # já aberto: fecha

width=640 height=140
read -r w h < <(hyprctl monitors -j | jq -r '.[] | select(.focused)
    | (if .transform % 2 == 1 then [.height, .width] else [.width, .height] end) as $s
    | "\($s[0] / .scale | floor) \($s[1] / .scale | floor)"')
x=$(((w - width) / 2)) y=$(((h - height) / 2))
((x > 0)) || x=0
((y > 0)) || y=0

touch ~/.cache/glass.css
exec wlogout -n -b 5 -c 6 -L $x -R $x -T $y -B $y -l ~/.config/wlogout/"layout-$ui_lang"
