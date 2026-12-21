#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="${HYPR_CONFIG_DIR:-$HOME/.config/hypr}"
CONFIG="${CONFIG_DIR}/hyprland.lua"
MODE="${1:-full}"
if (( $# > 0 )); then
  shift
fi

# Prevent nested/verify Hyprland from touching live systemd targets, session env, or RT priority
ISOLATED_ENV=(
  HYPRLAND_NO_RT=1
  HYPRLAND_NO_SD_NOTIFY=1
  HYPRLAND_NO_SD_VARS=1
  HYPRLAND_NO_SD_TARGET=1
  HYPR_TEST_MODE=1
)

# Script-global teardown state so EXIT/INT/TERM traps always see it after function return
TEST_SIG=""
TEST_PID=""
VERIFY_LOG=""

cleanup() {
  if [[ -n "$VERIFY_LOG" ]]; then
    rm -f "$VERIFY_LOG"
    VERIFY_LOG=""
  fi
  if [[ -n "$TEST_SIG" ]]; then
    local sig="$TEST_SIG" pid="$TEST_PID"
    TEST_SIG=""
    TEST_PID=""
    hyprctl -i "$sig" dispatch 'hl.dsp.exit()' >/dev/null 2>&1 || true
    if [[ -n "$pid" ]]; then
      for _ in $(seq 1 10); do
        kill -0 "$pid" 2>/dev/null || return 0
        sleep 0.1
      done
      kill "$pid" 2>/dev/null || true
    fi
  fi
}

trap cleanup EXIT
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM

usage() {
  cat <<EOF
Usage:
  $(basename "$0") [syntax|verify|ipc|full|-h|--help] [hyprctl_args...]
  $(basename "$0") run <cmd> [args...]

Modes:
  syntax  Tier 0: Run luac -p across all .lua files in \$CONFIG_DIR
  verify  Tier 0 + Tier 1: Syntax check + Hyprland --verify-config
  ipc     Tier 0 + Tier 2: Syntax check + silent nested Hyprland IPC check
  full    Tier 0 + Tier 1 + Tier 2 (default)
  run     Tier 0 + Tier 2: Start nested Hyprland, export HYPR_TEST_SIG, run <cmd>

Arguments:
  hyprctl_args  Extra arguments forwarded verbatim to hyprctl -i "\$TEST_SIG"
                (e.g., -j binds, --batch "cmd1 ; cmd2", repl 'return ...')
  <cmd> [args]  Command executed in 'run' mode with HYPR_TEST_SIG exported

Output:
  Status lines (PASS/FAIL) go to stderr; stdout contains only query/command output.

Environment overrides:
  HYPR_CONFIG_DIR  Override config path (default: \$HOME/.config/hypr)
EOF
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "FAIL: Missing required command '$1'" >&2
    exit 1
  }
}

require_config() {
  if [[ ! -f "$CONFIG" ]]; then
    echo "FAIL: Config file not found: $CONFIG" >&2
    return 1
  fi
}

# Tier 0: Fast Lua syntax check across all files
check_syntax() {
  require_cmd luac
  if [[ ! -d "$CONFIG_DIR" ]]; then
    echo "FAIL [Tier 0]: Config directory not found: $CONFIG_DIR" >&2
    return 1
  fi
  local files=()
  mapfile -t files < <(find "$CONFIG_DIR" -maxdepth 4 -name '*.lua' \
    -not -path '*/.agents/*' \
    -not -path '*/.vscode/*' | sort)

  if (( ${#files[@]} == 0 )); then
    echo "FAIL [Tier 0]: No .lua files found in $CONFIG_DIR" >&2
    return 1
  fi

  luac -p "${files[@]}"
  echo "PASS [Tier 0]: luac syntax OK (${#files[@]} files)" >&2
}

# Tier 1: Built-in headless verification
check_verify() {
  require_cmd Hyprland
  require_config
  VERIFY_LOG=$(mktemp /tmp/hypr-verify.XXXXXX.log)

  if env "${ISOLATED_ENV[@]}" Hyprland --verify-config -c "$CONFIG" >"$VERIFY_LOG" 2>&1; then
    echo "PASS [Tier 1]: Hyprland --verify-config OK" >&2
    rm -f "$VERIFY_LOG"
    VERIFY_LOG=""
  else
    echo "FAIL [Tier 1]: Hyprland --verify-config reported errors:" >&2
    tail -n 30 "$VERIFY_LOG" >&2
    rm -f "$VERIFY_LOG"
    VERIFY_LOG=""
    return 1
  fi
}

# Tier 2: Launch silent nested Hyprland and assert 0 configerrors
start_nested() {
  require_cmd hyprctl
  require_cmd jq
  require_config

  if [[ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    echo "FAIL [Tier 2]: HYPRLAND_INSTANCE_SIGNATURE is not set (no live Hyprland session)" >&2
    return 1
  fi

  local before_json after_json dispatch_out found=""
  before_json=$(hyprctl -j instances)

  # exec replaces sh directly with Hyprland so exec_cmd's PID-based window rules match the nested window
  dispatch_out=$(hyprctl dispatch "hl.dsp.exec_cmd([[exec env ${ISOLATED_ENV[*]} Hyprland -c '${CONFIG}']], { workspace = 'special:hyprtest silent', no_initial_focus = true })" 2>&1) || true
  if [[ "$dispatch_out" != "ok" ]]; then
    echo "FAIL [Tier 2]: hyprctl dispatch failed: ${dispatch_out}" >&2
    return 1
  fi

  for _ in $(seq 1 50); do
    after_json=$(hyprctl -j instances 2>/dev/null) || { sleep 0.1; continue; }
    found=$(jq -rn --argjson before "$before_json" --argjson after "$after_json" '
      ($before | map(.instance)) as $seen
      | [$after[] | select(.instance as $i | ($seen | index($i)) == null)][0]
      | if . then "\(.instance)\t\(.pid)" else "" end
    ')
    if [[ -n "$found" ]]; then
      IFS=$'\t' read -r TEST_SIG TEST_PID <<< "$found"
      break
    fi
    sleep 0.1
  done

  if [[ -z "$TEST_SIG" ]]; then
    echo "FAIL [Tier 2]: Nested Hyprland instance did not start within 5s" >&2
    return 1
  fi

  local errors
  errors=$(hyprctl -i "$TEST_SIG" configerrors)
  if [[ -n "${errors//[[:space:]]/}" ]]; then
    echo "FAIL [Tier 2]: configerrors detected:" >&2
    echo "$errors" >&2
    return 1
  fi

  local bind_count anim_stats
  bind_count=$(hyprctl -i "$TEST_SIG" -j binds | jq 'length')
  anim_stats=$(hyprctl -i "$TEST_SIG" -j animations | jq -r '"anims=\([.[0][] | select(.overridden)] | length)/\(.[0] | length) curves=\(.[1] | length)"')
  echo "PASS [Tier 2]: 0 configerrors | binds=${bind_count} | ${anim_stats}" >&2
}

check_ipc() {
  start_nested
  if (( $# > 0 )); then
    hyprctl -i "$TEST_SIG" "$@"
  fi
}

check_run() {
  if (( $# == 0 )); then
    echo "FAIL [run]: Missing command to execute" >&2
    usage >&2
    exit 2
  fi
  check_syntax
  start_nested
  export HYPR_TEST_SIG="$TEST_SIG"
  local rc=0
  "$@" || rc=$?
  return "$rc"
}

case "$MODE" in
  -h|--help) usage ;;
  syntax)    check_syntax ;;
  verify)    check_syntax && check_verify ;;
  ipc)       check_syntax && check_ipc "$@" ;;
  full)      check_syntax && check_verify && check_ipc "$@" ;;
  run)       check_run "$@" ;;
  *)
    usage >&2
    exit 2
    ;;
esac
