#!/usr/bin/env bash
# Instala a parte visual do pacote plasma6-macos (Prof. Juliano Ramos) no KDE,
# sem sudo e sem rodar o install.sh dele. Desfazer: restore.sh pacote
# Uso: apply-pacote.sh [caminho do zip]
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
config="${XDG_CONFIG_HOME:-$HOME/.config}"
data="$HOME/.local/share"
zip="${1:-$HOME/Downloads/plasma6-macos-profjulianoramos.zip}"

# --- Backup, só na primeira vez ---
backup="$data/kde-antes-do-pacote"
if [ ! -d "$backup" ]; then
    mkdir -p "$backup.tmp"
    while read -r f; do
        if [ -e "$config/$f" ]; then cp -a "$config/$f" "$backup.tmp/"; fi
    done < "$here/files.txt"
    mv "$backup.tmp" "$backup"
fi

# --- Arquivos ---
src=$(mktemp -d)
trap 'rm -rf "$src"' EXIT
bsdtar -xf "$zip" -C "$src"
part() { # nome, destino, [opções do bsdtar]
    mkdir -p "$2"
    bsdtar -xf "$src/plasma6-macos/assets/plasma6macos-$1.zip" -C "$2" "${@:3}"
}
part plasma-theme "$data"
part gtk-theme "$data/themes"
part icons "$data/icons"
part cursors "$HOME/.icons" # o KDE não o acha em ~/.local/share/icons
part fonts "$data/fonts"
part wallpapers "$data/wallpapers" --strip-components 3
part kwin-effect "$data" --include 'kwin/*'
part kvantum-config "$config/Kvantum" --include 'MacSequoia/*'
# Estes dois trazem programas já compilados e não são usados na barra nem no dock.
part plasmoids "$data/plasma" --exclude 'plasmoids/Plasma.Control.Hub/*' --exclude 'plasmoids/Plasma.Flex.Hub/*'
fc-cache "$data/fonts"

# --- Transparência: janelas e menus (Kvantum) e barra de título ---
for f in "$config"/Kvantum/MacSequoia/*.kvconfig; do
    sed -i -e 's/^reduce_window_opacity=.*/reduce_window_opacity=35/' \
        -e 's/^reduce_menu_opacity=.*/reduce_menu_opacity=30/' \
        -e 's/^transparent_dolphin_view=.*/transparent_dolphin_view=true/' "$f"
done
perl -0777 -pi -e 's{style="([^"]*fill:#(?:ffffff|f5f5f5)[^"]*)"}{my $s = $1; $s =~ s/fill-opacity:1(?![.\d])/fill-opacity:0.65/; qq(style="$s")}ge' \
    "$data"/aurorae/themes/MacSequoia-Light*/decoration.svg
rm -rf "$data/plasma/plasmoids/org.hykm.macdock"
cp -r "$here/macdock" "$data/plasma/plasmoids/org.hykm.macdock"

# --- Cores, ícones, cursor e fontes ---
plasma-apply-colorscheme MacSequoiaLight
plasma-apply-desktoptheme MacSequoia-Light
plasma-apply-cursortheme WhiteSur-cursors
/usr/lib/plasma-changeicons MacTahoe-light
general=(--notify --file kdeglobals --group General)
regular="400,0,0,0,0,0,0,0,0,0,0,1"
for key in font menuFont toolBarFont; do
    kwriteconfig6 "${general[@]}" --key $key "SF Pro Display,10,-1,5,$regular"
done
kwriteconfig6 "${general[@]}" --key smallestReadableFont "SF Pro Display,8,-1,5,$regular"
kwriteconfig6 "${general[@]}" --key fixed "FiraCode Nerd Font Mono,10,-1,5,$regular"
kwriteconfig6 --notify --file kdeglobals --group WM --key activeFont "SF Pro Display,10,-1,5,$regular"
if command -v kvantummanager >/dev/null; then
    kwriteconfig6 --file "$config/Kvantum/kvantum.kvconfig" --group General --key theme MacSequoia
    kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle kvantum
fi

# --- Janelas e animações ---
deco=(--file kwinrc --group org.kde.kdecoration2)
kwriteconfig6 "${deco[@]}" --key library org.kde.kwin.aurorae
kwriteconfig6 "${deco[@]}" --key theme __aurorae__svg__MacSequoia-Light
kwriteconfig6 "${deco[@]}" --key BorderSize None
kwriteconfig6 "${deco[@]}" --key BorderSizeAuto false
kwriteconfig6 "${deco[@]}" --key ButtonsOnLeft XIA
kwriteconfig6 "${deco[@]}" --key ButtonsOnRight ""
on=(magiclamp blur sheet slideback translucency kinetic_scale kinetic_fadingpopups kinetic_maximize)
off=(squash scale fadingpopups maximize)
effects() { qdbus6 org.kde.KWin /Effects "org.kde.kwin.Effects.$1" "$2"; }
for e in "${off[@]}"; do kwriteconfig6 --file kwinrc --group Plugins --key "${e}Enabled" false; done
for e in "${on[@]}"; do kwriteconfig6 --file kwinrc --group Plugins --key "${e}Enabled" true; done
qdbus6 org.kde.KWin /KWin reconfigure
for e in "${off[@]}"; do effects unloadEffect "$e"; done
for e in "${on[@]}"; do effects loadEffect "$e" >/dev/null; done

# --- Barra, dock e papel de parede ---
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat "$here/layout-pacote.js")"
plasma-apply-wallpaperimage "$data/wallpapers/Plasma-Tahoe"

# --- Apps GTK ---
qdbus6 org.kde.kded6 /modules/gtkconfig org.kde.GtkConfig.setGtkTheme MacTahoe-Light || true
