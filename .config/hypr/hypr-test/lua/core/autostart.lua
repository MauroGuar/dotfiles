--- Session autostart for non-systemd tools launched once on Hyprland start.
--- Exits early when HYPR_TEST_MODE == "1" so nested verification never spawns duplicate apps.
--- Systemd/UWSM boundary: ashell.service (enable at cutover), dunst.service (D-Bus auto-activated),
--- and hyprpolkitagent.service (enabled) are managed by systemd and intentionally omitted here.
--- Dependencies: lua.vars, lua.lib.helpers, Hyprland global `hl`.

if os.getenv("HYPR_TEST_MODE") == "1" then
    return
end

local vars = require("lua.vars")
local helpers = require("lua.lib.helpers")

hl.on("hyprland.start", function()
    helpers.exec_app("swaybg -i " .. vars.wallpaper)
    helpers.exec_app("copyq --start-server")
end)
