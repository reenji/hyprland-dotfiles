#!/usr/bin/env bash

pkill -x rofi

cliphist list | rofi -dmenu -p "Clipboard" | cliphist decode | wl-copy
