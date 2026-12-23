#!/bin/sh
# Vidro do terminal na cor do wallpaper; o kitty/kitty.conf inclui o que isto imprime.
sed -nE 's/@define-color glass_tint (#\w{6});/background \1\ncursor_text_color \1\nselection_foreground \1/p; s/@define-color glass_accent (#\w{6});/cursor \1\nselection_background \1/p' \
    ~/.cache/glass.css 2>/dev/null
