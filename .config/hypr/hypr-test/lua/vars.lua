--- Centralized read-only configuration constants for lua/core/* and lua/behavior/*.
--- Pure Lua data table with zero hl.* runtime dependency so Tier 0 tests can load it standalone.
--- UWSM note: editor_gui omits Ozone flags because ~/.config/uwsm/env exports ELECTRON_OZONE_PLATFORM_HINT.

---@class HyprApps
---@field terminal string
---@field file_manager string
---@field menu string
---@field browser string
---@field editor_gui string

---@class HyprMonitors
---@field laptop string
---@field external string

---@class HyprVars
---@field mod string
---@field ctrl string
---@field shift string
---@field alt string
---@field apps HyprApps
---@field monitors HyprMonitors
---@field wallpaper string
---@field workspaces_per_monitor integer

---@type HyprVars
local vars = {
    mod = "SUPER",
    ctrl = "CTRL",
    shift = "SHIFT",
    alt = "ALT",
    apps = {
        terminal = "ghostty",
        file_manager = "nemo",
        menu = "rofi -show drun",
        browser = "zen-browser",
        editor_gui = "code",
    },
    monitors = {
        laptop = "eDP-1",
        external = "HDMI-A-1",
    },
    wallpaper = (os.getenv("HOME") or "") .. "/Pictures/Wallpapers/purple-storm.jpg",
    workspaces_per_monitor = 10,
}

return vars
