-- Janelas: cantos arredondados, sombra suave, blur e animações com mola.
hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 1,
        col = {
            active_border   = "rgba(ffffff33)",
            inactive_border = "rgba(ffffff14)",
        },
    },
    decoration = {
        rounding       = 12,
        rounding_power = 2.4,
        shadow = {
            enabled      = true,
            range        = 24,
            render_power = 3,
            color        = "rgba(00000059)",
        },
        blur = {
            enabled = true,
            size    = 8,
            passes  = 3,
        },
    },
    misc = {
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
    },
})

hl.curve("mac",  { type = "spring", mass = 1, stiffness = 238, damping = 26 })
hl.curve("soft", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })

hl.animation({ leaf = "windows",    enabled = true, speed = 5, spring = "mac" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 5, spring = "mac",  style = "popin 85%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "soft", style = "popin 85%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "soft", style = "slide" })
hl.animation({ leaf = "fade",       enabled = true, speed = 4, bezier = "soft" })

-- Caelestia
hl.layer_rule({ match = { namespace = "caelestia-(border-exclusion|area-picker)" }, no_anim = true })
hl.layer_rule({ match = { namespace = "caelestia-(drawers|background)" }, animation = "fade" })

-- Dock: vidro fosco, e abaixo do Caelestia para o menu passar por cima.
hl.layer_rule({ match = { namespace = "dock" }, blur = true, ignore_alpha = 0.3, animation = "slide", order = 1 })
