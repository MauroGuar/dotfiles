--- Global keyboard, pointer, and touchpad options plus per-device Wacom tablet rules.
--- Loaded after animations.lua in hyprland.lua; reuses vars.monitors.external.
--- Dependencies: lua.vars, Hyprland global `hl`.

local vars = require("lua.vars")

-- Global keyboard, mouse, and touchpad settings
hl.config({
    input = {
        kb_layout = "es",
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        kb_rules = "",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = false,
        },
    },
})

-- Wacom tablet mapping: both enumerated libinput names are configured so either binds cleanly.
hl.device({
    name = "wacom-one-by-wacom-s-pen",
    output = vars.monitors.external,
    left_handed = true,
})
hl.device({
    name = "wacom-one-by-wacom-s-pen-1",
    output = vars.monitors.external,
    left_handed = true,
})
