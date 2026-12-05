# Working on I Am The Defiled

**Owner-approved idol lock:** Read `docs/IDOL_ART_DIRECTION_LOCK.md` at the start of every design, build, QA and release run. It overrides contradictory idol appearance/presentation in earlier design, backlog, specs and manuscript; preserve the manuscript unchanged. The canonical idol is a smooth black flat-topped cylinder in both forms; the winged concept is reserve only except the explicitly owner-approved, default-Off nonphysical Perceptual Anomalies impression described in the lock and `docs/PERCEPTUAL_ANOMALIES.md`. Apply the lock to all affected work and require owner approval for changes.

- First-person 3D horror demo in Godot 4.4.1 (GDScript), adapted from the novella in `docs/source/`. Built by ChatGPT/Codex scheduled runs: design `docs/superpowers/specs/2026-12-03-demo-design.md`, rules `docs/RUN_RULES.md`, queue `docs/BACKLOG.md`, specs `docs/specs/<item-id>.md`. Follow a spec's names and order; fix the spec in the same commit if it is wrong.
- The idol never moves on screen. It only changes position or pose between stills or while out of the player's view. Any code path that could move it in view is a bug, and there is a test for it.
- Horror is stills, silhouettes, sound and aftermath. No gore. The book's opening self-harm is never shown or playable.
- Gamepad first, 1280x800 first. Every feature must work on a Steam Deck controller; text at least 22 px at 1280x800.
- Simulation logic (notice, stalker, deduction, save) takes collaborators as arguments and never reads an autoload. Tuning numbers live in `core/tuning.gd`.
- Never call the global `randi()` / `randf()`. Use a seeded `RandomNumberGenerator` owned by the system.
- GDScript: tabs only. Autoload names (Game, Settings, Audio) must not match a `class_name`.
- Reference every model, texture and sound through `assets/asset_table.gd`; never hard-code an asset path in a script. Art and audio are CC0 or generated and listed in `assets/LICENSES.md`.
- Before calling a change done, run `GODOT_BIN=... bash tools/run_tests.sh` and keep it green. Visual changes: render with `--screenshot=PATH --fixture=NAME` and look at the image.

## Owner-approved demo addition (2026-12-04)
- Read `docs/PERCEPTUAL_ANOMALIES.md`. Ship the toggle, director and authored anomaly families in M4; optional for the player, required for demo acceptance. Core milestones and current claims remain intact; the feature does not affect gameplay or canon.

## Owner-approved demo addition (2026-12-05)
- Read `docs/AMBIENT_NARRATIVE_EVENTS.md` and issue #18. All five scripted, real but missable scenes are required demo content; separate from Perceptual Anomalies and core ledger. M3-2 reserves safe anchors; M4-3b/c implement and integrate before final gates. No player causality, interaction, camera lock, new mandatory evidence or gameplay effect. Keep CP1/CP2 moving.

## Delivery contract
- Follow `docs/RUN_RULES.md` and `docs/PIPELINE.md` for OpenAI runs. The novella and approved design remain authoritative; preserve the private repo, author attribution and original Claude handoff.
- Read the current branch, backlog, open pull requests and latest run log. Use one item per branch/PR; never start an item already claimed. Keep `main` green. Never force-push.
- The QA role is independent of implementation. A PR is not complete until the current head has real test evidence, visual evidence where relevant, and a QA review; never equate connector writes with a successful build.
- Never change CI, deployment credentials, repository visibility, or release gates as a side effect of an ordinary item. Do not publish the manuscript or raw source assets in game exports.
- Add an explicit reduced-flash/non-flashing mode (opaque cuts/fades preserve the idol's invisible movement) and independent audio/visual cues; do not rely on rapid flashes or colour alone. Keep original design intact otherwise. No unsanctioned changes to story canon.
- Headless/software metrics are proxies only. Steam Deck performance and gamepad feel require hardware playtest confirmation.
- Use actual runtime tools when present. If Godot, shell, or repository access is absent, report the blocker; prepare reviewable changes if feasible, but leave runtime checks pending.
