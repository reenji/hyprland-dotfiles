#!/usr/bin/env bash
# Abre as notificações no idioma escolhido (o swaync não tem tradução própria).
. ~/.config/viegphunt/lang.sh
[ "$ui_lang" = pt ] || exec swaync
config=~/.cache/swaync-pt.json
mkdir -p ~/.cache
jq '."text-empty" = "Sem notificações"
    | ."widget-config".dnd.text = "Não perturbe"
    | ."widget-config".title.text = "Central de notificações"' ~/.config/swaync/config.json > "$config" || exec swaync
exec swaync -c "$config"
