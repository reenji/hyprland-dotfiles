hl.on("hyprland.start", function()
    -- Janela de senha para apps que pedem privilégio de administrador.
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    -- Barra, notificações, wallpaper, menu e bloqueio de tela.
    hl.exec_cmd("caelestia shell -d")
    hl.exec_cmd("qs -p ~/dotfiles/quickshell/dock -d")
end)
