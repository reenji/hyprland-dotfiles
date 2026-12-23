#!/usr/bin/env bash
# Opens pavucontrol with the glass theme (themes/Vidro/gtk-4.0/gtk-dark.css).
mkdir -p ~/.cache
touch ~/.cache/glass.css
export GTK_THEME=Vidro:dark
export XDG_DATA_DIRS="$HOME/.config/viegphunt:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
exec pavucontrol
