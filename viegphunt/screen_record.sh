#!/usr/bin/env bash
# Liga e desliga a gravação do monitor em foco, com o áudio do sistema.
set -uo pipefail
dir="$HOME/Videos/Recordings"
state="$XDG_RUNTIME_DIR/screen-record"

if [ -f "$state" ] && read -r pid file < "$state" && [ "$(ps -o comm= -p "$pid")" = "gpu-screen-reco" ]; then
    kill -INT "$pid" # SIGINT encerra salvando o arquivo
    rm -f "$state"
    notify-send -a "Gravação" "Gravação salva" "$file"
    exit
fi

mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4"
monitor=$(hyprctl monitors -j | jq -r '.[] | select(.focused).name')
gpu-screen-recorder -w "$monitor" -f 60 -a default_output -o "$file" 2> "$XDG_RUNTIME_DIR/screen-record.log" &
pid=$!
sleep 1
if kill -0 "$pid" 2>/dev/null; then
    echo "$pid $file" > "$state"
    disown
    notify-send -a "Gravação" -t 2000 "Gravando a tela" "Super + Shift + R para parar"
else
    notify-send -a "Gravação" -u critical "A gravação falhou" "$(tail -n 2 "$XDG_RUNTIME_DIR/screen-record.log")"
fi
