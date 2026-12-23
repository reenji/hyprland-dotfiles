#!/usr/bin/env bash
# Bloqueia a tela. O hypr/hyprlock.conf lê estes textos do ambiente.
. ~/.config/viegphunt/lang.sh
LOCK_PASSWORD=$(t "Enter password..." "Digite a senha...")
export LOCK_PASSWORD
exec hyprlock "$@"
