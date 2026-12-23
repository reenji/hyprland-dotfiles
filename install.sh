#!/usr/bin/env bash
# Instala os apps do visual do ViegPhunt e remove o Caelestia.
# Rode como usuário normal: só os comandos com sudo alteram o sistema.
set -euo pipefail
[ "$EUID" -ne 0 ] || { echo "Não rode com sudo."; exit 1; }

# sudo: atualiza o sistema e instala os pacotes oficiais.
sudo pacman -Syu --needed \
    waybar swaync rofi rofi-emoji awww hyprlock hyprshot jq \
    thunar tumbler gvfs btop discord spotify-launcher \
    ttf-jetbrains-mono-nerd inter-font adw-gtk-theme \
    cliphist wl-clipboard gpu-screen-recorder ffmpeg libnotify mpv

# sudo: marca como "instalados por você" os que vieram com o Caelestia e
# continuam em uso, para a remoção abaixo não levá-los junto.
sudo pacman -D --asexplicit cliphist wl-clipboard gpu-screen-recorder ffmpeg libnotify

# AUR, nas revisões lidas em 2026-12-22. O makepkg usa sudo só para instalar.
build=~/.cache/viegphunt-build
mkdir -p "$build"
gpg --list-keys F4FDB18A9937358364B276E9E25D679AF73C6D2F &>/dev/null ||
    gpg --keyserver hkps://keys.openpgp.org --recv-keys F4FDB18A9937358364B276E9E25D679AF73C6D2F # assinatura do wlogout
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

# sudo: remove o Caelestia e o que só ele usava. O pacman mostra a lista e
# pede confirmação.
mapfile -t old < <(pacman -Qq caelestia-shell caelestia-cli quickshell-git \
    qt6-m3shapes-git libcava python-materialyoucolor ttf-rubik-vf caelestia-shell-debug libcava-debug \
    python-materialyoucolor-debug qt6-m3shapes-git-debug 2>/dev/null || true)
[ ${#old[@]} -eq 0 ] || sudo pacman -Rs "${old[@]}"
echo "Pronto. Saia do KDE e entre no Hyprland."
