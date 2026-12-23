# Carregado pelo ~/.bashrc.

# Troca o GIF do terminal: gif-terminal <nome> [velocidade]
gif-terminal() { ~/.config/viegphunt/gif_terminal.sh "$@"; }

# Specs do PC: uma vez por janela ou aba do kitty, não em bash dentro de bash.
if [[ $TERM == xterm-kitty && -n $KITTY_WINDOW_ID && $FASTFETCH_SHOWN != "$KITTY_PID:$KITTY_WINDOW_ID" ]] &&
    command -v fastfetch >/dev/null; then
    export FASTFETCH_SHOWN="$KITTY_PID:$KITTY_WINDOW_ID"
    if [ -f ~/.config/fastfetch/logo.gif ]; then fastfetch; else fastfetch --logo-type builtin --logo arch; fi
fi
