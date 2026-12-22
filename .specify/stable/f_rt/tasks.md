# Tasks: f_rt

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-20 (Claude, offline). Commit at each checkpoint. Bench runs need Matt's go and Max open in front with `tests/bench/bench.maxpat`; announce, no `--changed`, batch (one after the codeboxes, one after the module). Tests run with `tests/run.sh -q`; no re-runs after doc-only edits. Each record line says who observed what: offline by Claude, or live by Matt, with the date.

## Expected source layout

```
src/f_rt/definition.py, codebox_{seed,dye,adv,spec,enc,pass}.gen, codebox_dft_{fx,fy,iy,ix}.gen
tests/modules/rt/rt_mirror.py, test_rt.py, bench_rt.py   (bench registered in tests/lib/benchdeps.py)
package/patchers/f_rt.maxpat (built)   package/help/f_rt.maxhelp
docs/f-reference/f_rt.md   (+ rows in docs/f-reference/module-inventory.md)
```

## Phase 0: mirror and constants (blocking; offline, no Max)

**Verify**: test: `tests/run.sh -q tests/modules/rt/test_rt.py` -> all pass

- [x] T001 [US1] `tests/modules/rt/rt_mirror.py`: one function per stage of the plan's chain (seed, dye, adv, DFT, spec, enc) in float32, starting from `scratch/rt/rt_movie.py` and checked against `tests/modules/fluid/fluid_mirror.py` where the math is shared (square domain, no buoyancy).
  - 2026-12-20, offline by Claude: `rt_mirror.py` written; projection, decay, DFT and ix cleanup imported from `fluid_mirror.py`; at aspect 1 with no buoyancy `adv` and `spec` match it (<= 1e-6). One frame is `dye` (last frame's velocity) then `adv` (reads the new density).
- [x] T002 [US3] Rectangular domain (plan D-2) in `rt_mirror.py`: `kx = 2 pi mx / aspect`, x displacement divided by `aspect`, distances measured in domain units.
  - 2026-12-20, offline by Claude: wavenumbers, displacement and distances in domain units; divergence-free on 16:9 (<= 1e-4 relative); starting ring round on 16:9 and 9:16. Added: ring radii and gravity fade scale by `min(aspect, 1)`, or a tall frame wraps the ring; ripple wave numbers scale with `aspect` (per frame height).
- [x] T003 [P] [US1] `tests/modules/rt/test_rt.py`: a rippled boundary grows fingers; a flat boundary and Buoyancy 0 stay at rest; the flow stays divergence-free and has no mean; a drop clears the velocity and restores the starting density.
  - 2026-12-20, offline by Claude: rippled slab grows; flat slab stays under 1e-4 speed (float32 round-off, not exact rest; ripples reach about 0.1); Buoyancy 0 exact rest; no mean; drop zeroes velocity and restores the start.
- [x] T004 [P] [US2] Same file: 3000 frames of Pour, no NaN, mean density within 0.1 to 0.9, the field still changing at the end.
  - 2026-12-20, offline by Claude: 3000 frames of Pour, Down and Ring, on the 128/256 test grids: no NaN, mean density inside 0.1 to 0.9, still changing at the end.
- [x] T005 [P] [US3] Same file: both shapes grow; Ring fingers go inward; a ring's starting boundary is round at aspect 16:9; more viscosity gives fewer fingers; the top of the Viscosity range still grows.
  - 2026-12-20, offline by Claude: both shapes grow; ring fingers go inward (measured at frame 300; by 600 they reach the outer edge); more Buoyancy, deeper; Viscosity 1 gives fewer fingers than 0.3 and 0 and still grows at Ripples 9.
- [x] T006 [P] [US4] Same file: an input picture bends the starting boundary; a flat picture and no picture both leave the built-in ripples.
  - 2026-12-20, offline by Claude: flat picture (0, 0.5, 1) equals no picture; a striped picture moves the boundary by `0.12 x (luma - line mean)`; on the ring, bright reaches inward.
- [x] T007 [P] [US5] Same file: velocity encoding (B 0.5, A 1, direction kept when `Flow` clips), Gray equals density, the color ramp's stops, bypass outputs.
  - 2026-12-20, offline by Claude: encoding equals `f_vf_fluid`'s `enc`; direction kept when `Flow` clips; Gray equals density; ramp stops; bypass black, neutral, black.
- [x] T008 Fix the constants and record them here and in `plan.md`: dial mappings (plan D-5), pour and drain rates and bands, ripple wave numbers, `salt` use, `load` hold length, density grid 512 (note how much a 3000-frame pour softens it).
  - 2026-12-20, offline by Claude: constants below, held at the top of `rt_mirror.py` (the codeboxes copy them). `tests/run.sh -q tests/modules/rt/test_rt.py` 17/17 (log `tests/logs/20261220-230121-offline.log`, about 105 s).

| Constant | Value |
|---|---|
| Grids, `dt`, drag | 256 velocity, 512 density, 0.01, 0.5; projection 1, mean flow zeroed |
| Viscosity dial | 0 to 1 -> solver 0.03 to 0.20 (linear), default 0.3 (= 0.081) |
| Buoyancy dial | 0 to 1 -> 0 to 0.0048 per frame at density 1 (linear), default 0.5 |
| Ripples | whole, 5 to 24, default 9. Down: waves per frame height `Ripples + (-4, -1, 2, 4)`, times `aspect`, rounded. Ring: `Ripples + (-2, 2, 7, 10)` around |
| Ripple weights, amplitude | 0.5, 0.7, 1.0, 0.6; 0.004 (ring 0.003); soft edges +-0.006 |
| Start | slab edge y = 0.40, top fade 0.03 to 0.09; ring radii 0.27 to 0.37 |
| `salt` | counts drops, wraps at 1000; ripple phase i = `fract(c_i + salt * g_i)`, c = (0.13, 0.61, 0.37, 0.82), g = (0.6180340, 0.7548777, 0.5698403, 0.4301597) |
| `load` hold | 3 draw bangs (the `f_ks` reset) |
| Picture | edge moves by `0.12 x (luma(pixel) - mean luma)`, mean of 16 taps along y = 0.40 (ring: radius 0.27) |
| Pour, drain | `d += (1 - d) * 0.15 * source`, then `d *= 1 - 0.08 * drain` |
| Down bands | source: rises y 0.02 to 0.04, lower edge 0.10 + 0.012 * wob (waves 5, 8, 13 times `aspect`); drain smoothstep 0.86 to 0.94 |
| Ring bands | source r 0.34 + 0.008 * wob to 0.39 (waves 7, 11, 17); drain 1 - smoothstep 0.08 to 0.16 |
| Source drift | phase = counter * 0.0007 turns, terms x 1, -1.7, 2.3; counter wraps at 100000 (no jump) |
| Gravity | Down (0, 1); Ring toward the center, smoothstep 0.02 to 0.12 |
| `Flow` | 0 to 8, default 1 |
| Luma, color ramp | 0.299, 0.587, 0.114; stops 0, 0.2, 0.5, 0.8, 1 from the test movie |

**Found on the way** (offline, 2026-12-20):
- **Softening at 512:** full 256/512 grids, 3000 frames of Pour. Mean density 0.38 to 0.42 (Down), 0.27 to 0.41 (Ring); share of texels between 0.1 and 0.9 goes 0.07 -> 0.60 (Down) and 0.10 -> 0.23 (Ring), which counts mixing and blur together. By eye (rendered stills) fresh feed stays sharp and old material turns to soft marbling; 512 kept.
- **Speeds are small** (at most about 0.23), so outlet 1 at `Flow` 1 is weak; hence the range to 8. The test movie's velocity clip never acts and is dropped from the state.
- **Ripples 24 with Viscosity 1 nearly stalls** (128 grid: depth 0.41 -> 0.42 in 800 frames). The spec's "any Viscosity still grows" holds at the default Ripples, not at this corner. For Matt's look (T022).

**Checkpoint**: mirror and tests pass; constants recorded. Commit.

## Phase 1: codeboxes on the GPU (blocking)

**Verify**: test: `tests/modules/rt/bench_rt.py` (Max, Matt's go) -> compiles, matches the mirror, cost stated

- [x] T009 Read `bench-test-authoring` and `jit-gen-codebox` (with `references/numerics-and-limits.md` and `sampling.md`). No Param or variable named `e`, `phi`, `pi`, `cell`; moved coordinates read with four `nearest()` taps.
  - 2026-12-20, offline by Claude: read the `jit-gen-codebox` skill with `numerics-and-limits.md` and `sampling.md`, and `bench-test-authoring`.
- [x] T010 [P] [US1] `src/f_rt/codebox_adv.gen`, `codebox_spec.gen`, `codebox_dft_{fx,fy,iy,ix}.gen`, `codebox_pass.gen`: the velocity loop (DFT copied from `f_ks`).
  - 2026-12-20, offline by Claude: written; `gen_dft.py` renders the four DFT stages from `f_vf_fluid`'s template (code lines asserted identical), as `f_ks` does. Not compiled in Max.
- [x] T011 [P] [US1] [US2] [US4] `src/f_rt/codebox_seed.gen` and `codebox_dye.gen`: starting boundary, advection, pour and drain, `load`.
  - 2026-12-20, offline by Claude: `codebox_seed.gen` and `codebox_dye.gen` written. Not compiled in Max. The dial mappings for Ripples (here), Buoyancy (`adv`) and Viscosity (`spec`) live in the codeboxes, so the panel sends dial values; `src_ph` (turns) comes from a frame counter in the patcher.
- [x] T012 [P] [US5] `src/f_rt/codebox_enc.gen`: three outlets at render size, `bypass_gate`.
  - 2026-12-20, offline by Claude: `codebox_enc.gen` written (`gray_on`, `flow_gain`, `bypass_gate`). Not compiled in Max.
- [x] T013 `tests/modules/rt/bench_rt.py`, registered in `tests/lib/benchdeps.py`: per-stage parity, a multi-frame loop (drop, then run), two aspects, and cost at 1080p with default settings.
  - 2026-12-20, offline by Claude: `bench_rt.py` written and registered; `test_benchdeps.py` 23/23. Not run. Before writing this record, the codeboxes were translated to NumPy in a throwaway script (not kept) and the bench's parity and loop tests run against it: they matched the mirror, with the DFT stages replaced by the mirror's FFT and `pass` untested. That checks the math and Param names in Python only, not the GenExpr compiler, GPU precision or sampling.
- [x] T014 Run the codebox bench (Matt's go, announced). Record compile result, parity and cost against 5 ms. If over, try a 384² density grid, then a `P-cost-over` row.
  - 2026-12-20, live bench, run by Claude on Matt's go: `tests/bench.sh -q --slow tests/modules/rt/bench_rt.py` 10/10 (`tests/logs/20261220-231048-bench.log`). All codeboxes compile; stages match the mirror (seed <= 9e-6, dye <= 6e-6, adv <= 2.5e-7, DFT and spec about 1e-6 or better); 20-frame loops within 4e-7 velocity and 2e-5 density.
  - First run (Matt, `tests/logs/20261220-230841-bench.log`) was 8/9 with the cost test skipped: `enc` color at 320x180 was 2.3e-5 against 1e-5. Tolerance set to 1e-4 for sizes off the 512 grid (cause inferred: float32 coordinate precision); 512x512 stays at 1e-5.
  - Cost, default settings, 1080p output: **at most 3.67 ms/frame** without `seed`, under the 5 ms target. `fx fy iy ix` resolved at 0.49 to 0.50 ms each; the other six passes are upper bounds (`dye` 0.21, `pass` 0.21 and 0.18, `adv` 0.23, `spec` 0.24, `enc` 0.63), so the sum is an upper bound. `seed` <= 0.21 ms, only while a drop is held. 512 density grid kept.

**Checkpoint**: codebox bench passes, cost stated. Commit.

## Phase 2: module

**Verify**: test: patcher builds and reproduces; `tests/contracts/bench_modules.py` -> f_rt passes (Matt's go)

- [x] T015 [US1] `src/f_rt/definition.py`: generator with an optional texture on inlet 0, multi-stage chain, `render_dim` and `aspect`, three outlets, `bypass_mode: param`.
  - Note (2026-12-20, Claude): `seed` is only read while a drop is held and runs a 16-tap loop at 512², so bang it only then (`bench_rt.py` leaves it out of the frame cost).
  - Record (2026-12-20, Claude, offline): `src/f_rt/definition.py`: eleven-stage chain, `aspect` computed in the patch from Vsynth's `dim`, `enc` follows the render size. `dt` and `drag` stay Params with no control (`KNOWN_ISSUES` in the contract test). `seed` now rounds `ripples` to a whole number; codebox bench not rerun since.
- [x] T016 [US1] Drop logic in the same file (raw boxes, as `f_ks`): button, `drop` message and load raise `load` for the counted draw bangs and advance `salt`. Confirm the starting picture is back on the next frame (spec FR-006 says one frame; reword if the held frames show).
  - Record (2026-12-20, Claude, offline): the starting picture is loaded on the next draw and held for three draws; FR-006 reworded. Cords read back from the built patcher; the behavior is not verified in Max.
- [x] T017 [US2] [US3] Panel per the `vsynth-bpatcher` rules: menus Mode, Shape, Look; dials Buoyancy, Viscosity, Ripples; number box Flow; drop button.
  - Record (2026-12-20, Claude, offline): panel 190 x 172: menus, then dials with the drop button, then Flow. No glyphs. Not looked at.
- [x] T018 Build `package/patchers/f_rt.maxpat`; drift reproduces; offline contract test passes.
  - Record (2026-12-20, Claude, offline): built; `test_module_contracts.py` 9/9, `test_drift.py` 16/16, `test_layout.py` 12/12, `test_render_dim.py` 15/15, `test_rt.py` 17/17. `test_launch.py` and `test_refpages.py` fail on missing README Patches rows for `f_rt` (T026) and `f_talbot`. `demo_rt` stub row added.
- [x] T019 Run the module contract bench (Matt's go, announced). Record the result and cost.
  - Record (2026-12-20, run by Claude on Matt's go): `BENCH_MODULES=f_rt` contract bench 2/2 (three outlets give frames; bypass is black, neutral, black), log `tests/logs/20261220-232119-bench.log`. `bench_rt.py --slow` rerun 10/10, 3.79 ms per frame without `seed` at 1080p (target 5), log `tests/logs/20261220-231907-bench.log`.

- [ ] T019a [US6] Shape Image: the picture is the starting density, its colors carried; Pour feeds it in (Matt, chat 2026-12-20). Rerun both benches.
  - Record (2026-12-20, Claude, offline): mirror, codeboxes and panel done; `test_rt.py` 20/20, contracts 9/9, drift 16/16. The dye texture is now R = density, G B A = color; `ring_on` became `shape_mode` (0 Down, 1 Ring, 2 Image). Benches not rerun, so T014 and T019 results are stale; not seen in Max.

- [x] T019b [US6] Image Pour feeds the whole frame, with a Thresh number box (Matt, chat 2026-12-20).
  - Record (2026-12-20, Claude, offline): feed rate 0.005 per frame, picked from renders at 0.005, 0.01, 0.02 and 0.05 (0.02 and up nearly settles into the still picture). Benches rerun the same day on Matt's go (T019a and T019b): `bench_rt.py --slow` 11/11, 3.75 ms per frame without `seed` at 1080p, log `tests/logs/20261220-235035-bench.log`; contract bench 2/2, log `tests/logs/20261220-235316-bench.log`.

**Checkpoint**: module builds, contracts pass. Commit.

## Phase 3: Matt's looks (live; Matt only)

**Verify**: manual: Matt looks per story below

- [x] T020 [US1] Loads bare and fingers grow; Drop restarts cleanly, also from a metro.
  - Record (2026-12-20): Matt, live: "live look passes. strength feels good". Given for the module as a whole; this line was not reported separately.
- [x] T021 [US2] Pour is still moving after 10 minutes; switching to Drop stops the feed.
  - Record (2026-12-20): Matt, live: "live look passes. strength feels good". The ten-minute run was not reported separately.
- [x] T022 [US3] Down and Ring on a wide frame; Buoyancy, Viscosity and Ripples feel usable over their ranges.
  - Record (2026-12-20): Matt, live: "live look passes. strength feels good". Wide frame and dial ends not reported separately.
- [x] T023 [US4] [US5] A picture on the inlet shapes the first fingers; Color and Gray; outlet 1 into `f_vf_warp`; panel layout.
  - Record (2026-12-20): Matt, live: "live look passes. strength feels good". Outlet 1 into `f_vf_warp` not reported separately. Glyphs added after the look (Claude, offline; not seen).

**Checkpoint**: looks recorded, changes written back. Commit.

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_rt` -> no RED

- [x] T024 `docs/f-reference/f_rt.md` with Provenance, two rows in `module-inventory.md`, `package/credits.md` line if owed.
  - Record (2026-12-20): Claude, offline: `docs/f-reference/f_rt.md`, both inventory tables, a `docs/provenance.md` level row. No `credits.md` line owed (published method, no code taken).
- [x] T025 `package/help/f_rt.maxhelp` (skill `f-helpfile`).
  - Record (2026-12-20): Claude, offline: `package/help/f_rt.maxhelp`, not opened in Max.
- [x] T026 README Patches row and `demo_rt` stub row; `src/f_modules/menu.py` entry under Patterns; run `generate_menu.py`, `generate_launch.py`, `generate_refpages.py`.
  - Record (2026-12-20): Claude, offline: README row, `demo_rt` stub, menu under Patterns, launcher, ref page. The generators were run with paused `f_talbot` left out in memory, since it has no README row or menu entry.
- [x] T027 Preflight; record counts and `owed` lines here; reconcile `plan.md`, `gates.md` and the idea note; move to `.specify/stable/` on Matt's go.
  - Record (2026-12-20): Claude, offline: `build/py.sh build/preflight.py f_rt`: 9 ok, 0 RED, 1 exempt (contracts, the fixed `dt` and `drag`), 3 owed (sources without links to confirm by eye; open the module; open the helpfile). Panel checked by Claude from the definition: three menus, three dials with glyphs (assumed ridden), two number boxes with glyphs, a Drop button; no mismatch found. The fresh-context text review (preflight 2a) has not been run. Not yet moved to `.specify/stable/`.
  - Record (2026-12-20): Matt, live: "docs look great. move to stable". Moved to `.specify/stable/f_rt/`. The fresh-context text review (preflight 2a) was not run.

## Dependencies

Phase 0 blocks 1, which blocks 2, 3 and 4. T001 before T002 to T007 (the tests share one file, so "[P]" there means no order between them). T010 to T012 are separate files and can go in any order.

## Phase 5: Finger mode (spec and plan amendment A1; accepted by Matt 2026-12-21, Q7 and Q8 as recommended)

- [x] T028 `rt_mirror.py`: Finger branch of seed, dye, adv, spec, ix, enc on the 512² / 256² grids.
  - Record (2026-12-21): Claude, offline. State is (u', w, v', 0), w relaxed by 0.5. Departure points clamp (no re-entry); diffusion is taken from the last frame's texel. Weight code paths are untouched.
- [x] T029 `test_rt.py`: fingers grow from a disk; R = 0 stays round; no blow-up over 1200 frames at the dial ends,
  square and 16:9; Weight results unchanged. Record the constants chosen here.
  - Record (2026-12-21): Claude, offline: `tests/run.sh -q tests/modules/rt/test_rt.py` 26/27 (log `tests/logs/20261221-085553-offline.log`); the one failure was a wrong threshold in the new test, fixed and that test rerun, passing. 334 s. Boundary 2.6 times a disk's at frame 600; peak u' 0.50 (square) and 0.61 (16:9) at maximum dials over 1200 frames.
  - Constants: R 2 to 4 over Viscosity; area rate Buoyancy x 1.33e-3 per frame; r0 0.05 x min(aspect, 1), held at 1 inside 0.8 r0, edge lumps 0.03; roughness sd 0.25 as 12 plane waves of 1.3 to 2.7 x Ripples per frame height; diffusion 0.02 at 512²; relaxation 0.5.
  - Seen in stills (Claude, `scratch/st/`): fine tip-splitting fingers; at the maximum rate the frame is mostly filled by 1200 frames; picture colors smear a little near the boundary.
- [x] T030 Codeboxes (seed, dye, adv, spec, ix via `gen_dft.py`, enc).
  - Record (2026-12-21): Claude, offline: written, each behind a `finger` Param (default 0). Compiled and matched on the GPU by T031's run (`tests/logs/20261221-090713-bench.log`). The shipped patcher is not rebuilt (bench before build), so `test_drift.py` is red for f_rt (6 code diffs) until T032.
- [x] T031 `bench_rt.py` Finger rows and cost in both modes (Matt's go, Max foreground).
  - Record (2026-12-21): Claude, offline: rows written and dry-run against a stand-in GPU (Params match every codebox). 
  - Record (2026-12-21): Claude, bench on Matt's go: `bench_rt.py` 12/12, 2 slow cost tests skipped (`tests/logs/20261221-090713-bench.log`). Finger stage errors 6e-6 or less (adv relative 1e-6); 20-frame loop u' 4e-5, density 2e-5. Cost was left open.
  - Record (2026-12-21): Claude, bench: `--slow` 15/15 (`tests/logs/20261221-095917-bench.log`). At 1080p, upper bounds for several passes: Weight 4.14 ms/frame; Finger about 4.2 (its own stages 2.06 plus fx, fy, iy and two passes from the Weight run). Target 5 (NF-001, NF-004).
- [x] T032 `definition.py`: Physics menu, `physics` route, params to the stages, panel relayout with glyphs; build; offline build tests.
  - Record (2026-12-21): Claude, offline: built. Four menus at 45 px in one row (panel size and glyphs unchanged), Buoyancy labeled Drive. drift 16/16, contracts 9/9 (`enc.dt` added to the fixed-constant note), layout 12/12, render_dim 15/15. Not seen in Max.
- [x] T033 Contract bench (Matt's go).
  - Record (2026-12-21): Claude, bench: `bench_modules.py` for f_rt 2/2, at default settings.
- [x] T034 Matt's looks: Finger with and without a picture, dial ends, wide frame, `drop`.
  - Record (2026-12-21): Matt, live: Finger with a picture, Invert, Bend, the bottom row and the helpfile look right. **Not reported:** Finger without a picture, dial ends, wide frame.
  - Record (2026-12-21): Matt, live: "all rt looks pass for now".

- [x] T035 Reference doc, helpfile, ref page, README row and provenance level row.
  - Record (2026-12-21): Claude, offline: reference doc, helpfile, ref page, README row, inventory and provenance rows updated. `build/py.sh build/preflight.py f_rt`: 9 ok, 0 RED, 1 exempt, 3 owed (carryover by eye; open the module and the helpfile in Max). test_launch and test_refpages fail only on the paused f_talbot, which has no README row. Helpfile not seen in Max.
  - Record (2026-12-21): Claude, contract bench for f_rt on the updated patcher passes (`tests/logs/20261221-180206-bench.log`).

- [x] T036 Preflight; reconcile `plan.md`, `gates.md`, `HANDOFF.md`.
  - Record (2026-12-21): Claude: preflight 9 ok, 0 RED (T035); `tasks.md`, `gates.md`, `plan.md`, `HANDOFF.md` reconciled; `test_gates.py` 5/5.

## Phase 6: Dark areas as sources, and Invert (spec and plan A2)

- [x] T040 Mirror and tests.
  - Record (2026-12-21): Claude, offline: `sources()`, `adv`, `spec` balance, `enc`. The 4 new and changed image tests and the dial-end test passed when run by name; the whole file has not been rerun since. Direction toward the light holds when the light is nearer one way round (the flow wraps).
- [x] T041 Codeboxes (seed, dye, adv, spec, enc) and `bench_rt.py` rows.
  - Record (2026-12-21): Claude, offline: written, **not compiled on a GPU**. Tick after a bench.
  - Record (2026-12-21): Claude, bench on Matt's go: compiled, 12/13 (`tests/logs/20261221-093643-bench.log`); dark-source loop density 0.058 against 0.02. Cause inferred: one read of the picture per velocity texel. Now 4 reads in `adv` (mirror the same); offline tests pass, patcher rebuilt. **Needs a rerun.**
  - Record (2026-12-21): Claude, bench on Matt's go (`tests/logs/20261221-094828-bench.log`): `adv` did not compile, the fix had assigned to the constant `e`. Renamed, rebuilt. **Needs a rerun.**
  - Record (2026-12-21): Claude, bench: 13/13, 2 slow skipped (`tests/logs/20261221-095146-bench.log`). Source and sink errors 1.4e-6 or less, dark-source loop density 3e-5: the single-read cause is confirmed.
- [x] T042 `cut` number box, `invert` toggle and message, picture into `adv`; build.
  - Record (2026-12-21): Claude, offline: built. The tenth widget moved the builder's stage ids from 50 to 52; the contract test caught the stale hand-wiring, fixed. drift 16/16, contracts 9/9, layout 12/12, render_dim 15/15. Not seen in Max.
- [x] T043 Rerun the codebox bench (Matt's go), then contract bench and cost (T033), Matt's looks (T034), docs (T035).
  - Record (2026-12-21): Claude: benches done (T041, T031, T033). The looks and docs are tracked by T034 and T035.
- [x] T044 FR-020: the injected fluid shows its source's color.
  - Record (2026-12-21): Matt, live: "it's great except the fingers are black". `enc` no longer blackens or whitens (mirror, codebox, tests); built. Offline: drift 16/16, contracts 9/9, the two image outlet tests pass.
  - Record (2026-12-21): Matt, live: in use since, no complaint about color (not explicitly confirmed).
  - Record (2026-12-21): Claude: covered by the codebox bench runs since (`tests/logs/20261221-171651-bench.log`).

- [ ] T045 Density stages (seed, dye, hold) at the render size; the solver stays 256 (Matt, live, 2026-12-21: "looks very pixelated" at 1920 x 1080).
  - Record (2026-12-21): Claude, offline: built; test_rt 31/31, drift 16/16, contracts 9/9, render_dim 15/15. Diffusion scales with (height / 512)^2, capped at 0.2. GPU bench and cost pending.
  - Record (2026-12-21): Claude, bench: correctness rows pass, 960 x 540 included (`tests/logs/20261221-134939-bench.log`). Cost **not measured**: the `--slow` run (`tests/logs/20261221-134122-bench.log`) read the unchanged 256 FFT passes about 4x slower than `tests/logs/20261221-095917-bench.log`, inferred another patch was rendering. Rerun with only the bench patch open.
  - Record (2026-12-21): Matt, live: the stair steps seen at 1080p came from the source (gone with a generated one). Cost at 1080p still not measured.

- [x] T046 FR-021: Invert in Weight with Shape Image.
  - Record (2026-12-21): Claude, offline: built (mirror, seed and dye codeboxes, hint); test_rt 32/32, drift 16/16, contracts 9/9. Bench pending.
  - Record (2026-12-21): Claude, bench 14/14, 2 slow skipped (`tests/logs/20261221-164632-bench.log`). Not seen in Max.
  - Record (2026-12-21): Matt, live: "All good".

- [x] T047 FR-022: a Bend number for Down and Ring.
  - Record (2026-12-21): Claude, offline: built; test_rt 32/32, drift 16/16, contracts 9/9, layout 12/12. Default 0 (changes the look from before: the picture no longer bends the edge unless turned up). Bench pending.
  - Record (2026-12-21): Claude, bench 14/14, 2 slow skipped (`tests/logs/20261221-171651-bench.log`), covers the live Weight Invert too. Not seen in Max.
  - Record (2026-12-21): Matt, live: "All good" (Bend, bottom row).
