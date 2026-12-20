# Hyprland Modular Lua Configuration

Sandbox configuration targeting **Hyprland `0.57.2`** on **CachyOS (Arch Linux)** managed by **UWSM `0.27.3`**. Verified through `T17` (Tier 0+1+2+3, commit `c36aa96`), pending manual cutover from `~/.config/hypr/hypr-test/` to `~/.config/hypr/`.

## Architecture & Design Principles

- **Flat explicit entry point:** [hyprland.lua](hyprland.lua) issues 11 explicit `require()` calls in deterministic order — no dynamic loader loops or nested `init.lua` tables.
- **14 `.lua` files total:** `hyprland.lua`, `lua/vars.lua`, `lua/lib/helpers.lua`, 6 modules under `lua/core/`, and 5 modules under `lua/behavior/`.
- **Minimal surface area:** No `local.lua`, no `env.lua` (UWSM owns environment variables), and no `plugins.lua`.
- **Self-documenting config:** `lua/vars.lua` and `lua/lib/helpers.lua` carry LuaCATS annotations (checked against `/usr/share/hypr/stubs/hl.meta.lua` via `.vscode/settings.json`); all 54 keybinds declare action-only descriptions, and all 8 window rules declare unique semantic `name` fields.

## Directory Map

```text
hypr-test/
├── hyprland.lua                # Flat explicit 11-module require() entry point
├── README.md                   # Architecture, load order, UWSM boundary, verification, cutover
└── lua/
    ├── vars.lua                # Centralized constants (mods, apps, monitors, wallpaper, ws count)
    ├── lib/
    │   ├── README.md           # Helper API & UWSM launch boundary
    │   └── helpers.lua         # uwsm-app wrappers + description-checked bind registration
    ├── core/
    │   ├── README.md           # Core module overview & systemd/autostart boundary
    │   ├── monitors.lua        # eDP-1, HDMI-A-1, and catch-all fallback (output = "")
    │   ├── general.lua         # Gaps, borders, dwindle, allow_tearing, misc
    │   ├── decoration.lua      # Rounding, opacity, shadow, blur
    │   ├── animations.lua      # Master toggle (false), 6 curves (5 bezier, 1 spring), 17 leaves
    │   ├── input.lua           # Keyboard (es), pointer, touchpad, Wacom tablet rules
    │   └── autostart.lua       # HYPR_TEST_MODE-guarded swaybg & copyq startup
    └── behavior/
        ├── README.md           # Behavior overview, lifecycle split, bind & rule summary
        ├── rules.lua           # 8 uniquely named hl.window_rule() definitions
        ├── workspaces.lua      # Idempotent per-monitor 1..10 rules + 20 workspace binds
        ├── keybinds.lua        # 34 non-workspace binds (apps, windows, monitors, media, Discord)
        ├── gestures.lua        # 3-finger horizontal workspace swipe
        └── events.lua          # Load-time reload hook + 3 hl.on() lifecycle subscriptions
```

- **Module docs:** [lua/lib/README.md](lua/lib/README.md) · [lua/core/README.md](lua/core/README.md) · [lua/behavior/README.md](lua/behavior/README.md)
- **Direct imports:** [lua/vars.lua](lua/vars.lua) and [lua/lib/helpers.lua](lua/lib/helpers.lua) are pure data/utility modules required directly by consumer modules (cached in `package.loaded`), not listed in `hyprland.lua`.
- **Totals:** 14 `.lua` files · 11 `hyprland.lua` `require()` entries · 6 curves / 17 animation leaves · 8 named window rules · 54 binds (`20` workspace + `34` keybinds, 100% described).

## Load Order

[hyprland.lua](hyprland.lua) loads runtime modules in this exact sequence:

| # | Module | Why Order Matters |
| :--- | :--- | :--- |
| 1 | [lua/core/monitors.lua](lua/core/monitors.lua) | Declares physical layouts and catch-all `output = ""` before input mapping or workspace placement. |
| 2 | [lua/core/general.lua](lua/core/general.lua) | Establishes base layout (`dwindle`), borders/gaps, `misc`, and `allow_tearing = true` paired with tearing rules. |
| 3 | [lua/core/decoration.lua](lua/core/decoration.lua) | Applies rounding, opacity, shadow, and blur visuals. |
| 4 | [lua/core/animations.lua](lua/core/animations.lua) | Defines curves (`bezier`/`spring`) and 17 animation leaves behind `animations.enabled = false`. |
| 5 | [lua/core/input.lua](lua/core/input.lua) | Configures global input and binds Wacom tablet devices to `vars.monitors.external`. |
| 6 | [lua/core/autostart.lua](lua/core/autostart.lua) | Registers `hyprland.start` for non-systemd tools unless `HYPR_TEST_MODE == "1"`. |
| 7 | [lua/behavior/rules.lua](lua/behavior/rules.lua) | Registers all 8 named window rules before workspace/session startup. |
| 8 | [lua/behavior/workspaces.lua](lua/behavior/workspaces.lua) | Defines `apply_for_monitor`, `clear_monitor`, `apply_all`, and registers 20 workspace binds. |
| 9 | [lua/behavior/keybinds.lua](lua/behavior/keybinds.lua) | Registers all 34 non-workspace binds via `helpers.register_binds()`. |
| 10 | [lua/behavior/gestures.lua](lua/behavior/gestures.lua) | Registers the 3-finger horizontal workspace gesture. |
| 11 | [lua/behavior/events.lua](lua/behavior/events.lua) | Loaded last: runs synchronous `workspaces.apply_all()` (for `hyprctl reload`) and attaches `hyprland.start`, `monitor.added`, and `monitor.removed` hooks. |

## UWSM & Systemd Boundary

- **Environment variables:** Owned strictly by UWSM — never call `hl.env()` in this config.
  - `~/.config/uwsm/env` — shared toolkit/NVIDIA/Qt/Electron/cursor settings.
  - `~/.config/uwsm/env-hyprland` — Hyprland-specific cursor variable (`HYPRCURSOR_SIZE`).
  - `~/.config/uwsm/env.d/secrets` — local-only (`0600`), ignored by `~/.gitignore`.
- **Systemd user units (excluded from `autostart.lua`):**
  - `hyprpolkitagent.service` — `enabled`.
  - `dunst.service` — `static` (D-Bus auto-activated).
  - `ashell.service` — `disabled` during Phase 2; enable during cutover below.
- **Autostart (`lua/core/autostart.lua`):** Starts only `swaybg` and `copyq --start-server` via `helpers.exec_app()` (`uwsm-app --`), and returns early without registering `hyprland.start` when `os.getenv("HYPR_TEST_MODE") == "1"` so nested tests never spawn duplicate apps.
- **Keybind launch boundary (`lua/lib/helpers.lua`, `lua/behavior/keybinds.lua`):**
  - **`uwsm-app --` via `helpers.app()` / `helpers.exec_app()`:** 6 GUI app/launcher binds (`ghostty`, `nemo`, `zen-browser`, `code`, `rofi -show drun`, `normcap`).
  - **Raw `hl.dsp.exec_cmd()`:** 15 binds — 12 fast hardware/CLI controls (`brightnessctl`, `wpctl`, `playerctl`), `copyq show` (daemon IPC), `uwsm stop` (graceful session exit), and `grim - | satty -f - ...` (shell stdin pipe cannot cross `uwsm-app` systemd scopes).

## Verification

Run from `~/.config/hypr/` using `.agents/skills/hypr-verify/scripts/verify_hypr.sh`. Status lines (`PASS`/`FAIL`) go to `stderr`; query or command output goes to `stdout`, and extra arguments are forwarded verbatim to `hyprctl -i "$TEST_SIG"`.

```bash
SCRIPT=".agents/skills/hypr-verify/scripts/verify_hypr.sh"

"$SCRIPT" syntax                                         # Tier 0: luac -p across all 14 .lua files
"$SCRIPT" verify                                         # Tier 0 + Tier 1: Hyprland --verify-config
"$SCRIPT" ipc -j binds | jq 'length'                     # Tier 0 + Tier 2: nested Hyprland IPC (stdout only)
"$SCRIPT" full --batch "getoption general.allow_tearing ; getoption animations.enabled"  # Tier 0+1+2 (default)
"$SCRIPT" run bash -c 'hyprctl -i "$HYPR_TEST_SIG" -j workspacerules | jq length'       # Tier 0+2 custom command
```

- **Post-cutover override:** Pass `HYPR_TEST_DIR="$HOME/.config/hypr"` to verify the live directory after moving files out of `hypr-test/`.
- **Hyprland `0.57.2` quirks:**
  - `hl.animation()` strictly requires `bezier` or `spring` keys (rejects `curve`).
  - `hyprctl -j binds` stores Lua registry ref IDs in `.arg` rather than command strings; assert `uwsm-app --` / `uwsm stop` / raw-pipe strings in Tier 0 Lua stubs and assert counts, descriptions, and flags in Tier 2 `-j binds | jq`.
- **Latest integration result (`T17`, `c36aa96`):** `PASS [Tier 0+1+2+3]` — 14 files, 0 `configerrors` (boot + reload), 54/54 binds described, 21/35 animation leaves overridden (`spring:easy` + 5 custom beziers), headless hotplug `workspacerules` `10 -> 20`, `monitor = "+1"` wraparound verified, user-confirmed Tier 3 nested preview, `graphical-session.target` active.

## Cutover Checklist (Future Manual Steps — Not Executed)

1. Back up legacy `~/.config/hypr/hyprland.lua` and `~/.config/hypr/modules/` outside `~/.config/hypr/`.
2. Move `hypr-test/` contents (`hyprland.lua`, `README.md`, `lua/`) into `~/.config/hypr/`, preserving `AGENTS.md`, `.agents/`, `.vscode/` (and empty `plugins/` if desired), then remove the empty `hypr-test/` directory.
3. Review `status --short` in the bare dotfiles repo (`$HOME/.dotfiles.git/`), update tracked paths for the move (leaving unrelated local edits untouched), and commit locally.
4. Enable and start the bar service:
   ```bash
   systemctl --user enable --now ashell.service
   ```
5. Restart the UWSM session (`uwsm stop`, then log back in) and verify:
   - `hyprctl configerrors` prints no errors.
   - `ashell`, `swaybg`, and `copyq` are running, and `graphical-session.target` is active.
   - Workspaces (`1..10` per monitor), keybinds, monitor hotplug, and `hyprctl reload` behave as expected.
