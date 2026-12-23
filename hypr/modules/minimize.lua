-- Minimizing, which Hyprland lacks: the window goes to a special workspace that
-- is never shown, and stays in the bar (Waybar's wlr/taskbar).
local name = "minimized"
local box  = "special:" .. name
local last = {} -- addresses, oldest to newest
local from = {} -- address -> scratchpad the window came from

local function is_minimized(win)
    return win and win.workspace and win.workspace.name == box
end

local function minimize(win)
    if not win or not win.workspace or is_minimized(win) then return end
    local pad = win.workspace.special and win.workspace.name or nil
    -- Alone in its scratchpad: just close it. Moving the window would leave it
    -- empty, and its shortcut would open the app again.
    if pad and #hl.get_workspace_windows(pad) == 1 then
        if win.workspace.visible then
            hl.dispatch(hl.dsp.workspace.toggle_special((win.workspace.name:gsub("^special:", ""))))
        end
        return
    end
    last[#last + 1] = win.address
    from[win.address] = pad
    hl.dispatch(hl.dsp.window.move({ workspace = box, follow = false, window = win }))
end

local function restore(win)
    if not is_minimized(win) then return end
    -- Back to its original scratchpad; other windows, to the current workspace.
    local ws = from[win.address] or hl.get_active_workspace()
    if not ws then return end
    from[win.address] = nil
    hl.dispatch(hl.dsp.window.move({ workspace = ws, follow = false, window = win }))
    -- Focusing a minimized window opens the special workspace; close it again.
    local open = hl.get_active_special_workspace()
    if open and open.name == box then
        hl.dispatch(hl.dsp.workspace.toggle_special(name))
    end
    hl.dispatch(hl.dsp.focus({ window = win }))
end

-- Requests from the bar or from the app's own minimize button.
hl.on("window.minimize", function(win, state)
    if state then minimize(win) else restore(win) end
end)

-- Clicking in the bar focuses the window; if it was minimized, it comes back.
hl.on("window.active", restore)

hl.bind("SUPER + Z", function() minimize(hl.get_active_window()) end)
hl.bind("SUPER + SHIFT + Z", function()
    while #last > 0 do
        local address = table.remove(last)
        for _, win in ipairs(hl.get_windows()) do
            if win.address == address and is_minimized(win) then return restore(win) end
        end
    end
end)

return { restore = restore, is_minimized = is_minimized }
