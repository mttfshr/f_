# Tasks: f_ca

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open
with `tests/bench/bench.maxpat`.

## Phase 0: numbers and codeboxes (blocking)

- [x] T001 NumPy mirror and `tests/modules/ca/test_ca.py`: the hash (histogram, neighbor and
      generation correlation), the five Life rule sets (glider, block, blinker), trail recurrence, wrap
      and off, event counts.
- [x] T002 Ising in the mirror: checkerboard halves; show that updating all at once misbehaves;
      statistics at low, critical and high temperature.
- [x] T003 `src/f_ca/codebox_step.gen`, `codebox_half.gen`, `codebox_view.gen`.
      _T001, T002 (Claude, offline, 2026-12-17): `test_ca.py` 11/11. T003: written; compiled and benched with T004.
      Rows round up, not to nearest. Life and Ising compared with the webgpgpu pages (`spec.md` Sources)._
- [x] T004 `bench_ca.py`, registered in `benchdeps.py`: compiles, matches the mirror, state survives
      the loop, two render sizes (one not square).
      _Claude, live bench, 2026-12-17: 9/9, `tests/logs/20261217-090218-bench.log`. The first run
      (`20261217-090104`) was 8/9: at reset count 200000 the hash's `num * 911` passed 2^24; reduced first._
- [x] T005 Cost at 1080p against 2 ms; record it here.
      _At most 1.20 ms Life, 1.18 ms Ising (step 0.24 or 0.22, half 0.24, view 1080p 0.73; all upper bounds;
      the hold copy not included). Same log._

**Checkpoint**: T001 to T005.

## Phase 1: module, Life (stories 1, 2)

- [x] T006 `definition.py`: chain, clock, two outlets, reset, seed, edge, density, trail, speed,
      cells; bypass on `view`; build. Panel by the `vsynth-bpatcher` widget rules.
- [x] T007 Menu entry (Patterns), README Patches row, Demos stub `demo_ca`, launcher,
      `BYPASS_EXPECT`; contract and drift tests.
      _T006, T007 (Claude, offline, 2026-12-17): `src/f_ca/definition.py`, built; `drift.py f_ca` reproduces;
      contract, drift, layout, launch and menu tests pass (`tests/logs/20261217-090607-offline.log`); `tests/build`
      and `test_ca.py` passed before the last rebuild (`tests/logs/20261217-090531-offline.log`). Widgets: Noise,
      Speed, Cells are dials, Trail and Density numboxes, Rule, Seed, Edge menus, one Reset button. `b` (Field) is
      a message with no dial until T008 / T009; the rule menu lists the five Life rules (Ising joins at T009).
      `preflight.py f_ca`: 6 ok, 3 RED (no reference doc, helpfile or provenance row: T013, T014), 2 owed (source
      carryover, live look). Not opened in Max; panel layout not seen; module bypass row not benched._

**Checkpoint**: Life runs in Max with its trail; Matt plays it.
_Passed: Matt, live, 2026-12-17: "Life works" (not itemized: rules, trail, reset, texture seed, panel)._

## Phase 2: Ising (story 3)

- [x] T008 Labels that follow the rule menu; confirm `set` on the label comments, also after a preset
      recall and at load.
      _Built offline (Claude, 2026-12-17). Matt, live, 2026-12-17: "Ising works" (not itemized: preset recall and load
      not recorded)._
- [x] T009 Ising in the menu, texture field; Matt sweeps temperature and patches a half-dark image.
      _Built offline (Claude, 2026-12-17): Ising in the rule menu, `b` is now a dial (Field), panel 250 wide;
      offline tests pass (`tests/logs/20261217-091128-offline.log`). No codebox change, no bench. Matt, live, 2026-12-17:
      "Ising works" (sweep and half-dark image not itemized)._

## Phase 3: forest fire (story 4)

- [x] T010 Mirror, codebox, menu entry, bench.
      _Mirror, codeboxes and menu entry done (Claude, offline, 2026-12-17; `test_ca.py` 13/13,
      `tests/logs/20261217-091435-offline.log`); bench owed. Fire spreads to the four side neighbors. Growth is
      `0.001 + 0.099 a^2` (never quite 0, so a burned forest returns), lightning `b^4 x 0.0005`. The trail follows
      the fire only._
      _Claude, live bench, 2026-12-17 (Matt's go): 10/10, `tests/logs/20261217-091843-bench.log`, forest exact over
      100 generations. Cost upper bounds: step 0.27, half 0.27, view 1080p 0.73, about 1.27 ms (hold not included);
      Life 1.25, Ising 1.26._
- [x] T011 Matt plays growth and lightning.
      _Matt, live, 2026-12-17: "Forest works" (dial ranges not commented on)._

## Phase 4: close

- [x] T012 Compare our code with the webgpgpu lessons listed in `spec.md` Sources; record the result.
      _Done with T003: recorded in `spec.md` Sources and `docs/f-reference/f_ca.md` Provenance. The forest-fire page
      (added later) was not compared._
- [x] T013 Reference doc, inventory rows, provenance row.
      _Claude, offline, 2026-12-17: Yellow; also a line in `package/credits.md` for Matt's review._
- [x] T014 Helpfile.
      _Claude, offline, 2026-12-17: `package/help/f_ca.maxhelp`, not opened in Max._
- [x] T015 `module-preflight`; idea note, gates and handoff.
      _`build/py.sh build/preflight.py f_ca`, 2026-12-17: 10 ok, 0 RED, 0 exempt, 3 owed (source carryover,
      confirmed by eye by Claude; live looks at the module and the helpfile; the module was seen by Matt, per
      T007 to T011). Not run: the fresh-context text review (2a), `--tests`, the module contract bench. Panel
      checked by Claude from the definition, 2026-12-17: four dials (a, b, speed, cells), two numboxes (trail,
      density), three menus, as the widget rules say; `b` has no name in the Life rules and no dial has a glyph._

T012 runs before the first commit of the codeboxes (`docs/provenance.md`), so it is done with T003.

## Phase 5: grid up to the render size (Matt, 2026-12-17)

- [x] T016 State textures sized to the grid (one texel per cell), Cells up to 3840 (capped at the render width),
      bench and cost at 1080p.
      _Built offline (Claude, 2026-12-17; `test_ca.py` 13/13 and offline tests, `tests/logs/20261217-092707-offline.log`).
      Bench owed. Cost of a full grid is not measured; inferred 4 to 5 ms. Matt chose to raise the limit with that
      estimate in front of them. Also in this change: Seed, Edge and Reset moved above the dials (Matt)._

- [x] T017 Decay: dead cells fade out on out0 (Matt, 2026-12-17: "Fade on main outlet").
      _Built offline (Claude, 2026-12-17): state G now holds the generations since a cell was on, and the view
      computes trail and fade from it, so both dials also change what is already on screen. Offline tests pass;
      bench owed with T016. Default 0 (no fade)._
      _Changed the same day: Matt meant cells that do not move. Decay now fades a cell by how long it has stayed as
      it is (state G = since on + 4096 x held); the dead-cell fade is gone. Bench still owed._
      _Claude, live bench, 2026-12-17 (Matt's go): 10/10, `tests/logs/20261217-093529-bench.log`, covering T016 and T017.
      Cost upper bounds at 1080p, hold copy not included: 256 cells 1.15 to 1.17 ms; one cell per pixel 2.22 ms
      (step, half, view about 0.74 each), a little over the 2 ms typical target. Matt's look at Decay owed._
      _Matt, live, 2026-12-17: "All good" (new panel, fine grid and Decay; not itemized)._
      _Preflight re-run, `build/py.sh build/preflight.py f_ca --tests`, 2026-12-17: 11 ok, 0 RED, 0 exempt, 5 owed
      (source carryover; two live looks, the module one since given by Matt; `bench_ca.py`, run 10/10 after the last
      codebox change, log 20261217-093529; the module contract bench, not run). Panel checked by Claude from the
      definition, 2026-12-17: Rule, Seed, Edge menus; Speed, Cells, a, b dials; Decay, Trail, Density numboxes; no
      glyphs. By the widget rules Cells (set once, a change restarts) could be a numbox. Text review (2a) not run.
      Found by eye: the README row still describes Life only._
      _Matt, 2026-12-17: Cells made a numbox (now bottom row with Decay, Trail, Density) and the README row updated;
      preflight after: 11 ok, 0 RED, 5 owed. The new panel not yet seen in Max._
      _reviewed offline by Claude (fresh context), 2026-12-17: R1 pass, R2 concern, R3 concern, R4 pass, R5 pass; no
      fails. R2: the helpfile names no concrete pairing (a slow video into Ising, out1 alone for fire fronts). R3:
      owed checks are recorded in the docs, not in the README or helpfile. Outside the rules: spec FR-006 and the
      spec's status line are out of date. Advisory, Matt decides. Not covered: Max behavior, patcher contents._
      _Module contract bench, 2026-12-17 (Matt's go, `BENCH_MODULES=f_ca`): 2/2, `tests/logs/20261217-214118-bench.log`.
      Preflight `--tests` after: 11 ok, 0 RED, 5 owed; its two bench lines still print "not run" (it did not pick up
      these logs), so they are stale. Helpfile look: fine (Matt, live, 2026-12-17, not itemized). f_ca closed._
      _Fixed on Matt's go, 2026-12-17: spec FR-006 and status line; two pairings added to the helpfile (R2). The review
      predates these edits._

## 2026-12-25: moved to stable/ (Matt's go)

Matt: move a module now if all it waits on is a helpfile check. `build/py.sh build/preflight.py f_ca` 2026-12-25: 0 RED. No open task; helpfile look passed 2026-12-17.
