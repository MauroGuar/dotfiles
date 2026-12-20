--- Window decoration options: rounding, opacity, drop shadows, and kawase blur.
--- Loaded after general.lua in hyprland.lua; omits legacy commented blur preset
--- and dead/invalid wezterm-blur layer rule (layer rules match namespace, not class).
--- Dependencies: Hyprland global `hl`.

hl.config({
    decoration = {
        rounding = 10,
        -- Smoother squircle curve; 2.0 is circular, 4.0 is a standard squircle.
        rounding_power = 5,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },
        blur = {
            enabled = true,
            ignore_opacity = true,
            size = 10,
            passes = 4,
            new_optimizations = true,
            xray = false,
            vibrancy = 0.17,
            vibrancy_darkness = 0.0,
            brightness = 1.0,
            contrast = 0.6,
            noise = 0.0,
        },
    },
})
