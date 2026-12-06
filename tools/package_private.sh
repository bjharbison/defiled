#!/usr/bin/env bash
# M1-8: local restricted CP1 packaging; never publishes a release.
set -euo pipefail
cd "$(dirname "$0")/.."
root="$(pwd -P)"
[[ $# -eq 1 && "$1" = /* ]] || { echo "Supply an absolute empty output directory" >&2; exit 2; }
mkdir -p "$1"
out="$(realpath "$1")"
[[ "$out" != "$root" && "$out" != "$root/"* && -z "$(ls -A "$out")" ]] ||
  { echo "Output must be empty and outside the checkout" >&2; exit 2; }
git diff --quiet && git diff --cached --quiet || { echo "Tracked changes present" >&2; exit 2; }
sha="$(git rev-parse HEAD)"
export GODOT_BIN="$(command -v "${GODOT_BIN:-godot}")"
version="$("$GODOT_BIN" --version)"
[[ "$version" == 4.4.1.stable* ]] || { echo "Wrong Godot: $version" >&2; exit 1; }
python3 tests/test_export_pack.py
bash tools/run_tests.sh
mkdir -p "$out"/{linux,windows,evidence,artifacts,stage}
# Stage only reviewed runtime files from the exact commit, never the whole repo.
# Selected-scene export traverses editor dependency metadata and the previous
# run emitted an empty dependency path. Export all resources of this isolated
# project instead; the independent PCK policy still fails closed.
stage="$out/stage"
runtime=(
  project.godot export_presets.cfg
  core/bootstrap.tscn core/bootstrap.gd core/game.gd core/save.gd core/settings.gd core/tuning.gd
  audio/audio_director.gd audio/station_soundscape.gd audio/pulse_haptics.gd
  assets/asset_table.gd assets/generated/lower_ring_greybox.tscn
  player/fp_controller.tscn player/fp_controller.gd player/input_adapter.gd player/interactable.gd
  world/drift_zone.gd world/zone_selector.gd world/corridor_lighting.gd
  levels/test_corridor/test_corridor.tscn levels/test_corridor/corridor_root.gd
  ui/corridor_hud.tscn ui/subtitles.tscn ui/subtitles.gd ui/prompts.tscn ui/prompts.gd ui/input_glyphs.gd
)
# Keep tracked script UIDs where present. No globs or raw source directories.
for file in "${runtime[@]}"; do
  if [[ "$file" == *.gd ]] && git cat-file -e "$sha:$file.uid" 2>/dev/null; then
    runtime+=("$file.uid")
  fi
done
git archive "$sha" -- "${runtime[@]}" | tar -xf - -C "$stage"
for file in "${runtime[@]}"; do
  test -f "$stage/$file" && test ! -L "$stage/$file" && test -s "$stage/$file"
done
printf '%s\n' "${runtime[@]}" | sort > "$out/evidence/staged-runtime.txt"
"$GODOT_BIN" --headless --path "$stage" --editor --import 2>&1 | tee "$out/evidence/stage-import.log"
if grep -Eq '(^|[[:space:]])(SCRIPT ERROR|ERROR):' "$out/evidence/stage-import.log"; then
  echo "Isolated export project import reported errors" >&2; exit 1
fi
export_one() {
  local preset="$1" binary="$2" log="$3"
  "$GODOT_BIN" --headless --path "$stage" --export-release "$preset" "$binary" 2>&1 | tee "$log"
  if grep -Eq '(^|[[:space:]])(SCRIPT ERROR|ERROR):' "$log"; then
    echo "Export reported errors: $preset" >&2; exit 1
  fi
  test -s "$binary"
  test -s "$(dirname "$binary")/defiled.pck"
}
export_one "Linux x86_64" "$out/linux/defiled.x86_64" "$out/evidence/linux-export.log"
export_one "Windows x86_64" "$out/windows/defiled.exe" "$out/evidence/windows-export.log"
for os in linux windows; do
  python3 tools/check_export_pack.py "$out/$os/defiled.pck" --inventory "$out/evidence/$os-inventory.txt"
done
chmod +x "$out/linux/defiled.x86_64"
# Smoke from exported files only, with isolated user data and no project path.
smoke_home="$(mktemp -d)"
trap 'rm -rf "$smoke_home"' EXIT
(
  cd "$out/linux"
  HOME="$smoke_home" XDG_DATA_HOME="$smoke_home/data" XDG_CONFIG_HOME="$smoke_home/config" \
    timeout --kill-after=5s 30s ./defiled.x86_64 --headless --verbose --quit-after 120
) 2>&1 | tee "$out/evidence/linux-smoke.log"
grep -F 'Godot Engine v4.4.1.stable' "$out/evidence/linux-smoke.log"
if grep -Eq '(^|[[:space:]])(SCRIPT ERROR|ERROR):' "$out/evidence/linux-smoke.log"; then
  echo "Exported Linux executable reported runtime errors" >&2; exit 1
fi
test "$(grep -Fc 'CP1 READY test_corridor' "$out/evidence/linux-smoke.log")" -eq 1
echo "Linux exported process exited 0 after verified corridor launch (not exported route or hardware)." | tee -a "$out/evidence/linux-smoke.log"
for os in linux windows; do
  binary=defiled.exe
  [[ "$os" != linux ]] || binary=defiled.x86_64
  cp docs/INSTALL.md "$out/$os/INSTALL.md"
  printf 'Build: CP1 corridor candidate (restricted; acceptance pending)\nCommit: %s\nGodot: %s\nPlatform: %s x86_64\nTests: full project runner and pack policy passed\nLinux: corridor-ready headless launch passed; exported route unverified\nWindows: export/inventory only; not executed\nSteam Deck: unverified hardware\n' \
    "$sha" "$version" "$os" > "$out/$os/MANIFEST.txt"
  (
    cd "$out/$os"
    sha256sum "$binary" defiled.pck INSTALL.md MANIFEST.txt > SHA256SUMS
    sha256sum -c SHA256SUMS
    zip -q "$out/artifacts/defiled-cp1-candidate-$os-$sha.zip" "$binary" defiled.pck INSTALL.md MANIFEST.txt SHA256SUMS
    unzip -t "$out/artifacts/defiled-foundation-$os-$sha.zip"
  )
done
(cd "$out/artifacts"; sha256sum ./*.zip > ZIP-SHA256SUMS)
cp "$out/evidence/"*.{log,txt} "$out/artifacts/"
echo "Restricted local CP1 candidate package evidence for $sha at $out/artifacts (no release created)."
