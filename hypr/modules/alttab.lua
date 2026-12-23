-- Alt+Tab: percorre as janelas da mais recente à mais antiga, inclusive as
-- minimizadas e as dos scratchpads; soltar o Alt foca a escolhida.
-- A lista na tela é desenhada por viegphunt/alttab.py, avisado por eventos.
local minimize = require("modules.minimize")

local list  = nil -- endereços, enquanto o Alt estiver pressionado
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
    -- Restaurar antes de focar: o contrário abriria o workspace das minimizadas
    -- e outra janela dele entraria no histórico de foco.
    if minimize.is_minimized(win) then
        minimize.restore(win)
    else
        hl.dispatch(hl.dsp.focus({ window = win }))
    end
    -- Um scratchpad ainda aberto cobriria a janela. Só fecha depois do foco,
    -- também para não sujar o histórico.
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
    -- Sem janela em foco, o primeiro Tab já deve cair na mais recente.
    local active = hl.get_active_window()
    index = (active and active.address == list[1]) and 1 or 0

    -- O Hyprland não dispara o bind de soltar o Alt depois de uma combinação,
    -- então a tecla é consultada enquanto a troca está em andamento.
    poll = hl.timer(function()
        if not hl.is_key_down("Alt_L") then finish(true) end
    end, { timeout = 15, type = "repeat" })
    -- Num toque rápido a troca é direta, sem piscar a lista.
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
-- Só existe durante a troca, para não roubar o Alt+Esc dos apps.
cancel = hl.bind("ALT + Escape", function() finish(false) end)
cancel:set_enabled(false)

-- ignore_alpha deixa a sombra em volta do painel fora do desfoque.
hl.layer_rule({ match = { namespace = "alttab" }, blur = true, ignore_alpha = 0.3 })
