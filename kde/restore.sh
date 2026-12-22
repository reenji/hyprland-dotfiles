#!/usr/bin/env bash
# Volta o KDE ao padrão de fábrica; com "pacote", ao visual anterior ao apply-pacote.sh.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
config="${XDG_CONFIG_HOME:-$HOME/.config}"
backup="$HOME/.local/share/kde-antes-do-mac"
if [ "${1:-}" = pacote ]; then backup="$HOME/.local/share/kde-antes-do-pacote"; fi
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
