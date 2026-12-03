# Rules for scheduled build runs

> **OpenAI migration (2026-12-03):** `AGENTS.md` and `docs/PIPELINE.md` govern ChatGPT/Codex runs and supersede the historical Claude-specific instructions below wherever they conflict (especially direct-main merging, agent identity, environment assumptions, reporting and stop controls). Preserve the original rules for reference. No unverified runtime claims or direct code merges; independent QA and PR checks are required.

These runs are unattended. Nobody is watching. Never ask a question: take the most reasonable reading, write the call and the reason in `docs/RUNLOG.md`, and finish. The one exception is an action that cannot be undone and could reasonably go either way: prepare it, describe it in the report, and leave it for Brian.

## Start of every run

1. Clone `bjharbison/defiled` (push access) and set `git config user.name "Claude"`, `user.email "noreply@anthropic.com"`.
2. Read, in order: `CLAUDE.md`, `docs/superpowers/specs/2026-12-03-demo-design.md`, `docs/BACKLOG.md`, the last 6 entries of `docs/RUNLOG.md`, `docs/PLAYTEST_NOTES.md`, then `docs/ARCHITECTURE.md` once it exists. Read the chapters of `docs/source/I_Am_The_Defiled.pdf` that your item touches (the design names them).
3. Get Godot 4.4.1: download `Godot_v4.4.1-stable_linux.x86_64.zip` from `https://github.com/godotengine/godot/releases/download/4.4.1-stable/`, unzip outside the repo, export `GODOT_BIN`. Only GitHub is reachable from the shell; do not try other hosts, and do not try pip or npm installs.
4. `git fetch origin` and list remote branches. If an unmerged `run/*` branch exists, finishing or fixing it is the first job, ahead of any new item. Exception: a branch whose last commit is less than 3 hours old may belong to a run still in progress; leave it alone and pick a different item.
5. Run `bash tools/run_tests.sh` (once it exists). If `main` is red, fixing `main` is the first job.

## Picking work

- Take the top item in `docs/BACKLOG.md` that is not done, not blocked, and matches the run's role: `[F]` for the Design run, `[O]` for Build runs. A Build run may only take an `[O]` item whose spec exists in `docs/specs/`. If none is ready, a Build run takes the top `[O-free]` item (needs no spec) in the earliest milestone that still has open items; if there is none, it adds test coverage for existing code and says so. It never jumps ahead to a later milestone.
- One item finished and tested beats three started. Stop starting new items when roughly two thirds of the session's budget is used.
- If an item proves much larger than written, split it in the backlog and do the first part.

## Doing work

- Branch `run/YYYYMMDD-<role>-<item-id>` from current `main`.
- Tests first for logic. Keep the anti-goals in the design and the rules in `CLAUDE.md`.
- Visual work: render fixtures with `xvfb-run "$GODOT_BIN" --path . -- --screenshot=PATH --fixture=NAME` and look at the images. The cloud renderer is a software approximation: judge composition, readability, darkness levels and regressions, not final lighting or frame rate. Horror scenes must still be readable: check that the path forward is visible in every screenshot.
- Assets: CC0 only, from GitHub repos reachable by `git clone` (known good: `KayKit-Game-Assets/KayKit-Space-Base-Bits-1.0`, `KayKit-Game-Assets/KayKit-Prototype-Bits-1.0`, `KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0`, `KenneyNL/Starter-Kit-FPS`, `KenneyNL/Starter-Kit-City-Builder`), from `assets/inbox/`, or generated in code. Read each pack's license file before copying anything; copy only the files used; clone packs outside the repo. Record every pack in `assets/LICENSES.md`. Reference every asset through `assets/asset_table.gd`. Keep the repo under 400 MB; textures at most 2K.
- Text: adapted from the novella in the book's voice; short signature lines may be used as written (see design section 4). Violence is stylized: stills, silhouettes, cutaways, aftermath. Never gore, and never the self-harm from the book's opening as anything shown or played.
- Do not weaken or delete a test to get green. If a test is wrong, fix it and explain in the run log.

## Finishing

- Green (`bash tools/run_tests.sh` passes, screenshots looked at): `git fetch origin main`, rebase the run branch on it, re-run tests, fast-forward `main`, push `main`, delete nothing.
- Not green: push the run branch, leave `main` alone, and write exactly what fails in the run log.
- Never force-push. Never delete or rewrite branches, tags or history. Never commit secrets, tokens or build outputs (exports go to releases, not git).
- Update `docs/BACKLOG.md` (mark done with date and commit, add newly found items in the right milestone) and append a `docs/RUNLOG.md` entry. These two files may be committed straight to `main` even when the code branch is not merged.
- An item that has failed in three runs: mark it `BLOCKED` with the reason and say so in the report.
- End commit messages with the attribution lines the session's system reminders specify.

## Checkpoint builds

When the last item of a milestone that ends with a checkpoint is done, the run that finishes it:
1. Downloads `Godot_v4.4.1-stable_export_templates.tpz` from the same GitHub release and installs the templates.
2. Exports Linux x86_64 (the Steam Deck build) and Windows x86_64 with the presets in `export_presets.cfg`, zips each, and smoke-tests the Linux build headless.
3. Publishes a GitHub pre-release `demo-cpN` with both zips and `docs/INSTALL.md` (try `gh release create`; if GitHub refuses, send Brian the zips with SendUserFile and say why).
4. Tells Brian the checkpoint is ready and what to try on the Deck. Runs do not wait for him; his notes arrive in `docs/PLAYTEST_NOTES.md`.

## Report

SendUserMessage, under 120 words, phone-friendly: item worked, whether it reached `main`, one notable decision, what is next, and progress as "N of M backlog items done". Build B attaches one fresh screenshot with SendUserFile. Then a PushNotification with a one-line summary if that tool is available.

## Stop condition

When every item in `docs/BACKLOG.md` is done and section 2 of the design is fully met, the Design run publishes release `demo-v0.1.0`, calls `list_triggers`, turns off (`update_trigger` with `enabled=false`) every scheduled task whose name starts with "Defiled —", and tells Brian. No run deletes a scheduled task.
