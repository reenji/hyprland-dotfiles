#!/usr/bin/env bash
# Rode dentro do Hyprland. Salva o diagnóstico em ~/.cache/hypr-check.log
mkdir -p ~/.cache
{
    date
    echo "session: $XDG_CURRENT_DESKTOP / $XDG_SESSION_TYPE"
    echo "LIBVA_DRIVER_NAME=$LIBVA_DRIVER_NAME NVD_BACKEND=$NVD_BACKEND"
    echo "## config errors"; hyprctl configerrors
    echo "## monitors"; hyprctl monitors
    echo "## video"; vainfo 2>&1 | grep -E 'Driver version|error|failed'
    echo "## gpu"; nvidia-smi --query-gpu=name,driver_version,memory.used --format=csv
    echo "## processes"; pgrep -af 'polkit-kde|waybar|swaync|awww|xdg-desktop-portal'
    echo "## failed units"; systemctl --user --failed --no-legend
    echo "## log"; hyprctl rollinglog | grep -E 'ERR|CRIT' | tail -20
} 2>&1 | tee ~/.cache/hypr-check.log
