-- Windows that appear and disappear on top of the current workspace.
-- If the scratchpad is empty, the shortcut also opens the app.
local pads = {
    { name = "music",  key = "M",   cmd = "spotify-launcher",               class = "(?i)spotify" },
    { name = "chat",   key = "D",   cmd = "discord",                        class = "(?i)discord" },
    { name = "system", key = "Tab", cmd = "kitty --class btop-pad -e btop", class = "btop-pad" },
}

for _, pad in ipairs(pads) do
    local ws = "special:" .. pad.name
    hl.workspace_rule({ workspace = ws, gaps_out = 60 })
    hl.window_rule({ name = "pad-" .. pad.name, match = { class = "^" .. pad.class .. "$" }, workspace = ws })
    hl.bind("SUPER + " .. pad.key, function()
        local open = hl.get_workspace(ws)
        if not open or #hl.get_workspace_windows(ws) == 0 then
            hl.dispatch(hl.dsp.exec_cmd(pad.cmd))
        end
        hl.dispatch(hl.dsp.workspace.toggle_special(pad.name))
    end)
end

-- "Open" in the tray icon: the click was on the bar, not on the app, so Hyprland
-- does not let the app take focus and only marks the window as urgent.
hl.on("window.urgent", function(win)
    if not win or not win.workspace or win.workspace.visible then return end
    for _, pad in ipairs(pads) do
        if win.class:lower() == pad.class:gsub("^%(%?i%)", "") then
            hl.dispatch(hl.dsp.focus({ window = win }))
            return
        end
    end
end)
