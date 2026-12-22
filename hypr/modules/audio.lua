-- Teclas de volume (wpctl vem com o WirePlumber). "-l 1" limita a 100%.
-- locked: funciona com a tela bloqueada; repeating: repete ao segurar.
local hold = { locked = true, repeating = true }
local once = { locked = true }

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), hold)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), hold)
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), once)
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), once)

-- Teclas de mídia (pacote playerctl).
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"), once)
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"), once)
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), once)
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), once)

-- Mixer gráfico (pacote pavucontrol).
hl.bind("SUPER + A", hl.dsp.exec_cmd("pavucontrol"))
