# Loaded by ~/.bashrc.

# Changes the terminal GIF: gif-terminal <name> [speed]
gif-terminal() { ~/.config/viegphunt/gif_terminal.sh "$@"; }

# PC specs: once per kitty window or tab, not in a bash inside another.
if [[ $TERM == xterm-kitty && -n $KITTY_WINDOW_ID && $FASTFETCH_SHOWN != "$KITTY_PID:$KITTY_WINDOW_ID" ]] &&
    command -v fastfetch >/dev/null; then
    export FASTFETCH_SHOWN="$KITTY_PID:$KITTY_WINDOW_ID"
    if [ -f ~/.config/fastfetch/logo.gif ]; then fastfetch; else fastfetch --logo-type builtin --logo arch; fi
fi
