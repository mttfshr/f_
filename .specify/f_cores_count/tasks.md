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
- [x] T022 DONE 2026-11-29 (offline files by Claude; RUN by Claude on Matt's go with Max foreground while Matt stepped away): `tests/modules/cores_count/bench_cores_count.py` 7/7 (`tests/logs/20261129-132833-bench.log`; the first run, 2/7, was a test bug: a 1x1 outlet comes back from the bench as a 2-D array, fixed by reshaping to (h, w, 4)). All three codeboxes COMPILE on the GPU. Detect equals the mirror texel for texel (256x256 noise, 144x256); each sum stage equals `block_sum` exactly at 256x256, 1080x1920, 255x129, 1001x563 and 64x33 (worst error 0); the four-stage ladder equals the plain sum exactly at all five sizes (stage sizes at 1080x1920: 135x240, 17x30, 3x4, 1x1, as the mirror says); detector to count end to end: GPU = mirror exactly on noise 256 (22054), noise 1001x563 (187642) and an upsampled f_cgl state at 1080x1920 (132); the counter over the 12-frame scripted sequence at three (full_scale, rate_ms) settings matches `counter_step` (up and down exact, rate within 1e-5), outlets RGB equal with alpha 1, the state chained job to job; bypass is black with alpha 1 on all four outlets; the first frame pulses nothing. Cost (`bench_cores_count_cost.py`, 1/1, `tests/logs/20261129-132902-bench.log`), every row an UPPER BOUND at the bench floor: 256x256 detect 0.236, s1 0.205, s2 0.205, s3 0.199, s4 0.211, sum 1.057 ms per frame; 1920x1080 detect 0.745, s1 0.340, s2 0.447, s3 0.437, s4 0.398, sum 2.367 ms per frame (the floor repeats per row, so the sums overstate: the true chain is under these). Not covered: the shipped patcher (size network, timer, feedback loop), which only the module contract bench and a live look see; Phase 3 adds the `BYPASS_EXPECT` entry and the contract bench run.

## Phase 2: Matt's looks, Phase 3: registration and docs

Phase 2 (Matt's live look) needs a demo patch and the module open in Max; not started.

## Phase 3: registration and docs

- [x] T040 DONE 2026-11-29 (Claude offline): `("Core Count", "cores_count", V)` in the Routing / Mod category of `src/f_modules/menu.py` (provisional, `G-menu` is Matt's to move; the outlets are control textures, so not Adapters like `f_cores`); `build/py.sh build/generate_menu.py` regenerated `f_modules.maxpat` and `f_addmod.js`.
- [x] T041 DONE 2026-11-29 (Claude offline): README Patches row in Routing / Mod (94 characters; no warning mark yet: nothing has been looked at in Max), an `unbuilt` Demos stub `demo_cores_count`, `generate_launch.py` run (70 modules, 59 clickable, 11 grayed: no helpfile yet); `tests/build/test_launch.py` and `test_generate_menu.py` pass (`tests/logs/20261129-133101-offline.log`).
- [x] T042a DONE 2026-11-29 (Claude offline): `tests/contracts/bench_modules.py`: `BYPASS_EXPECT` (const black, alpha 1, outlets 1 to 4), `PARTIAL_BYPASS_BY_DESIGN`, `INPUT_SIZE` (render size); two rows in `docs/f-reference/module-inventory.md`. `benchdeps` was done in T022. The contract bench has NOT been run (needs Matt's go, Max foreground, `BENCH_MODULES=f_cores_count`).
- [ ] T042b `docs/f-reference/f_cores_count.md` (with `## References`): the upstream of the helpfile; plain-language lead (the `f_cores` lesson).
- [ ] T043 `package/help/f_cores_count.maxhelp` through the `f-helpfile` skill, after T042b.
- [ ] T044 Dashboard tags (`.specify/dashboard_tags.toml`: `emergent-objects`, `discrete-items`).
- [ ] T045 Preflight: Part 1 is 6 ok, 2 RED (doc, helpfile) on 2026-11-29; Part 2a review and 2b look after the doc and helpfile exist.

## Record

(empty)
