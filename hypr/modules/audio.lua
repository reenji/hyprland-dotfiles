-- Volume keys, shown on screen (SwayOSD, viegphunt/start_osd.sh). With it off,
-- wpctl takes over, which comes with WirePlumber; "-l 1" caps it at 100%.
-- locked: works on the lock screen; repeating: repeats while held.
local hold = { locked = true, repeating = true }
local once = { locked = true }

local function volume(osd, wpctl)
    return hl.dsp.exec_cmd("swayosd-client " .. osd .. " || wpctl " .. wpctl)
end

hl.bind("XF86AudioRaiseVolume", volume("--output-volume raise --max-volume 100", "set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), hold)
hl.bind("XF86AudioLowerVolume", volume("--output-volume lower", "set-volume @DEFAULT_AUDIO_SINK@ 5%-"), hold)
hl.bind("XF86AudioMute",        volume("--output-volume mute-toggle", "set-mute @DEFAULT_AUDIO_SINK@ toggle"), once)
hl.bind("XF86AudioMicMute",     volume("--input-volume mute-toggle", "set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), once)

-- Media keys (playerctl package).
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"), once)
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"), once)
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), once)
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), once)

-- Graphical mixer (pavucontrol package), with the glass theme.
hl.bind("SUPER + A", hl.dsp.exec_cmd("~/.config/viegphunt/mixer.sh"))
