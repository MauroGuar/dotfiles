# lua/core/

Hardware, compositor visuals, input, and session startup foundations for `hypr-test/`. Loaded first by [hyprland.lua](../../hyprland.lua) in the exact order below, before `lua/behavior/`.

## Files (Load Order)

| # | File | Responsibility | Dependencies |
| :--- | :--- | :--- | :--- |
| 1 | [monitors.lua](monitors.lua) | Configures `eDP-1` (`1920x1080@144` at `0x0`), `HDMI-A-1` (`1920x1080@100` at `1920x0`), and catch-all fallback (`output = ""`). | `lua.vars`, `hl` |
| 2 | [general.lua](general.lua) | Sets `general` gaps, borders, `layout = "dwindle"`, `allow_tearing = true`, `dwindle.preserve_split = true`, and `misc` options. | `hl` |
| 3 | [decoration.lua](decoration.lua) | Sets rounding, opacity, drop shadow, and kawase blur options. | `hl` |
| 4 | [animations.lua](animations.lua) | Sets `animations.enabled = false`, 6 curves (5 bezier, 1 spring), and 17 `hl.animation()` leaf overrides. | `hl` |
| 5 | [input.lua](input.lua) | Sets global keyboard (`es`), pointer, and touchpad options plus per-device Wacom tablet rules. | `lua.vars`, `hl` |
| 6 | [autostart.lua](autostart.lua) | Registers `hyprland.start` to launch non-systemd session tools (`swaybg`, `copyq`) unless `HYPR_TEST_MODE == "1"`. | `lua.vars`, `lua.lib.helpers`, `hl` |

## Key Notes

- **`monitors.lua`:** Keep the catch-all `output = ""` (`mode = "preferred"`, `position = "auto"`, `scale = 1`) last so it only matches outputs without an explicit rule above (`vars.monitors.laptop` / `vars.monitors.external`).
- **`general.lua`:** `allow_tearing = true` is the master switch paired with `immediate = true` window rules in `lua/behavior/rules.lua`. `misc.force_default_wallpaper = 1` disables default anime wallpapers. Omits `debug.disable_logs` (default `true`) and unused `master`/`scrolling` layout blocks.
- **`decoration.lua`:** `rounding_power = 5` yields a smoother squircle (`2.0` circular, `4.0` standard squircle). Omits the legacy commented blur preset and invalid `wezterm-blur` layer rule (layer rules match namespace, not class).
- **`animations.lua`:** `animations.enabled = false` is kept as a ready-to-flip master toggle. On Hyprland `0.57.2`, `hl.animation()` strictly requires `bezier` or `spring` (rejects `curve`). The `"easy"` spring fixes the legacy `dampening` typo to `damping = 15.8273644` (~0.94 zeta); leaf `speed` values are in deciseconds (`1` = 100ms).
- **`input.lua`:** Configures both enumerated Wacom libinput names (`wacom-one-by-wacom-s-pen` and `wacom-one-by-wacom-s-pen-1`) mapped to `vars.monitors.external` with `left_handed = true`.

## UWSM & Systemd Boundary

- `autostart.lua` starts only tools without systemd user units: `swaybg -i <vars.wallpaper>` and `copyq --start-server`, launched via `helpers.exec_app()` (`uwsm-app --`) on `hyprland.start`.
- `ashell.service` (systemd user unit, enabled at cutover), `dunst.service` (D-Bus auto-activated), and `hyprpolkitagent.service` (enabled) are managed by systemd/UWSM and intentionally absent from `autostart.lua`.
- When `os.getenv("HYPR_TEST_MODE") == "1"`, `autostart.lua` returns early before registering `hyprland.start` so nested verification runs never spawn duplicate apps.
