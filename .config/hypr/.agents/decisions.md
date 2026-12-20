# Hyprland Architecture Decisions Log

Permanent record of settled architectural conventions, tool boundaries, and rejected alternatives for `~/.config/hypr/` (Hyprland `0.57.2`, UWSM `0.27.3`).

### D-01 — Three-tier modular layout
- **Decision:** Organize Lua code into `lua/vars.lua`, `lua/lib/`, `lua/core/`, and `lua/behavior/`, keeping `monitors.lua` separate from `input.lua` and `decoration.lua` separate from `animations.lua`.
- **Why:** Isolates pure data, stateless helpers, system/visual foundations, and interactive behavior so each concern changes without unintended coupling.
- **Constraint:** Place new modules inside the matching tier; do not merge unrelated domains back into combined files.

### D-02 — Flat, explicit `require()` entry point
- **Decision:** `hyprland.lua` loads modules via a flat, explicit, ordered sequence of `require()` statements; `lua.vars` and `lua.lib.helpers` are required directly by consumers.
- **Why:** Guarantees deterministic load order and immediate failure on broken imports.
- **Constraint:** No dynamic directory scanners, wildcard `require("./lua/*")`, `pcall` loader loops, or `init.lua` barrel files.

### D-03 — Personal-only scope
- **Decision:** Keep the config tailored to this machine with no multi-host override layer or plugin scaffolding; `.gitignore`, `.luarc.json`, and `.vscode/settings.json` stay outside Lua module scope.
- **Why:** Speculative extensibility adds indirection with zero single-user value.
- **Constraint:** Do not add `local.lua`, `local_vars.lua`, `custom/` overrides, or `plugins.lua` placeholders.

### D-04 — UWSM & systemd own env, daemons, and session exit
- **Decision:** `~/.config/uwsm/env` and `env-hyprland` (plus git-ignored `env.d/secrets`, `chmod 600`) own environment variables; `systemctl --user` owns compositor-adjacent units (`hyprpolkitagent`, D-Bus `dunst`, `ashell`); `uwsm stop` exits the session.
- **Why:** Keeps session environment, daemon lifecycle, and graceful teardown under UWSM/systemd instead of duplicating them inside Hyprland.
- **Constraint:** Do not add `lua/core/env.lua`, call `hl.env()`, spawn systemd-managed daemons from Lua, or read/commit secret values.

### D-05 — `uwsm-app --` wrapper boundary & rule-free `helpers.app()`
- **Decision:** `lua/lib/helpers.lua` exports `helpers.app(cmd)` (`hl.dsp.exec_cmd("uwsm-app -- " .. cmd)`) and `helpers.exec_app(cmd)` (`hl.exec_cmd("uwsm-app -- " .. cmd)`) for GUI apps; raw `hl.dsp.exec_cmd()` handles fast CLI controls (`brightnessctl`, `wpctl`, `playerctl`), daemon IPC (`copyq show`), `uwsm stop`, and shell stdin pipes (`grim - | satty`).
- **Why:** Places GUI apps in systemd scopes via `uwsm-app --` while avoiding scope overhead and broken stdin pipes for CLI/piped commands.
- **Constraint:** `helpers.app(cmd)` intentionally omits a `rules` parameter; window behavior belongs in `lua/behavior/rules.lua` via `class`/`title` matching.

### D-06 — Split runtime `hl.on(...)` hooks from guarded `autostart.lua`
- **Decision:** Runtime `hl.on(...)` listeners live in `lua/behavior/events.lua` (not `hooks.lua`); session startup stays isolated in `lua/core/autostart.lua` behind an early `if os.getenv("HYPR_TEST_MODE") == "1" then return end` guard.
- **Why:** Prevents nested verification sessions from spawning duplicate apps and keeps ongoing compositor lifecycle logic distinct from one-shot startup.
- **Constraint:** Only launch tools lacking systemd units from `autostart.lua`, and keep the `HYPR_TEST_MODE` guard at the top of the file.

### D-07 — Mandatory bind descriptions, loop/helper registration & named rules
- **Decision:** Register grouped binds through `helpers.register_binds()`, generate repetitive binds with Lua loops, attach action-only `{ description = "..." }` flags to every `hl.bind()`, and set a unique semantic `name = "..."` on every window/layer rule.
- **Why:** `register_binds()` asserts non-empty descriptions at load time, keeping binds and rules machine-readable and self-documenting without duplicate boilerplate.
- **Constraint:** Never repeat the key combination inside a bind description or adjacent comment, and never omit `name` on `hl.window_rule()` or `hl.layer_rule()`.

### D-08 — Module READMEs, LuaCATS & minimal inline comments
- **Decision:** Maintain root `~/.config/hypr/README.md` plus per-folder `README.md` files (`lua/lib/`, `lua/core/`, `lua/behavior/`), concise `---` file headers, full LuaCATS annotations on `vars.lua` and `helpers.lua`, and high-signal inline comments only.
- **Why:** Keeps architecture discoverable and typed for `lua-language-server` without bloating declarative config files.
- **Constraint:** No decorative ASCII banner boxes, no redundant comments restating obvious keys, and no column-aligned trailing comments.

### D-09 — Per-monitor workspace IDs & reload-safe lifecycle
- **Decision:** Assign each monitor an independent range (`mnt.id * vars.workspaces_per_monitor + i`, displayed `1..10`) in `lua/behavior/workspaces.lua` with a per-load `applied_monitors` map; `lua/behavior/events.lua` runs `apply_all()` at load and subscribes to `hyprland.start`, `monitor.added`, and `monitor.removed`.
- **Why:** Survives `hyprctl reload` (where `hyprland.start` does not re-fire) and monitor hotplug/unplug without fragile external state.
- **Constraint:** Do not reintroduce `/tmp` sentinel files, timer-based startup delays, or `print()` debug output.

### D-10 — Native relative monitor cycling & catch-all fallback
- **Decision:** Cycle focus and windows across monitors with native `monitor = "+1"` (wraparound verified on Hyprland `0.57.2`), and keep a catch-all `output = ""` (`mode = "preferred"`, `position = "auto"`) rule in `lua/core/monitors.lua`.
- **Why:** Eliminates custom Lua monitor-lookup helpers and ensures unknown or hotplugged outputs initialize cleanly without errors.
- **Constraint:** Keep the `output = ""` fallback rule last in `monitors.lua`, and do not restore the dropped legacy helpers (`findMonitorByName`, `findMonitorByNameIdx`, `getNextMonitor`, `monitorsTableStr`).

### D-11 — Pure-data `lua/vars.lua` & bare app commands
- **Decision:** Keep `lua/vars.lua` a pure Lua data table with zero `hl.*` calls, build paths from `os.getenv("HOME")` (no hardcoded username), and store bare app names such as `"code"` without Ozone or toolkit flags.
- **Why:** Allows standalone Lua tests to load constants without mocking `hl` and keeps toolkit environment policy centralized in `~/.config/uwsm/env`.
- **Constraint:** Do not reference `hl.*`, hardcode `/home/<user>`, or embed env-managed flags inside `vars.lua`.

### D-12 — Single active layout (`dwindle` only)
- **Decision:** Configure only the active `dwindle` layout block in `lua/core/general.lua`.
- **Why:** Keeps layout configuration truthful to what actually runs and avoids dead option drift.
- **Constraint:** Omit unused `master` and `scrolling` blocks unless the active layout changes.

### D-13 — Hyprland `0.57.2` Lua animation & `binds` IPC constraints
- **Decision:** Specify `bezier` or `spring` on `hl.animation()` and `damping` on spring curves; assert bind command strings in Tier 0 Lua stubs and counts/descriptions/flags in Tier 2 `hyprctl -j binds`.
- **Why:** Verified on `0.57.2`: `hl.animation()` rejects `curve`, spring curves reject `dampening`, and `hyprctl -j binds` exposes Lua registry ref IDs in `.arg` instead of command strings.
- **Constraint:** Re-verify these quirks before changing them on a newer Hyprland release.

## How to Maintain This File

- **Add** a new `D-XX` entry when adopting a durable convention, changing a tool boundary, or rejecting an architectural alternative (never for routine preference tweaks, keybind lists, or task status).
- **Update** an existing entry in place only for minor factual clarifications (e.g., an exact binary or API rename).
- **Supersede** a reversed decision rather than deleting history: mark the old entry `Superseded by D-XX` and add the replacement as the next `D-XX` number.
