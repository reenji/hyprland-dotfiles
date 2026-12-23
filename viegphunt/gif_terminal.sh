#!/usr/bin/env bash
# Troca o GIF que o fastfetch mostra ao abrir o terminal.
# Uso: gif_terminal.sh <nome> [velocidade]; sem nome, lista a pasta.
set -uo pipefail
. ~/.config/viegphunt/lang.sh
dir="$HOME/Videos/gif terminal"
logo="$HOME/.config/fastfetch/logo.gif"
mkdir -p "$dir" "$(dirname "$logo")"

mapfile -t files < <(find -L "$dir" -maxdepth 1 -type f -regextype posix-extended \
    -iregex '.*\.(gif|mp4|webm|mkv|mov|png|jpe?g|webp)' -printf '%f\n' | sort)

list() {
    t "Usage: gif-terminal <name> [speed]" "Uso: gif-terminal <nome> [velocidade]"
    t "In $dir:" "Em $dir:"
    if [ ${#files[@]} -gt 0 ]; then
        printf '  %s\n' "${files[@]%.*}"
    else
        t "  (empty: put a GIF, video or image there)" "  (vazia: coloque um GIF, vídeo ou imagem nela)"
    fi
}

# Tanto faz a extensão e maiúscula ou minúscula.
search() {
    local f name
    for f in "${files[@]}"; do
        name="${f%.*}"
        if [[ "${f,,}" == "${1,,}" || "${name,,}" == "${1,,}" ]]; then
            file="$dir/$f"
            return
        fi
    done
    return 1
}

[ $# -gt 0 ] || { list; exit; }

# Nome com espaço funciona sem aspas. Um número no fim é a velocidade,
# a não ser que faça parte do nome.
speed=1
if ! search "$*"; then
    last="${*: -1}"
    if [ $# -gt 1 ] && [[ $last =~ ^[0-9]+([.,][0-9]+)?$ && $last =~ [1-9] ]] && search "${*:1:$#-1}"; then
        speed=${last/,/.}
    else
        t "Not found: $*" "Não achei: $*" >&2
        list >&2
        exit 1
    fi
fi

new="${logo%.gif}.new.gif"
if ! ffmpeg -v error -nostdin -y -i "$file" -t 20 \
    -vf "setpts=PTS/$speed,fps=20,scale=360:360:force_original_aspect_ratio=decrease:flags=lanczos,split[a][b];[a]palettegen=stats_mode=full[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" \
    "$new"; then
    rm -f "$new"
    t "Could not convert $file" "Não deu para converter $file" >&2
    exit 1
fi
mv "$new" "$logo"

[ -z "${KITTY_WINDOW_ID:-}" ] || fastfetch
t "Done: $(basename "$file") at ${speed}x. It shows up in every new terminal." \
    "Pronto: $(basename "$file") em ${speed}x. Aparece em todo terminal novo."
