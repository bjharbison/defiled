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

## 2026-12-03 — Design, M0-1 (pending independent QA)
- Prepared architecture contract and specs M0-3, M0-4, M0-5, M0-6, M1-2. Reviewed approved design and available novella context; no playtest notes to triage. No game code or completion boxes changed. Five specs prepared, four in M0 (builds still depend on M0-2 and merge).
- Decisions: conservative non-flashing default; opaque-cover invariant for all idol changes, stable input actions, versioned checkpoint validation, provisional performance budgets and explicit hardware gate. M1-1 can refine movement values; preserve scope and chapter order. No test execution or runtime claim for docs-only work.
- Next: independent QA review/merge M0-1; M0-2 may proceed in parallel, then M0-3/4/5/6 in dependency order; M0-7 export. M1-1 corridor/feel specs next design item once eligible. Sprint target M0 Dec 4, CP1 Dec 5; actual completion gated by verified merges.
