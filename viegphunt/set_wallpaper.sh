#!/usr/bin/env bash
# Aplica um wallpaper: imagem ou GIF (awww) ou vídeo (mpvpaper).
# Uso: set_wallpaper.sh <arquivo> | --random | --init (restaura o último)
set -uo pipefail
. ~/.config/viegphunt/lang.sh
dir="$HOME/Pictures/Wallpapers"
current="$HOME/.cache/wallpaper-current"
# Fora de ~/.cache/awww: o awww apaga o que não reconhece nessa pasta.
still="$HOME/.cache/wallpaper-lock.png"

random() {
    find "$dir" -maxdepth 1 -type f \
        -regextype posix-extended -iregex '.*\.(png|jpe?g|webp|gif|mp4|webm|mkv|mov)' | shuf -n 1
}

# Logo após o login o monitor pode ainda não estar pronto: tenta por 5 s.
show() {
    for _ in {1..10}; do
        awww img "$1" --transition-type any --transition-duration 2 && return
        sleep 0.5
    done
}

case "${1:-}" in
    --random) file=$(random) ;;
    --init)
        for _ in {1..50}; do awww query &>/dev/null && break; sleep 0.1; done
        file=$(cat "$current" 2>/dev/null)
        [ -f "$file" ] || file=$(random) ;;
    *) file="${1:-}" ;;
esac
[ -f "$file" ] || exit 1
file=$(realpath "$file")

# Quadro parado: fundo da tela de bloqueio e o que aparece até o vídeo abrir.
ffmpeg -v error -y -i "$file" -vf "scale='min(1920,iw)':-2" -frames:v 1 "$still" || exit 1
pkill -x mpvpaper

case "${file,,}" in
    *.mp4 | *.webm | *.mkv | *.mov)
        show "$still"
        if command -v mpvpaper >/dev/null; then
            # Pausa quando está coberto ou há janela em tela cheia.
            setsid -f mpvpaper --auto-pause --auto-mode FULL \
                -o "no-audio loop-file=inf hwdec=auto panscan=1.0" ALL "$file" &>/dev/null
        else
            notify-send -a Wallpaper "$(t "mpvpaper is missing" "Falta o mpvpaper")" \
                "$(t "Run install.sh from the repository" "Rode o install.sh do repositório")"
        fi ;;
    *) show "$file" ;;
esac
echo "$file" > "$current"

# Vidro da barra e do Alt+Tab na cor do wallpaper.
~/.config/viegphunt/glass_colors.py "$file"
