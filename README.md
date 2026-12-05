# I Am The Defiled

*The station is failing. Something else is waiting.*

A first-person cosmic horror and psychological thriller set aboard **Kaspar Station — the Drift**, a deteriorating orbital station where reality no longer obeys familiar rules.

Adapted from the novella *I Am The Defiled* by **A. H. Silas**. Developed for **Steam Deck and PC** in **Godot 4.4.1** using GDScript.

**Status: in active development.** The initial deliverable is a roughly 20-minute, three-chapter playable demo. The demo is the foundation for a larger adaptation of the novella, not the finished full game.

[Development backlog](docs/BACKLOG.md) · [Installation](docs/INSTALL.md) · [Development log](docs/RUNLOG.md) · [Builds and checks](https://github.com/bjharbison/defiled/actions)

## The experience

Kaspar Station is a place of worn metal, amber lighting, unreliable machinery and exhausted people. Its permanent two-degree list and the mechanical pulse of a dead thruster make the station itself part of the horror.

Play as Cole, a salvage trader trying to avoid being noticed, and Detective Ellen Ruiz, investigating impossible events. The threat cannot be fought. The canonical idol is a smooth black cylinder with flat ends and faint worn inscriptions; it never visibly moves or changes size. Horror emerges through stillness, silence, missing time, impossible spatial relationships and consequences.

## The demo

| Chapter | Perspective | Experience |
| --- | --- | --- |
| Ship's Night | Cole | Reverse stealth: protect others by avoiding notice. |
| The Spur | Detective Ruiz | Examine clues, assemble evidence and make deductions. |
| The Dormitory | Detective Ruiz | Escape an impossible threat that changes position only when concealed. |

### Planned signature features

- **Reverse stealth and missing time:** being noticed has consequences for other people; incidents and lost time are tracked.
- **Freeze-frame horror:** discrete changes in reality, never visible idol movement; no combat.
- **Investigation:** environmental clues, a notebook and evidence-based deductions.
- **Perceptual Anomalies:** an optional, default-off setting for rare peripheral impressions, impossible shadows, environmental disturbances and ambiguous sounds. The physical idol stays canonical and gameplay is unaffected.
- **Ambient Narrative Events:** five approved, real but missable background incidents — Behind the Glass, The Elevator, The Surveillance Feed, The Sealed Hatch and The Distant Disaster. They cannot be influenced by the player and are separate from the player's incident ledger. See [design issue #18](https://github.com/bjharbison/defiled/issues/18).
- **Atmosphere:** industrial decay, layered mechanical sound, subtle visual distortion and ordinary station life interrupted by unexplained events.

These describe the intended demo, not a claim that all features are implemented today.

## Platforms and accessibility

| | Target |
| --- | --- |
| Engine | Godot 4.4.1 stable, GDScript |
| Platforms | Linux x86_64 (Steam Deck), Windows x86_64 |
| Primary input | Gamepad; keyboard and mouse fallback |
| Deck display | 1280 × 800; 30 FPS or better target |
| Rendering | Forward+ with Deck and PC quality presets |
| Accessibility | Non-flashing mode by default, reduced motion, readable adjustable subtitles, hold/toggle interaction options |

The project prioritizes readability, non-graphic presentation and accessibility without sacrificing tension. Physical Steam Deck performance must be confirmed by hardware playtesting; automated tests and headless timings are not hardware certification.

## Builds and installation

This is a **private development repository**. Only authorized collaborators may access builds.

1. Open the repository's [Actions](https://github.com/bjharbison/defiled/actions) or [Releases](https://github.com/bjharbison/defiled/releases) page.
2. Select a successful, explicitly labeled playable checkpoint or release candidate when available. Foundation packaging artifacts are not playable demos.
3. Download the appropriate platform package, extract it, and keep the executable and matching PCK together.
4. For Steam Deck, use Desktop Mode and add the native Linux executable to Steam as a non-Steam game. For Windows, run the extracted executable.

Follow [INSTALL.md](docs/INSTALL.md) for exact installation, checksums, controller mapping and packaging details.

## Development

Clone the private repository using your authorized GitHub account. Open `project.godot` in Godot **4.4.1 stable** and import the project. Development scenes and test fixtures may exist before the complete game flow is playable.

On Linux, run the existing verification suite with the pinned engine:

```bash
GODOT_BIN=/path/to/godot bash tools/run_tests.sh
```

See [performance and capture instructions](docs/PERF.md) for rendered fixture screenshots, measurement limitations and provisional performance budgets. Use the approved packaging script for exports rather than exporting the full development checkout.

### Project documentation

| Document | Purpose |
| --- | --- |
| [Approved demo design](docs/superpowers/specs/2026-12-03-demo-design.md) | Gameplay, chapters and acceptance criteria |
| [Architecture](docs/ARCHITECTURE.md) | System ownership, data contracts and integration |
| [Idol art direction](docs/IDOL_ART_DIRECTION_LOCK.md) | Binding physical design and presentation rules |
| [Perceptual Anomalies](docs/PERCEPTUAL_ANOMALIES.md) | Optional perceptual effects |
| [Backlog](docs/BACKLOG.md) | Live implementation status |
| [Run log](docs/RUNLOG.md) | Development decisions, verified results and blockers |
| [Playtest notes](docs/PLAYTEST_NOTES.md) | Feedback from actual gameplay |
| [Agent instructions](AGENTS.md) | Development and verification requirements |
| [Pipeline](docs/PIPELINE.md) | Independent QA and delivery process |

## Roadmap

- **CP1 — Feel the Drift:** first playable station corridor with movement, sound and lighting.
- **CP2 — Three chapters:** integrated core gameplay and story in rough production form.
- **Demo v0.1.0:** complete approved demo features, visual polish, accessibility, testing and private platform builds.
- **Post-demo:** a dedicated visual vertical slice, iterative improvements to the demo, then expansion into the full novella adaptation. See [the post-demo roadmap](https://github.com/bjharbison/defiled/issues/21).

The roadmap is quality-driven. Follow the live backlog and verified release artifacts rather than interpreting planned milestones as completed functionality.

## Credits and rights

Original novella: *I Am The Defiled*, by **A. H. Silas**. The manuscript remains the author's work and is included privately with permission for this adaptation. Do not redistribute it or private development builds. No public game license or release is implied by this README.

Asset provenance is tracked in [assets/LICENSES.md](assets/LICENSES.md). The project uses original/generated or CC0 assets in accordance with its development rules. Concept images are art-direction references, not claims of actual rendered gameplay.
