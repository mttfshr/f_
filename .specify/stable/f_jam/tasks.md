# Tasks: f_jam

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-21 (Claude, offline). Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine; one after the codeboxes, one after the module. Each record line says who observed what: offline by Claude, or live by Matt, with the date.

## Phase 0: spike answers still owed (Matt, live)

- [x] T001 [US1] In `scratch/jammed/jammed_grains_field.maxpat`: frame rate at 1,500 and 3,000 discs with Push 30, and whether the discs gather at the vortex center, also when it is moved up (Flip Y). Reopen it first: its push was wrong until 2026-12-21, see T010. If the rate is well below the gravity patch, revisit the default Count.
  - 2026-12-22, live by Matt: "all live looks pass" (no numbers given).
  - 2026-12-21, live by Matt, in the fixed patch: "Yes, it steers well". Flip Y is not needed in the module (its bench: a field pointing down moves the discs down).

## Phase 1: offline core (Block 1)

**Verify**: test: `tests/run.sh -q tests/modules/jam/test_jam.py` -> all pass

- [x] T002 [US1, US3] `package/javascript/f_jam.js`: layout for any aspect, gravity turn, force lookup, and the position, scale and color matrices, with the math in plain functions.
  - 2026-12-21, offline by Claude: `f_jam.js` written (v8), run in Node only, never in Max. Waits for the first `dim` before laying out; exactly half the discs are large. For T010/T011 to check in Max: whether a restart leaves old velocities (the spike did not clear them), and that an unplugged field reads back black.
- [x] T003 [US1, US3] `test_jam.py`, script part: layouts have no overlaps and stay in frame across Count, Fill, Size mix and aspect; forces point the right way on a known field; a black field gives zero force.
  - 2026-12-21, offline by Claude: 54 layouts (Count 1 to 3,000, three Fill and Size mix pairs, three aspects): no overlap, none outside; forces within 2e-6 of the exact field; black gives zero. About 0.04 ms per frame at 2,000 discs, Node. `tests/logs/20261221-225432-offline.log`, 13/13 with T004 and T005.
- [x] T004 [US4] `jam_mirror.py`: capture, flood, center map and disc picture. Test the map against a brute-force nearest-edge answer for 1, 200 and 1,000 mixed discs, clumped and spread. Set the allowed error first, since jump flooding is approximate.
  - 2026-12-21, offline by Claude: limits set before the first run (0.1 percent of pixels over half a pixel off, none over 2). Measured at 480 x 270: no pixel over half a pixel off, worst 0.16 pixel (1,000 clumped); exact center and radius inside discs. Same log.
- [x] T005 [US5] Same files: density stages; a full pack reads near its covered share, an empty frame reads 0, Spread keeps the average.
  - 2026-12-21, offline by Claude: full pack 0.891 to 0.906 against 0.9069; empty 0; average within 1.2e-4 of the discs' area and unchanged by Spread. Seven deliberate breaks in temporary copies (wrong y sign, no black guard, overlaps, late frames, too few passes, distance to center, no reflection) each failed the tests.
- [x] T006 Commit.
  - 2026-12-21, offline by Claude: committed with this record.

## Phase 2: codeboxes (Block 2)

- [x] T007 [US4] `codebox_flood.gen` and `codebox_comp.gen`, from the mirror (`jit-gen-codebox` skill first).
  - 2026-12-21, by Claude (bench): matched the mirror at the render size, but the chain cost 6.4 ms at 1080p (`tests/logs/20261221-230526-bench.log`), over the target. So the flood runs at half size (plan D-2): `codebox_half.gen` added, and `comp` joins the capture with the flood. Mirror and tests changed the same way, 13/13 offline (`tests/logs/20261221-230625-offline.log`).
- [x] T008 [US5] `codebox_cov.gen`, `codebox_blur.gen`, `codebox_dens.gen`, from the mirror: 128 x 128 for any frame shape, reflecting at the edges.
- [x] T009 `bench_jam.py`, registered in `tests/lib/benchdeps.py`: each stage against the mirror at a non-square size, and GPU cost at 1080p with the full pass count (`bench-test-authoring` skill first). Commit.
  - 2026-12-21, by Claude (bench): 7/7 at 320 x 180 and 180 x 320 (`tests/logs/20261221-230656-bench.log`). Center map exact inside discs, worst 0.12 pixel off elsewhere. Cost at 1080p at most 3.0 ms: 11 flood passes 0.7 ms (from the slope of repeated work), the other five stages upper bounds, 2.3 ms together. Not covered: the disc draw, the capture, the physics and the patcher.

## Phase 3: module (Block 3)

- [x] T010 [US4] Probe patch in `scratch/jammed/`: centers through `jit.gl.multiple` color into a float32 capture, compared with the script's own numbers (plan D-1). Matt opens it.
  - 2026-12-21, offline by Claude: moved ahead of Phase 2. `scratch/jammed/jp_probe.maxpat` (gitignored; made by `build_probe.py`) runs the real `f_jam.js` and physics and checks centers through color, drawing shape and direction, readback direction (the Flip Y half of T001), the floor position, and whether Restart stops the discs. It writes `scratch/jammed/probe_result.txt`. Tried against a simulated Max: passes when all is well, and each of seven faults is reported. Opened by Matt, below.
  - 2026-12-21, live by Matt (run), read by Claude from `scratch/jammed/probe_result_1.txt`: readback upright (no Flip Y); `restart` leaves the discs still, no `reset` needed; lowest disc 0.69 percent of the height into the floor; capture float32. **Colors came through wrong**: not one disc's center matched, cause not known. The "upside down" and "round" lines are void: the probe chose the direction from the color errors.
  - 2026-12-21, offline by Claude: `scratch/jammed/jp_probe2.maxpat` finds the direction from where discs are drawn, sends the color five ways and saves raw values.
  - 2026-12-21, live by Matt (run), read by Claude from `scratch/jammed/probe2_dump.txt`: **the color route works.** All 5,000 rows are bit-identical once read as A, R, G, B, the plane order of a Jitter matrix; both probes had read R, G, B, A. All 1,000 discs were drawn at their centers, upright. The first probe's "upright readback" line is void too (it tested x, not y); rows run top-down in the bench note of 2026-09-22 (`tests/lib/jxf.py`), measured on `jit.matrix`, not on `jit.gl.asyncread`.
  - 2026-12-21, offline by Claude: the same mistake was in the field lookup, in `f_jam.js` and in the spike: alpha was read as the x push, so discs were shoved right. Fixed in both; the test now feeds Max's plane order, failed on the old script and passes on the new one (13/13, `tests/logs/20261221-230103-offline.log`).
- [x] T011 [US1 to US5] `definition.py` and `jam_scene.py`: scene, walls that follow `r dim`, three outlets, panel, bypass. Build; drift and contract tests offline.
  - 2026-12-21, offline by Claude: built. The scene is inline in `definition.py`, as `f_sandpile` does it, so there is no `jam_scene.py`. The codeboxes now take the render size as Params (`dim` reads 1 inside a live module), and the flood is a fixed 12 passes. Drift 16/16, contracts 9/9, layout 12/12.
- [x] T012 Module contract bench. Commit.
  - 2026-12-21, by Claude (bench, in Max): contract bench 2/2 (`tests/logs/20261221-231628-bench.log`). New `bench_jam_module.py` runs the built module, 5/5 (`tests/logs/20261221-231758-bench.log`): all 1,000 discs in the center map, picture and map agree, gravity piles down, a field pushes the way it points, no push when unplugged. Codebox bench again after the size change, 7/7, at most 3.8 ms at 1080p (`tests/logs/20261221-231905-bench.log`).
  - (The numbers in the next two points were taken with wrong collision sizes; T021 has the right ones.)
  - Found there: a pile squashes. One-off runs, no log kept: share of the discs' own area visible in a pile of 1,000, and ms per frame at 3,000 discs, by physics rate: 60 Hz 0.82, 18.4 ms; 120 Hz 0.92, 22.2 ms; 180 Hz 0.93, 28.0 ms; 240 Hz 0.93, 32.0 ms. Built at 120 Hz.
  - Also one-off: 1,000 discs pushed into a corner, discs left in the map: Push 10 1,000; Push 30 about 970, steady from 130 to 600 frames, so buried and not leaking; Push 100 818. Into a central sink: Push 30 1,000; Push 100 944. The default of 30 comes from the spike and is Matt's to judge (T013).
- [x] T013 [US1, US2, US3, US5] Matt looks: unconnected pile with Turn; vortex and fluid fields; the material controls; density; bypass; a 9:16 frame.
  - 2026-12-22, live by Matt: "all live looks pass" (no numbers given).
- [x] T014 Matt looks: two instances in one patch; frame rate at the default Count in a normal patch; the Push limit.
  - 2026-12-22, live by Matt: "all live looks pass" (no numbers given).

## Phase 4: first reader (Block 4)

- [x] T015 [US4] Matt decides the reader (plan, Block 4: `f_vf_seeds` input recommended). Open its code and confirm the change fits before starting.
  - 2026-12-21, Matt: `f_vf_seeds`. It fits: only the merge stage changes, and it compiles.
- [x] T016 [US4] Build it, with its existing behavior unchanged when no map is connected (its current tests and bench pass).
  - 2026-12-21, by Claude: inlet 4 of `f_vf_seeds`. Size 0.2 (the default) is the disc's own radius. Offline: mirror tests 11/11 and 5/5, drift, contracts, layout and render_dim pass. In Max: merge codebox 2/2 (`tests/logs/20261221-232452-bench.log`), live module 2/2 (`tests/logs/20261221-232608-bench.log`), contract 2/2 (`tests/logs/20261221-232312-bench.log`).
  - One-off, no log: the previous patcher against the new one with no map, two settings, all three outlets: difference 0. A real `f_jam` map of 300 discs: seed coord equals the map, no mark outside its disc.
  - The codebox bench feeds six inputs and silently drops a seventh, so `bench_vf_seeds.py` packs two inputs into one.
- [x] T017 [US4] Matt looks: marks ride the discs through a jam and a slip.
  - 2026-12-22, live by Matt: "all live looks pass" (no numbers given).

- [x] T021 **Defect in `f_jam`: few discs are crushed by gravity.** Find the cause and fix it, then add low Counts to `bench_jam_module.py`, which only runs 1,000.
  - 2026-12-21, by Claude, in Max. Cause: `jit.phys.multiple` ignores new sizes for discs it already has unless they are sent again after a physics step, so after any restart the discs collided at their old sizes while the picture showed the new ones. Nearest distance over drawn diameter was 0.54 at Count 300 and 1.31 at Count 1,000 with Fill 0.2 (1 is right). Tried without effect: `local_scaling`, sending twice in one frame, shrinking to one disc in the same frame, resetting `shape`, `enable`, `kinematic`, `worldname`, `physparams`, `shareshape`.
  - Fix: `f_jam.js` sends the layout again two frames after a restart. Script test 13/13 (`tests/logs/20261221-234435-offline.log`), live bench 6/6 with 100, 300 and 3,000 discs and a thin Fill added (`tests/logs/20261221-234440-bench.log`), `f_vf_seeds` live 2/2 (`tests/logs/20261221-234556-bench.log`).
  - It also made the T012 one-off numbers wrong (step rates, Push limits, 22 ms at 3,000). Again with right sizes, no log: distance over diameter in a pile of 3,000 at 60 / 120 / 240 Hz: 0.63 / 0.96 / 0.99, so 120 Hz stays; 3,000 discs hold the bench's 60 fps; corner push in `docs/f-reference/f_jam.md`, Limits.

## Phase 5: close-out (Block 5)

- [x] T018 `docs/f-reference/f_jam.md`, module-inventory rows, provenance and Sources. 2026-12-22, by Claude; the six sources without a link checked against the doc's Provenance.
- [x] T019 Helpfile (`f-helpfile` skill), README row and demo stub row, menu entry, launcher and reference pages regenerated. 2026-12-22, by Claude: `package/help/f_jam.maxhelp`; the `f_vf_seeds` helpfile now lists its five inlets, from 0.
- [x] T020 Preflight report cited; Matt's helpfile look; move to `stable/` on Matt's go.
  - 2026-12-22, by Claude: preflight `f_jam` 9 ok, 0 RED, 1 exempt, 3 owed; the sources are done since, the module's live look passed (T013), so the helpfile look remains.
  - 2026-12-22, Matt: "Move it to stable", asked on condition that both helpfiles look right. Moved to `.specify/stable/f_jam/`, links updated.
