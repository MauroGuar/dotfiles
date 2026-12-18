-- Import internal variables
local ivf = require("modules.internalVarsAndFunc")

---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER"
local ctrl = "CTRL"
local shift = "SHIFT"
local alt = "ALT"

-- **** OPEN PROGRAMS **** --
-- SP + Return = Open Terminal
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(ivf.terminal))

-- SP + E = Open File Manager
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(ivf.fileManager))

-- SP + F1 = Open Browser
hl.bind(mainMod .. " + F1", hl.dsp.exec_cmd(ivf.browser))

-- SP + C = Open GUI Editor
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(ivf.editorGui))
-- ** End OPEN PROGRAMS ** --

--

-- **** WINDOW MANAGEMENT **** --
-- SP + Q = Close Window
hl.bind(mainMod .. " + Q", hl.dsp.window.close())

-- SP + F = Toggle Fullscreen Mode
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({
    action = "toggle"
}))

-- SP + V = Toggle Floating Mode
hl.bind(mainMod .. " + V", hl.dsp.window.float({
    action = "toggle"
}))

-- SP + H/L/K/J = Move Focus Left/Right/Up/Down
hl.bind(mainMod .. " + H", hl.dsp.focus({
    direction = "left"
}))
hl.bind(mainMod .. " + L", hl.dsp.focus({
    direction = "right"
}))
hl.bind(mainMod .. " + K", hl.dsp.focus({
    direction = "up"
}))
hl.bind(mainMod .. " + J", hl.dsp.focus({
    direction = "down"
}))

-- SP + Mouse:272/Mouse:273 = Drag/Resize Window (Resize only works with floating windows) 
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), {
    mouse = true
})
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), {
    mouse = true
})

-- SP + ALT + N = Move Window to Next Monitor.
hl.bind(mainMod .. " + " .. alt .. " + N", function()
    local nextMonitor = ivf.getNextMonitor(hl.get_active_monitor().name)
    hl.dispatch(hl.dsp.window.move({
        monitor = nextMonitor,
        follow = true
    }))
end)

-- SP + N = Change Focus to Next Monitor
hl.bind(mainMod .. " + N", function()
    local nextMonitor = ivf.getNextMonitor(hl.get_active_monitor().name)
    hl.dispatch(hl.dsp.focus({
        monitor = nextMonitor
    }))
end)
-- ** End WINDOW MANAGEMENT ** --

--

-- **** SYSTEM CONTROLS MANAGEMENT **** ----
-- BRIGHTNESS
-- SP + ALT + F5/F6 = Decrease/Increase Brightness
hl.bind(mainMod .. " + " .. alt .. " + F6",
    hl.dsp.exec_cmd("brightnessctl -n0 -e4 set 5%+ && ashell msg brightness-up"), {
        locked = true,
        repeating = true
    })
hl.bind(mainMod .. " + " .. alt .. " + F5",
    hl.dsp.exec_cmd("brightnessctl -n0 -e4 set 5%- && ashell msg brightness-down"), {
        locked = true,
        repeating = true
    })
-- XF86MonBrightnessUp/XF86MonBrightnessDown = Decrease/Increase Brightness (if available)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -n0 -e4 set 5%+ && ashell msg brightness-up"), {
    locked = true,
    repeating = true
})
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -n0 -e4 set 5%- && ashell msg brightness-down"), {
    locked = true,
    repeating = true
})

-- AUDIO MEDIA KEYS
-- XF86AudioRaiseVolume/XF86AudioLowerVolume = Increase/Decrease Volume
hl.bind("XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 1%+ && ashell msg volume-up"), {
        locked = true,
        repeating = true
    })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%- && ashell msg volume-down"),
    {
        locked = true,
        repeating = true
    })
-- XF86AudioMute/XF86AudioMicMute = Mute/Unmute Audio Output/Input
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && ashell msg volume-toggle-mute"),
    {
        locked = true,
        repeating = true
    })
hl.bind("XF86AudioMicMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && ashell msg microphone-toggle-mute"), {
        locked = true,
        repeating = true
    })
-- XF86AudioNext/XF86AudioPause/XF86AudioPlay/XF86AudioPrev = Next/Play/Pause/Previous Track
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), {
    locked = true
})
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), {
    locked = true
})
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), {
    locked = true
})
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), {
    locked = true
})
-- ** End SYSTEM CONTROLS MANAGEMENT ** -- 

--

-- **** UTILITIES **** --
-- SP + D = Rofi drun
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(ivf.menu))

-- SP + ALT + M = Shutdown/Exit Hyprland
hl.bind(mainMod .. " + " .. alt .. " + M",
    hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- SP + X = Clipboard Manager (copyq)
hl.bind(mainMod .. " + X", hl.dsp.exec_cmd("copyq show"))

-- SP + SHIFT + S = Screenshot
hl.bind(mainMod .. " + " .. shift .. " + S",
    hl.dsp.exec_cmd('grim - | satty -f - --copy-command wl-copy -o "~/Pictures/Screenshots/%Y-%m-%d_%H-%M-%S.png"'))

-- SP + SHIFT + O = OCR Screenshot
hl.bind(mainMod .. " + " .. shift .. " + O",
    hl.dsp.exec_cmd("normcap --color='#c4a7e7' --screenshot-handler grim --clipboard-handler wlclipboard"))
-- ** End UTILITIES ** --

--

-- **** DISCORD **** --
-- CTRL + ALT + L = Toggle Mute
hl.bind(ctrl .. " + " .. alt .. " + L", hl.dsp.send_shortcut({
    mods = "CTRL SHIFT",
    key = "M",
    window = "class:^(discord)$"
}))

-- CTRL + ALT + P = Toggle Deafen
hl.bind(ctrl .. " + " .. alt .. " + P", hl.dsp.send_shortcut({
    mods = "CTRL SHIFT",
    key = "D",
    window = "class:^(discord)$"
}))
-- ** End DISCORD ** --
