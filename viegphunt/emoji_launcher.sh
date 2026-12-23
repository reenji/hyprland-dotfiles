#!/usr/bin/env bash
. ~/.config/viegphunt/lang.sh

pkill -x rofi

rofi "${rofi_lang[@]}" -show emoji
