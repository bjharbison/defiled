#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT_BIN="${GODOT_BIN:-godot}"
if ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
  echo "Set GODOT_BIN to the Godot 4.4.1 executable" >&2
  exit 1
fi
version="$("$GODOT_BIN" --version)"
case "$version" in
  4.4.1.stable*) ;;
  *) echo "Expected Godot 4.4.1 stable; got $version" >&2; exit 1 ;;
esac
python3 tests/validate_project.py
python3 tests/test_checked_godot.py
python3 tests/test_gameplay_recording.py
python3 tools/checked_godot.py -- "$GODOT_BIN" --headless --path . --editor --import
python3 tools/checked_godot.py --require-marker "Headless foundation checks passed;" -- "$GODOT_BIN" --headless --path . --script res://tests/headless_tests.gd

export GODOT_BIN
python3 tools/checked_godot.py -- bash tests/test_tools_cli.sh

# Verify the opt-in recording input route without pretending to render a movie.
DEFILED_RECORD_GAMEPLAY=1 python3 tools/checked_godot.py --require-marker "BOT SUCCESS test_corridor" -- timeout 90s "$GODOT_BIN" --headless --path . --fixed-fps 60 -- --bot --level=test_corridor
