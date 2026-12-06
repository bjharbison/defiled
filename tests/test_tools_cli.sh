#!/usr/bin/env bash
set -euo pipefail
GODOT_BIN="${GODOT_BIN:-godot}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
run_probe() {
  "$GODOT_BIN" --headless --path . --script res://tools/perf_probe.gd -- "$@"
}
run_probe --fixture=empty_corridor --frames=180 --json="$tmp/perf.json"
python3 - "$tmp/perf.json" <<'PY'
import json, math, sys
with open(sys.argv[1], encoding="utf-8") as f:
    d = json.load(f)
assert d["schema"] == 1 and d["fixture"] == "empty_corridor"
assert d["headless"] is True and d["frames"] == 180
assert d["draw_calls"] is None and d["visible_instances"] is None
assert d["lights"] == 2 and d["shadow_lights"] == 0
assert all(math.isfinite(d[k]) and d[k] >= 0 for k in ("mean_ms", "p95_ms"))
print("Verified actual headless probe JSON (CPU proxy, not hardware FPS).")
PY
if run_probe --fixture=unknown --frames=180 --json="$tmp/bad.json"; then
  echo "Unknown fixture incorrectly succeeded" >&2; exit 1
fi
if run_probe --fixture=empty_corridor --frames=179 --json="$tmp/bad.json"; then
  echo "Invalid frame count incorrectly succeeded" >&2; exit 1
fi
if "$GODOT_BIN" --headless --path . --script res://tools/screenshot.gd -- --fixture=empty_corridor --screenshot="$tmp/headless.png"; then
  echo "Headless screenshot incorrectly succeeded" >&2; exit 1
fi
test ! -e "$tmp/bad.json"
test ! -e "$tmp/headless.png"
# Ordinary project startup must reach the real playable scene, not an empty shell.
mkdir -p "$tmp/cp1-home/data" "$tmp/cp1-home/config"
appdata="$tmp/cp1-home/data/godot/app_userdata/I Am The Defiled"
for launch in first repeat; do
  if [[ "$launch" == repeat ]]; then
    mkdir -p "$appdata"
    printf '[settings]\nschema=1\nsubtitle_size=36\nreduce_motion=true\nflash_mode="none"\n' > "$appdata/settings.cfg"
    printf 'CP1 sentinel: do not write or remove\n' > "$tmp/checkpoint.expected"
    cp "$tmp/checkpoint.expected" "$appdata/checkpoint.json"
  fi
  HOME="$tmp/cp1-home" XDG_DATA_HOME="$tmp/cp1-home/data" XDG_CONFIG_HOME="$tmp/cp1-home/config" \
    timeout 30s "$GODOT_BIN" --headless --path . --fixed-fps 60 --quit-after 120 >"$tmp/cp1-$launch.log" 2>&1 || { cat "$tmp/cp1-$launch.log"; exit 1; }
  cat "$tmp/cp1-$launch.log"
  test "$(grep -Fc 'CP1 READY test_corridor' "$tmp/cp1-$launch.log")" -eq 1
  if [[ "$launch" == first ]]; then
    test -z "$(find "$tmp/cp1-home" -name checkpoint.json -print -quit)"
  else
    cmp "$tmp/checkpoint.expected" "$appdata/checkpoint.json"
  fi
done
python3 tests/test_export_pack.py
# Run the actual controller-driven route, not a teleport or geometry-only probe.
timeout 90s "$GODOT_BIN" --headless --path . --fixed-fps 60 -- --bot --level=test_corridor >"$tmp/bot.log" 2>&1 || { cat "$tmp/bot.log"; exit 1; }
cat "$tmp/bot.log"
grep -Fq 'BOT SUCCESS test_corridor' "$tmp/bot.log"
for marker in stair_top stair_bottom service_entry service_exit hab_panel_approach hab_exit; do
  grep -Fq "BOT REACHED $marker" "$tmp/bot.log"
done
grep -Fq 'BOT INTERACT hab_panel' "$tmp/bot.log"
grep -Fq 'BOT CROUCH verified' "$tmp/bot.log"
grep -Fq 'BOT STAND verified' "$tmp/bot.log"
set +e
timeout 15s "$GODOT_BIN" --headless --path . --fixed-fps 60 -- --bot --level=unknown >"$tmp/bad-bot.log" 2>&1
bad_bot_status=$?
set -e
cat "$tmp/bad-bot.log"
test "$bad_bot_status" -eq 1
grep -Fq 'BOT FAILED' "$tmp/bad-bot.log"
if command -v xvfb-run >/dev/null 2>&1; then
  display=(xvfb-run -a -s "-screen 0 1600x1000x24")
elif [[ -n "${DISPLAY:-}" ]]; then
  display=()
else
  echo "Rendered fixture capture NOT performed: no display or xvfb-run"
  exit 0
fi
DEFILED_CAPTURE_PREVIEW=1 "${display[@]}" "$GODOT_BIN" --path . --rendering-method gl_compatibility --script res://tools/screenshot.gd -- --fixture=empty_corridor --screenshot="$tmp/fixture.png"
python3 - "$tmp/fixture.png" <<'PY'
import struct, sys
with open(sys.argv[1], "rb") as f:
    header = f.read(24)
assert header[:8] == b"\x89PNG\r\n\x1a\n"
assert struct.unpack(">II", header[16:24]) == (1280, 800)
print("Rendered fixture PNG header verified: 1280x800. Visual inspection still required.")
PY
if "${display[@]}" "$GODOT_BIN" --path . --rendering-method gl_compatibility --script res://tools/screenshot.gd -- --fixture=empty_corridor --screenshot="$tmp/missing/out.png"; then
  echo "Unwritable screenshot path incorrectly succeeded" >&2; exit 1
fi
DEFILED_CAPTURE_PREVIEW=1 "${display[@]}" "$GODOT_BIN" --path . --rendering-method gl_compatibility --script res://tools/screenshot.gd -- --fixture=settings_menu --screenshot="$tmp/settings.png"
python3 - "$tmp/settings.png" <<'PY'
import struct, sys
with open(sys.argv[1], "rb") as f:
    header = f.read(24)
assert header[:8] == b"\x89PNG\r\n\x1a\n"
assert struct.unpack(">II", header[16:24]) == (1280, 800)
print("Settings fixture PNG header verified; visual QA pending.")
PY
DEFILED_CAPTURE_PREVIEW=1 "${display[@]}" "$GODOT_BIN" --path . --rendering-method gl_compatibility --script res://tools/screenshot.gd -- --fixture=controller_test --screenshot="$tmp/controller.png"
python3 - "$tmp/controller.png" <<'PY'
import struct, sys
with open(sys.argv[1], "rb") as f:
    header = f.read(24)
assert header[:8] == b"\x89PNG\r\n\x1a\n"
assert struct.unpack(">II", header[16:24]) == (1280, 800)
print("Controller fixture PNG header verified; visual QA pending.")
PY
for fixture in corridor_entry corridor_stairs corridor_crawl corridor_hab idol_cover_test idol_cover_black idol_cover_after hud_test hud_test_max; do
  DEFILED_CAPTURE_PREVIEW=1 "${display[@]}" "$GODOT_BIN" --path . --rendering-method gl_compatibility --script res://tools/screenshot.gd -- --fixture="$fixture" --screenshot="$tmp/$fixture.png"
  python3 - "$tmp/$fixture.png" <<'PY'
import struct, sys
with open(sys.argv[1], "rb") as f:
    header = f.read(24)
assert header[:8] == b"\x89PNG\r\n\x1a\n"
assert struct.unpack(">II", header[16:24]) == (1280, 800)
print("Corridor PNG dimensions verified; independent image review pending.")
PY
done
"${display[@]}" "$GODOT_BIN" --path . --rendering-method gl_compatibility --script res://tests/test_light_cover_graphical.gd
echo "Capture/performance CLI checks passed."
