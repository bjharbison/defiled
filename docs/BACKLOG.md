# I Am The Defiled — demo backlog

OpenAI delivery rules and independent QA: `docs/PIPELINE.md`. The original 41 IDs are preserved; owner-approved Perceptual Anomalies adds three M4 items and Ambient Narrative Events adds two (46 total); completion requires merged, verified work.

Work top to bottom. Roles: `[F]` Design run, `[O]` Build run (needs a spec in `docs/specs/<id>.md`), `[O-free]` Build run, no spec needed. Mark done as `- [x] ... (YYYY-MM-DD, abc1234)`. Rules: `docs/RUN_RULES.md`. Design: `docs/superpowers/specs/2026-12-03-demo-design.md`.

The Design run keeps at least four `[O]` items specced ahead at all times; writing those specs comes before its own `[F]` item when the buffer is low. An `[O]` item with a spec is marked `(spec: yes)`.

## M0 Foundations

- [x] M0-1 [F] Architecture doc `docs/ARCHITECTURE.md` from design section 5 (folders, autoloads, signals between systems, data formats, test strategy). Specs for M0-3 to M0-6 and M1-2. (2026-12-03, fe8d7e1)
- [x] M0-2 [O-free] Project skeleton: `project.godot` (Godot 4.4.1, Forward+, 1280x800 window, stretch mode canvas_items/expand), folders from the design, `Game`/`Settings`/`Audio` autoload stubs, `tools/run_tests.sh`, `tests/validate_project.py` (tabs only, no global `randi()`/`randf()`, every `.tscn` loads, asset-table rule), `tests/headless_tests.gd` runner, `.gitignore` (build/, .godot/), `AGENTS.md` kept current (preserve CLAUDE.md). (2026-12-03, 96e1b2c)
- [x] M0-3 [O] Input map, gamepad first (Deck layout): move, look, crouch, lean L/R, interact, hold-act, flashlight, notebook, pause; glyph switching on last-used device; keyboard and mouse fallback. (spec: yes) (2026-12-04, 15fe091)
- [x] M0-4 [O] `tools/screenshot.gd` fixtures and `tools/perf_probe.gd`; `docs/PERF.md` with budgets for the Deck preset. (spec: yes) (2026-12-04, fc1ead9)
- [x] M0-5 [O] Settings and quality presets as data (Deck, PC) with a settings menu: sensitivity, invert Y, subtitle size, volumes, reduce motion, reduced-flash/non-flashing mode; saved to `user://settings.cfg`. (spec: yes) (2026-12-05, 46ce494)
- [x] M0-6 [O] Save: chapter checkpoints, atomic write, versioned format, tests. (spec: yes) (2026-12-04, 2324e20)
- [x] M0-7 [O-free] Export presets for Linux x86_64 and Windows x86_64 and `docs/INSTALL.md` (PC; Steam Deck as non-Steam game, recommended controller layout). (2026-12-05, 7438a1e)

## M1 Feel the Drift (checkpoint CP1)

- [x] M1-1 [F] Greybox test corridor design and the "feel" spec: Drift list sway, stairwell stagger, the pulse (audio + rumble), ventilation and hum layers. Specs for M1-2 to M1-6. (2026-12-04, 290854c)
- [x] M1-2 [O] First-person controller: walk, slow walk, sprint (noise), crouch, lean, interact, hold-to-act, head bob, Drift sway with reduce-motion option. (spec: yes) (2026-12-05, d1e96eb)
- [x] M1-3 [O] `levels/test_corridor/`: Lower Ring greybox from CC0 space-base kit pieces with a stairwell (handrails both sides), a crawlway and a hab door; `world/drift_zone.gd`. (spec: yes) (2026-12-05, 9140dd6)
- [x] M1-4 [O] Audio director and generated station soundscape: recycled-air hiss, conduit ticks, far clangs, the pulse, the idol's layered flute tones (synthesized), ducking. (spec: yes) (2026-12-05, 606ce85)
- [x] M1-5 [O] Lighting look: amber night-cycle strips, emergency red, guttering strip shader, light-change post-process (stutter, depth shift); Deck and PC values; early micro-fixture validating opaque cuts and invisible idol repositioning. (spec: yes) (2026-12-05, 3365ebf)
- [x] M1-6 [O] Subtitles and prompt UI (amber-on-black terminal style, 22 px minimum at 1280x800). (spec: yes) (2026-12-06, 5b745d5)
- [x] M1-7 [O-free] Bot player v1: follow a level's waypoint path headless, trigger interactions, exit non-zero on stall. `--bot --level=NAME`. (2026-12-06, 71b279e)
- [ ] M1-8 [O-free] Checkpoint CP1: export, release `demo-cp1` (walk the test corridor on the Deck).

## M2 Horror systems

- [x] M2-1 [F] Horror systems design: notice model and numbers, the stills presenter (data format for sequences, capture of actor poses, timing, audio), missing time, the idol stalker's director and mover rules. Tests for each written as specs. Specs for M2-3 to M2-9. (2026-12-04, 4818551)
- [x] M2-2 [F] The idol asset design (`docs/specs/M2-2.md`; implementation and visual verification in M2-5): two static flat-topped black cylindrical states, faint worn inscriptions, exact dimensions and visibility-gated position/scale changes per `docs/IDOL_ART_DIRECTION_LOCK.md`. Winged concept reserve only except optional nonphysical perceptual impression per art lock (M4-1a/M4-1b/M4-3a). (2026-12-04, 461c659)
- [ ] M2-3 [O] Notice system (vision cone, light sampling, noise, eye contact) with tests; NPC routines v1 (idle, walk path, work). (spec: yes)
- [ ] M2-4 [O] Light-change build-up driven by notice value. (spec: yes)
- [ ] M2-5 [O] Production pillar assets and asset acceptance tests per M2-2; stills presenter: pause simulation, play a sequence, black-frame cuts, silence, restore with the sting. Test fixture sequence in the test corridor; normal and non-flashing opaque-cut modes. (spec: yes)
- [ ] M2-6 [O] Missing time: cut, resume point, chrono, event log; body count in `Game`. (spec: yes)
- [ ] M2-7 [O] Inspect, notebook and deduction (data-driven clues) with tests. (spec: yes)
- [ ] M2-8 [O] Hiding (locker, under bunk, hold breath) and flashlight with stutter. (spec: yes)
- [ ] M2-9 [O] Idol stalker: director tension band + strobe-only mover. Test: never moves visibly in either normal or non-flashing mode. (spec: yes)

## M3 The chapters (checkpoint CP2)

- [x] M3-1 [F] Chapter scripts: beats, every line of text (subtitles, notebook entries, clue text, deduction statements, terminal logs, end card), adapted from the novella. Store as data in `story/`. Write `docs/story/ADAPTATION.md` noting what came from which chapter. (2026-12-05, 4e874d4)
- [x] M3-2 [F] Level designs for all three chapters: layouts, sightlines, NPC routes, hiding spots, strobe timing, checkpoints. Specs for M3-3 to M3-8; reserve safe ambient stage anchors per `docs/AMBIENT_NARRATIVE_EVENTS.md` without blocking core checkpoints. (2026-12-05, 998ec72)
- [ ] M3-3 [O] Chapter 1 "Ship's Night" level build with NPCs and notice tuning. (spec: yes)
- [ ] M3-4 [O] Chapter 1 maintenance bay finale (scripted stills sequence, Cole frozen, idol back in the bag). (spec: yes)
- [ ] M3-5 [O] Chapter 2 "The Spur" level, clues and deduction. (spec: yes)
- [ ] M3-6 [O] Chapter 3 "The Dormitory" setup scene and the take sequence. (spec: yes)
- [ ] M3-7 [O] Chapter 3 chase level, hatch seal finale. (spec: yes)
- [ ] M3-8 [O] Title screen, chapter cards, pause menu, end card with body count; full flow through `Game`. (spec: yes)
- [ ] M3-9 [O-free] Bot player completes all three chapters headless; add to `run_tests.sh` as a slow test.
- [ ] M3-10 [O-free] Checkpoint CP2: export, release `demo-cp2` (full demo in greybox-plus).

## M4 Polish and release

- [x] M4-1 [F] Art and lighting pass plan per chapter; playtest-notes triage. (2026-12-05, 1115220)
- [x] M4-1a [F] Perceptual Anomalies design, specs and acceptance fixtures per `docs/PERCEPTUAL_ANOMALIES.md` (owner-approved demo scope). (2026-12-05, 1a6ddae)
- [ ] M4-1b [O] Perceptual Anomalies director, persistent Extras toggle, cosmetic cue presentation, generated assets/provenance and tests; (spec: yes).
- [ ] M4-2 [O] Art pass Chapter 1. (spec: yes)
- [ ] M4-3 [O] Art pass Chapters 2 and 3. (spec: yes)
- [ ] M4-3a [O] Perceptual Anomalies integration across all chapters, deterministic fixtures, accessibility/visual and gameplay invariance verification; (spec: yes).
- [ ] M4-3b [O] Ambient Narrative Events director, local stage adapter, catalog schema and deterministic fixture/tests; no core incident ledger changes. (spec: yes)
- [ ] M4-3c [O] Integrate all five approved ambient events across three chapters, visual/audio, accessibility and gameplay-invariance QA, private export assets. (spec: yes)
- [ ] M4-4 [O-free] Performance pass for the Deck preset against `docs/PERF.md`; record numbers.
- [ ] M4-5 [O-free] Accessibility pass: reduce motion, subtitle size, hold-vs-toggle, non-flashing mode, colour-only cues checked.
- [ ] M4-6 [F] Final review against design section 2 and owner-approved Perceptual Anomalies and Ambient Narrative Events acceptance; fix list.
- [ ] M4-7 [O-free] Release `demo-v0.1.0` (see stop condition in `docs/RUN_RULES.md`).
