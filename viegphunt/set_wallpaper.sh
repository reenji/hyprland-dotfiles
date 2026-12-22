#!/usr/bin/env bash
# Aplica um wallpaper e guarda uma cópia para a tela de bloqueio.
# Uso: set_wallpaper.sh <imagem> | --random | --init (só se não houver nenhum)
set -euo pipefail
dir="$HOME/Pictures/Wallpapers"
# Fora de ~/.cache/awww: o awww apaga o que não reconhece nessa pasta.
lock="$HOME/.cache/wallpaper-lock.png"

random() { find "$dir" -maxdepth 1 -type f ! -iname '*.md' | shuf -n 1; }

case "${1:-}" in
    --random) image=$(random) ;;
    --init)
        for _ in {1..50}; do awww query &>/dev/null && break; sleep 0.1; done
        [ -f "$lock" ] && exit 0
        image=$(random) ;;
    *) image="${1:-}" ;;
esac
[ -f "$image" ] || exit 0

# Logo após o login o monitor pode ainda não estar pronto: tenta por 5 s.
for _ in {1..10}; do
    awww img "$image" --transition-type any --transition-duration 2 && break
    sleep 0.5
done
ffmpeg -v error -y -i "$image" -vf "scale='min(1920,iw)':-2" -frames:v 1 "$lock"
