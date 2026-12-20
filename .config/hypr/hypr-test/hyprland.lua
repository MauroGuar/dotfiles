--- Modular Hyprland configuration entry point (sandbox under ~/.config/hypr/hypr-test/).
--- Uses a flat, explicit require() sequence with deterministic load order (no loader loops;
--- env vars are owned by UWSM, and no local.lua or plugins.lua files are loaded).
--- lua.vars and lua.lib.helpers are required directly by consumer modules.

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
