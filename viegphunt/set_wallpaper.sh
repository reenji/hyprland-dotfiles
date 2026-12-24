#!/usr/bin/env bash
# Sets a wallpaper: image or GIF (awww) or video (mpvpaper).
# Usage: set_wallpaper.sh <file> | --random | --init (restores the last one)
set -uo pipefail
. ~/.config/viegphunt/lang.sh
dir="$HOME/Pictures/Wallpapers"
current="$HOME/.cache/wallpaper-current"
# Outside ~/.cache/awww: awww deletes what it does not recognise in there.
still="$HOME/.cache/wallpaper-lock.png"
lock="${XDG_RUNTIME_DIR:-/tmp}/set-wallpaper.lock"

random() {
    find "$dir" -maxdepth 1 -type f \
        -regextype posix-extended -iregex '.*\.(png|jpe?g|webp|gif|mp4|webm|mkv|mov)' | shuf -n 1
}

# mpvpaper sometimes hangs while closing and would keep running next to the
# new one: wait up to 2 s and, if it is still there, force it.
stop_video() {
    pkill -x mpvpaper || return 0
    for _ in {1..20}; do
        pgrep -x mpvpaper >/dev/null || return 0
        sleep 0.1
    done
    pkill -KILL -x mpvpaper
}

# Right after login the monitor may not be ready yet: retry for 5 s.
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

# One change at a time; if a newer request came in while waiting, it wins.
exec 9>>"$lock"
echo $$ > "$lock"
flock 9
[ "$(cat "$lock")" = $$ ] || exit 0

# Still frame: lock screen background, and what shows until the video starts.
ffmpeg -v error -y -i "$file" -vf "scale='min(1920,iw)':-2" -frames:v 1 "$still" || exit 1
stop_video

case "${file,,}" in
    *.mp4 | *.webm | *.mkv | *.mov)
        show "$still"
        if command -v mpvpaper >/dev/null; then
            # Pauses when covered or when a window is full screen.
            setsid -f mpvpaper --auto-pause --auto-mode FULL \
                -o "no-audio loop-file=inf hwdec=auto hwdec-threads=1 panscan=1.0" ALL "$file" &>/dev/null 9>&-
        else
            notify-send -a Wallpaper "$(t "mpvpaper is missing" "Falta o mpvpaper")" \
                "$(t "Run install.sh from the repository" "Rode o install.sh do repositório")"
        fi ;;
    *) show "$file" ;;
esac
echo "$file" > "$current"

# Glass of the bar, Alt+Tab, the mixer and the terminal in the wallpaper's colour.
~/.config/viegphunt/glass_colors.py "$file"

# Spotify theme in the same colour; shows up when Spotify is reopened.
~/.config/viegphunt/spotify_theme.py "$still"
