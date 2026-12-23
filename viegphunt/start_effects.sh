#!/usr/bin/env bash
# Starts EasyEffects in the background. The first time, with the Vidro equalizer
# already on; anyone who has effects of their own keeps them.
preset="${XDG_DATA_HOME:-$HOME/.local/share}/easyeffects/output/Vidro.json"
if [ ! -e "$preset" ]; then
    mkdir -p "${preset%/*}"
    cp ~/.config/viegphunt/easyeffects/Vidro.json "$preset"
    # It only accepts a preset once it is running: waits up to 10 s.
    grep -qs '^plugins=.' "${XDG_CONFIG_HOME:-$HOME/.config}/easyeffects/db/easyeffectsrc" ||
        for _ in {1..20}; do
            sleep 0.5
            pactl list short sinks | grep -q easyeffects_sink || continue
            easyeffects --load-preset Vidro
            break
        done &
fi
exec easyeffects --service-mode --hide-window
