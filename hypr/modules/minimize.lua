-- Minimizar, que o Hyprland não tem: a janela vai para um workspace especial
-- que nunca é exibido e continua na barra (wlr/taskbar da waybar).
local pads = require("modules.scratchpads")

local name = "minimized"
local box  = "special:" .. name
local last = {} -- endereços, do mais antigo ao mais recente

local function is_minimized(win)
    return win and win.workspace and win.workspace.name == box
end

local function minimize(win)
    if not win or not win.workspace or is_minimized(win) then return end
    -- Sozinha num scratchpad: fecha-o, senão ficaria aberto e vazio. Para o
    -- próprio app dele, isso já basta.
    local ws = win.workspace
    if ws.special and #hl.get_workspace_windows(ws.name) == 1 then
        if ws.visible then hl.dispatch(hl.dsp.workspace.toggle_special((ws.name:gsub("^special:", "")))) end
        if not pads.is_guest(win) then return end
    end
    last[#last + 1] = win.address
    hl.dispatch(hl.dsp.window.move({ workspace = box, follow = false, window = win }))
end

local function bring(win)
    -- O app de um scratchpad volta para ele; as demais, ao workspace atual.
    local ws = pads.home(win) or hl.get_active_workspace()
    if not ws then return end
    hl.dispatch(hl.dsp.window.move({ workspace = ws, follow = false, window = win }))
    -- Focar a janela abriu o workspace especial em que ela estava, e um
    -- scratchpad aberto a cobriria: fecha.
    local open = hl.get_active_special_workspace()
    if open and open.name ~= ws then
        hl.dispatch(hl.dsp.workspace.toggle_special((open.name:gsub("^special:", ""))))
    end
    hl.dispatch(hl.dsp.focus({ window = win }))
end

local function restore(win)
    if is_minimized(win) then bring(win) end
end

-- Clicar na barra foca a janela, e isso abre o workspace especial em que ela
-- está: a minimizada volta, e a convidada de um scratchpad fechado vem sem o
-- app dele. A decisão espera o foco assentar, porque ao abrir o Hyprland foca
-- antes a última janela usada ali.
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

-- Pedido vindo da barra; o dos próprios apps o Hyprland 0.57 descarta.
hl.on("window.minimize", function(win, state)
    if state then minimize(win) else restore(win) end
end)

-- "Ocultar" no aviso de tela compartilhada do Brave é um desses pedidos
-- descartados: aqui o clique no link, na ponta direita, minimiza o aviso.
-- shortcut: posição fixa do link, trocar quando o Hyprland repassar o pedido.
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
