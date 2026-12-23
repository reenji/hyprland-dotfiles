#!/usr/bin/env bash
# Deixa o KDE parecido com o macOS (temas WhiteSur, de vinceliuice). Sem sudo.
# Faz backup antes; para voltar, rode restore.sh.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
config="${XDG_CONFIG_HOME:-$HOME/.config}"
data="$HOME/.local/share"

# --- Backup, só na primeira vez ---
backup="$data/kde-antes-do-mac"
if [ ! -d "$backup" ]; then
    mkdir -p "$backup.tmp"
    while read -r f; do
        if [ -e "$config/$f" ]; then cp -a "$config/$f" "$backup.tmp/"; fi
    done < "$here/files.txt"
    mv "$backup.tmp" "$backup"
fi

# --- Temas, em versões fixas. Só copia arquivos; não roda os instaladores ---
if [ ! -d "$data/aurorae/themes/WhiteSur-dark" ] || [ ! -d "$data/themes/WhiteSur-Dark" ]; then
    src=$(mktemp -d)
    trap 'rm -rf "$src"' EXIT
    fetch() { # repositório, commit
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

# --- Cores, ícones, cursor e fontes ---
plasma-apply-colorscheme WhiteSurDark
plasma-apply-desktoptheme WhiteSur-dark
plasma-apply-cursortheme macOS
/usr/lib/plasma-changeicons WhiteSur-dark
for key in font menuFont toolBarFont; do
    kwriteconfig6 --notify --file kdeglobals --group General --key $key "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
done
kwriteconfig6 --notify --file kdeglobals --group General --key smallestReadableFont "Inter,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
kwriteconfig6 --notify --file kdeglobals --group WM --key activeFont "Inter,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"

# Estilo dos botões e menus: precisa do pacote kvantum.
if command -v kvantummanager >/dev/null; then
    kwriteconfig6 --file "$config/Kvantum/kvantum.kvconfig" --group General --key theme WhiteSurDark
    kwriteconfig6 --notify --file kdeglobals --group KDE --key widgetStyle kvantum-dark
fi

# --- Janelas: fechar, minimizar e maximizar à esquerda; efeito lâmpada ---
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

# Busca no centro da tela, como o Spotlight (Alt+Espaço).
kwriteconfig6 --file krunnerrc --group General --key FreeFloating true

# --- Barra, dock e papel de parede ---
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat "$here/layout.js")"
plasma-apply-wallpaperimage "${1:-$data/wallpapers/WhiteSur-dark}"

# --- Apps GTK ---
qdbus6 org.kde.kded6 /modules/gtkconfig org.kde.GtkConfig.setGtkTheme WhiteSur-Dark || true
