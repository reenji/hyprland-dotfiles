-- Visual do ViegPhunt (github.com/ViegPhunt/Dotfiles), convertido para Lua.
hl.config({
    general = {
        gaps_in          = 2,
        gaps_out         = 5,
        border_size      = 2,
        resize_on_border = true,
        layout           = "master",
        col = {
            inactive_border = "rgba(595959aa)",
        },
    },
    decoration = {
        rounding = 2,
        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = "rgba(1a1a1aee)",
        },
        blur = {
            enabled        = true,
            size           = 6,
            passes         = 3,
            ignore_opacity = true,
        },
    },
    -- Igual ao layout Tile do Krohnkite: principal à esquerda com metade da
    -- tela, e janelas novas no fim da pilha à direita.
    master = {
        orientation = "left",
        mfact       = 0.5,
        new_status  = "slave",
        new_on_top  = false,
    },
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
    },
})

-- Borda da janela em foco na cor do wallpaper. Global: viegphunt/glass_colors.py
-- a chama de novo a cada troca.
function glass_border()
    local file = io.open(os.getenv("HOME") .. "/.cache/glass.css")
    local accent = file and file:read("a"):match("glass_accent #(%x+)") or "cdd6f4"
    if file then file:close() end
    hl.config({ general = { col = { active_border = "rgba(" .. accent .. "aa)" } } })
end
glass_border()

hl.curve("ease",     { type = "bezier", points = { { 0.25, 0.1 },  { 0.25, 1 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.13, 0.99 }, { 0.29, 1.05 } } })

hl.animation({ leaf = "windows",     enabled = true, speed = 5, bezier = "overshot", style = "gnomed" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 5, bezier = "ease",     style = "slide bottom" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "layers",      enabled = true, speed = 5, bezier = "ease",     style = "popin 90%" })
hl.animation({ leaf = "fade",        enabled = true, speed = 3, bezier = "ease" })
hl.animation({ leaf = "border",      enabled = true, speed = 2, bezier = "ease" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 5, bezier = "overshot", style = "slide" })

-- Vidro fosco na barra, no menu de saída e nas notificações.
hl.layer_rule({ match = { namespace = "logout_dialog" }, blur = true })
-- ignore_alpha: só as ilhas da barra são desfocadas, não o vão entre elas.
hl.layer_rule({ match = { namespace = "waybar" }, blur = true, blur_popups = true, ignore_alpha = 0.3 })
hl.layer_rule({ match = { namespace = "swaync-(control-center|notification-window)" }, blur = true, ignore_alpha = 0.5 })
-- A central desce de cima e volta para lá, como o mixer.
hl.layer_rule({ match = { namespace = "swaync-control-center" }, animation = "slide top" })
-- O painel desce da barra sozinho; a animação do Hyprland moveria a tela toda.
hl.layer_rule({ match = { namespace = "volume-panel" }, blur = true, ignore_alpha = 0.3, no_anim = true })
hl.layer_rule({ match = { namespace = "swayosd" }, blur = true, ignore_alpha = 0.3 })
hl.layer_rule({ match = { namespace = "rofi" }, blur = true, ignore_alpha = 0.3 })

-- Terminal (kitty/kitty.conf) e mixer completo (viegphunt/mixer.sh), de vidro, com
-- os cantos das ilhas da barra.
hl.window_rule({
    name     = "glass-windows",
    match    = { class = "^(kitty|org.pulseaudio.pavucontrol)$" },
    rounding = 16,
})
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})
hl.window_rule({
    name     = "fix-xwayland-drags",
    match    = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
