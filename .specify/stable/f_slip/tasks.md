# Tasks: f_slip

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-22 (Claude, offline). 
Commit at each checkpoint. Bench runs: announce first, Max in front, hold if Matt is using the machine. Each record line says who
observed what (offline by Claude, or live by Matt) and when. **[Matt]** marks a task that needs him.

## Phase 0: answers

- [x] T001 Read and credit a source on lock loops and on how a TV finds its rows (`docs/provenance.md` first). Update Sources in `spec.md`. Blocks T003. **Done 2026-12-23 (Claude, offline):** five sources credited; the loop and the slip-rate formula hold up, Pull's form and the vertical loop are ours (`spec.md`, "Checked against sources").
- [x] T002 **[Matt]** Yes, 2026-12-23. The rule question in plan P-2: a script that fills a small texture counts as control data and needs no new exception.

## Phase 1: offline core

**Verify**: test: `tests/run.sh -q tests/modules/slip/test_slip.py` -> all pass

- [x] T003 [US1, US2, US3] `package/javascript/f_slip.js`: `Slip` ported (P-1), Detune table (P-5), `hit`, Roll, unwrapped rows (P-7), measured time. No script globals inside loops.
  - 2026-12-23, offline by Claude (Node, not run in Max): 16 settings at 30 and 60 fps, 400 frames each with hits and slips, match `late_pull.py` to 3e-8 of a width; still when locked; recovery 3.58, .455 and .170 s at Grip 0, .5 and 1, the same at 24 to 120 fps; 32 corners with an uneven clock and bad numbers stay finite, no seam. The checks were throwaway; T004 and T005 are the tests.
  - Same day, two faults found while writing the tests and fixed: every readback restarted the slow brightness average (it cut Pull's bends to well under their size), and a loop read `Math` from the script's globals, which made a frame about 8 times slower in Node (.19 ms, now about .02).
  - Reads **red and green** from the strip (plan P-3). `timing 1` sends the average ms every 5 s from outlet 2, for T011.
- [x] T004 [US1, US3] `tests/modules/slip/test_slip.py` with `run_script.js`: same shifts as the Python; exactly still when locked; recovery range at least 10 to 1; 30 and 60 fps agree; the now-and-then zone at least 15% of Detune at Grip .5; D6 and D7 at Damping .5.
- [x] T005 [US2] Same file: two pictures bend less than 30% alike; a black picture gives no pull; five minutes at every corner, finite.
- [x] T006 [US1, US4] `tests/modules/slip/slip_mirror.py`: edge, move and map, including rows that pass a whole width.
  - T004 to T006, 2026-12-23, offline by Claude: 15 of 15 pass (`tests/logs/20261223-163931-offline.log`, local). Rows match the Python to 3e-8 of a width. The two videos in the tests are made up, since real footage is not in the repo; they give a zone of 32 and 27%. The real two, run once through the shipped script (2 frames of delay left out), give 27 and 34% at Grip .5, as in the spec, and full Detune slips about 4 times a second at Grip .75 and never at Grip 1.
  - For T007: `slip_mirror.py` places the edge taps off texel borders, reads with `nearest()`, and moves with four `nearest()` taps, so no shift is an exact copy (`sample()` is not exact there, `jit-gen-codebox` sampling notes).
- [x] CHECKPOINT: commit. 2026-12-23.

## Phase 2: codeboxes

**Verify**: command: `tests/bench.sh -q tests/modules/slip/bench_slip.py` -> all pass

- [x] T007 [US1, US2, US4] `src/f_slip/codebox_edge.gen`, `codebox_move.gen`, `codebox_map.gen` (`jit-gen-codebox` skill first). The edge stage writes red and green (P-3).
  - 2026-12-23, offline by Claude: written; compiled and benched in T008. Their text, run as JavaScript on a 64 x 45 picture, matches the mirror: edge 6e-8, move 2e-5, map 3e-7; no shift and bypass are exact copies.
  - For T009: `move` and `map` render at the render size (`map` reads only the 1 x 540 strip, so its size must be set), `edge` at 1 x 540; `move` and `edge` need `fw` and `fh`. The script's message for the roll is now `param roll_amt`.
- [x] T008 `tests/modules/slip/bench_slip.py`, registered in `tests/lib/benchdeps.py` (`bench-test-authoring` skill first): each stage against T006 at a non-square size; GPU cost at 1080p against 2 ms.
  - 2026-12-23, bench run by Claude in Max, Matt's go: 5 of 5 (`tests/logs/20261223-164534-bench.log`, local). At 320 x 180 and 180 x 320: edge 1e-7 (also at 1280 x 720), move 5e-4 on white noise and exact when locked, map 1.4e-6. Cost at 1080p at most 1.58 ms for the three stages; each reading is an upper bound, the bench's own overhead.
  - The first run failed on edge (up to .08 off on pictures of 540 rows or fewer): `nearest()` blends when a read is off a texel's center and the picture is being enlarged. The reads now snap to centers, so `edge` needs `fw` and `fh` too. The map's limit was also raised, 1e-6 to 4e-6, for float32 row numbers near 540 (the reason is in the test).
- [x] CHECKPOINT: commit. 2026-12-23.

## Phase 3: module

**Verify**: command: `build/py.sh build/drift.py -v f_slip` -> no drift; the contract bench passes

- [x] T009 [US1 to US4] `src/f_slip/definition.py`: script and readback as raw boxes, two outlets, feedback pair, panel, bypass that passes the picture and stops the script (`vsynth-bpatcher` skill first). The `demo_slip` stub row in `README.md` in the same change.
  - 2026-12-23, offline by Claude: written and built; loaded in Max in T010. No drift; `tests/logs/20261223-165018-offline.log` (contracts, 9 of 9), `20261223-165019-offline.log` (script, 15 of 15); both local.
  - Two changes to the plan, noted there: the picture's arrival sets off a frame, not `r draw`; Feedback has no pass-and-hold pair.
  - Panel: five dials with glyphs (four new ones in `f_dial_glyphs.js`), then a Feedback button and Hit. `timing 1` prints the script's ms per frame.
- [x] T010 `tests/contracts/bench_modules.py` row and `tests/modules/slip/bench_slip_module.py`: the strip read back equals the edge stage (P-3); locked at Pull 0 the output equals the input; bypass is exact, with outlet 1 at 0.5.
  - 2026-12-23, run in Max by Claude, Matt's go: 7 of 7 (`tests/logs/20261223-170312-bench.log`), contract bench 2 of 2 (`20261223-170525-bench.log`); both local, at 640 x 640 on a still picture.
  - The 1 x 540 readback arrives as sent, red in plane 1 and green in plane 2, within 2e-7 of the mirror's edge stage (P-3 settled). Pull 1 and Feedback settle within .2% of the bend the script gives offline. Bypass exact, outlet 1 at 0.5.
  - Locked at Pull 0 the picture is an exact copy, about 8 s after load. At 3 s a roll too small to see was left (7e-6 on noise), from the load itself.
- [x] T011 Two copies in one patch; script time from the log against 1 ms.
  - 2026-12-23, same run: a copy that gets no messages stays exactly still while the other leans and is hit. Script .28 to .36 ms a frame in 5 s averages over about 23 s, slipping with Pull, Detune and Roll up. Not in that number: unpacking the readback. Not tried: minutes at a time, where `v8` can slow down (`docs/max-reference/v8_script_speed.md`).
- [x] CHECKPOINT: commit. 2026-12-23.
- [x] T012 **[Matt]** [US1, US2] Hit it on a beat at low and high Grip; Pull and Feedback on live video.
- [x] T013 **[Matt]** [US3, US4] Ride Detune and Roll; low Damping (P-6); the softness of slants at 60 fps; outlet 1 in another module; the panel. He sets defaults.
  - 2026-12-23, Matt, live, on T012 and T013 together: "live looks pass -- it works great". No changes asked for, so the defaults, the panel and the link between Damping and strength (P-6) stay as built. He gave no separate notes per item.
- [x] T014 Tuning goes back into `src/f_slip/` and the mirror; tests rerun. Commit.
  - 2026-12-23: nothing to put back, no tuning asked for.

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_slip` -> no RED

- [x] T015 `docs/f-reference/f_slip.md`, two rows in `docs/f-reference/module-inventory.md`, the `docs/provenance.md` row. Credit the source read in T001.
  - 2026-12-23, offline by Claude. Credits also in `package/credits.md`; level Green.
- [x] T016 `package/help/f_slip.maxhelp` (`f-helpfile` skill). **[Matt]** opens it once.
  - 2026-12-23: written by Claude, offline, **not opened in Max yet**. Opened by Matt the same day: "helpfile looks right". Four messages to try (hit both ways, detune .7 and 0) and a second preview for outlet 1.
- [x] T017 README Patches row (110 characters) and `src/f_modules/menu.py` (Warp is the proposal; the family is Matt's), then regenerate menu, launcher and reference pages. Verify: `tests/run.sh -q tests/build/test_launch.py`, `tests/run.sh -q tests/build/test_refpages.py`.
  - 2026-12-23: menu group Space & Optics (Matt: "Yes, start it", to Claude's proposal). Launch 10 of 10, reference pages 3 of 3 (`tests/logs/20261223-171608-offline.log`, local); menu up to date.
- [x] T018 `module-preflight` skill; counts recorded here. Reconcile the root `.specify/plan.md` and this file.
  - 2026-12-23: `build/py.sh build/preflight.py f_slip`: 9 ok, 0 RED, 1 exempt (controls that drive the script, listed in `KNOWN_ISSUES`), 3 owed. Two owed lines are looks in Max: the module at its defaults (played live by Matt, T012) and the helpfile (T016). The third, sources without a link, was checked by eye: our own notes and model memory, nothing missing from the doc.
  - Panel checked by Claude from the definition, same day: five dials, each with a glyph, all assumed ridden live; Feedback a button that names its state; Hit a button. No number boxes or menus. No mismatch found.
  - Reviewed offline by Claude (fresh context), 2026-12-23, on Matt's go: R1 pass, R2 pass, R3 pass, R4 pass, R5 concern; advisory, Matt decides. Checked against the files, all four hold, and all were fixed the same day on Matt's go, with the credits line; the review predates the fixes: (1) the helpfile says outlet 1 is "gray where nothing moves", but Roll is not in it; (2) the helpfile does not say Pull imitates a fault, which `spec.md` asks for; (3) the doc says settling times hold "down to 15 frames a second", which is the script's limit; the test covers 24 to 120; (4) the doc lists no defaults. Small: `package/credits.md` leaves out the patent the doc cites. Not covered: Max behavior, patcher contents.
- [x] T019 **[Matt]** Go for `.specify/stable/f_slip/`. 2026-12-23: "move it to stable".

## Order

T001 blocks T003. T002 blocks T009. T008 needs T006 and T007. T012 and T013 in one session.
