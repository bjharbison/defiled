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

## 2026-12-03 — independent QA: canon + M0-1
- Merged PR #2, e7237f7: reviewed art lock dimensions, static pillar states, no visible scaling/motion, source preservation and safety; workflow 47235304143 was docs-only. The canon lock controls all later specs.
- Merged PR #1, fe8d7e1: independent architecture/spec review, reconciled both backlog edits in a non-force merge commit 5dd8f5d, preserving canon and five spec flags. Fresh docs-only workflow 47244959852 succeeded. Marked M0-1 complete. No game/runtime claims from either docs PR.
- PR #3 passed initial Godot verification 47237412850 (3 Python validator tests; Godot 4.4.1 import and one instantiated bootstrap scene). Recheck against updated main before accepting. Test-size minimum coverage belongs with UI work; enforce 22 px in M0-5/M1-6. No visual change to bootstrap, no screenshot required yet.
- Next: M0-2 integration verification; then M0-3 input, M0-4 tooling, M0-5 settings, M0-6 save, M0-7 export. No owner approval needed for ready merges; physical Deck testing remains pending until playable checkpoint.

## 2026-12-03 22:35 ET — independent QA: M0-2
- Merged PR #3 via normal merge, 96e1b2c9bdc0cdc3b4cd4aaf96b1bfb2df089534. Independently reviewed 22-file diff; no visual gameplay changes, manuscript or external assets. Exact PR head 21c2f99ba8fe1edd01762295a7b5b30afdc49092 was ahead of current main 98dde272664eb5fb25fa9d04b0d66d0bb664249f with zero behind. Verified Actions run 47245154346, job 144746442758: pinned Godot 4.4.1 import, three Python validator unit tests, static validation and headless foundation scene instantiation passed. No screenshot applicable; no hardware or playable demo claim.
- Marked M0-2 complete: 2/41. M0-3 input, M0-4 tools, M0-6 save and M0-7 export are now eligible per architecture; M0-5 depends on M0-3. Prioritize M0-3; keep one item per PR. Enforce 22px UI and non-flashing mode in applicable future items. No manual owner approval required; Deck validation pending at playable checkpoint.

## 2026-12-04 — Design, M1-1 (pending independent QA)
- Read main, approved design, canon lock, existing specs and playtest notes (none new); no open PRs at start. Main 558a1f6, push verification 47260375601 succeeded. M0-1/2 merged, 2/41 complete.
- Added M1-1 corridor/feel and M1-3/4/5/6 implementation specs; existing M1-2 controller spec retained, no input API or speed changes. Four existing M0 specs plus five M1 specs (nine total outstanding after this PR merges, subject to dependencies).
- Decisions: 33m linear/reversible CP1 corridor with slope collision, paired rails, low crawlway and panel; camera-only two-degree list, conservative original audio and haptics, opaque-cover rendered-frame acknowledgment before/after static pillar swap, non-flashing default and 22px UI. No threat/story event in CP1; isolated proxy fixture only. Owner art lock controls, no anatomy or visible scaling.
- Docs only, no Godot execution or screenshot claimed. Independent QA to review and merge, then mark M1-1 complete. Next: M0-3/4/5/6/7 implementation, M1 controller/corridor/audio/light/HUD then bot and private CP1 export. Next design M2-1 horror system specs and M2-2 pillar asset design. Hardware verification remains pending; no owner intervention for ordinary merges.

## 2026-12-04 02:36 ET — independent QA: M0-3
- Merged PR #5 via normal merge, 15fe091903016e87aeae34397ec313d66015a297. Exact head 4d14e03ba490707bc38e9ff39b290687efafa6ad was zero behind main 558a1f645b3a40a6c2deabe8b8fe8f195c388bc7. Reviewed all six changed files against M0-3 and M1-2 specs; confirmed Actions run 47282428600 job 144871004164 ran Godot 4.4.1, three Python tests, static validation, input mappings/device switching/analog vectors/modal interaction context checks and bootstrap instantiation successfully. No visual change, no screenshot required; real controller navigation and focus remain to verify in M0-5/M1-6, interaction cancellation in M1-2. No hardware claim.
- M0-3 complete, 3/41. M0-4 capture/perf, M0-5 settings/accessibility, M0-6 saves, M0-7 export next. PR #4 M1-1 docs independently reviewed; initial verification 47275706642 succeeded on the pre-input base, but now needs fresh integration before merge. No owner intervention needed.

## 2026-12-04 04:36 ET — independent QA: M1-1 and M0-4
- Merged PR #4 (M1-1) via normal merge, 290854c0ec3c097bad81a3ce7e01e88783ec6a95. Reviewed seven docs files against approved design, controller/settings contracts and owner art lock; exact head a1595e23b56011c3037c1314b452cadbe8e78162 was zero behind main 96bb5d94900bd1586525b4439e4303445df58b97; Actions 47290896079 job 144898763511 succeeded including existing Godot 4.4.1 input/foundation checks. Documentation only, no new gameplay/visual claims. Marked M1-1 complete, 4/41; M0 remains first for builds. Next design M2-1.
- PR #6 M0-4: reviewed 11 files; exact head 469ee15580a20c35b635f8e6d13f2b5055e2ba85 passed Actions 47299839768 job 144928340820 including Godot 4.4.1 import, helper checks, two scenes, real 180-frame headless JSON (mean 6.900ms, p95 6.931ms, null render counters), CLI negative exits and actual 1280x800 software GL PNG. Independently inspected decoded 256x160 preview from private job log: clearly readable synthetic corridor with visible floor/walls/end markers, not gameplay art. Dummy audio and software renderer warnings expected; no Deck or rendered perf-counter verification claimed. Real Forward+ and non-headless probe metrics remain future evidence. No source prose needed for synthetic fixture; no new story adaptation. After docs merge main advanced, so PR #6 needs fresh integration; leave pending until current head CI succeeds. No owner action. Critical path M0-4/5/6/7 then M1 controller and corridor.

## 2026-12-04 06:37 ET — Design, M2-1 (pending independent QA)
- Main d8bcfbd (push verification 47308315203 success); 4/41 completed, PR #6 M0-4 active with exact-head integration run 47308389838 success, left to QA. No new playtest notes. Read approved design, architecture, relevant M0/M1 specs, idol lock and private source Ch2/4/10/12/13 via available uploaded PDF. No manuscript copied or changed.
- Prepared M2-1 contract and M2-3..9 specs, flags only; no completion marked. Provisional decisions: highest NPC exposure (not crowd sum), authored incident minutes/resume markers, single event arbiter and covered token handoff, 7 clue IDs and exact-set deduction with retries, accessible breath/flashlight context, path-distance tension band and exposed-stall pressure. No visible pillar motion, anatomy, gore or playable self-harm; both modes require presented opaque cover before/after any mutation. Preserve story beats and distinguish 19-minute Spur gap from 11-minute maintenance-bay footage; no new lore.
- Docs only; no runtime, screenshot or hardware claims. Independent QA should reconcile backlog/log with concurrent merges and verify current head/base. Eight already specified outstanding build items including pending M0-4 and seven new M2 specs (M2 items not yet build-eligible until M0/M1 and prerequisite gates). Next design M2-2 production cylinder asset spec/asset design; M3-1 script adaptation after that. Builds remain M0-first; no manual approval or scope cuts.
