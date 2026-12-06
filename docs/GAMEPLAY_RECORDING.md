# Gameplay capture — owner request, 2026-12-06

Development evidence only; not a public trailer, new story feature, release, or hardware benchmark. Do not interfere with M1-8 packaging or other active claims. The owner requests a continuous 30–60 second first-person pre-alpha clip with both actual music and sound effects and repeatable recordings at major milestones. Preserve the approved art/sound/accessibility rules and independent QA.

## CP1 corridor capture

On an owner-controlled Linux checkout of an independently verified commit, with Godot 4.4.1 stable, Python 3, FFmpeg/FFprobe (H.264/AAC encoders), and a graphical display or Xvfb, run:

```sh
GODOT_BIN=/path/to/godot python3 tools/record_gameplay.py --output /private/defiled-cp1.mp4
```

Use an existing restricted output directory outside the checkout, not a public or synchronized directory. The script refuses existing files and GitHub Actions, uses a fresh isolated settings directory and temporary movie, runs the existing six-waypoint controller-driven corridor bot in recording mode, and requires its genuine success marker. It never uploads media. Default renderer is Forward+; for software previews explicitly pass `--renderer gl_compatibility` and label the difference. Capture is fixed-step at 60 simulation/render frames per second, encoded to 1280x800 30 FPS H.264 with the actual stereo 48 kHz AAC master mix. No replacement music, AI-generated video, teleports, cutaways or staged interactions. Movie Maker is an offline engine capture, not a real-time hardware performance test.

The opt-in bot slows traversal, gently turns toward route markers through its existing input boundary, pauses at the panel to show the HUD and briefly holds at the end. Ordinary regression route is unchanged. Recording pace, duration, camera composition and sound mix are provisional until tested. The current soundscape is the actual M1-4 station pulse/ventilation/Foley; not all approved musical arrangements or production-quality sounds are implemented. If the actual music/effects are inaudible or not yet implemented, report that honestly and re-record after the existing audio tasks; do not add post-production music to fake gameplay.

The MP4 gate requires one H.264 video track, one stereo AAC track, 1280x800, 30 FPS, 30–60 seconds, synchronized track lengths and non-silent measured audio. This proves only technical media properties, not that both music and effects are distinct, in sync perceptually or pleasant. Inspect the actual video and listen before delivery: check route/door/HUD readability, movement, non-flashing settings, no visible idol movement, audio separation, no intrusive debug material or manuscript. No raw source/credentials. Include commit SHA, actual engine/renderer, recording length, exact tests, known shortcomings and explicit hardware status when sharing via an authorized restricted channel. No public build or public clip upload.

## Milestone recordings

At the first verified playable corridor (CP1), signature horror systems (M2), connected three-chapter checkpoint (CP2), polish/accessibility checkpoint (M4), and final release candidate, produce a new private gameplay clip where supported. For later milestones, extend the existing bot's registered chapter routes under the corresponding approved bot/integration work (M3-9); do not assert that the current corridor-only tool supports chapters. Capture a representative actual route from the verified milestone commit using the same recording and validation contract; default non-flashing mode for any manifestation, and default-Off perceptual anomalies unless explicitly demonstrated in a separately labeled safe clip. Record a new clip when a materially changed sound mix is ready. Keep captures out of git and game packs, preserve existing independent exact-head QA, no API spend, no cadence/deadline change and no backlog completion credit from footage alone.

If restricted rendering or delivery is unavailable, report the blocked capture rather than uploading a public Actions artifact or presenting a simulation/illustration as gameplay. CI may verify metadata gate unit tests and the paced headless bot route, which are explicitly not an actual movie or audio review. The current implementation supports CP1 only; subsequent recording checkpoints remain acceptance work.
