#!/usr/bin/env bash
# Abre as notificações no idioma escolhido (o swaync não tem tradução própria).
. ~/.config/viegphunt/lang.sh
mkdir -p ~/.cache
touch ~/.cache/glass.css # importado por swaync/style.css
[ "$ui_lang" = pt ] || exec swaync
config=~/.cache/swaync-pt.json
jq '."text-empty" = "Sem notificações"
    | ."widget-config".dnd.text = "Não perturbe"
    | ."widget-config".title.text = "Central de notificações"' ~/.config/swaync/config.json > "$config" || exec swaync
exec swaync -c "$config"
