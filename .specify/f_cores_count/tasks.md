# Tasks: f_cores_count

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-29 (Claude, with Matt). No module code yet; Phase 0 decisions accepted 2026-11-29.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit). Read `CLAUDE.md` Claims before ticking anything.

## Phase 0: gates and the mirror (BLOCKING for Phase 1)

Matt chose on 2026-11-29 (chat): the outlet is a 1x1 float32 texture; events are both triggers and a smoothed rate; v1 triggers mean "count went up" and "count went down". Matt accepted Claude's recommendations on T001 to T009 on 2026-11-29 (chat: "Accept all"); D9 (menu category) stays held by `G-menu`. Phase 0 is done (T011, T012). Next: Phase 1, T020.

- [x] T001 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE verification tiers] Which tiers apply: tier 1 mirror (yes: the reduction, the detector pin, the counter), tier 2 bench correctness (yes), tier 2 cost (record an upper bound, or resolve with the amplified method only if a number is needed), tier 3 live (yes). Recommend as stated.
- [x] T002 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D1] Name. Recommend `f_cores_count`.
- [x] T003 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D2] Separate module reading the field, with its own detector copy. Recommend yes.
- [x] T004 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D3] Reduction: block sums (not averages), out-of-range reads 0. Recommend k = 8 (4 stages at 1080p).
- [x] T005 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D4] Four outlets: count, up, down, rate. Recommend as spec.
- [x] T006 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D5] Count scaling: `full_scale` Param, default 64, not clamped. Recommend yes.
- [x] T007 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D6] Pulses one frame; `rate` a one-pole of `abs(count change)` with the time constant in ms from elapsed time, 250 ms clamp. Recommend yes.
- [x] T008 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D7] One 1x1 feedback state (previous count, rate); pulses lag one frame, documented. Recommend yes.
- [x] T009 DECIDED (Matt, 2026-11-29, chat: "Accept all") [GATE D8] Bypass = neutral black on every outlet. Recommend yes.
- [x] T010 [GATE D9] Menu category. Held by `G-menu`; decide at Phase 3 (not a Phase 1 blocker).
- [x] T011 [CLAUDE] DONE 2026-11-29 (offline Claude): `tests/modules/cores_count/cores_count_mirror.py` and `test_cores_count.py`, 11/11 (`tests/run.sh -q tests/modules/cores_count/test_cores_count.py`, `tests/logs/20261129-122244-offline.log`; one first run failed on my own tolerance, a test premise, fixed). Covered: stage ladder (1080x1920, k 8: 135x240, 17x30, 3x4, 1x1), block sum equals plain sum exactly at nine sizes including 255x129, 1001x563, 1x7, 7x1 (k 2 and 8), all-ones 1080x1920, count equals the detector's marks on noise, and equals the float64 reference on 12 saved spike states (PT, DT, STAB, FRZ; scratch states are gitignored, the test skips if absent), uniform field 0, counter pulses and closed-form rate (d (1 - (1-a)^n)), dt clamp, decay; a model of `an.mean` is inexact at 1080x1920 (inferred model, edge read assumed to clamp); mutation check: the averaging and edge-dropping variants are both caught. NumPy mirror and tests in `tests/modules/cores_count/` (after T001 to T009): the reduction against the plain sum on 256x256, 1080x1920, 255x129, 1001x563, 1x7; detector equal to `cores_mirror`; counter closed form; one mutation check. Record the run and log path here.
- [x] T012 [CLAUDE] DONE 2026-11-29 (offline, read from `build/build_patcher.py` lines 1282 and 2100, not built): a `pix_chain` node's `gen` is resolved as `def_dir / gen`, so `"gen": "../f_cores/codebox_detect.gen"` should reach `f_cores`' codebox; `gen_code` inline is the other route. Inferred until a build runs. Trade-off: editing that codebox would then drift both modules; a copy pinned by a mirror test avoids that. Decide at Phase 1 (T020). Can the builder reuse `src/f_cores/codebox_detect.gen` from another module, or must it be copied? Record the answer (read `build/spec.md`, `references/builder.md`).

## Phase 1: build (after T001 to T009 and T011)

- [x] T020 DONE 2026-11-29 (offline Claude, never compiled on the GPU): `src/f_cores_count/codebox_detect.gen` (a PINNED COPY of `f_cores`' file, Matt's choice 2026-11-29; the test pins the bytes), `codebox_sum.gen` (one file, four stages, 8 by 8 block sum, out-of-range reads 0), `codebox_count.gen` (counter: out1 count/full_scale, out2 up, out3 down, out4 rate/full_scale, out5 state). Deviations from the spec text, to confirm: `rate` is scaled by `full_scale` like the count (spec D5 named only the count); the state holds at 1x1 so a frame-size change does NOT reset it (at most one pulse after a resize; FR-005 is met for load only); four sum stages cap the frame at 4096 on a side.
- [x] T021 DONE 2026-11-29 (offline Claude): `src/f_cores_count/definition.py` (detect, s1 to s4, count, hold; raw-box network turns `r dim` into each stage's `@dim` and in/out size Params with `expr ($i1 + 7) / 8`, and a `timer` feeds `dt`), `build/build_patcher.py` wrote `package/patchers/f_cores_count.maxpat`; drift 1 of 1 reproduces; preflight Part 1 (`build/py.sh build/preflight.py f_cores_count`): patcher, drift, contracts, bypass ok; registration, readme, doc, helpfile RED as expected (Phase 3); tests 13/13 (`tests/logs/20261129-122529-offline.log`, adds the detector-copy pin and the stage-id check). NOT checked: that the codeboxes compile on the GPU, that the size network and timer do what they should in Max.
- [ ] T022 Bench WRITTEN 2026-11-29 (offline Claude), NOT RUN: `tests/modules/cores_count/bench_cores_count.py` (detect, one sum stage and the four-stage ladder against the mirror and the plain sum at 256x256, 1080x1920, 255x129, 1001x563, 64x33; end to end on noise and an upsampled f_cgl state; the counter over a scripted sequence with the state chained job to job; bypass; first frame) and `bench_cores_count_cost.py` (a record), registered in `tests/lib/benchdeps.py`. Run needs Matt's go and Max in the foreground: `tests/bench.sh -q tests/modules/cores_count/bench_cores_count.py`, then the cost file. Not covered by these: the shipped patcher (size network, timer, feedback), which the module contract bench sees (`BYPASS_EXPECT` entry owed in Phase 3).

## Phase 2: Matt's looks, Phase 3: registration and docs

Written when Phase 1 is done. Registration follows the `f_cores` list (menu, README row and Demos stub, `BYPASS_EXPECT`, `benchdeps`, inventory, helpfile, reference doc, preflight).

## Record

(empty)
