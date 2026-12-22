#!/usr/bin/env bash
pkill -x rofi
dir="$HOME/Pictures/Wallpapers"

name=$(for a in "$dir"/*.{png,jpg,jpeg,webp}; do
    [ -f "$a" ] && printf '%s\0icon\x1f%s\n' "$(basename "$a")" "$a"
done | rofi -dmenu -p "Wallpaper")

[ -n "$name" ] && exec ~/.config/viegphunt/set_wallpaper.sh "$dir/$name"
