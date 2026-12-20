--- Physical display layout and catch-all hotplug fallback.
--- Loaded first in hyprland.lua so monitor geometry is established before workspace/window rules.
--- Dependencies: lua.vars (monitor port names) and Hyprland global `hl`.

local vars = require("lua.vars")

hl.monitor({
    output = vars.monitors.laptop,
    mode = "1920x1080@144",
    position = "0x0",
    scale = 1,
})

hl.monitor({
    output = vars.monitors.external,
    mode = "1920x1080@100",
    position = "1920x0",
    scale = 1,
})

-- Keep catch-all fallback last so it only matches outputs without an explicit rule above.
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})
