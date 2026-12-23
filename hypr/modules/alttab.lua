-- Alt+Tab: cycles through windows from most to least recent, including minimized
-- and scratchpad ones; releasing Alt focuses the chosen window.
-- The on-screen list is drawn by viegphunt/alttab.py, driven by events.
local minimize = require("modules.minimize")

local list  = nil -- addresses, while Alt is held
local index = 1
local shown = false
local poll, delay, cancel

local function notify(msg)
    hl.dispatch(hl.dsp.event("alttab " .. msg))
end

local function find(address)
    for _, win in ipairs(hl.get_windows()) do
        if win.address == address then return win end
    end
end

local function focus(win)
    -- Restore before focusing: the other way round would open the minimized
    -- workspace and put another of its windows in the focus history.
    if minimize.is_minimized(win) then
        minimize.restore(win)
    else
        hl.dispatch(hl.dsp.focus({ window = win }))
    end
    -- A scratchpad left open would cover the window. Close it only after
    -- focusing, again to keep the history clean.
    local open = hl.get_active_special_workspace()
    win = find(win.address)
    if open and win and win.workspace and win.workspace.name ~= open.name then
        hl.dispatch(hl.dsp.workspace.toggle_special((open.name:gsub("^special:", ""))))
        hl.dispatch(hl.dsp.focus({ window = win }))
    end
end

local function finish(accept)
    if not list then return end
    local address = list[index]
    list = nil
    poll:set_enabled(false)
    delay:set_enabled(false)
    cancel:set_enabled(false)
    if shown then notify("hide") end
    shown = false
    local win = accept and find(address)
    if win then focus(win) end
end

local function start()
    local wins = {}
    for _, win in ipairs(hl.get_windows()) do
        if win.mapped and win.focus_history_id >= 0 then wins[#wins + 1] = win end
    end
    if #wins == 0 then return false end
    table.sort(wins, function(a, b) return a.focus_history_id < b.focus_history_id end)

    list = {}
    for i, win in ipairs(wins) do list[i] = win.address end
    -- With no focused window, the first Tab must land on the most recent one.
    local active = hl.get_active_window()
    index = (active and active.address == list[1]) and 1 or 0

    -- Hyprland does not fire a release bind for Alt after a key combination, so
    -- the key is polled while switching.
    poll = hl.timer(function()
        if not hl.is_key_down("Alt_L") then finish(true) end
    end, { timeout = 15, type = "repeat" })
    -- A quick tap switches directly, without flashing the list.
    delay = hl.timer(function()
        if not list then return end
        shown = true
        notify("show " .. index .. " " .. table.concat(list, ","))
    end, { timeout = 120, type = "oneshot" })
    cancel:set_enabled(true)
    return true
end

local function step(by)
    if not list and not start() then return end
    if index == 0 and by < 0 then index = 1 end
    index = (index - 1 + by) % #list + 1
    if shown then notify("select " .. index) end
end

hl.bind("ALT + Tab", function() step(1) end, { repeating = true })
hl.bind("ALT + SHIFT + Tab", function() step(-1) end, { repeating = true })
-- Only active while switching, so apps keep their own Alt+Esc.
cancel = hl.bind("ALT + Escape", function() finish(false) end)
cancel:set_enabled(false)

-- ignore_alpha keeps the shadow around the panel out of the blur.
hl.layer_rule({ match = { namespace = "alttab" }, blur = true, ignore_alpha = 0.3 })
