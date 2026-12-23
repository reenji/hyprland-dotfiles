#!/usr/bin/env bash
# Lists images, GIFs and videos in ~/Pictures/Wallpapers.
. ~/.config/viegphunt/lang.sh
pkill -x rofi
dir="$HOME/Pictures/Wallpapers"
thumbs="$HOME/.cache/wallpaper-thumbs"
mkdir -p "$thumbs"
shopt -s nullglob nocaseglob

name=$(for a in "$dir"/*.{png,jpg,jpeg,webp,gif,mp4,webm,mkv,mov}; do
    base=$(basename "$a") icon="$a"
    case "${a,,}" in
        *.gif | *.mp4 | *.webm | *.mkv | *.mov)
            icon="$thumbs/$base.png"
            [ "$icon" -nt "$a" ] || ffmpeg -v error -y -i "$a" -vf scale=256:-2 -frames:v 1 "$icon" ;;
    esac
    printf '%s\0icon\x1f%s\n' "$base" "$icon"
done | rofi "${rofi_lang[@]}" -dmenu -i -p "$(t "Wallpaper" "Papel de parede")")

[ -n "$name" ] && exec ~/.config/viegphunt/set_wallpaper.sh "$dir/$name"
