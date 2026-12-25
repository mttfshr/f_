# Tasks: f_sandpile

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open
with `tests/bench/bench.maxpat`.

## Phase 0: numbers and codeboxes (blocking)

- [x] T001 NumPy mirror and `tests/modules/sandpile/test_sandpile.py`: conservation, order
      independence, center-pile symmetry, hash rates at small chances, texture weighting, owed count.
      _Claude, offline, 2026-12-17: `test_sandpile.py` 8/8, `tests/logs/20261217-095701-offline.log`. The first
      run failed one hit-share row at rain 64: the `f_ca` hash spaces one cell's rare events evenly (see
      `plan.md`); changed for this module and a per-cell spread check added._
- [x] T002 Mirror at 256 x 144: rain 1, 4, 16, 64; choose the random start's heights (activity within a
      few seconds); confirm the rain range and default.
      _Claude, offline, 2026-12-17, throwaway NumPy, 256 x 144, 60 generations = 1 s. Start mean 2.3 (shares
      of 1, 2, 3: 0.2, 0.3, 0.5): 2.7% of cells toppling at 1 s, 9.6% at 3 s, 11% at 10 s. Mean 2.2: 0.3%, 2.8%,
      7.4%. Mean 2.1: under 0.4% at 3 s. From mean 2.2 after 100 s: rain 1, 3%; 4, 12%; 16, 34%; 64, 81% (mean
      height 6.7). Range 0 to 64 and default 4 kept; start mean 2.3 (`spec.md` D6 note)._
- [x] T003 `src/f_sandpile/codebox_step.gen`, `codebox_view.gen`.
      _Written 2026-12-17 (Claude, offline). Not compiled: that is T004. `codebox_step.gen` includes the Center
      drop, so T008 is left with the menu, its bench case and Matt's look._
- [x] T004 `bench_sandpile.py`, registered in `benchdeps.py`: compiles, matches the mirror, state
      survives the loop, two render sizes (one not square).
      _`tests/modules/sandpile/bench_sandpile.py` written and registered (`test_benchdeps.py` 23/23)._
      _Claude, live bench, 2026-12-17 (Matt's go): 8/8, `tests/logs/20261217-100158-bench.log`. Steps exact,
      including 100 generations; view within 6e-8._
- [x] T005 Cost at 1080p against 2 ms, at 256 cells and at one cell per pixel; record it here.
      _Same log, upper bounds only (no stage was GPU bound), hold copy not included. 256 cells: step 0.32, view
      1080p 0.80, four steps + view <= 2.09 ms. One cell per pixel: step 0.73, view 0.78, <= 3.69 ms. So 2 ms is
      neither met nor exceeded as measured at the default; the full grid is under 5 ms. Not decided: Matt._

**Checkpoint**: T001 to T005.

## Phase 1: module (stories 1 to 3)

- [x] T006 `definition.py`: chain, clock, two outlets, reset, start, rain, speed, cells, trail, texture
      weighting; bypass on `view`; build. Panel by the `vsynth-bpatcher` widget rules.
- [x] T007 Menu entry (Patterns), README Patches row, Demos stub `demo_sandpile`, launcher,
      `BYPASS_EXPECT`; contract and drift tests.
      _T006, T007 (Claude, offline, 2026-12-17): `src/f_sandpile/definition.py`, built, reproduces (`drift.py`);
      contract, drift, layout, launch and bench-registration tests (`tests/logs/20261217-100449-offline.log`) and
      menu, launch and preflight tests (`tests/logs/20261217-100525-offline.log`) pass. The four step stages are
      banged in order by a `[t b b b b b]` from `r draw`, then the view; `draw_triggers` would leave the order to
      box position. The Drop menu (Spread / Center) is already on the panel. `preflight.py f_sandpile`: 6 ok, 3 RED
      (no reference doc, helpfile or provenance row: T009, T010), 2 owed. Not opened in Max; module contract bench
      not run._

**Checkpoint**: it runs in Max; Matt plays it with and without a video in the inlet.
_Matt, live, 2026-12-17: "It works" (not itemized: avalanches, outlet 1, video in the inlet, Center pile, frame
rate and preset recall not recorded)._

_Matt, 2026-12-17, after trying it: "it feels incomplete": wants textures driving things and parameter control
over the automaton's behavior. Options mocked offline (Claude, NumPy, not in the repo); design not decided.
Phase 3 waits for it._

_Then: "spec all three", plus a mask. `spec.md` "Additions after the first live use" (stories 5 to 8, FR-013
to FR-017, Q12 to Q16). Plan and tasks for them wait on the answers._

## Phase 2: center pile (story 4)

- [x] T008 (closed 2026-12-25, Matt: defaults are fine; no separate look at Center recorded) `drop` Center: mirror case, codebox, menu, bench; Matt watches it grow.
      _Mirror, codebox, menu and bench done with Phases 0 and 1; Matt's look owed._

## Version 2 (spec stories 5 to 8; before Phase 3)

- [x] T012 Mirror and tests: lump toppling, conservation with wind, mask and leak, scaling on a `k` change,
      FR-017 (all off equals version 1, cell for cell), the dither's evenness and lattice pattern.
      _Claude, offline, 2026-12-17: `test_sandpile.py` 16/16, `tests/logs/20261217-102605-offline.log`. Behaviors
      rendered from the mirror (not kept in the repo): no lattice seen with wind or leak. Leak's maximum lowered
      from 0.25 to 0.1 (at 0.25 the top of the dial was nearly dead)._
- [x] T013 Codeboxes: `maps_a`, `maps_b`, `step`, `view`.
      _Written 2026-12-17, not compiled (that is T014). `bench_sandpile.py` rewritten for them, not run. The
      definition and the built patcher are still version 1, so `test_drift.py` fails for `f_sandpile` until T016._
- [x] T014 Bench against the mirror (Matt's go).
      _Claude, live bench, 2026-12-17: 9/9, `tests/logs/20261217-103902-bench.log`. Two earlier runs were 8/9 on
      piles of up to 2,000,000 grains with wind and lumps (`20261217-103436` off by 3, `20261217-103715` off by
      1): products past 2^24 in the wind, leak and rescale arithmetic. All three are now split to stay exact._
- [x] T015 Cost at 1080p; if over 2 ms at 256 cells, take it to Matt (D16).
      _Same log, upper bounds only, hold copy not included: maps + 4 steps + view <= 2.07 ms at 256 cells, <= 5.17 ms
      at one cell per pixel. Two earlier runs gave 2.18 and 2.35 at 256 cells. No stage was GPU bound, so neither the
      2 ms target nor 5 ms is shown to be met or exceeded. Matt decides (D16)._
- [x] T016 `definition.py`: four inlets, map stages, bang order, four dials; build; offline tests.
      _Claude, offline, 2026-12-17: built and reproduces; offline tests pass (`tests/logs/20261217-104057-offline.log`).
      Wiring checked from the patcher file: each inlet's texture and connected flag reach their stages; bang order
      maps_a, s1 to s4, view. Panel 190 x 232: six dials, Cells and Trail numboxes. Not opened in Max._
- [x] T017 Module contract bench (Matt's go); Matt's look: each inlet, each dial.

**Checkpoint**: version 2 plays in Max.
      _Claude, live contract bench, 2026-12-17: 2/2 for `f_sandpile`, `tests/logs/20261217-114324-bench.log` (outlets
      1 and 2, bypass black on both). The log notes the `bypass 1` message does not drive it, as for other
      param-bypass modules; neither the doc nor the helpfile lists that message._

## Phase 3: close
      _Matt, live, 2026-12-17: "they're working great -- especially with the vecfield". Contract bench not run.
      Wants more of the straight branching across the frame. Claude, offline mirror-style sims, same day: it
      appears when the sand starts level (2 or 3) and fades back to noise (gone by about 6000 generations at
      level 2); settling quiet cells back to 2 or 3 did not keep it going._
      _Matt asked for level starts; added (Start: Level 2, Level 3). Claude, offline, 2026-12-17; not benched or
      seen in Max._
      _Matt: drop Angle, make Wind the field's strength. Done, offline, 2026-12-17._
      _Claude, live bench, 2026-12-17, with level starts and no Angle: 9/9, `tests/logs/20261217-110410-bench.log`.
      Cost read higher than in `103902`: 4.85 ms at 256 cells (was 2.07), 5.48 ms at one cell per pixel (was 5.17);
      maps_a and maps_b did not change in cost-bearing ways, so the machine's state is the suspected cause (not
      verified). Not seen in Max._
      _Matt: replace the Drop menu with a Spread dial. Done, offline, 2026-12-17; not benched or seen in Max._
      _Matt: nothing rendered after it. Claude renamed a suspected GPU reserved word (`half`) and rebuilt; not
      confirmed. Matt then asked for a Decay control on outlet 0; added, offline, 2026-12-17._
      _Matt: a fully faded cell should start over. Added (restarts with the Start choice). Offline sim at decay
      0.8: random and level 3 keep running; level 2 thins to large geometric shapes by 20,000 generations. The
      earlier "settling to level did not keep it going" note came from a sim that re-flattened quiet cells every
      generation, so it does not hold. Not benched or seen in Max._
      _Claude, live bench, 2026-12-17: 9/9 with Spread, Decay and start over, `tests/logs/20261217-113208-bench.log`.
      Cost upper bounds 2.20 ms at 256 cells, 5.27 ms at one cell per pixel, so the 4.85 reading did not recur._
      _Matt, live, 2026-12-17, with a screenshot of large geometric areas: "looks great! I think these types ore
      areas are fascinating" (which build and settings were not said)._

- [x] T009 Reference doc, inventory rows, provenance row.
      _Claude, offline, 2026-12-17: `docs/f-reference/f_sandpile.md`, both inventory rows, provenance Green._
- [x] T010 Helpfile.
      _Claude, offline, 2026-12-17: `package/help/f_sandpile.maxhelp`, with a vortex patched into inlet 3 and
      `reset` / `start 3` messages. Not opened in Max._
- [x] T011 `module-preflight`; idea note, gates and handoff.
      _Claude, offline, 2026-12-17: `build/preflight.py f_sandpile` 10 ok, 0 RED, 3 owed (sources without links;
      Matt's look at module and helpfile). Idea note, gates, handoff updated. Panel checked by Claude from the
      definition: the ridden controls (assumed) are dials, amounts are numboxes, Start is a menu, no numbox in the
      first row; no dial has a glyph, and Depth, Spread and Leak are the ones whose names say least. Text review (2a)
      and module contract bench (T017) not run._
      _Reviewed offline by Claude (fresh context, one Sonnet subagent), 2026-12-17: R1 pass, R2 concern, R3 concern,
      R4 pass, R5 pass; advisory, Matt decides. R2: the helpfile's "color, warp or halftone" output line is generic,
      halftone has no support in doc or spec, and the doc names no downstream pairing. R3: `spec.md` still says
      "planned, nothing built" in the Additions section; T017 records no itemized look by Matt. Also: spec says cost
      "not measured"; the doc's 2.2 ms upper bound at 256 cells is above 2 ms and Limits names only one cell per
      pixel. Not covered: Max behavior, patcher contents._
      _Claude, offline, 2026-12-17, on Matt's go: output line (helpfile and doc), the two stale spec lines and the
      cost limit fixed. These edits were not re-reviewed._
      _Matt, live, 2026-12-17, on the helpfile: "Looks right" (not itemized)._

## 2026-12-25: moved to stable/ (Matt's go)

Matt, chat, 2026-12-25: "move all the quick look modules to stable, the defaults are fine". He did not itemize a look per module. No open task.
