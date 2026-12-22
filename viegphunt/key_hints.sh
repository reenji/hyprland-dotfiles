#!/usr/bin/env bash
pkill -x rofi
rofi -dmenu -i -p "Atalhos" -theme-str "window { width: 900px; } listview { lines: 11; }" <<'K' >/dev/null
Super                   Menu de apps
Super + Enter           Terminal
Super + E               Arquivos
Super + B               Navegador
Super + Q               Fechar janela
Super + Shift + Q       Forçar o fechamento da janela
Super + V               Histórico de cópias
Super + M               Música (Spotify)
Super + D               Conversas (Discord)
Super + Tab             Monitor do sistema (btop)
Print                   Captura de uma área
Super + Print           Captura da tela inteira
Super + Shift + R       Iniciar ou parar a gravação
Super + F               Janela flutuante
Super + J               Trocar a direção da divisão
Super + P               Pseudo-tile
Super + setas           Mudar o foco
Super + 1 a 0           Ir para o workspace
Super + Shift + 1 a 0   Mover a janela para o workspace
Super + W               Escolher wallpaper (imagem, GIF ou vídeo)
Super + Shift + W       Wallpaper aleatório
Super + N               Central de notificações
Super + A               Mixer de áudio
Super + .               Emojis
Super + L               Bloquear a tela
Super + Shift + M       Sair do Hyprland
K
