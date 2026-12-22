-- Super+H mostra a lista (viegphunt/key_hints.sh).
-- Volume e mídia ficam em audio.lua; Super+M, D e Tab em scratchpads.lua.
local mod     = "SUPER"
local scripts = "~/.config/viegphunt/"

local function run(keys, cmd)
    hl.bind(keys, hl.dsp.exec_cmd(cmd))
end

-- Apps
-- Super sozinho abre o menu ao soltar a tecla; combinações não o acionam.
hl.bind(mod .. " + SUPER_L", hl.dsp.exec_cmd(scripts .. "app_launcher.sh"), { release = true })
run(mod .. " + Return", "kitty")
run(mod .. " + E", "thunar")
run(mod .. " + B", "firefox")
run(mod .. " + H", scripts .. "key_hints.sh")

-- Capturas
run("Print", "hyprshot -m region -o ~/Pictures/Screenshots")
run(mod .. " + Print", "hyprshot -m output -m active -o ~/Pictures/Screenshots")
run(mod .. " + SHIFT + R", scripts .. "screen_record.sh")

-- Utilitários
run(mod .. " + V", scripts .. "clipboard_launcher.sh")
run(mod .. " + period", scripts .. "emoji_launcher.sh")
run(mod .. " + N", "swaync-client -t -sw")
run(mod .. " + L", "hyprlock")
run(mod .. " + W", scripts .. "wallpaper_select.sh")
run(mod .. " + SHIFT + W", scripts .. "wallpaper_random.sh")

-- Janelas
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.kill())
hl.bind(mod .. " + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P", hl.dsp.window.pseudo())
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
end

-- Workspaces
for i = 1, 10 do
    local key = i % 10 -- workspace 10 fica na tecla 0
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Sair
hl.bind(mod .. " + SHIFT + M", hl.dsp.exit())
