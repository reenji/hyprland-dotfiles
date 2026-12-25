-- Super+H shows the list (viegphunt/key_hints.sh).
-- Volume and media live in audio.lua; Super+M, D and Tab in scratchpads.lua;
-- Super+Z in minimize.lua; Alt+Tab in alttab.lua.
local mod     = "SUPER"
local scripts = "~/.config/viegphunt/"

local function run(keys, cmd)
    hl.bind(keys, hl.dsp.exec_cmd(cmd))
end

-- Apps
-- Super alone opens the menu on release; combinations do not trigger it.
hl.bind(mod .. " + SUPER_L", hl.dsp.exec_cmd(scripts .. "app_launcher.sh"), { release = true })
run(mod .. " + Return", "kitty")
run(mod .. " + E", "thunar")
run(mod .. " + B", "firefox")
run(mod .. " + H", scripts .. "key_hints.sh")

-- Screenshots
run("Print", "hyprshot -m region -o ~/Pictures/Screenshots")
run(mod .. " + Print", "hyprshot -m output -m active -o ~/Pictures/Screenshots")
run(mod .. " + SHIFT + R", scripts .. "screen_record.sh")

-- Utilities
run(mod .. " + V", scripts .. "clipboard_launcher.sh")
run(mod .. " + period", scripts .. "emoji_launcher.sh")
run(mod .. " + N", "swaync-client -t -sw")
run(mod .. " + L", scripts .. "lock.sh")
run(mod .. " + W", scripts .. "wallpaper_select.sh")
run(mod .. " + SHIFT + W", scripts .. "wallpaper_random.sh")

-- Windows
hl.bind(mod .. " + Q", hl.dsp.window.close())
-- window.kill() kills the process, and every window of the app with it. So it is
-- only used when the focused window is the only one of its process.
hl.bind(mod .. " + SHIFT + Q", function()
    local win = hl.get_active_window()
    if not win then return end
    local count = 0
    for _, other in ipairs(hl.get_windows()) do
        if other.pid == win.pid then count = count + 1 end
    end
    hl.dispatch(count == 1 and hl.dsp.window.kill() or hl.dsp.window.close())
end)
hl.bind(mod .. " + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Focus, swapping and resizing, as in Krohnkite.
local step  = 50
local sizes = { left = { -step, 0 }, right = { step, 0 }, up = { 0, -step }, down = { 0, step } }
for dir, size in pairs(sizes) do
    hl.bind(mod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. dir, hl.dsp.window.swap({ direction = dir }))
    hl.bind(mod .. " + CTRL + " .. dir, hl.dsp.window.resize({ x = size[1], y = size[2], relative = true }), { repeating = true })
end
hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + SHIFT + Return", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + F11", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + CTRL + Return", hl.dsp.layout("swapwithmaster master"))
hl.bind(mod .. " + R", hl.dsp.layout("orientationnext"))

-- Workspaces
for i = 1, 10 do
    local key = i % 10 -- workspace 10 is on key 0
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Exit
hl.bind(mod .. " + SHIFT + M", hl.dsp.exit())

-- Discord: Page Down toggles the microphone (global shortcut via portal)
hl.bind("Next", hl.dsp.global("discord:discord-toggle-mute"))
