# Language of menus and messages: English, or Portuguese if
# ~/.config/dotfiles-lang contains "pt" (written by install.sh --portuguese).
# Usage: . ~/.config/viegphunt/lang.sh; t "English" "Português"
ui_lang=en
[ "$(cat "$HOME/.config/dotfiles-lang" 2>/dev/null)" = pt ] && ui_lang=pt
t() { if [ "$ui_lang" = pt ]; then echo "$2"; else echo "$1"; fi; }
rofi_lang=(-theme-str "entry { placeholder: \"$(t "Type to filter" "Digite para filtrar")\"; }")
