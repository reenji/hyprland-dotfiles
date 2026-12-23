#!/usr/bin/env bash
# Locks the screen. hypr/hyprlock.conf reads this text from the environment.
. ~/.config/viegphunt/lang.sh
LOCK_PASSWORD=$(t "Enter password..." "Digite a senha...")
export LOCK_PASSWORD
exec hyprlock "$@"
