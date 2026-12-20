---
name: hypr-large-change
description: >-
  Runs the two-phase brownfield workflow for Mode 4 (Large) Hyprland Lua
  configuration changes at ~/.config/hypr/ using temporary
  .agents/changes/<slug>/{spec.md,state.md} artifacts. Use whenever adding a new
  module folder, executing a multi-module refactor, handling a breaking Hyprland
  upgrade, making a major ecosystem change, or resuming an active
  .agents/changes/<slug>/ ticket queue. Don't use for Mode 0–3 inquiries or
  single-session edits, config testing (use hypr-verify), or Git ops alone (use
  dotfiles-git).
---

# Hyprland Large-Change Skill (Mode 4)

Manages multi-session architectural changes in `~/.config/hypr/` without polluting permanent workspace files. All planning state lives temporarily under `.agents/changes/<slug>/` and is retired once shipped.

## When to Activate

- Creating a new module tier/folder under `~/.config/hypr/lua/`
- Multi-module refactors touching 5+ files or shared abstractions
- Breaking Hyprland or UWSM upgrades requiring staged migration
- Resuming an existing `.agents/changes/<slug>/state.md` ticket queue

---

## Phase 1: Planning (Fresh Session — Gemini Neon High, Ponytail `lite`)

1. **Read-Only Audit First:**
   - Read `~/.config/hypr/README.md`, affected subfolder `README.md`s, target `.lua` files, and `.agents/decisions.md`.
   - Check `hyprctl version` and verify every relevant `hl.*` API against `~/.local/share/hyprland-wiki/` (`WIKI_ROUTER.md` first).
   - Run **`dotfiles-git` Procedure A** (read-only pre-flight audit) if repo tracking, `.gitignore`, or secret hygiene is relevant.
   - Never ask questions answerable by reading existing files.

2. **Grill-Me Interview:**
   - Resolve every design ambiguity in focused batches of **3–5 questions**.
   - Present lettered options (`A`, `B`, `C`, ...) with one **(Recommended)** choice per question.
   - Surface simpler options in one line (`ponytail lite`) when a lighter design exists.
   - Do not write any artifacts until the user confirms the interview is complete.

3. **Emit Change Artifacts (After User Confirmation):**
   Create `.agents/changes/<slug>/` with two files:
   - **`spec.md`:** Goal, scope boundaries, file-by-file module specs, wiki citations (`content/...`), Documentation Standard checklist, and acceptance criteria.
   - **`state.md`:** Context summary, a `## Deviations & Decisions Log` section (initially empty), and an atomic ticket queue (ideally one file per ticket):

   ```markdown
   | ID | Status | Target File(s) | Assigned Model | Doc Check | Verification | Commit Scope |
   | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
   | T01 | PENDING | `lua/...` | Gemini Neon High | Header + README | `hypr-verify` Tier 0+2 | `refactor(hypr): ...` |
   ```

   Only assign **Gemini Neon High** (complex logic, events, keybinds, rules, monitors, integration) or **Gemini Helium High** (declarative modules, standalone `README.md`s).

---

## Phase 2: Implementation (Fresh Session per Atomic Ticket — Ponytail `full`)

1. **Mandatory Boot Sequence:** Read `.agents/changes/<slug>/state.md` (including `## Deviations & Decisions Log`) and the relevant sections of `.agents/changes/<slug>/spec.md`.
2. **One Atomic Ticket per Session:** Work strictly on the next `PENDING` ticket; never bleed into subsequent tickets.
3. **Mandatory Implementation Plan Gate:** Verify every `hl.*` call against `~/.local/share/hyprland-wiki/`, emit a native Antigravity **Implementation Plan** artifact per `AGENTS.md` Section 5, and wait for explicit user approval before any write.
4. **Execute & Verify:**
   - Optionally stage multi-file work in `/tmp/hypr-stage` and validate via `HYPR_CONFIG_DIR=/tmp/hypr-stage` before touching `~/.config/hypr/`.
   - Run the ticket's verification via **`hypr-verify`**. If any check fails, **halt**—do not commit and do not mark the ticket `DONE`.
5. **Commit & Update State:**
   - Commit atomically via **`dotfiles-git` Procedure B** (or **Procedure D** for deletions); local commit only.
   - Update `.agents/changes/<slug>/state.md`: set `Status` to `DONE`, and log the short commit hash and one-line verification summary (e.g., `PASS [Tier 0+1+2]: luac OK, 0 configerrors`).

---

## Mid-Flight Deviation Protocol (Mandatory)

Whenever *any* deviation from `spec.md` arises during Phase 2 (user-requested or agent-suggested):

1. Obtain explicit user approval first.
2. Update `.agents/changes/<slug>/spec.md` so the spec stays authoritative.
3. Append a dated entry to `## Deviations & Decisions Log` in `.agents/changes/<slug>/state.md` stating **what** changed, **why**, and **which future tickets are impacted** so fresh sessions inherit it immediately.

---

## Completion & Retirement

When every ticket in `state.md` is `DONE`:

1. **Distill durable choices:** Add any new long-lived conventions, tool boundaries, or rejected alternatives to `.agents/decisions.md` (as the next `D-XX` entry, or mark superseded entries `Superseded by D-XX`). Never copy routine ticket status or temporary notes into `decisions.md`.
2. **Retire the workspace:** Remove `.agents/changes/<slug>/` once shipped so no stale change state lingers.
