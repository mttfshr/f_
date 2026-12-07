# Tasks: f_timemap

**Spec**: spec.md · **Plan**: plan.md · Created 2026-12-06 (Claude). Nothing built.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

## Phase 0: gates (blocking)

- [ ] T001 [MATT] Try `jit.fx.tp.warp` on moving footage with a gradient map (its help patch), then say: build f_timemap anyway, or drop it.
- [ ] T002 [MATT] Accept or change plan.md Decisions 1 to 6 (ranges, defaults, map selection).
- [ ] T003 [CLAUDE] Record the tiers: tier 1 mirrors the read math, tier 2 is a module bench, no codebox bench for the shader (reason in plan.md).

## Phase 1: risks (scratch, before the build)

- [ ] T010 [CLAUDE] Extend `scratch/timemap_probe/`: `char` ring, two instances, a size switch, a float32 source, 1920 x 1080.
- [ ] T011 [MATT] Run it: instances independent, no stale frames after a size change, float32 source looks right, map the right way up, console lines.
- [ ] T012 [CLAUDE] Read `tests/lib/modulebench.py` and `benchclient.py`: can a module bench step frames and time this chain? Write the answer in plan.md. Skill: `bench-test-authoring`.

## Phase 2: mirror and build (US1, US2, US3)

- [ ] T020 [CLAUDE] `tests/modules/timemap/timemap_mirror.py` and `test_timemap.py`: head and written, delay clamp, rounding, two-slice mix, no wrap, `written` 0 and 1, restart, frozen. Run that one file with Matt's go.
- [ ] T021 [CLAUDE] `package/javascript/f_timemap_ring.js` (write, freeze, reset, restart on size change).
- [ ] T022 [CLAUDE] `package/code/f_timemap_read.jxs` (plan Decision 3; ramps; `map_on`).
- [ ] T023 [CLAUDE] `src/f_timemap/` `definition.py`, `codebox_out.gen`, `timemap_scene.py`; build, drift, offline contract test. Skills: `vsynth-bpatcher`, `jit-gen-codebox`.
- [ ] T024 [CLAUDE] README: Patches row (marked unverified), `demo_timemap` stub row; menu entry in `src/f_modules/menu.py` (category provisional, `G-menu`); run both generators.

## Phase 3: GPU (ask once, one bench session)

- [ ] T030 [CLAUDE] `tests/modules/timemap/bench_timemap.py`: numbered frames; constant and ramp maps, Depth 0, offset, interp, freeze, reset; register in `benchdeps.py`. Skill: `bench-test-authoring`.
- [ ] T031 [CLAUDE] `bench_timemap_cost.py`: whole chain at 1080p against 2 ms (Constraint 7); over 5 ms needs a gates row.
- [ ] T032 [CLAUDE] Contract bench, `BENCH_MODULES=f_timemap`.

## Phase 4: looks (Matt, live)

- [ ] T040 [MATT] US1: one source, ramps X, Y, radial; Depth 0 matches the input.
- [ ] T041 [MATT] US2: gradient, then noise or a shape on inlet 1; unplugging returns to the ramp.
- [ ] T042 [MATT] US3: freeze, sweep Offset; Reset.
- [ ] T043 [MATT] Two instances, a render size change, bypass, panel, console lines. Edits go back to `definition.py`.

## Phase 5: docs and close

- [ ] T050 [CLAUDE] `docs/f-reference/f_timemap.md` (include the `jit.fx.tp.warp` difference) and `module-inventory.md` rows.
- [ ] T051 [CLAUDE] Helpfile. Skill: `f-helpfile`.
- [ ] T052 [MATT] Helpfile look.
- [ ] T053 [CLAUDE] Preflight; update gate `P-wavetable-clip`. Skill: `module-preflight`.
