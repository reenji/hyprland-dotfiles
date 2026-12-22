#!/usr/bin/env bash
# Volta o KDE ao que era antes do apply.sh. Depois, saia da sessão e entre de novo.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
config="${XDG_CONFIG_HOME:-$HOME/.config}"
backup="$HOME/.local/share/kde-antes-do-mac"
[ -d "$backup" ] || { echo "Backup não encontrado em $backup"; exit 1; }

# O Plasma regrava as configs ao fechar: precisa estar parado durante a cópia.
systemctl --user stop plasma-plasmashell.service
while read -r f; do
    rm -rf "${config:?}/$f"
    if [ -e "$backup/$f" ]; then cp -a "$backup/$f" "$config/"; fi
done < "$here/files.txt"
qdbus6 org.kde.KWin /KWin reconfigure
systemctl --user start plasma-plasmashell.service
echo "Restaurado. Saia da sessão e entre de novo para completar."
