hl.on("hyprland.start", function()
    -- Janela de senha para apps que pedem privilégio de administrador.
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("dunst")
end)
