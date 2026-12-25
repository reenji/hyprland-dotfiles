-- Janelas que aparecem e somem por cima do workspace atual.
-- Se o app não estiver no scratchpad, o atalho o traz de onde estiver, ou o abre.
local pads = {
    { name = "music",  key = "M",   cmd = "spotify-launcher",               class = "(?i)spotify" },
    { name = "chat",   key = "D",   cmd = "discord",                        class = "(?i)discord" },
    { name = "system", key = "Tab", cmd = "kitty --class btop-pad -e btop", class = "btop-pad" },
}

local M = {}

local function belongs(win, pad)
    return win.class:lower() == pad.class:gsub("^%(%?i%)", "")
end

-- O scratchpad do app da janela, se houver. Vem da classe, e não de uma
-- anotação, para sobreviver ao reload da configuração.
function M.home(win)
    for _, pad in ipairs(pads) do
        if belongs(win, pad) then return "special:" .. pad.name end
    end
end

-- Janela de outro app, aberta por cima de um scratchpad: nasceu dentro dele.
function M.is_guest(win)
    for _, pad in ipairs(pads) do
        if win.workspace.name == "special:" .. pad.name then return not belongs(win, pad) end
    end
    return false
end

-- Garante que o app esteja no scratchpad antes de mostrá-lo.
local function fetch(pad, ws)
    local away = {}
    for _, win in ipairs(hl.get_windows()) do
        if win.workspace and belongs(win, pad) then
            if win.workspace.name == ws then return end
            away[#away + 1] = win
        end
    end
    if #away == 0 then hl.dispatch(hl.dsp.exec_cmd(pad.cmd)) end
    for _, win in ipairs(away) do
        hl.dispatch(hl.dsp.window.move({ workspace = ws, follow = false, window = win }))
    end
end

for _, pad in ipairs(pads) do
    local ws = "special:" .. pad.name
    hl.workspace_rule({ workspace = ws, gaps_out = 60 })
    hl.window_rule({ name = "pad-" .. pad.name, match = { class = "^" .. pad.class .. "$" }, workspace = ws })
    hl.bind("SUPER + " .. pad.key, function()
        local open = hl.get_active_special_workspace()
        if not open or open.name ~= ws then fetch(pad, ws) end
        M.shown = ws -- pelo atalho, as convidadas aparecem junto (minimize.lua)
        hl.dispatch(hl.dsp.workspace.toggle_special(pad.name))
    end)
end

-- "Abrir" no ícone da bandeja: o clique foi na barra, não no app, então o
-- Hyprland não deixa o app puxar o foco e só marca a janela como urgente.
hl.on("window.urgent", function(win)
    if not win or not win.workspace or win.workspace.visible then return end
    for _, pad in ipairs(pads) do
        if belongs(win, pad) then
            hl.dispatch(hl.dsp.focus({ window = win }))
            return
        end
    end
end)

return M
