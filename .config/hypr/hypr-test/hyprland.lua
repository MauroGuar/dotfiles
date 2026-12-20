--- Modular Hyprland configuration entry point (sandbox under ~/.config/hypr/hypr-test/).
--- Uses a flat, explicit require() sequence with deterministic load order (no loader loops;
--- env vars are owned by UWSM, and no local.lua or plugins.lua files are loaded).
--- Incremental migration bootstrap: subsequent tickets append one require() line in spec order.

require("lua.core.monitors")
require("lua.core.general")
require("lua.core.decoration")
require("lua.core.animations")
require("lua.core.input")
require("lua.core.autostart")
require("lua.behavior.rules")
require("lua.behavior.workspaces")
require("lua.behavior.keybinds")
require("lua.behavior.gestures")
require("lua.behavior.events")
