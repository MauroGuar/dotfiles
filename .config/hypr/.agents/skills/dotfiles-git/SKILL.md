---
name: dotfiles-git
description: >-
  Audits, stages, reviews, and commits files in the user's bare Git dotfiles
  repository ($HOME/.dotfiles.git/ with work-tree $HOME) using explicit bash
  commands, 3-layer filtering rules, and secret-prevention checks. Use during
  Planning pre-flight audits or after verifying an Implementation ticket.
  Don't use for Hyprland config testing (use hypr-verify) or standard project
  repositories with a local .git directory.
---

# Dotfiles Bare Git Repository Skill

## Repository Model (Read Before Acting)
- **Invocation (Bash — aliases do NOT expand in non-interactive shells):**
  ```bash
  DOTFILES=(/usr/bin/git --git-dir="$HOME/.dotfiles.git/" --work-tree="$HOME")
  ```

* **In-place tracking:** Config files stay at their real paths under `$HOME`; never move or symlink them.
* **Remote:** GitHub `dotfiles` (`origin`), default branch `main`.
* **3-Layer Filtering:**
1. **Whitelist status (`status.showUntrackedFiles = no`):** Hides untracked files from `status` only. It does **NOT** stop `add .` or `add -A` from staging `$HOME`.
2. **Tracking exclusions (`~/.gitignore` or `$HOME/.dotfiles.git/info/exclude`):** Blocks subfiles inside tracked directories (e.g., `.config/hypr/.vscode/`, `.config/uwsm/env.d/secrets`). Does not untrack already-indexed files.
3. **Local checkout exclusions (`$HOME/.dotfiles.git/info/sparse-checkout`, `--no-cone`):** Keeps remote root files (`README.md`, `LICENSE`) on GitHub without materializing them in `$HOME`.



---

## Decision Tree

1. **Planning Phase (Read-Only Audit)** → Run **Procedure A (Pre-Flight Audit)** only. Do not write or stage anything.
2. **Implementation Phase (Post-Verification Ticket Commit)** → Run **Procedure B (Atomic Ticket Commit)** only after `hypr-verify` passes and the Implementation Plan is approved.
3. **Untracking an accidentally indexed file** → Run **Procedure C (Safe Untrack)** only with explicit user approval.
4. **Syncing with remote (`pull` / `push`)** → Stop and request explicit user confirmation first (commits stay local per ticket by default).

---

## Procedure A: Pre-Flight Audit (Strictly Read-Only)

Run during Planning before proposing Git tracking decisions. **NEVER print secret values** from `~/.config/uwsm/env` or `~/.config/uwsm/env.d/secrets`.

```bash
DOTFILES=(/usr/bin/git --git-dir="$HOME/.dotfiles.git/" --work-tree="$HOME")

# 1. Tracked file inventory
"${DOTFILES[@]}" ls-files

# 2. Branch & upstream tracking state
"${DOTFILES[@]}" branch -vv

# 3. Secret hygiene check on HEAD:.config/uwsm/env (variable NAMES only, never values)
"${DOTFILES[@]}" show HEAD:.config/uwsm/env 2>/dev/null \
  | grep -E '^[[:space:]]*(export[[:space:]]+)?[A-Za-z_][A-Za-z0-9_]*=' \
  | sed -E 's/=.*$/=<REDACTED>/'

# 4. Filtering & sparse-checkout inspection
ls -la "$HOME/.gitignore" "$HOME/.dotfiles.git/info/exclude" "$HOME/.dotfiles.git/info/sparse-checkout" 2>/dev/null || true
cat "$HOME/.dotfiles.git/info/sparse-checkout" 2>/dev/null || true

# 5. UWSM secrets file existence & permissions (NEVER cat/print contents)
stat -c '%a %n' "$HOME/.config/uwsm/env.d/secrets" 2>/dev/null || echo "NOT PRESENT: ~/.config/uwsm/env.d/secrets"

# 6. Pre-commit gitleaks hook status
ls -la "$HOME/.dotfiles.git/hooks/pre-commit" "$HOME/.dotfiles.git/gitleaks.toml" 2>/dev/null || true

```

Report all six findings clearly in the Planning summary.

---

## Procedure B: Atomic Ticket Commit

Execute only after the ticket's approved edits and `hypr-verify` checks pass:

```bash
DOTFILES=(/usr/bin/git --git-dir="$HOME/.dotfiles.git/" --work-tree="$HOME")

# 1. Inspect current tracked status
"${DOTFILES[@]}" status --short

# 2. Stage ONLY the exact file(s) listed in the approved Implementation Plan
#    NEVER use -f, ., -A, or ~
"${DOTFILES[@]}" add -- "$HOME/.config/hypr/hypr-test/<exact_path>"

# 3. Mandatory staged diff review — verify exact scope and zero secrets
"${DOTFILES[@]}" diff --cached

# 4. Commit with Conventional Commits (NEVER pass --no-verify; allow gitleaks hook to run)
"${DOTFILES[@]}" commit -m "feat(hypr-test): <concise atomic description>"

# 5. Capture short hash for .agents/state.md
"${DOTFILES[@]}" rev-parse --short HEAD

```

* If `add -- <path>` fails because the path is ignored, **do NOT pass `-f`**. Stop and ask the user whether to update `~/.gitignore` / `$HOME/.dotfiles.git/info/exclude`.
* If the `pre-commit` (`gitleaks`) hook rejects the commit, **halt immediately**, report the redacted finding to the user, and never bypass the hook.

---

## Procedure C: Safe Untrack / Sparse-Checkout Updates (Explicit Approval Required)

* **Untrack without deleting from disk:**
```bash
"${DOTFILES[@]}" rm -r --cached -- "$HOME/<exact_path>"

```


* **Update sparse-checkout safely (always pass complete rules in one call):**
```bash
"${DOTFILES[@]}" sparse-checkout set --no-cone "/*" "!/README.md" "!/LICENSE"

```


* **Pull conflicts:** Back up any conflicting local file first; never run `fetch origin && reset --hard origin/main` without explicit user confirmation.

---

## Hard Prohibitions

* NEVER run `git init ~` or create `.git` inside `$HOME`.
* NEVER move config files out of their original paths in `$HOME`.
* NEVER run `add .`, `add -A`, `add ~`, or `add -f`.
* NEVER commit without reviewing `diff --cached`, and NEVER pass `--no-verify`.
* NEVER run `sparse-checkout init --no-cone` without explicit rules (an empty filter removes tracked files like `.config/hypr/` from disk).
* NEVER run `push`, `pull`, `reset --hard`, `push --force`, `rm` without `--cached`, or `gc --prune=now` without explicit user confirmation.
* NEVER read aloud, log, or commit secret values from `~/.config/uwsm/env` or `~/.config/uwsm/env.d/secrets`.
