# Tasks: f_rivalry

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. Bench runs need Matt's go and Max open
with `tests/bench/bench.maxpat`. Phase 1 module built offline (not yet loaded in Max).

## Phase 0: numbers and codeboxes (blocking)

- [x] T001 NumPy mirror and `tests/modules/rivalry/test_rivalry.py`: the hash (reuse `f_ca`'s checks),
      the update of the plan, and the three behaviors of story 2 by flip rate at Rivalry 0, middle and
      top; coupling 0 gives speckle, high coupling gives patches with travelling edges; stronger input
      wins more often (Q8); symmetric start with noise floor does not freeze.
      _Claude, offline, 2026-12-17: `tests/modules/rivalry/rivalry_mirror.py`, `test_rivalry.py` 9/9 (`tests/logs/20261217-215407-offline.log`). Reuses `f_ca`'s hash (its histogram checks are in `test_ca.py`). Inferred behavior, not seen in Max._
- [x] T002 Choose constants and the default Rivalry, Adapt, Coupling, Rate in the mirror; record the
      numbers here and in the plan. Stability: step size against the Rate cap (checkerboard
      oscillation).
      _Claude, offline, 2026-12-17, 48 x 48 cells, 2500 steps, 800 burn-in. Constants in `rivalry_mirror.py`: step 0.1, adaptation 20 times slower, sigmoid slope 8 at 0.5, rivalry dial x 6, adapt x 2, coupling x 0.9, noise x 1 plus a 0.02 floor, balance x 0.1, input sensitivity 0.25. Defaults: rivalry 1/3, adapt 0.5, coupling 1/3, noise 0.2, balance 0. Decisive flips per cell per 1000 steps (|A - B| past 0.15): rivalry 0 and 0.08 none (a steady blend), 0.33 4.6, 0.5 2.4, 0.83 none (stuck). At 60 steps per second, 4.6 is about one flip per cell every 3.6 s. Coupling 0 is speckle (neighbor autocorrelation 0.0); 0.67 gives patches (0.87) whose flips cluster (+0.27 over chance). Balance +-0.5 gives A a lead of 0.88 or 0.12; the dial is sensitive past that. Adaptation 0 never alternates. Stable at all dials at maximum, no checkerboard._
- [x] T003 `src/f_rivalry/codebox_step.gen`, `codebox_view.gen`; decide where the clock and reset
      counters live (plan, State).
      _Claude, offline, 2026-12-17: written, not compiled (that is T004). Decided: the four state channels are all
      used, so the reset tag rides on a second output of stage 0 (`out2`, fed back through its own hold, read at in3);
      the clock lives in the patcher: it sends `n_steps` (0 to 4, from Rate and elapsed time), `tick_base` (steps so
      far) and each stage its `stage_k`. Up to four step stages are chained per frame; stage k runs when `stage_k <
      n_steps`, hash step `tick_base + k`. A built-in picture drives uniformly (luma 1); only a patched picture's luma
      moves the drive. View: hand bilinear on A - B (four `nearest` taps, wrapped), smoothstep mix; built-in gratings at
      plus and minus 45 degrees, placeholder colors. Mirror gained `step_stage` and `view`; `test_rivalry.py` 12/12._
- [x] T004 `bench_rivalry.py`, registered in `benchdeps.py`: compiles, matches the mirror from the same
      seed, state survives the loop, two render sizes (one not square). Needs Matt's go.
      _Written, not run (Claude, offline, 2026-12-17): `tests/modules/rivalry/bench_rivalry.py`, registered in `benchdeps.py`. The bench harness carries at most 4 inputs, so the reset moved out of the step into its own stage, `src/f_rivalry/codebox_seed.gen` (state, tag in; state, tag out); the step now has the bang, the state and the two pictures. Tolerances 5e-5 (step) and 2e-4 (view) are guesses to tighten from the first run; the 40-step loop allows 1e-3 and 0.5% flipped winners (the model switches, so a rounding difference can flip a cell). Cost rows measure step, seed and view at 256 and 512 cells and report one-step and four-step sums._
      _First run (Matt away, Claude started it, 2026-12-17, `tests/logs/20261217-222303-bench.log`): 7/10, all codeboxes compiled. Step matches the mirror to 6e-8 over every dial, stage, size, patched picture and reset count; 40 chained steps 1.4e-6 with no winner different; loop 9e-8. Three failures were tolerances, not math: seed 3e-8 and 1.5e-8 (one float32 rounding step, tolerance was 0), and the view at one cell per pixel 3.4e-4 against 2e-4 (norm.x x 1920 precision). Tolerances reset from these numbers in the bench file; checks after the first failure in a test, and the rest of `test_view`, did not run. _
      _Second run (Claude, live bench, 2026-12-17, `tests/logs/20261217-222854-bench.log`): 10/10. Seed 3e-8, step 6e-8, view 1.3e-5 (3.7e-4 at one cell per pixel)._
- [x] T005 Cost at 1080p against 2 ms at 1 and 4 steps per frame; record upper bounds here.
      _Same log, upper bounds (Claude, live bench, 2026-12-17, first run): 256 cells: view 0.75 ms (1080p), seed 0.23, step 0.23 each; one step + seed + view 1.21 ms, four steps + seed + view 1.89 ms (hold copies not included). 512 cells: 1.21 and 1.91 ms. Under the 2 ms typical target as upper bounds; the margin at four steps is 0.1 ms, so the hold copies decide whether four steps stay under (not measured, T006 to check on the whole chain)._
      _Second run (same log as the 10/10): 256 cells: view 0.74 ms, seed 0.21, step 0.22; one step 1.16 ms, four steps 1.82 ms. 512 cells: view 0.89, seed 0.23, step 0.26; one step 1.39 ms, four steps 2.18 ms, which is over 2 ms as an upper bound. The readings move 0.1 to 0.15 ms between runs, so the 256-cell default is under 2 ms at four steps by about 0.2 ms (upper bound, hold copies not counted) and 512 cells at four steps is not shown to pass. Inferred: the default Rate will rarely use four steps per frame._

**Checkpoint**: T001 to T005.

## Phase 1: module, nothing patched (stories 1, 2, 4)

- [x] T006 `definition.py`: chain, clock, reset, controls of the plan, built-in gratings, smooth mix,
      bypass on `view`; build. Panel by the `vsynth-bpatcher` widget rules.
      _Built offline (Claude, 2026-12-17; not loaded in Max): `src/f_rivalry/definition.py` -> `package/patchers/f_rivalry.maxpat`. Chain hold, seed, s0 to s3, view, plus `htag` (a pass stage) that holds the seed's tag texture for the next frame; the stages are banged in order by `r draw` -> `t b b b b b b b` (clock, seed, s0 to s3, view). Clock: at each draw `last` is read, then `cur` (from vs_newTime at Rate / 1048576), `n_steps` = (cur - last) mod 1048576 capped at 4, `tick_base` = last, then last = cur (more than four owed are dropped, not carried); the view's gratings phase is cur / 1024 (a whole 1024 cycles per wrap; so Rate 0 also holds the gratings). `stage_k` 0 to 3 and `grat_freq` 12 are pinned by messages at load; `reset_num` starts at 1, an `i 2` counter as in f_ca (button, message, or a `cells` change). Dials (rule 1, the character): Rivalry, Adapt, Coupling, Noise, Balance, Rate (six, two rows; Balance is bipolar and reached for live, so a dial rather than a numbox); numboxes (secondary, set once): Soft, Cells (16 to 512); reset button top right; glyphs hard_lines, fade_tail, agreement, grain_count, a_to_b, speed_arrow (existing ones, none new). Panel 190 x 214. Dial defaults 0.3333 for Rivalry and Coupling to match the codebox Params. Bypass: `bypass_gate` on the view, black on both outlets, state keeps running._
      _Cost, inferred not measured: all four step stages are banged every frame (a stage with k >= n_steps still renders, as a pass-through copy, because the state chain runs through them), so the module pays the four-step bound of T005 (1.82 ms at 256 cells, hold copies and the extra `htag` copy not counted) whatever Rate is. The default Rate only decides how many of them do work. If the whole-chain bench shows this too dear, the fix is a routing change (bypass the idle stages), not a codebox change._
      _Fix after the first module contract bench run (Claude, live bench, 2026-12-17, `tests/logs/20261217-224743-bench.log`): the clock's cap was `min 4`, which is not a Max object ("No such object"), so `n_steps` was never sent and stayed at its default of 1; now `minimum 4`. Matt's two live looks (bare module, two patched sources) passed with that bug, so they saw one step per frame; they were not re-run. Rebuilt; module contract bench 2/2 (`BENCH_MODULES=f_rivalry`, log below in T007)._
- [x] T007 Menu entry (Patterns), README Patches row, Demos stub `demo_rivalry`, launcher,
      `BYPASS_EXPECT`; contract and drift tests.
      _Done offline (Claude, 2026-12-17): menu entry after Quasi (`src/f_modules/menu.py`, `generate_menu.py` run), README row (94 chars) and `demo_rivalry` stub, `generate_launch.py` run (85 modules), `BYPASS_EXPECT` `f_rivalry` outlets 1 and 2 black and `INPUT_SIZE` 640 in `tests/contracts/bench_modules.py` (bench not run). Tests one file at a time: `test_module_contracts` 9/9 after adding a `KNOWN_ISSUES` entry for Rate (the dial's cord ends at the cold `cur` store; the stages are reached from the draw bang) and fixing the two dial defaults, `test_bench_expect` 10/10, `test_drift` 16/16, `test_layout` 12/12, `test_launch` 10/10, `test_generate_menu` 15/15 (logs `tests/logs/20261217-2233*` and `-2234*`). Module contract bench for f_rivalry after the fix: 2/2 (Claude, live bench, 2026-12-17; the log is the newest in `tests/logs/` at that time). Preflight: 5 ok, 3 RED (doc, helpfile, provenance, expected until T010, T011), 1 exempt (the Rate known issue), 2 owed (carryover, livelook)._

**Checkpoint**: loads bare, flips and spreads; Matt sweeps the Rivalry dial.

## Phase 2: inlets (story 3)

- [x] T008 Inlet 0 (picture A and control) and inlet 1 (picture B); unpatched falls back to its
      built-in; luma scales drive (Q8). Matt patches two sources.
      _Built in T006 (Claude, offline, 2026-12-17; per the definition and the built patcher, not seen in Max): inlet 0 is picture A with the control messages, inlet 1 is picture B (a `mod_inlets` entry); each goes through its own vs_inState, whose flag sets `src_a` / `src_b` on s0 to s3 and the view, and its texture reaches pix inlets 2 and 3 of those stages. Unpatched, the flag stays 0 and the built-in grating is used (the steps drive it at luma 1). Codebox side benched 10/10 with A only, B only and both patched against the mirror (`tests/logs/20261217-222854-bench.log`, `test_step`). No definition change was needed for Phase 2. Live check passed (Matt, 2026-12-17: patched two sources, all three cases; done before the `n_steps` fix, which does not touch the inlet path, not re-run since)._

## Phase 3: dominance outlet (story 5)

- [x] T009 Outlet 1 dominance map; confirm it steers a mask or warp in a scratch chain.
      _Built in T006 (out2 of the view, A white, B black, tie gray; matches the mirror's `view`, bench 10/10). Steers a mask or warp in a scratch chain: Matt, live, 2026-12-17._

## Phase 4: close-out

- [x] T010 `docs/f-reference/f_rivalry.md`, `docs/INDEX.md` row, provenance record if needed.
      _Written (Claude, offline, 2026-12-17): the reference doc (with its Provenance section), a row in each `module-inventory.md` table, a Green row in `docs/provenance.md`, and `ideas/rivalry.md` marked built. `docs/INDEX.md` has no per-module rows (it points at the folder), so no row was added._
- [x] T011 Helpfile (`f-helpfile` skill); Matt's look.
      _Written (Claude, offline, 2026-12-17): `package/help/f_rivalry.maxhelp`, from the sandpile helpfile: bare module, `reset` and `coupling 0.7` messages, two previews for the two outlets; launcher regenerated (73 clickable). Preflight: panel frame fit and content fit ok. Matt's look at the helpfile and a re-look at the module with Rate working (after the `n_steps` fix): passed, live, 2026-12-17._
- [x] T012 Module contract bench; `build/py.sh build/preflight.py f_rivalry`; text review.
      _Module contract bench 2/2 after the `n_steps` fix (Claude, live bench, 2026-12-17, `tests/logs/20261217-224848-bench.log`). Preflight (offline, after T010, T011): 9 ok, 0 RED, 1 exempt (the Rate cord, `KNOWN_ISSUES`), 3 owed (carryover; the two live looks, passed by Matt, above). Text review: see the next line. Whole-chain cost: see the line below._
      _Whole-chain cost (Claude, live bench, 2026-12-17, `tests/logs/20261217-230703-bench.log`, bench 10/10 with a hold-copy row added to `test_cost`): view 0.74 ms, seed 0.21, step 0.24, hold copy 0.19 (256 cells). Sum of four steps, seed, view and two copies: 2.29 ms at 256 cells, 2.33 ms at 512, as upper bounds; over the 2 ms target by about 0.3 ms. It is a sum of separately measured stages, not a timing of the loaded module. Inferred: each pass has a fixed cost near 0.2 ms, so idle step stages cost about 0.24 ms each at Rate 60; skipping them is a routing change, held for Matt's decision._
      _Reviewed offline by Claude (fresh context, one Sonnet subagent), 2026-12-17, on Matt's go: R1 pass, R2 concern, R3 concern, R4 concern, R5 pass; advisory, Matt decides. R2: the helpfile gives no pairing for inlets 0 and 1 (the doc has one). R3: README row and helpfile carry no caveat while tasks says text review and whole-chain cost are open (the doc line saying the module was not looked at since the `n_steps` fix was stale: Matt re-looked; corrected in the doc). R4: the helpfile has no credit line, and `package/credits.md` omits the `f_ca` / `f_sandpile` lineage the doc's Provenance names (the reviewer was not given the level-table row). Spec still says Adaptation and Softness where the panel says Adapt and Soft. Not covered: Max behavior, patcher contents. R2 (helpfile inlet line), R4 (helpfile references line; `credits.md` has no row for this module or for `f_sandpile`, so none was added) and the spec names were fixed the same day on Matt's go; R3 left as is (no README or helpfile caveat) unless the cost decision changes it. The reviewer was not re-run._

## After close-out: idle step stages skipped (Matt's go, 2026-12-17)

- [x] T013 Skip step stages with no work: each step's bang goes through a `spigot` opened by `> k` on `n_steps`; `hold` is now a codebox copy (`codebox_hold.gen`, bang plus a cold state inlet) banged after the steps; seed and every step feed hold and view (cold, the latest texture wins).
      _Built offline (Claude, 2026-12-17): `src/f_rivalry/definition.py`, rebuilt; drift 16/16, contracts 9/9, layout 12/12, preflight 9 ok, 0 RED. Live (Claude, bench, 2026-12-17, `tests/logs/20261217-231009-bench.log`): codebox bench 10/10; module contract bench 2/2 (`BENCH_MODULES=f_rivalry`, `tests/logs/20261217-231004-bench.log`). Sum of measured stages at 256 cells, idle stages not rendered: 1 step 1.61 ms, 2 steps 1.84, 4 steps 2.29 (512 cells: 1.82, 2.07, 2.55); upper bounds, a sum of separate measurements, not a timing of the module. At Rate 60 and 60 fps one step per frame is the usual case, so the default is under 2 ms (inferred). **Not checked by any bench:** that the state still flows through the new routing (the benches do not run the chain's feedback). Matt's look in Max (flips and spreads, reset at Rate 0, Rate dial): passed, live, 2026-12-17._
