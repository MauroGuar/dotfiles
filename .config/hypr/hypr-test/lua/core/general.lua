--- Core layout, borders, gaps, tearing master toggle, dwindle, and misc options.
--- Loaded after monitors.lua in hyprland.lua; omits debug.disable_logs (default true)
--- and unused master/scrolling layout blocks.
--- Dependencies: Hyprland global `hl`.

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 5,
        border_size = 2,
        col = {
            active_border = {
                colors = { "rgba(6a3fc7ee)", "rgba(35265ffc)", "rgba(b6a4f8f0)" },
                angle = 315,
            },
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = false,
        -- Master switch paired with immediate = true window rules in lua/behavior/rules.lua.
        allow_tearing = true,
        layout = "dwindle",
    },
    dwindle = {
        preserve_split = true,
    },
    misc = {
        -- Disables default anime wallpapers.
        force_default_wallpaper = 1,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
})
