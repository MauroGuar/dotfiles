--- Non-workspace keybinds (34 binds) registered via helpers.register_binds().
--- UWSM boundary: GUI apps use helpers.app() (`uwsm-app -- `); fast CLI controls,
--- copyq IPC, `uwsm stop`, and shell-piped `grim | satty` stay on raw hl.dsp.exec_cmd().
--- Dependencies: lua.vars, lua.lib.helpers, Hyprland global `hl`.

local vars = require("lua.vars")
local helpers = require("lua.lib.helpers")

local mouse_flags = { mouse = true }
local locked_flags = { locked = true }
local locked_repeat_flags = { locked = true, repeating = true }

local brightness_up = "brightnessctl -n0 -e4 set 5%+ && ashell msg brightness-up"
local brightness_down = "brightnessctl -n0 -e4 set 5%- && ashell msg brightness-down"

helpers.register_binds({
    -- Applications
    {
        keys = vars.mod .. " + Return",
        action = helpers.app(vars.apps.terminal),
        description = "Open terminal",
    },
    {
        keys = vars.mod .. " + E",
        action = helpers.app(vars.apps.file_manager),
        description = "Open file manager",
    },
    {
        keys = vars.mod .. " + F1",
        action = helpers.app(vars.apps.browser),
        description = "Open web browser",
    },
    {
        keys = vars.mod .. " + C",
        action = helpers.app(vars.apps.editor_gui),
        description = "Open code editor",
    },

    -- Windows
    {
        keys = vars.mod .. " + Q",
        action = hl.dsp.window.close(),
        description = "Close active window",
    },
    {
        keys = vars.mod .. " + F",
        action = hl.dsp.window.fullscreen({ action = "toggle" }),
        description = "Toggle fullscreen",
    },
    {
        keys = vars.mod .. " + V",
        action = hl.dsp.window.float({ action = "toggle" }),
        description = "Toggle floating",
    },
    {
        keys = vars.mod .. " + H",
        action = hl.dsp.focus({ direction = "left" }),
        description = "Focus window left",
    },
    {
        keys = vars.mod .. " + L",
        action = hl.dsp.focus({ direction = "right" }),
        description = "Focus window right",
    },
    {
        keys = vars.mod .. " + K",
        action = hl.dsp.focus({ direction = "up" }),
        description = "Focus window up",
    },
    {
        keys = vars.mod .. " + J",
        action = hl.dsp.focus({ direction = "down" }),
        description = "Focus window down",
    },
    -- mouse:272 = LMB
    {
        keys = vars.mod .. " + mouse:272",
        action = hl.dsp.window.drag(),
        flags = mouse_flags,
        description = "Drag active window",
    },
    -- mouse:273 = RMB
    {
        keys = vars.mod .. " + mouse:273",
        action = hl.dsp.window.resize(),
        flags = mouse_flags,
        description = "Resize active window",
    },

    -- Monitors
    {
        keys = vars.mod .. " + " .. vars.alt .. " + N",
        action = hl.dsp.window.move({ monitor = "+1", follow = true }),
        description = "Move active window to next monitor",
    },
    {
        keys = vars.mod .. " + N",
        action = hl.dsp.focus({ monitor = "+1" }),
        description = "Focus next monitor",
    },

    -- Brightness
    {
        keys = vars.mod .. " + " .. vars.alt .. " + F6",
        action = hl.dsp.exec_cmd(brightness_up),
        flags = locked_repeat_flags,
        description = "Increase screen brightness",
    },
    {
        keys = vars.mod .. " + " .. vars.alt .. " + F5",
        action = hl.dsp.exec_cmd(brightness_down),
        flags = locked_repeat_flags,
        description = "Decrease screen brightness",
    },
    {
        keys = "XF86MonBrightnessUp",
        action = hl.dsp.exec_cmd(brightness_up),
        flags = locked_repeat_flags,
        description = "Increase screen brightness",
    },
    {
        keys = "XF86MonBrightnessDown",
        action = hl.dsp.exec_cmd(brightness_down),
        flags = locked_repeat_flags,
        description = "Decrease screen brightness",
    },

    -- Audio
    {
        keys = "XF86AudioRaiseVolume",
        action = hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 1%+ && ashell msg volume-up"),
        flags = locked_repeat_flags,
        description = "Increase audio volume",
    },
    {
        keys = "XF86AudioLowerVolume",
        action = hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%- && ashell msg volume-down"),
        flags = locked_repeat_flags,
        description = "Decrease audio volume",
    },
    {
        keys = "XF86AudioMute",
        action = hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle && ashell msg volume-toggle-mute"),
        flags = locked_repeat_flags,
        description = "Toggle audio output mute",
    },
    {
        keys = "XF86AudioMicMute",
        action = hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle && ashell msg microphone-toggle-mute"),
        flags = locked_repeat_flags,
        description = "Toggle microphone mute",
    },

    -- Media
    {
        keys = "XF86AudioNext",
        action = hl.dsp.exec_cmd("playerctl next"),
        flags = locked_flags,
        description = "Next media track",
    },
    {
        keys = "XF86AudioPause",
        action = hl.dsp.exec_cmd("playerctl play-pause"),
        flags = locked_flags,
        description = "Play or pause media",
    },
    {
        keys = "XF86AudioPlay",
        action = hl.dsp.exec_cmd("playerctl play-pause"),
        flags = locked_flags,
        description = "Play or pause media",
    },
    {
        keys = "XF86AudioPrev",
        action = hl.dsp.exec_cmd("playerctl previous"),
        flags = locked_flags,
        description = "Previous media track",
    },

    -- Utilities
    {
        keys = vars.mod .. " + D",
        action = helpers.app(vars.apps.menu),
        description = "Open application launcher",
    },
    -- uwsm stop gracefully tears down the session instead of hl.dsp.exit().
    {
        keys = vars.mod .. " + " .. vars.alt .. " + M",
        action = hl.dsp.exec_cmd("uwsm stop"),
        description = "Exit Hyprland session",
    },
    {
        keys = vars.mod .. " + X",
        action = hl.dsp.exec_cmd("copyq show"),
        description = "Toggle clipboard manager",
    },
    -- Raw exec_cmd: shell stdin pipe cannot cross uwsm-app systemd scopes.
    {
        keys = vars.mod .. " + " .. vars.shift .. " + S",
        action = hl.dsp.exec_cmd('grim - | satty -f - --copy-command wl-copy -o "~/Pictures/Screenshots/%Y-%m-%d_%H-%M-%S.png"'),
        description = "Capture and annotate screenshot",
    },
    {
        keys = vars.mod .. " + " .. vars.shift .. " + O",
        action = helpers.app("normcap --color='#c4a7e7' --screenshot-handler grim --clipboard-handler wlclipboard"),
        description = "Capture text with OCR",
    },

    -- Discord
    {
        keys = vars.ctrl .. " + " .. vars.alt .. " + L",
        action = hl.dsp.send_shortcut({
            mods = "CTRL SHIFT",
            key = "M",
            window = "class:^(discord)$",
        }),
        description = "Toggle Discord mute",
    },
    {
        keys = vars.ctrl .. " + " .. vars.alt .. " + P",
        action = hl.dsp.send_shortcut({
            mods = "CTRL SHIFT",
            key = "D",
            window = "class:^(discord)$",
        }),
        description = "Toggle Discord deafen",
    },
})
