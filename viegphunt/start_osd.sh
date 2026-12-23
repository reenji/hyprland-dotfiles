#!/usr/bin/env bash
# Mostra o volume na tela ao usar as teclas (hypr/modules/audio.lua).
mkdir -p ~/.cache
touch ~/.cache/glass.css
exec swayosd-server --style ~/.config/viegphunt/osd.css
