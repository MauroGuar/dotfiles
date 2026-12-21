# lua/lib/

Shared stateless helper modules for `~/.config/hypr/`. Importing modules here has zero side effects; the Hyprland global `hl` is accessed only when helper functions are invoked.

## Files & API

| File | Responsibility |
| :--- | :--- |
| [helpers.lua](helpers.lua) | UWSM `uwsm-app --` launch wrappers and batch keybind registration enforcing non-empty action-only descriptions. |

### `helpers.lua`

| Function | Parameters | Returns | Behavior |
| :--- | :--- | :--- | :--- |
| `helpers.app(cmd)` | `cmd: string` | `HL.Dispatcher` | Returns `hl.dsp.exec_cmd("uwsm-app -- " .. cmd)`. |
| `helpers.exec_app(cmd)` | `cmd: string` | — | Calls `hl.exec_cmd("uwsm-app -- " .. cmd)`. |
| `helpers.register_binds(binds)` | `binds: BindSpec[]` | — | Asserts `type(entry.description) == "string" and entry.description ~= ""`, shallow-copies `entry.flags` without mutating the caller's table, sets `opts.description = entry.description`, and calls `hl.bind(entry.keys, entry.action, opts)`. |

### `BindSpec`

| Field | Type | Description |
| :--- | :--- | :--- |
| `keys` | `string` | Key chord passed to `hl.bind()` (e.g. `"SUPER + Return"`). |
| `action` | `HL.Dispatcher\|fun(): any` | Hyprland dispatcher table or Lua callback. |
| `description` | `string` | Mandatory action-only description (never repeat keys). |
| `flags?` | `HL.BindOptions` | Optional bind flags (`locked`, `repeating`, `mouse`, etc.). |

## UWSM Launch Boundary

- Use `helpers.app()` / `helpers.exec_app()` (`uwsm-app --`) for GUI apps so UWSM places them in systemd app units rather than inside the compositor's unit.
- Keep quick CLI controls, `uwsm stop`, and shell pipelines on raw `hl.dsp.exec_cmd()`.

## Excluded Legacy Helpers

Legacy monitor helpers were dropped in favor of native `monitor = "+1"`.
