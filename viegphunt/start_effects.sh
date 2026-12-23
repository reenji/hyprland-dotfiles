#!/usr/bin/env bash
# Liga o EasyEffects em segundo plano. Na primeira vez, já com o equalizador
# Vidro; quem tem efeitos próprios continua com eles.
preset="${XDG_DATA_HOME:-$HOME/.local/share}/easyeffects/output/Vidro.json"
if [ ! -e "$preset" ]; then
    mkdir -p "${preset%/*}"
    cp ~/.config/viegphunt/easyeffects/Vidro.json "$preset"
    # Ele só aceita a predefinição depois de aberto: espera até 10 s.
    grep -qs '^plugins=.' "${XDG_CONFIG_HOME:-$HOME/.config}/easyeffects/db/easyeffectsrc" ||
        for _ in {1..20}; do
            sleep 0.5
            pactl list short sinks | grep -q easyeffects_sink || continue
            easyeffects --load-preset Vidro
            break
        done &
fi
exec easyeffects --service-mode --hide-window
