--- Centralized Hyprland lifecycle event hub for per-monitor workspace rules.
--- Runs apply_all() synchronously on load (for hyprctl reload, where hyprland.start does not re-fire)
--- and subscribes to hyprland.start, monitor.added, and monitor.removed via hl.on().
--- Startup app launches stay isolated in lua/core/autostart.lua behind HYPR_TEST_MODE.
--- Loaded last in hyprland.lua. Dependencies: lua.behavior.workspaces, Hyprland global `hl`.

local workspaces = require("lua.behavior.workspaces")

-- hyprland.start does not re-fire on hyprctl reload.
workspaces.apply_all()

hl.on("hyprland.start", workspaces.apply_all)
hl.on("monitor.added", workspaces.apply_for_monitor)
hl.on("monitor.removed", workspaces.clear_monitor)
