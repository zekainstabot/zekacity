#!/usr/bin/env bash
set -euo pipefail

GODOT_BIN="${GODOT_BIN:-godot}"
LOG_DIR="${RUNNER_TEMP:-/tmp}/zekacity-godot-tests"
mkdir -p "$LOG_DIR"

# Bound every engine invocation so a stuck headless process cannot hold CI forever.
EDITOR_TIMEOUT="${GODOT_EDITOR_TIMEOUT_SECONDS:-180}"
RUNTIME_TIMEOUT="${GODOT_RUNTIME_TIMEOUT_SECONDS:-30}"

check_log() {
  local log_file="$1"
  # Godot 3.6 headless editor emits this known VisualServer teardown warning
  # even on a clean project. Filter only this exact shutdown message; all
  # other engine/script errors remain fatal.
  local filtered_log="$LOG_DIR/$(basename "$log_file").filtered"
  grep -vF 'ERROR: VisualServer attempted to free a NULL RID.' "$log_file" > "$filtered_log" || true
  if grep -En '(^|[[:space:]])ERROR:|SCRIPT ERROR|Parse Error|Failed to load script|Invalid call|Invalid set index|Nonexistent function|Attempt to call' "$filtered_log"; then
    echo "Godot script errors were detected."
    return 1
  fi
}

echo "[1/2] Import and parse project scripts (Godot editor; timeout: ${EDITOR_TIMEOUT}s)"
set +e
timeout --signal=TERM --kill-after=15s "${EDITOR_TIMEOUT}s" "$GODOT_BIN" --no-window --editor --path . --quit 2>&1 | tee "$LOG_DIR/editor.log"
status=${PIPESTATUS[0]}
set -e
if [ "$status" -eq 124 ] || [ "$status" -eq 137 ]; then
  echo "Godot editor validation timed out after ${EDITOR_TIMEOUT}s. Log: $LOG_DIR/editor.log"
  exit 124
elif [ "$status" -ne 0 ]; then
  echo "Godot editor validation exited with code $status. Log: $LOG_DIR/editor.log"
  exit "$status"
fi
check_log "$LOG_DIR/editor.log"

echo "[2/2] Instantiate main scene and run one controlled frame (timeout: ${RUNTIME_TIMEOUT}s)"
set +e
timeout --signal=TERM --kill-after=15s "${RUNTIME_TIMEOUT}s" "$GODOT_BIN" --no-window --audio-driver Dummy --path . -s tests/runtime_smoke.gd 2>&1 | tee "$LOG_DIR/runtime.log"
status=${PIPESTATUS[0]}
set -e
if [ "$status" -eq 124 ] || [ "$status" -eq 137 ]; then
  echo "Godot runtime smoke test timed out after ${RUNTIME_TIMEOUT}s. Log: $LOG_DIR/runtime.log"
  exit 124
elif [ "$status" -ne 0 ]; then
  echo "Godot runtime smoke test exited with code $status. Log: $LOG_DIR/runtime.log"
  exit "$status"
fi
check_log "$LOG_DIR/runtime.log"

echo "Godot syntax and runtime smoke tests passed."
