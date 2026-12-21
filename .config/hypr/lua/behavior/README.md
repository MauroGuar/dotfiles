# lua/behavior/

Window rules, per-monitor workspaces, keybinds, trackpad gestures, and lifecycle event wiring for `~/.config/hypr/`. Loaded after `lua/core/` by [hyprland.lua](../../hyprland.lua) in the exact order below.

## Files (Load Order)

| # | File | Responsibility | Dependencies |
| :--- | :--- | :--- | :--- |
| 1 | [rules.lua](rules.lua) | Declares 8 uniquely named `hl.window_rule()` entries (XWayland fixes, gaming tearing, app placement). | `hl` |
| 2 | [workspaces.lua](workspaces.lua) | Manages idempotent per-monitor `1..10` workspace rules (`mnt.id * 10 + i`) and registers 20 workspace keybinds. | `lua.vars`, `lua.lib.helpers`, `hl` |
| 3 | [keybinds.lua](keybinds.lua) | Registers 34 non-workspace keybinds (apps, windows, monitors, brightness, audio, media, utilities, Discord). | `lua.vars`, `lua.lib.helpers`, `hl` |
| 4 | [gestures.lua](gestures.lua) | Declares the 3-finger horizontal trackpad workspace swipe (`hl.gesture()`). | `hl` |
| 5 | [events.lua](events.lua) | Runs load-time `workspaces.apply_all()` and wires `hyprland.start`, `monitor.added`, and `monitor.removed` hooks. | `lua.behavior.workspaces`, `hl` |

## Lifecycle Split (`workspaces.lua` ↔ `events.lua`)

- **`workspaces.lua`** owns workspace rule definitions, per-load state, and binds:
  - Uses ID scheme `mnt.id * vars.workspaces_per_monitor + i` (`mnt.id * 10 + i`), setting `default = (i == 1)`, `default_name = tostring(i)`, and `persistent = true`, and renames any workspace pre-created by `CMonitor::onConnect` before `monitor.added` fired via `hl.dsp.workspace.rename()`.
  - Tracks applied outputs in an in-memory `applied_monitors` table keyed by `mnt.name`, recreated fresh on every `hyprctl reload` (no `/tmp` sentinel file, no `print()` spam).
  - Exports `apply_for_monitor(mnt)`, `clear_monitor(mnt)` (drops the cache entry on unplug so re-plug re-applies cleanly), and `apply_all()`.
  - Registers 20 binds at load via `helpers.register_binds()` (`1..10` focus + move with `follow = true`; `i % 10` maps workspace 10 to `"0"`), resolving `hl.get_active_monitor()` live with a nil guard.
- **`events.lua`** owns non-autostart `hl.on()` subscriptions and reload triggering:
  - Calls `workspaces.apply_all()` synchronously on load to cover `hyprctl reload`, where `hyprland.start` does not re-fire.
  - Subscribes `hyprland.start` → `workspaces.apply_all`, `monitor.added` → `workspaces.apply_for_monitor`, and `monitor.removed` → `workspaces.clear_monitor`.
  - Startup app launches stay isolated in `lua/core/autostart.lua` behind `HYPR_TEST_MODE == "1"`.

## UWSM Keybind Boundary & Bind Summary

- **54 total binds** (`20` in `workspaces.lua` + `34` in `keybinds.lua`), 100% registered with action-only `{ description = "..." }` via `helpers.register_binds()`.
- **`helpers.app()` (`uwsm-app -- `):** 6 GUI app/launcher binds — terminal (`ghostty`), file manager (`nemo`), browser (`zen-browser`), code editor (`code`), launcher menu (`rofi`), and OCR (`normcap`).
- **Raw `hl.dsp.exec_cmd()`:** 15 binds:
  - Fast hardware/CLI controls: 4 brightness (`brightnessctl ... && ashell msg ...`), 4 audio (`wpctl ... && ashell msg ...`), and 4 media (`playerctl ...`).
  - `copyq show` (IPC to running daemon).
  - `uwsm stop` (graceful session teardown instead of `hl.dsp.exit()`).
  - `grim - | satty -f - ...` (shell stdin pipe cannot cross `uwsm-app` systemd scopes).
- **Other `keybinds.lua` binds (13):** 9 window controls (including `mouse:272` LMB drag and `mouse:273` RMB resize), 2 monitor binds using native `monitor = "+1"` (2-monitor wraparound verified in `T13`), and 2 Discord `hl.dsp.send_shortcut()` binds targeting `class:^(discord)$`.
- **Flags:** 12 `locked`, 8 `repeating` (brightness + audio), 2 `mouse`.

## Window Rules (`rules.lua`)

- All 8 `hl.window_rule()` calls carry unique semantic `name` fields: `suppress-maximize-events`, `fix-xwayland-drags`, `minecraft-tearing`, `factorio-tearing`, `move-hyprland-run`, `copyq-float`, `satty-screenshot-ws`, and `xournalpp-cheatsheet-float`.
- `minecraft-tearing` and `factorio-tearing` set `immediate = true` and pair with `general.allow_tearing = true` in `lua/core/general.lua`.
- Notable selectors/expressions: `^$` matches empty-class/title XWayland drag ghost windows; `monitor_w-window_w-0 35` anchors `copyq` top-right with 35px bar clearance; `m~10` sends `satty` to the 10th workspace on the current monitor.
