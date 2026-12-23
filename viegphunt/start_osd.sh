#!/usr/bin/env bash
# Shows the volume on screen when the keys are used (hypr/modules/audio.lua).
mkdir -p ~/.cache
touch ~/.cache/glass.css
exec swayosd-server --style ~/.config/viegphunt/osd.css
