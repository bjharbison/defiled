# Run log

Newest last. Each entry: date and time (ET), run role, item, outcome, judgment calls, next.

## 2026-12-03 — setup (interactive session)
- Created the design, run rules, backlog and CLAUDE.md from the conversation with Brian. Demo scope: Cole "Ship's Night", Ruiz "The Spur", Ruiz "The Dormitory", Godot 4.4.1, Steam Deck first.
- Judgment calls: chapter order Cole → Spur → Dormitory (as proposed to Brian); Forward+ renderer with a Deck preset; no gore and no playable self-harm.
- Next: Design run takes M0-1; Build runs take M0-2 (no spec needed).

## 2026-12-03 — OpenAI pipeline migration
- Verified private repo read/write access. Added AGENTS.md, docs/PIPELINE.md and Godot verification workflow. Original design and source preserved; no game code or backlog items marked complete.
- Decisions: independent QA/PR gates instead of direct-main agent merges; early stills micro-fixture; non-flashing option and hardware verification distinguished from CI. Scheduled ChatGPT jobs may use a real Codex runtime if exposed; connector-only changes require CI. Optional Codex runner needs explicit API credential and activation.
- Next: M0-1 design and M0-2 project skeleton. Verify workflow results; runtime not yet tested.
