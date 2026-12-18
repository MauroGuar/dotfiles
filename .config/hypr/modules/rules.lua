---------------
---- RULES ----
---------------
hl.window_rule({
    -- Ignore maximize requests from all apps.
    name = "suppress-maximize-events",
    match = {
        class = ".*"
    },

    suppress_event = "maximize"
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false
    },

    no_focus = true
})

hl.window_rule({
    name = "move-hyprland-run",
    match = {
        class = "hyprland-run"
    },

    move = "20 monitor_h-120",
    float = true
})

hl.window_rule({
    match = {
        class = ".*Minecraft.*"
    },
    immediate = true
})

hl.window_rule({
    match = {
        class = "factorio"
    },
    immediate = true
})

hl.window_rule({
    name = "copyq-float",
    match = {
        class = "com.github.hluk.copyq"
    },
    float = true,
    size = "650 600",
    move = "monitor_w-window_w-0 35"
})

hl.window_rule({
    name = "satty-screenshot-ws",
    match = {
        class = "com.gabm.satty"
    },
    workspace = "m~10"
})

hl.window_rule({
    name = "xournalpp-cheatsheet-float",
    match = {
        class = "^xournalpp-cheatsheet$"
    },
    float = true,
    center = true
})
