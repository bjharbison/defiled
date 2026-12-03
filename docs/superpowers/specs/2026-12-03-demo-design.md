# I Am The Defiled — playable demo design (approved 2026-12-03)

Source: "I Am The Defiled", a novella by A. H. Silas (a friend of Brian's), in `docs/source/I_Am_The_Defiled.pdf`. This repo is private. The game adapts that story.

## 1. Intent

Turn the novella into a first-person 3D horror/thriller in the spirit of *Alien: Isolation*: a slow, oppressive, hand-built space station, sound you lean in to listen to, and a threat you cannot fight. The demo is the first step toward a full Godot game. It must prove three things:

1. **The station feels real.** Kaspar Station ("the Drift") has a permanent two-degree list, the dead thruster's "pulse" you feel in your teeth on the Lower Ring, the amber counterfeit-evening lighting, recycled air, handrails on both sides of every stairwell.
2. **Two ways to play the same horror.** As **Cole** the threat is you: anyone who notices you can die, so you avoid being seen. As **Ruiz** you investigate, then you are hunted by something you never see move.
3. **The idol's signature.** When "the light changes", time stops moving smoothly. The world plays as freeze-frames ("stills"), sound cuts out, and the idol moves only between frames. You never see it move. This presentation is the game's identity and gets the most care.

Who it is for: Brian, his friend (the author), and later a wider audience. It must install and play well on the **Steam Deck** (as a non-Steam game) and on PC.

## 2. The demo (finish line)

About 20 minutes, three chapters, played in this order, plus a title screen and an end card.

### Chapter 1 — Cole: "Ship's Night" (based on Ch. 10, ~8 min)
- Ship's night on the Lower Ring. Cole walks home carrying the duffel bag, through corridors, a stairwell, a small concourse of night-shift workers and service crawlways.
- **Notice system.** NPCs have vision cones and hearing. Light level, crouching, distance, running and eye contact (looking at an NPC's face for too long) raise a "light change" meter shown diegetically: the lights stutter, a pressure hum rises, the image depth shifts. A full meter triggers an **Idol event**: freeze-frame stills, the NPC is taken (shown in silhouette and cutaway, never gore), then **missing time**: hard cut to black, Cole wakes somewhere further along with a chrono showing minutes lost.
- Being noticed is not game over. It costs a life. The end card counts them: "You were noticed 2 times. 2 people are dead."
- The chapter ends with a scripted, unavoidable scene: the card game in the maintenance bay off Spur Nine. A stranger nods at Cole. The player keeps control of the camera but Cole will not move (the book's point: "his body would not move"). Four stills. The idol is eight inches tall in the bag again.

### Chapter 2 — Ruiz: "The Spur" (based on Ch. 2 and 4, ~6 min)
- Ruiz, with Alvarez as a companion voice, examines the decommissioned access spur behind the recycling plant.
- **Inspect and notebook.** 6 to 8 clues: the chain on the mag-bolt, the wound pattern, the absence of defensive wounds, the guttering ceiling strip, the corridor camera log with the 19-minute gap, the empty duffel bag with a small shape pressed into the foam, Cole's withdrawn complaint (via a terminal). Clues go into Ruiz's paper notebook.
- A short **deduction** at the end: link clues to statements ("Somebody else was in this room", "He's the reason it happened"). Getting it right ends the chapter with Cole's name written in the notebook. Wrong links get Alvarez's "gang thing" line and a retry.
- No threat in this chapter. Dread comes from sound, the flickering strip and one moment where the light almost changes.

### Chapter 3 — Ruiz: "The Dormitory" (based on Ch. 12 and 13, ~6 min)
- The dormitory block two decks above the dead thruster. Brief setup with Cole and Alvarez in the room (a few lines, cycles passing as fades).
- The light changes. Scripted: the idol unfolds, Cole is taken, Alvarez moves toward him and is taken. The room's hatch jams.
- **Chase.** Ruiz must cross a small dormitory maze (bunk rooms, a washroom, a utility corridor, a stairwell) to the manual seal hatch. The lights strobe. **The idol moves only when the lights strobe dark**, and it is closer each time the lights come back. Flute notes grow louder as it nears. Ruiz can hide in lockers and under bunks (hold breath), and use a flashlight that stutters. Caught means a freeze-frame death and a restart from the chapter checkpoint.
- Ending: Ruiz reaches the hatch and holds to pull the manual seal down. Through the metal: the flute notes, "I am the defiled… Isn't this what you wanted." Fade.

### End card
The evidence-release manifest from Ch. 14 ("Bronze-black idol, decorative, provenance unknown") and the hauler leaving past the sister module wreckage. "End of demo." The Chapter 1 body count.

### Finish line (all must hold)
- The three chapters play start to finish on a gamepad at 1280x800 with no keyboard or mouse.
- Linux x86_64 and Windows x86_64 exports in a GitHub release `demo-v0.1.0`, with `docs/INSTALL.md` covering the Steam Deck (add as non-Steam game, controller layout).
- Deck quality preset holds 30 fps or better in the heaviest scene by the run's measurement method (frame time from a headless timing harness plus draw-call and light counts within the budgets in `docs/PERF.md`; Brian confirms on hardware).
- The bot player completes every chapter headless on the default seed.
- All tests green.

## 3. Goals, non-goals, anti-goals

Goals: atmosphere first; the freeze-frame idol presentation; controller-first; Deck-ready from day one; an architecture that grows into the full game (more chapters, more of the book).

Non-goals for the demo: the whole novella; combat or weapons (there are none in the book); open world; procedural content; voice acting (subtitled text with generated "voice" murmurs at most); Steam store release; achievements.

Anti-goals (a failure even if it technically works):
- Seeing the idol move smoothly. Ever.
- Gore as the payoff. Horror comes from stills, silhouettes, cutaways, sound cutting out and the aftermath. Stylized, never explicit.
- The self-harm in the book's opening (Cole's offering) as anything the player does or sees. Reference it at most indirectly (a ration tin, a bandaged wrist in a still). Never playable.
- Jump scares as the main tool.
- A Deck build that "technically runs" at 15 fps.
- Walls of text. Text is short, subtitled, readable at Deck size (minimum 22 px at 1280x800).

## 4. Constraints

- Engine: **Godot 4.4.1**, GDScript, Forward+ renderer with a Deck quality preset (lower shadow resolution, no SDFGI, volumetric fog low or off, render scale 0.75 to 1.0 with FSR). If Forward+ cannot hold the Deck budget after the M4 performance pass, the Design run may switch the Deck preset's settings but not the renderer without noting it in the run log.
- Resolution: designed for 1280x800 (16:10); scale cleanly to 1080p and 1440p.
- Input: gamepad first (Steam Deck layout), keyboard and mouse supported. All prompts show gamepad glyphs when a gamepad was the last device used.
- Assets: CC0 only (kits listed in `docs/RUN_RULES.md`), or generated in code. Every asset goes through `assets/asset_table.gd` and `assets/LICENSES.md`. The idol model is built for this game (procedural mesh or hand-assembled from primitives plus a shader) so it is unique.
- Audio: CC0 or generated in code (the idol's layered flute tones, the pulse hum, ventilation, distant clangs can all be synthesized with `AudioStreamGenerator` or baked to `.wav` by a tool script). The idol's voice is 3 to 4 thin tones "layered wrong", with subtitles.
- Text: adapted from the novella. Short lines from the book (the idol's "I am the defiled", "Isn't this what you wanted", "Now we match", Alvarez's "Gang thing") are used as written; everything else is written for the game in the book's voice. Names and places follow the book.
- Repo under 400 MB; textures 2K max.

## 5. Architecture (the parts decided)

Autoloads (names must not match any `class_name`):
- `Game` (`core/game.gd`): chapter flow, current chapter, checkpoint load, the body count, scene changes.
- `Settings` (`core/settings.gd`): quality preset (Deck, PC), sensitivity, invert Y, subtitles size, master/music/sfx volume; saved to `user://settings.cfg`.
- `Audio` (`audio/audio_director.gd`): buses (Master, Ambience, SFX, Idol, UI), the pulse layer, ducking for Idol events.

Systems (scenes and scripts; simulation logic takes collaborators as arguments and does not read autoloads):
- `player/fp_controller.gd`: walk, crouch, lean left/right, slow walk, sprint (loud), interact, hold-to-act; camera bob; **Drift sway** (constant 2° roll offset blended with a slow drift, stronger on the Lower Ring, toggle "reduce motion" in settings).
- `player/flashlight.gd` (Ruiz only), `player/hide_controller.gd` (lockers, under-bunk).
- `world/drift_zone.gd`: per-area values for list strength, pulse intensity (audio + controller rumble), gravity feel.
- `horror/notice_system.gd`: perception for NPCs (vision cone, light sampling at the player, noise events, eye contact time). Produces a 0..1 notice value. Pure logic with tests.
- `horror/light_change.gd`: the "light changes" build-up (light stutter, hum, depth shift post-process) driven by a 0..1 value.
- `horror/stills_presenter.gd`: **the freeze-frame engine.** On an Idol event it pauses the simulation, then shows a sequence of authored or captured stills (pose snapshots of actors, the idol placed per still), hard cuts between them with a short black frame, audio silence except the flute notes, then restores time with the "collapsing shriek" sting. Sequences are data (`horror/sequences/*.tres`).
- `horror/missing_time.gd`: cut to black, move the player to a resume point, advance the chrono, record what happened.
- `horror/idol_stalker.gd` (Chapter 3): a director in the spirit of Alien: Isolation's two-brain design: a "director" that knows where Ruiz is and keeps the idol within a tension band, and a local mover that only changes the idol's position during strobe-dark frames, never in view. Pure logic with tests (it must never move while lit and in view).
- `investigation/inspect.gd`, `investigation/notebook.gd`, `investigation/deduction.gd`: clue data in `investigation/clues/*.tres`; deduction rules tested.
- `ui/subtitles.gd`, `ui/prompts.gd` (glyphs), `ui/notebook_ui.gd`, `ui/pause_menu.gd`, `ui/title.gd`, `ui/end_card.gd`.
- `core/save.gd`: chapter checkpoints only, atomic write, versioned.
- `npc/npc.gd`: simple routines (idle, walk a path, work), perception hook, a "taken" state.
- Levels: `levels/ch1_ships_night/`, `levels/ch2_the_spur/`, `levels/ch3_dormitory/`, `levels/test_corridor/` (greybox test bed).

Testing and verification:
- `tools/run_tests.sh` runs `tests/validate_project.py` (static checks: tabs, asset table rule, no global `randi()`, every scene loads, text size minimum) and `tests/headless_tests.gd`.
- `tools/screenshot.gd`: `--screenshot=PATH --fixture=NAME` renders a fixture to an image.
- `tools/bot_player.gd`: walks a chapter's navigation path headless, triggers interactions, exits non-zero on a stall. `--bot --chapter=N`.
- `tools/perf_probe.gd`: loads a scene with the Deck preset and records draw calls, lights, visible instances and average frame time.

## 6. Approaches considered

1. **Godot project built by scheduled runs, greybox first (chosen).** One Fable Design run and two Opus Build runs a day from one backlog, same pattern as Wraith Gate. Greybox levels play end to end early; art and lighting come after the systems prove fun. Trade-off: slow to look good, fast to be playable and testable headless.
2. Three.js browser prototype first, then port. Faster to show, but it would be thrown away and does not run as a Deck app. Rejected: Brian wants the real Godot project.
3. Art-first vertical slice (one gorgeous corridor). Looks great early, but the systems that make the horror (notice, stills, stalker) would come late and be retrofitted. Rejected.

## 7. Left to the builder

Exact level layouts within the chapter descriptions; the idol mesh design (bronze-black, folded wings, a face of coiled tentacles that look like they have shifted); shader specifics; tuning numbers (kept in `core/tuning.gd`); which CC0 kits fit each space; UI styling (a worn, utilitarian station-terminal look, amber on near-black).
