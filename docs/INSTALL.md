# Private build installation

M0-7 verifies packaging of the foundation bootstrap only. It is not CP1, a playable demo, or a hardware performance claim. Later checkpoint artifacts must be labeled CP1/CP2 only after their own acceptance gates.

## Download and verify

From an authenticated GitHub session with access to this private repository, open Actions > Private export verification > the successful run for the recorded commit. Download the artifact, then extract the platform ZIP. Keep executable and matching defiled.pck side by side. MANIFEST.txt records the exact checkout SHA, engine version, build type and verification limits; SHA256SUMS covers the packaged files. On Linux run `sha256sum -c SHA256SUMS` in the extracted folder; on Windows compare `Get-FileHash -Algorithm SHA256` results with SHA256SUMS. Do not redistribute these private builds.

## Steam Deck (Linux x86_64)

In Desktop Mode, extract to a local folder (for example ~/Games/Defiled), mark defiled.x86_64 executable (Properties > Permissions, or `chmod +x defiled.x86_64`), and in Steam choose Games > Add a Non-Steam Game > Browse to the executable. Set Start In to the extracted folder, return to Gaming Mode, and use the standard Gamepad layout, native Linux runtime (do not force Proton). Target 1280x800. Default input: left stick move, right stick look, A interact/hold, B crouch, X notebook, Y flashlight, LB/RB lean, LT slow walk, L3 sprint, Menu/Start pause. Some actions will only function once their gameplay milestones are implemented. Default non-flashing mode and reduce-motion options are provided by M0-5 when integrated. Verify controls, readability, frame pacing, sound and both accessibility modes on actual hardware at CP1/CP2; record notes in docs/PLAYTEST_NOTES.md. Headless smoke is not Deck certification.

## PC (Windows x86_64 or Linux x86_64)

Extract fully, then run defiled.exe (Windows) or defiled.x86_64 (Linux; chmod as above). Keep the PCK beside it. Use a controller or keyboard/mouse fallback. Windows is exported and its PCK inspected in CI, not executed on Windows by this workflow. Foundation launches an empty bootstrap; quit normally or with Alt+F4. Do not confuse this with playable content.

## Reproduce packaging (maintainers)

Install Godot 4.4.1 stable and its matching official export templates in Godot's standard export_templates directory, plus Python 3, zip, unzip, coreutils, and Xvfb on Linux for existing fixture tests. Run `GODOT_BIN=/path/to/godot bash tools/package_private.sh /absolute/empty/output-directory` from a clean checkout. The script runs existing tests, both exports, strict PCK inventory checks, isolated Linux headless smoke and creates ZIPs with manifest/checksums. No source manuscript, docs tree, tools, tests or raw asset inbox in the PCK; only this installation document is intentionally copied outside it. Output is not committed.

The packager stages only an explicit list of reviewed runtime files from the exact git commit in a clean directory, preserving tracked script UIDs where present. Both presets export all resources **in that isolated staging project**, not the full checkout. This avoids selected-scene dependency traversal that emitted an empty path in the first Linux export attempt; the precise upstream dependency metadata cause is not confirmed. Always use the packaging script, not a direct export from the full checkout. As checkpoint/chapter entry scenes and runtime data are introduced, extend the staging allowlist for the reviewed dependencies, explicitly include non-resource runtime data as needed, extend the fail-closed inventory policy only for reviewed formats/paths, and repeat tests. The staging manifest is part of the private evidence. Do not include the source PDF, docs/source, development fixtures or raw source assets. No credentials or API keys are needed. Private artifacts are not public releases; final v0.1.0 remains subject to independent QA and physical Deck validation.
