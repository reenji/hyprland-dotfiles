#!/usr/bin/env bash
. ~/.config/viegphunt/lang.sh
pkill -x rofi

english() { cat <<'K'
Super                   App menu
Super + Enter           Terminal
Super + E               Files
Super + B               Browser
Super + Q               Close window
Super + Shift + Q       Force close (focused window only)
Super + V               Clipboard history
Super + M               Music (Spotify)
Super + D               Chat (Discord)
Super + Tab             System monitor (btop)
Print                   Capture an area
Super + Print           Capture the whole screen
Super + Shift + R       Start or stop recording
Alt + Tab               Switch windows (Shift goes back, Esc cancels)
Super + Z               Minimize window
Super + Shift + Z       Restore the last minimized window
Super + F               Floating window
Super + P               Pseudo-tile
Super + arrows          Move focus
Super + J / K           Focus down / up
Super + Shift + arrows  Swap windows
Super + Ctrl + arrows   Resize window
Super + Shift + Enter   Maximize the focused window (toggle)
Super + F11             Fullscreen, covering the bar (toggle)
Super + Ctrl + Enter    Make it the main window
Super + R               Rotate the layout
Super + 1 to 0          Go to workspace
Super + Shift + 1 to 0  Move window to workspace
Super + W               Choose wallpaper (image, GIF or video)
Super + Shift + W       Random wallpaper
Super + N               Notification center
Super + A               Audio mixer
Super + .               Emojis
Super + L               Lock the screen
Super + Shift + M       Exit Hyprland
K
}

portuguese() { cat <<'K'
Super                   Menu de apps
Super + Enter           Terminal
Super + E               Arquivos
Super + B               Navegador
Super + Q               Fechar janela
Super + Shift + Q       Forçar o fechamento (só da janela em foco)
Super + V               Histórico de cópias
Super + M               Música (Spotify)
Super + D               Conversas (Discord)
Super + Tab             Monitor do sistema (btop)
Print                   Captura de uma área
Super + Print           Captura da tela inteira
Super + Shift + R       Iniciar ou parar a gravação
Alt + Tab               Alternar entre janelas (Shift volta, Esc cancela)
Super + Z               Minimizar a janela
Super + Shift + Z       Restaurar a última minimizada
Super + F               Janela flutuante
Super + P               Pseudo-tile
Super + setas           Mudar o foco
Super + J / K           Foco para baixo / para cima
Super + Shift + setas   Trocar a janela de lugar
Super + Ctrl + setas    Redimensionar a janela
Super + Shift + Enter   Maximizar a janela em foco (liga e desliga)
Super + F11             Tela cheia, cobrindo a barra (liga e desliga)
Super + Ctrl + Enter    Tornar a janela principal
Super + R               Girar o layout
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
}

"$(t english portuguese)" | rofi "${rofi_lang[@]}" -dmenu -i -p "$(t "Shortcuts" "Atalhos")" \
    -theme-str "window { width: 900px; } listview { lines: 11; }" >/dev/null
