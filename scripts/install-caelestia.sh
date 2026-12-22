#!/usr/bin/env bash
# Instala o Caelestia pelo AUR, nas revisões dos scripts lidas em 2026-12-22.
# Rode como usuário normal: o makepkg pede sudo só para instalar.
set -euo pipefail
[ "$EUID" -ne 0 ] || { echo "Não rode com sudo."; exit 1; }

# pacote e commit do AUR revisado, em ordem de dependência
pkgs=(
    "libcava 39403443c8208f5d9adaaed7c8347c439efe52cf"
    "python-materialyoucolor 2e90b2b2b6abfba844af4a4ddf05ad89cb27052f"
    "ttf-rubik-vf df5b264003f0d39ba75f42970074ff2465ed527c"
    "qt6-m3shapes-git f4184f7e028ca685d9739a66725645830327b532"
    "quickshell-git 237fb7f2ddc4ef7b0e92a3f4b1e142da92e38495"
    "caelestia-cli d81a193d6a9b92860beca5ee6038fd268ac6be94"
    "caelestia-shell 6a78d13ec30d58056b8c5df7cce1fbf9acc345bb"
)

# sudo: atualiza o sistema inteiro antes, para compilar contra as versões atuais.
sudo pacman -Syu --needed base-devel git

build=~/.cache/caelestia-build
mkdir -p "$build"
for entry in "${pkgs[@]}"; do
    read -r name rev <<< "$entry"
    if pacman -Q "$name" &>/dev/null; then
        echo "== $name já instalado"
        continue
    fi
    echo "== $name"
    [ -d "$build/$name/.git" ] || git clone "https://aur.archlinux.org/$name.git" "$build/$name"
    git -C "$build/$name" fetch -q origin
    git -C "$build/$name" checkout -q "$rev"
    # -s: dependências do repositório oficial; -i: instala o pacote. Ambos usam sudo.
    (cd "$build/$name" && makepkg -si --needed)
done
echo "Pronto."
