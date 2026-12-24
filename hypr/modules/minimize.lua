-- Minimizar, que o Hyprland não tem: a janela vai para um workspace especial
-- que nunca é exibido e continua na barra (wlr/taskbar da waybar).
local name = "minimized"
local box  = "special:" .. name
local last = {} -- endereços, do mais antigo ao mais recente
local from = {} -- endereço -> scratchpad de onde a janela saiu

local function is_minimized(win)
    return win and win.workspace and win.workspace.name == box
end

local function minimize(win)
    if not win or not win.workspace or is_minimized(win) then return end
    local pad = win.workspace.special and win.workspace.name or nil
    -- Sozinha no scratchpad, basta fechá-lo: movê-la o deixaria vazio, e o
    -- atalho dele abriria o app de novo.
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
    -- Volta ao scratchpad de origem; as demais, ao workspace atual.
    local ws = from[win.address] or hl.get_active_workspace()
    if not ws then return end
    from[win.address] = nil
    hl.dispatch(hl.dsp.window.move({ workspace = ws, follow = false, window = win }))
    -- Focar uma janela minimizada abre o workspace especial; fecha de novo.
    local open = hl.get_active_special_workspace()
    if open and open.name == box then
        hl.dispatch(hl.dsp.workspace.toggle_special(name))
    end
    hl.dispatch(hl.dsp.focus({ window = win }))
end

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

-- Clicar na barra foca a janela; se estava minimizada, ela volta.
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
