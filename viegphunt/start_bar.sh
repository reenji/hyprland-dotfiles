#!/usr/bin/env bash
# Starts the bar in the chosen language. It imports these three cache files.
. ~/.config/viegphunt/lang.sh
mkdir -p ~/.cache
ln -sfn ~/.config/waybar/"lang-$ui_lang.json" ~/.cache/waybar-lang.json
touch ~/.cache/glass.css
: > ~/.cache/waybar-dock.css # written by volume_panel.py
exec waybar
