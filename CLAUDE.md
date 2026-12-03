# Working on I Am The Defiled

- First-person 3D horror demo in Godot 4.4.1 (GDScript), adapted from the novella in `docs/source/`. Built by scheduled runs: design `docs/superpowers/specs/2026-12-03-demo-design.md`, rules `docs/RUN_RULES.md`, queue `docs/BACKLOG.md`, specs `docs/specs/<item-id>.md`. Follow a spec's names and order; fix the spec in the same commit if it is wrong.
- The idol never moves on screen. It only changes position or pose between stills or while out of the player's view. Any code path that could move it in view is a bug, and there is a test for it.
- Horror is stills, silhouettes, sound and aftermath. No gore. The book's opening self-harm is never shown or playable.
- Gamepad first, 1280x800 first. Every feature must work on a Steam Deck controller; text at least 22 px at 1280x800.
- Simulation logic (notice, stalker, deduction, save) takes collaborators as arguments and never reads an autoload. Tuning numbers live in `core/tuning.gd`.
- Never call the global `randi()` / `randf()`. Use a seeded `RandomNumberGenerator` owned by the system.
- GDScript: tabs only. Autoload names (Game, Settings, Audio) must not match a `class_name`.
- Reference every model, texture and sound through `assets/asset_table.gd`; never hard-code an asset path in a script. Art and audio are CC0 or generated and listed in `assets/LICENSES.md`.
- Before calling a change done, run `GODOT_BIN=... bash tools/run_tests.sh` and keep it green. Visual changes: render with `--screenshot=PATH --fixture=NAME` and look at the image.
