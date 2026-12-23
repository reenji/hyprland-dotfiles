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

-- Pedido vindo da barra ou do botão de minimizar do próprio app.
hl.on("window.minimize", function(win, state)
    if state then minimize(win) else restore(win) end
end)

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
