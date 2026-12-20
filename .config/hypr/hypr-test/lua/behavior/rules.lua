--- Named static and dynamic window rules (XWayland fixes, gaming tearing, app placement).
--- Loaded after lua/core/general.lua (which enables general.allow_tearing = true).
--- Dependencies: Hyprland global `hl`.

-- Global / XWayland fixes
hl.window_rule({
    name = "suppress-maximize-events",
    match = {
        class = ".*",
    },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        -- RE2 `^$` matches empty class/title XWayland ghost windows created during drags.
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

-- Gaming tearing (paired with general.allow_tearing = true in lua/core/general.lua)
hl.window_rule({
    name = "minecraft-tearing",
    match = {
        class = ".*Minecraft.*",
    },
    immediate = true,
})

hl.window_rule({
    name = "factorio-tearing",
    match = {
        class = "factorio",
    },
    immediate = true,
})

-- App placement
hl.window_rule({
    name = "move-hyprland-run",
    match = {
        class = "hyprland-run",
    },
    move = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name = "copyq-float",
    match = {
        class = "com.github.hluk.copyq",
    },
    float = true,
    size = "650 600",
    -- Top-right corner of the active monitor, 35px below the top edge (bar clearance).
    move = "monitor_w-window_w-0 35",
})

hl.window_rule({
    name = "satty-screenshot-ws",
    match = {
        class = "com.gabm.satty",
    },
    -- `m~10` selects the 10th workspace on the current monitor (1-indexed absolute query).
    workspace = "m~10",
})

hl.window_rule({
    name = "xournalpp-cheatsheet-float",
    match = {
        class = "^xournalpp-cheatsheet$",
    },
    float = true,
    center = true,
})
