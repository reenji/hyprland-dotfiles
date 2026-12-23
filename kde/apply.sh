#!/usr/bin/env bash
# Makes KDE look like macOS (WhiteSur themes, by vinceliuice). No sudo.
# Backs up first; to go back, run restore.sh.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
config="${XDG_CONFIG_HOME:-$HOME/.config}"
data="$HOME/.local/share"

# --- Backup, first time only ---
backup="$data/kde-antes-do-mac"
if [ ! -d "$backup" ]; then
    mkdir -p "$backup.tmp"
    while read -r f; do
        if [ -e "$config/$f" ]; then cp -a "$config/$f" "$backup.tmp/"; fi
    done < "$here/files.txt"
    mv "$backup.tmp" "$backup"
fi

# --- Themes, at pinned versions. Only copies files; does not run the installers ---
if [ ! -d "$data/aurorae/themes/WhiteSur-dark" ] || [ ! -d "$data/themes/WhiteSur-Dark" ]; then
    src=$(mktemp -d)
    trap 'rm -rf "$src"' EXIT
    fetch() { # repository, commit
        git init -q "$src/$1"
        git -C "$src/$1" fetch -q --depth 1 "https://github.com/vinceliuice/$1" "$2"
        git -C "$src/$1" checkout -q FETCH_HEAD
    }
    fetch WhiteSur-kde cf4df59ce91004f7ea39358b1b8ff917d5c329f7
    fetch WhiteSur-gtk-theme d5782652d412137e26fb8ff55b55a5572e4c6995
    k="$src/WhiteSur-kde"
    mkdir -p "$data"/{aurorae/themes,color-schemes,plasma/desktoptheme,wallpapers,themes} "$config/Kvantum"
    cp -r "$k/color-schemes/WhiteSurDark.colors" "$data/color-schemes/"
    cp -r "$k/plasma/desktoptheme/WhiteSur-dark" "$data/plasma/desktoptheme/"
    cp -r "$k/plasma/desktoptheme/"{icons,weather} "$data/plasma/desktoptheme/WhiteSur-dark/"
    cp -r "$k/wallpaper/"* "$data/wallpapers/"
    cp -r "$k/Kvantum/WhiteSur" "$config/Kvantum/"
    deco="$data/aurorae/themes/WhiteSur-dark"
    cp -r "$k/aurorae/main/WhiteSur-dark" "$deco"
    cp "$k/aurorae/common/assets-dark/"*.svg "$k/aurorae/metadata.desktop" "$k/aurorae/metadata.json" "$deco/"
    cp "$k/aurorae/main/WhiteSur-darkrc" "$deco/"
    sed -i 's/WhiteSur/WhiteSur-dark/g' "$deco/metadata.desktop" "$deco/metadata.json"
    tar -xf "$src/WhiteSur-gtk-theme/release/WhiteSur-Dark.tar.xz" -C "$data/themes"
fi

# --- Colours, icons, cursor and fonts ---
plasma-apply-colorscheme WhiteSurDark
plasma-apply-desktoptheme WhiteSur-dark
plasma-apply-cursortheme macOS
/usr/lib/plasma-changeicons WhiteSur-dark
for key in font menuFont toolBarFont; do
    kwriteconfig6 --notify --file kdeglobals --group General --key $key "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
done
kwriteconfig6 --notify --file kdeglobals --group General --key smallestReadableFont "Inter,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --notify --file kdeglobals --group WM --key activeFont "Inter,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"

# Button and menu style: needs the kvantum package.
if command -v kvantummanager >/dev/null; then
    kwriteconfig6 --file "$config/Kvantum/kvantum.kvconfig" --group General --key theme WhiteSurDark
    kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle kvantum-dark
fi

# --- Windows: close, minimize and maximize on the left; magic lamp effect ---
deco=(--file kwinrc --group org.kde.kdecoration2)
kwriteconfig6 "${deco[@]}" --key library org.kde.kwin.aurorae
kwriteconfig6 "${deco[@]}" --key theme __aurorae__svg__WhiteSur-dark
kwriteconfig6 "${deco[@]}" --key ButtonsOnLeft XIA
kwriteconfig6 "${deco[@]}" --key ButtonsOnRight ""
kwriteconfig6 --file kwinrc --group Plugins --key magiclampEnabled true
kwriteconfig6 --file kwinrc --group Plugins --key squashEnabled false
qdbus6 org.kde.KWin /KWin reconfigure
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect squash
qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect magiclamp

# Search in the centre of the screen, like Spotlight (Alt+Space).
kwriteconfig6 --file krunnerrc --group General --key FreeFloating true

# --- Bar, dock and wallpaper ---
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat "$here/layout.js")"
plasma-apply-wallpaperimage "${1:-$data/wallpapers/WhiteSur-dark}"

# --- GTK apps ---
qdbus6 org.kde.kded6 /modules/gtkconfig org.kde.GtkConfig.setGtkTheme WhiteSur-Dark || true
