#!/usr/bin/env bash
# Rode dentro do Hyprland. Salva o diagnóstico em ~/.cache/hypr-check.log
mkdir -p ~/.cache
{
    date
    echo "sessão: $XDG_CURRENT_DESKTOP / $XDG_SESSION_TYPE"
    echo "LIBVA_DRIVER_NAME=$LIBVA_DRIVER_NAME NVD_BACKEND=$NVD_BACKEND"
    echo "## erros de config"; hyprctl configerrors
    echo "## monitores"; hyprctl monitors
    echo "## vídeo"; vainfo 2>&1 | grep -E 'Driver version|error|failed'
    echo "## gpu"; nvidia-smi --query-gpu=name,driver_version,memory.used --format=csv
    echo "## processos"; pgrep -af 'polkit-kde|caelestia|quickshell|xdg-desktop-portal'
    echo "## unidades com falha"; systemctl --user --failed --no-legend
    echo "## log"; hyprctl rollinglog | grep -E 'ERR|CRIT' | tail -20
} 2>&1 | tee ~/.cache/hypr-check.log
