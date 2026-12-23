-- Hyprland only: KDE's Qt apps keep the Plasma theme.
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("XCURSOR_THEME", "macOS")
hl.env("XCURSOR_SIZE", "24")

-- Portuguese (install.sh --portuguese): apps also open in Portuguese, if the
-- system has that locale generated.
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
