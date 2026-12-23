-- Só vale no Hyprland: apps Qt do KDE mantêm o tema do Plasma.
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("XCURSOR_THEME", "macOS")
hl.env("XCURSOR_SIZE", "24")

-- Português (install.sh --portuguese): os apps também abrem em português, se o
-- sistema tiver esse idioma gerado.
local file = io.open(os.getenv("HOME") .. "/.config/dotfiles-lang")
if file then
    local lang = file:read("l")
    file:close()
    local locales = lang == "pt" and io.popen("locale -a")
    if locales then
        if locales:read("a"):find("pt_BR.utf8", 1, true) then hl.env("LANG", "pt_BR.UTF-8") end
        locales:close()
    end
end
