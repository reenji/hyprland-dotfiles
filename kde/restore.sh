#!/usr/bin/env bash
# Resets KDE to its defaults; with "pacote", to the look before apply-pacote.sh.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
config="${XDG_CONFIG_HOME:-$HOME/.config}"
backup="$HOME/.local/share/kde-antes-do-mac"
if [ "${1:-}" = pacote ]; then backup="$HOME/.local/share/kde-antes-do-pacote"; fi
[ -d "$backup" ] || { echo "Backup not found in $backup"; exit 1; }

# Plasma rewrites its configs on exit: it must be stopped during the copy.
systemctl --user stop plasma-plasmashell.service
while read -r f; do
    rm -rf "${config:?}/$f"
    if [ -e "$backup/$f" ]; then cp -a "$backup/$f" "$config/"; fi
done < "$here/files.txt"
qdbus6 org.kde.KWin /KWin reconfigure
systemctl --user start plasma-plasmashell.service
echo "Restored. Log out and back in to finish."
