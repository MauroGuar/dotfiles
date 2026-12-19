---
name: hypr-verify
description: >-
  Runs fast, deterministic, non-hijacking verification of Hyprland Lua
  configuration changes inside ~/.config/hypr/hypr-test/ using luac syntax
  checks, Lua unit stubs, Hyprland --verify-config, and silent nested
  Hyprland IPC assertions (no screenshots). Use after editing any file in
  hypr-test/ or when planning ticket verification commands. Don't use for Git
  operations (use dotfiles-git) or modifying the live Hyprland session.
---

# Hyprland Lua Verification Skill

## Core Principles
- **Zero screenshots:** Never capture screenshots or perform visual inspection loops for routine validation.
- **Zero desktop hijacking:** Automated tests must never steal focus, alter your live workspace, mutate the live compositor (`hyprctl reload/eval` without `-i <test_sig>`), or leak into the active UWSM systemd/D-Bus session.
- **Black-box script execution:** Invoke `.agents/skills/hypr-verify/scripts/verify_hypr.sh` directly by mode/arguments. Run `verify_hypr.sh --help` if you need usage details—do not read the full script source unless the ticket specifically asks to edit it.
- **Autostart guard:** Ensure `hypr-test/lua/core/autostart.lua` exits early when `os.getenv("HYPR_TEST_MODE") == "1"` so nested tests never spawn duplicate GUI apps.

---

## Verification Tier Decision Tree

Pick the **lowest (fastest) tier** that proves the ticket's acceptance criteria:

| Tier       | Mechanism                                                                                         | Speed   | Hijacks System? | When to Use                                                                                                |
| :--------- | :------------------------------------------------------------------------------------------------ | :------ | :-------------- | :--------------------------------------------------------------------------------------------------------- |
| **Tier 0** | `luac -p` + standalone `lua` stub test                                                            | < 0.1 s | No              | Always run first; sufficient for `vars.lua`, `lib/helpers.lua`, pure Lua helpers, and event callback logic |
| **Tier 1** | `Hyprland --verify-config -c ~/.config/hypr/hypr-test/hyprland.lua`                               | ~0.5 s  | No              | Fast parse/API validation of declarative modules when no runtime IPC query is required                     |
| **Tier 2** | `verify_hypr.sh ipc` / `full` (silent nested Hyprland on `special:hyprtest` + `hyprctl -i <sig>`) | ~2–3 s  | No              | Verifying resolved options, binds, animations, rules, monitors, events, or full `hyprland.lua` boot        |
| **Tier 3** | Human visual / physical input test                                                                | Human   | **Yes**         | Touchpad `gestures.lua`, visual animation/blur feel, or final cutover. **MUST notify the user first.**     |

---

## Standard Invocation (Black-Box Script)

Script path: `.agents/skills/hypr-verify/scripts/verify_hypr.sh`

All `PASS`/`FAIL` status lines go to **stderr**, so **stdout** contains only raw `hyprctl` or command output (safely pipeable to `jq`). Extra arguments are forwarded verbatim (`"$@"`) without word-splitting.

```bash
SCRIPT=".agents/skills/hypr-verify/scripts/verify_hypr.sh"

# Tier 0 only (Lua syntax across all files in hypr-test/)
"$SCRIPT" syntax

# Tier 0 + Tier 1 (syntax + isolated Hyprland --verify-config)
"$SCRIPT" verify

# Tier 0 + Tier 2 (syntax + silent nested Hyprland + 0 configerrors)
"$SCRIPT" ipc

# Full automated check (Tier 0 + Tier 1 + Tier 2) with verbatim hyprctl args
"$SCRIPT" full getoption general.border_size
"$SCRIPT" full --batch "getoption general.gaps_in ; getoption general.allow_tearing"
"$SCRIPT" full -j binds | jq 'length'
"$SCRIPT" full -j animations | jq '.[1] | map(.name)'
"$SCRIPT" ipc repl 'return hl.get_config("general.border_size")'

# Multi-step isolated IPC check (exports HYPR_TEST_SIG and tears down cleanly)
"$SCRIPT" run bash -c '
  hyprctl -i "$HYPR_TEST_SIG" output create headless test-2 >/dev/null
  hyprctl -i "$HYPR_TEST_SIG" -j monitors | jq -e "length == 2"
'
```

### Nested Isolation Guarantees

`verify_hypr.sh` launches nested Hyprland inside the user's host session with:

* Hidden window placement via Lua dispatcher (`exec env ...` preserves PID for rule matching): `hl.dsp.exec_cmd("exec env ...", { workspace = "special:hyprtest silent", no_initial_focus = true })`
* Systemd / UWSM isolation (applied to both Tier 1 `--verify-config` and Tier 2): `HYPRLAND_NO_RT=1 HYPRLAND_NO_SD_NOTIFY=1 HYPRLAND_NO_SD_VARS=1 HYPRLAND_NO_SD_TARGET=1 HYPR_TEST_MODE=1`
* Guaranteed teardown: global `EXIT`/`INT`/`TERM` trap dispatches `hyprctl -i "$TEST_SIG" dispatch 'hl.dsp.exit()'` with a `kill "$TEST_PID"` fallback so zero nested instances leak.

---

## Per-Module Test Playbook

| Target Module                | Tier       | Recommended Verification                                                                                                                                                                     |
| ---------------------------- | ---------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `lua/vars.lua`               | Tier 0     | `verify_hypr.sh syntax` + `lua -e 'local v = dofile(os.getenv("HOME").."/.config/hypr/hypr-test/lua/vars.lua"); assert(type(v)=="table" and v.mod)'`                                         |
| `lua/lib/helpers.lua`        | Tier 0     | `verify_hypr.sh syntax` + inline `lua` stub mocking `hl.bind` / `hl.dsp.exec_cmd` / `hl.exec_cmd` to assert `uwsm-app -- ` prefixing and batch bind registration with description validation |
| `lua/core/general.lua`       | Tier 1 + 2 | `verify_hypr.sh full --batch "getoption general.layout ; getoption general.allow_tearing"`                                                                                                   |
| `lua/core/decoration.lua`    | Tier 1 + 2 | `verify_hypr.sh full --batch "getoption decoration.rounding ; getoption decoration.blur.enabled"`                                                                                            |
| `lua/core/animations.lua`    | Tier 1 + 2 | `verify_hypr.sh full -j animations \| jq` — assert expected curves/overridden leaves exist (note: Hyprland `0.57.2` requires `bezier`/`spring` keys, not `curve`)                            |
| `lua/core/input.lua`         | Tier 1 + 2 | `verify_hypr.sh full getoption input.kb_layout`                                                                                                                                              |
| `lua/core/monitors.lua`      | Tier 1 + 2 | `verify_hypr.sh full -j monitors` + `verify_hypr.sh run` using `output create headless test-2` (never `wayland`, which opens a visible window)                                               |
| `lua/core/autostart.lua`     | Tier 0 + 2 | Lua stub test asserting expected `uwsm-app --` startup commands (with `HYPR_TEST_MODE` unset) and early exit (when `=1`) + `verify_hypr.sh ipc` confirming clean load                        |
| `lua/behavior/rules.lua`     | Tier 1 + 2 | `verify_hypr.sh full` confirming 0 `configerrors`                                                                                                                                            |
| `lua/behavior/workspaces.lua`| Tier 0 + 2 | Lua stub test verifying idempotent per-monitor rules & 20 loop binds + `verify_hypr.sh run` creating a `headless` output and asserting `workspacerules` + `-j binds \| jq`                    |
| `lua/behavior/keybinds.lua`  | Tier 0 + 2 | Tier 0 Lua stub asserting exact `uwsm-app --` / `uwsm stop` / raw commands (Hyprland `0.57.2` `-j binds` puts Lua ref IDs in `.arg`) + `verify_hypr.sh ipc -j binds \| jq` for bind count/descriptions/flags + `verify_hypr.sh run` for 2-monitor `+1` wraparound |
| `lua/behavior/events.lua`    | Tier 0 + 2 | Lua stub test triggering mocked `hl.on` callbacks + `verify_hypr.sh run` testing `output create/remove headless` and `workspacerules`                                                        |
| `lua/behavior/gestures.lua`  | Tier 1 + 3 | `verify_hypr.sh verify` + **notify user** for brief physical touchpad confirmation                                                                                                           |
| `hyprland.lua` (Integration) | Tier 2 + 3 | `verify_hypr.sh full` + `verify_hypr.sh run` multi-monitor/reload assertions + **notify user** for visible nested walkthrough before cutover                                                 |

---

## Handling Failures & Reporting

1. If any tier fails, **do NOT commit** and **do NOT mark the ticket `DONE`**.
2. Inspect the exact error line (and `hyprctl -i <sig> rollinglog` if needed during a nested run), cross-check syntax against `~/.local/share/hyprland-wiki/`, fix the module, and re-run the test.
3. Record a compact one-line verification summary in `.agents/state.md`, e.g.:
`PASS [Tier 0+1+2]: luac OK (6 files), --verify-config OK, 0 configerrors, binds=42`.