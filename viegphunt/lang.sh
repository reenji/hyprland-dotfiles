# Idioma dos menus e avisos: inglês, ou português se ~/.config/dotfiles-lang
# contiver "pt" (gravado por install.sh --portuguese).
# Uso: . ~/.config/viegphunt/lang.sh; t "English" "Português"
ui_lang=en
[ "$(cat "$HOME/.config/dotfiles-lang" 2>/dev/null)" = pt ] && ui_lang=pt
t() { if [ "$ui_lang" = pt ]; then echo "$2"; else echo "$1"; fi; }
rofi_lang=(-theme-str "entry { placeholder: \"$(t "Type to filter" "Digite para filtrar")\"; }")
