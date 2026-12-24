#!/usr/bin/env bash
# Installs the packages (Arch Linux) and links the configuration into ~/.config.
# Run it as a normal user: only the sudo commands change the system.
set -euo pipefail

lang=en install=yes
usage() {
    cat <<'U'
Usage: ./install.sh [--portuguese] [--links]
  --portuguese  everything in Brazilian Portuguese (default: English)
                tudo em português do Brasil (padrão: inglês)
  --links       only link the configuration, without installing packages
                só liga as configurações, sem instalar pacotes
U
}
for arg in "$@"; do
    case "$arg" in
        --portuguese) lang=pt ;;
        --links) install=no ;;
        -h | --help) usage; exit ;;
        *) usage >&2; exit 1 ;;
    esac
done
t() { if [ "$lang" = pt ]; then echo "$2"; else echo "$1"; fi; }

[ "$EUID" -ne 0 ] || { t "Do not run this with sudo." "Não rode com sudo."; exit 1; }
here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)

# Each language has its own branch, with the code comments translated.
branch=main
[ "$lang" = pt ] && branch=portugues
case "$(git -C "$here" branch --show-current 2>/dev/null)" in
    "$branch") ;;
    main | portugues)
        if git -C "$here" switch -q "$branch"; then exec "$here/install.sh" "$@"; fi
        t "Could not switch to branch $branch; code comments stay as they are." \
            "Não deu para mudar para a branch $branch; os comentários do código ficam como estão." ;;
esac

packages() {
    command -v pacman >/dev/null || {
        t "This installer only supports Arch Linux and derivatives." "Este instalador é só para Arch Linux e derivados."
        exit 1
    }

    # sudo: updates the system and installs the official packages.
    # rtkit: PipeWire does not pull it in, and without it audio crackles when the CPU is busy.
    sudo pacman -Syu --needed \
        hyprland hyprlock hyprshot xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
        polkit-kde-agent plasma-integration \
        waybar swaync rofi rofi-emoji awww kitty fastfetch jq \
        python python-gobject gtk3 gtk-layer-shell \
        networkmanager network-manager-applet \
        wireplumber pipewire-pulse rtkit libpulse pavucontrol playerctl easyeffects lsp-plugins-lv2 swayosd \
        thunar tumbler gvfs btop firefox discord spotify-launcher \
        ttf-jetbrains-mono-nerd inter-font adw-gtk-theme \
        cliphist wl-clipboard gpu-screen-recorder ffmpeg libnotify mpv \
        git base-devel

    # AUR, at the revisions reviewed on 2026-12-22. makepkg uses sudo only to install.
    local build=~/.cache/viegphunt-build name rev
    mkdir -p "$build"
    gpg --list-keys F4FDB18A9937358364B276E9E25D679AF73C6D2F &>/dev/null ||
        gpg --keyserver hkps://keys.openpgp.org --recv-keys F4FDB18A9937358364B276E9E25D679AF73C6D2F # wlogout signature
    while read -r name rev; do
        if pacman -Q "$name" &>/dev/null; then continue; fi
        [ -d "$build/$name/.git" ] || git clone "https://aur.archlinux.org/$name.git" "$build/$name"
        git -C "$build/$name" checkout -q "$rev"
        (cd "$build/$name" && makepkg -si --needed < /dev/tty)
    done <<'P'
wlogout 9904ef2a49026b70e5288965423ee503c95f09cd
apple_cursor 8990f4e4677df6147dc0872a85b586a5adc686d8
whitesur-icon-theme 96a14475f7e05f7e0315b416c7faf03b5f2b5c60
mpvpaper 722e4f19d16466d5e96650bc14294bbebe00c822
P
    rm -rf "$build"

    # sudo: generates the Portuguese locale, used by apps in the Hyprland session.
    # The language of the rest of the system does not change.
    if [ "$lang" = pt ] && ! locale -a | grep -qx pt_BR.utf8; then
        sudo sed -i 's/^#[[:space:]]*\(pt_BR\.UTF-8 UTF-8\)/\1/' /etc/locale.gen
        sudo locale-gen
    fi
}

# link <item> [target]: links ~/.config/<target> to this repository. Whatever was there goes to the backup.
backup="$HOME/.config/backup-dotfiles-$(date +%Y%m%d-%H%M%S)"
link() {
    local source="$here/$1" target="$HOME/.config/${2:-$1}"
    [ "$(readlink -f "$target")" = "$source" ] && return
    if [ -e "$target" ] || [ -L "$target" ]; then
        mkdir -p "$(dirname "$backup/${2:-$1}")"
        mv "$target" "$backup/${2:-$1}"
        echo "Backup: $backup/${2:-$1}"
    fi
    mkdir -p "$(dirname "$target")"
    ln -s "$source" "$target"
    echo "$(t Linked Ligado): $target"
}

[ "$install" = no ] || packages

for item in colors hypr rofi swaync viegphunt waybar wlogout kitty/kitty.conf fastfetch/shell.sh \
    pipewire/pipewire-pulse.conf.d/app-icons.conf pipewire/client.conf.d/app-icons.conf; do
    link "$item"
done
link "fastfetch/config-$lang.jsonc" fastfetch/config.jsonc
mkdir -p ~/Pictures/Wallpapers ~/Pictures/Screenshots ~/.cache "$HOME/Videos/gif terminal"
touch ~/.cache/glass.css
# Copies, not links: the random pick only takes regular files. Yours are never overwritten.
cp --update=none "$here"/wallpapers/* ~/Pictures/Wallpapers/

# PC specs when the terminal opens, and the gif-terminal command.
grep -qsF fastfetch/shell.sh ~/.bashrc ||
    printf '\n[ -f ~/.config/fastfetch/shell.sh ] && . ~/.config/fastfetch/shell.sh\n' >> ~/.bashrc

# Read by viegphunt/lang.sh and hypr/modules/session.lua.
echo "$lang" > ~/.config/dotfiles-lang

echo
t "Done. The wallpapers are in ~/Pictures/Wallpapers (add your own there). Adjust
hypr/modules/monitors.lua to your monitor, restart the PC (otherwise apps with sound
may close on their own) and log in to the Hyprland session." \
  "Pronto. Os wallpapers estão em ~/Pictures/Wallpapers (ponha os seus lá também). Ajuste
hypr/modules/monitors.lua ao seu monitor, reinicie o PC (sem isso, programas com som
podem fechar sozinhos) e entre na sessão Hyprland."
