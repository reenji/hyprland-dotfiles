hl.on("hyprland.start", function()
    -- Janela de senha para apps que pedem privilégio de administrador.
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")

    -- Notificações, barra, rede e wallpaper.
    hl.exec_cmd("~/.config/viegphunt/start_notifications.sh")
    hl.exec_cmd("~/.config/viegphunt/start_bar.sh")
    hl.exec_cmd("~/.config/viegphunt/alttab.py")
    hl.exec_cmd("~/.config/viegphunt/start_effects.sh")
    hl.exec_cmd("~/.config/viegphunt/start_osd.sh")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("~/.config/viegphunt/set_wallpaper.sh --init")

    -- Histórico de cópias.
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    hl.exec_cmd("~/.config/viegphunt/gtkthemes.sh")
end)
