# M0-4 performance and capture contract

Godot 4.4.1; no measurement here certifies physical Steam Deck performance.
Run from the repository root after importing the project with the pinned engine.

```bash
xvfb-run -a "$GODOT_BIN" --path . --rendering-method gl_compatibility --script res://tools/screenshot.gd -- --screenshot=/tmp/fixture.png --fixture=empty_corridor
"$GODOT_BIN" --headless --path . --script res://tools/perf_probe.gd -- --fixture=empty_corridor --frames=180 --json=/tmp/perf.json
```

The fixture is a synthetic, neutral hallway of inline box primitives, not the playable CP1 corridor and not a final lighting reference. No manuscript, idol, external art or story content. The registry rejects arbitrary scene paths. Extend the registry as real fixtures become available. Capture requires a rendered display, 12 warmup frames, active camera and 1280×800 PNG; use an absolute writable output path outside git. For CI only, an opt-in small preview of this synthetic fixture is printed in private job logs for visual review. Full-size screenshot stays in temporary storage; no committed exports.

Probe uses 60 warmup frames and at least 180 samples of monotonic process-frame intervals, with engine FPS cap disabled and vsync disabled when a real display is used. JSON schema 1 reports mean and nearest-rank p95, actual renderer/driver and platform. Headless counters are null (UNKNOWN), not zero. A non-headless probe uses visible-pass draw calls and rendered objects (not unique mesh instances) from the last sampled frame; authored light counts are separate and not visibility/activation measurements. Do not treat software GL or headless CPU time as GPU frame time. Record hardware, OS, renderer, fixture, settings and commit for each future measurement.

## Provisional Deck targets

| Metric | Target |
|---|---|
| Resolution | 1280×800, 0.75–1.0 render scale |
| Physical Deck frame time | ≤33.3 ms / 30+ fps |
| Headless CPU p95 (runner-specific proxy) | ≤16 ms, flag only |
| Visible draw calls | ≤500 |
| Visible rendered objects (proxy for instances) | ≤350 |
| Active local lights | ≤12 |
| Shadow-casting lights | ≤4 |
| SDFGI / volumetric fog | Off by default |
| Texture dimensions | ≤2K |

Counters exceeding targets are investigation flags, not proof of a hardware failure. Light node counts are conservative proxies; M4 verifies active counts. Deck preset application is M0-5; until then do not label probe output as measured Deck preset performance. M1-5/M4 add representative fixtures and actual hardware validation. Record adjustments and measured reasons here, never adjust budgets simply to turn a failed test green.

## Current evidence

No measurements claimed before this PR's exact-head CI executes. The test runner exercises parser/registry/statistics, real headless JSON, negative CLI exits and a rendered synthetic fixture when a display or xvfb is available. A missing display is explicitly reported, not a screenshot pass. Inspect actual fixture image/preview independently before accepting visual evidence; actual gameplay screenshots and bot completion await later milestones.
