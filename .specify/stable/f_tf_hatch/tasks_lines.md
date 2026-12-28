# Tasks: f_tf_hatch, Lines style

Spec: `spec_lines.md`. Plan: `plan_lines.md`. Created 2026-12-27 (Claude). Each record line says who observed what.

## Phase 0: spike

- [x] T097 Offline mock against hatch (Claude, NumPy, 2026-12-27; `spike/lines/offline_mock.py`).
- [x] T098 Codeboxes compile and grow lines on the GPU (Claude, codebox bench, 2026-12-27; `spike/lines/bench_stripes.py`, 1/1).
- [x] T099 Scratch patch with a live picture; Matt: "Good when moving" (live, 2026-12-27).
  Settings seen in the patch later, after Matt had been playing with it (read from the screen by Claude, 2026-12-27; he did not say he prefers them): spacing 6, bite 2.3, tone 1, floor 0.03, noise 0.3, Strength 231, on the turning leaves still.
- [x] T101 [US1] Cost probe (Claude, codebox bench, 2026-12-27; `spike/lines/bench_idle_cost.py`, `tests/logs/20261227-095941-bench.log`). Measured at 3840 x 2160 and divided by 16 for the 960 x 540 grid (the scaling is inferred). **Idle:** all five passes read at the bench floor, so at most 0.80 ms together; the real cost is not resolved. **Active:** only `along` resolved (0.26 ms); the five are at most 0.89 ms. Strokes by upper bounds is 4.62 + 0.80 = 5.42 ms against the 5 ms gate; both terms are mostly floor readings. Claude's lean: go on in hatch, and size the loop stages to a few texels in Strokes (plan).

## Phase 1: offline core

**Verify**: test: `tests/run.sh -q tests/modules/tf_hatch/test_tf_hatch_lines.py` -> all pass

- [x] T102 [US2] `tf_hatch_lines_mirror.py`, one function per stage. Find the cause of the near-vertical zigzag and fix it. Done (Claude, offline, 2026-12-27): `tf_hatch_lines_mirror.py`. **Zigzag cause:** equal march steps of a whole number of texels (vertical lines at spacing 10: ripple 0.33); **fix:** uneven steps, 0.7 to 1.3 of spacing/5 (0.003).
- [x] T103 [US2] Tests: direction and spacing on synthetic fields, defects without a seam, start from zero, restart, settling frames. Done (Claude, offline, 2026-12-27): `test_tf_hatch_lines.py`. An even field comes to rest; around defects the lines creep.
- [x] T104 [US3] Tests: controls at both ends, non-square and tall grids, zero tensor, unconnected input. Done (Claude, offline, 2026-12-27): same file. Dial limits in spec L6.

## Phase 2: codeboxes

- [x] T105 [US1 to US3] New codeboxes (Claude, 2026-12-27): `src/f_tf_hatch/codebox_lines_{blur_h,blur_v,along,across}.gen` and `codebox_stage_e3_style.gen` (E3 with the Style choice; style 0 equals the shipped E3 exactly). Not wired: the shipped patcher is unchanged. The E2 early-out and the idle early-outs moved to T107.
- [x] T106 Bench (Claude, live GPU, 2026-12-27): `bench_tf_hatch_lines.py` 7/7 (`tests/logs/20261227-104234-bench.log`). **`sample()` read nearest at the loop's coordinates** (error to 0.03), so `along` and `across` blend four `nearest()` taps by hand. Five loop stages at most 1.53 ms at 960 x 540 (4K reading / 16, inferred). Cost of Strokes with the idle stages moved to T108.

## Phase 3: module

- [x] T107 `definition.py`: stages, Style menu, panel swap, build; drift, contract, layout and render-size tests (`vsynth-bpatcher` skill first). Done (Claude, 2026-12-27): `f_hatch_style.js`, `test_tf_hatch_wiring.py`; offline tests green.
- [x] T108 Module contract bench; cost of both styles in the built module; the old hatch bench rerun. Commit. Done (Claude, live GPU, 2026-12-27): module contract bench 2/2, Lines bench 8/8; hatch bench 12/13, its 5 ms sum read 5.41 and 5.25 on upper bounds while E2 and E3 side by side with the old code were unchanged (about 4.4 ms). Lines and Tone seen running in the built module on the fruit still.
- [x] T109 [US1, US2] Matt looks: old patches, camera, a wide frame. Patch: `scratch/hatch_lines_looks.maxpat` (gitignored; `scratch/hatch_lines/gen_looks.py` writes it). Passed on Matt's word (2026-12-27, chat: tick and close). He used the looks patch and his feedback was acted on. **No look recorded** at old saved patches, the camera or a wide frame (the squished looks patch was fixed, not confirmed on screen).
- [x] T110 [US3] Matt looks: each control in both styles. Passed (Matt, live, 2026-12-27): Strokes "MUCH better ... the controls feel intuitive now"; Lines feedback acted on (settling, Spacing floor, Tone hiding, Restless removed). Not every control has its own recorded verdict.

## Phase 4: close-out

- [x] T111 `docs/f-reference/f_tf_hatch.md`, module-inventory and `f_tensor_type.md` rows, provenance and Sources. Done (Claude, 2026-12-27).
- [x] T112 Helpfile, README row, demo note, reference pages and launcher regenerated; preflight report cited. Done (Claude, 2026-12-27): `build/py.sh build/preflight.py f_tf_hatch` 10 ok, 0 RED, 1 exempt (contracts), 2 owed (`livelook`: module, helpfile); `generate_launch.py --check` and `generate_refpages.py --check` up to date. Demo note: no demo shows the Lines style yet.
