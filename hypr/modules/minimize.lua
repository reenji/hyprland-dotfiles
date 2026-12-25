-- Minimizing, which Hyprland lacks: the window goes to a special workspace that
-- is never shown, and stays in the bar (Waybar's wlr/taskbar).
local pads = require("modules.scratchpads")

local name = "minimized"
local box  = "special:" .. name
local last = {} -- addresses, oldest to newest

local function is_minimized(win)
    return win and win.workspace and win.workspace.name == box
end

local function minimize(win)
    if not win or not win.workspace or is_minimized(win) then return end
    -- Alone in a scratchpad: close it, or it would stay open and empty. For the
    -- scratchpad's own app, that is enough.
    local ws = win.workspace
    if ws.special and #hl.get_workspace_windows(ws.name) == 1 then
        if ws.visible then hl.dispatch(hl.dsp.workspace.toggle_special((ws.name:gsub("^special:", "")))) end
        if not pads.is_guest(win) then return end
    end
    last[#last + 1] = win.address
    hl.dispatch(hl.dsp.window.move({ workspace = box, follow = false, window = win }))
end

local function bring(win)
    -- A scratchpad app goes back to it; other windows, to the current workspace.
    local ws = pads.home(win) or hl.get_active_workspace()
    if not ws then return end
    hl.dispatch(hl.dsp.window.move({ workspace = ws, follow = false, window = win }))
    -- Focusing the window opened the special workspace it was in, and an open
    -- scratchpad would cover it: close it.
    local open = hl.get_active_special_workspace()
    if open and open.name ~= ws then
        hl.dispatch(hl.dsp.workspace.toggle_special((open.name:gsub("^special:", ""))))
    end
    hl.dispatch(hl.dsp.focus({ window = win }))
end

local function restore(win)
    if is_minimized(win) then bring(win) end
end

-- Clicking in the bar focuses the window, which opens the special workspace it
-- is in: a minimized one comes back, and a guest of a closed scratchpad comes
-- without its app. The decision waits for focus to settle, because on opening
-- Hyprland first focuses the last window used there.
local function open_special()
    local open = hl.get_active_special_workspace()
    return open and open.name
end

pads.shown = open_special()
local settle
hl.on("workspace.special_active", function()
    settle = hl.timer(function()
        local open, win = open_special(), hl.get_active_window()
        if win and win.workspace and win.workspace.name == open
            and (open == box or open ~= pads.shown and pads.is_guest(win)) then
            bring(win)
        end
        pads.shown = open_special()
    end, { timeout = 1, type = "oneshot" })
end)

-- Requests from the bar; Hyprland 0.57 drops the ones from the apps themselves.
hl.on("window.minimize", function(win, state)
    if state then minimize(win) else restore(win) end
end)

-- "Hide" in Brave's screen sharing notice is one of those dropped requests:
-- here, clicking the link, at the right end, minimizes the notice.
-- shortcut: fixed link position, replace when Hyprland forwards the request.
hl.bind("mouse:272", function()
    local win, cur = hl.get_active_window(), hl.get_cursor_pos()
    if not win or not cur or win.class ~= "" or not win.floating then return end
    if not (win.title:find("compartilhando") or win.title:find("sharing")) then return end
    local right, top = win.at.x + win.size.x - cur.x, cur.y - win.at.y
    if right >= 0 and right <= 75 and top >= 0 and top <= win.size.y then minimize(win) end
end, { non_consuming = true, release = true })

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
