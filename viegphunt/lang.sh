# Idioma dos menus e avisos: inglês, ou português se ~/.config/dotfiles-lang
# contiver "pt" (gravado por install.sh --portuguese).
# Uso: . ~/.config/viegphunt/lang.sh; t "English" "Português"
ui_lang=en
[ "$(cat "$HOME/.config/dotfiles-lang" 2>/dev/null)" = pt ] && ui_lang=pt
t() { if [ "$ui_lang" = pt ]; then echo "$2"; else echo "$1"; fi; }
rofi_lang=(-theme-str "entry { placeholder: \"$(t "Type to filter" "Digite para filtrar")\"; }")
# Vidro do rofi na cor do wallpaper; o fim é a transparência (60% e 30%).
rofi_lang+=(-theme-str "* { $(sed -nE 's/@define-color glass_tint (#\w{6});/glass-tint: \199;/p; s/@define-color glass_accent (#\w{6});/glass-accent: \14d;/p' \
    ~/.cache/glass.css 2>/dev/null) }")
