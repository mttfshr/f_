# Tasks: f_sirds

Reopened 2026-10-09 by a maintenance pass (`.specify/maintenance/SKILL.md`);
no `.specify/f_sirds/` folder existed anywhere (root/`stable/`/`paused/`) —
this module graduated straight to `docs/` and was never revisited. Task IDs
are per directory: `f_sirds/T001`.

---

- [x] **T001 — 13 stages in step, and cost.** Both measured 2026-12-25
  (Claude, live bench, Max 9.2.2). Cost accepted by Matt 2026-12-25 (gate
  `P-cost-over`).
  - **In step:** `tests/modules/sirds/bench_sirds_module.py`, shipped patcher,
    4/4 (`tests/logs/20261225-133428-bench.log`). A new pattern shows in all
    13 strips on the first frame; a new depth map does too, with no mixed
    frame. Control: a copy with a one-frame delay between stages 6 and 7
    shows the whole old picture on that frame, so the bench sees a late one.
  - **Cost** (`bench_sirds_module_cost.py`, whole chain,
    `tests/logs/20261225-133102-bench.log`): **5.1 ms a copy at 1920 x 1080**
    (1, 4, 8 copies: 5.05, 20.2, 40.6 ms a frame) and **20.7 ms at 4K**. The
    typical-module target is 2 ms; above 5 needs a gates row.
  - **Edge sampling, settled:** the shipped chain wraps a read left of the
    picture (strip 1, negative `depth_factor`), not clamps.

- [x] **T002 — contract bench and drift.** Read against the files 2026-12-25
  (Claude): the 2026-10-09 text was stale. `tests/contracts/bench_modules.py`
  runs every shipped module, and `f_sirds` is a processor, so it asserts
  outlet 0 equals inlet 0 exactly under the bypass toggle; no `BYPASS_EXPECT`
  entry is needed. Run for this module 2026-12-25: 2/2
  (`tests/logs/20261225-133102-bench.log`). No `drift_baseline.json` entry is
  needed: `build/drift.py f_sirds` rebuilds from `build_sirds.py`,
  `[script] ok`. The toggle is Max's own `@bypass` on all 13 pix, not the
  stage codebox's `Param` (`G-bypass-native`).

- [x] **T005 — follow the render size** (Matt, 2026-12-25, from the first
  look: "it doesn't seem to respond to render dims changes"). `build_sirds.py`
  sends `r dim` into all 13 stages (`@adapt 0`, char). Rerun on that build
  (Claude, live bench): same-frame, render size and wrap 5/5, contract 2/2
  after giving `f_sirds` a render-sized bench input
  (`tests/logs/20261225-135743-bench.log`, `-140007-bench.log`). **Cost now
  2.3 ms a copy at 1920 x 1080, 9.9 ms at 4K** (1.7 and 11.5 after T006), replacing T001's 5.1 and
  20.7: those ran with float32 inputs, which the stages took on (inferred).

- [x] **T006 — wrong dots at positive depth.** Found 2026-12-25 (Claude,
  offline mirror) after Matt's look: with a positive `depth * depth_factor`
  the right end of each strip read from its own strip, not yet written by
  that stage; 4.1% of pixels unlike a left-to-right stereogram at 0.15, 9.7%
  at 0.3, seen as vertical stripes in the raised shape. Linear sampling also
  blurred the dots left to right. **Fixed the same day (Matt: "Fix both"):**
  such a read takes one more repeat, and the chain is read in whole texels.
  `dim` read 0 inside the module's stages (the first bench of the fix failed
  3 of 6), so `r dim` also sends the width to stages 1 to 12 as `render_w`.
  **Evidence** (Claude): `test_sirds.py` 9/9 against a left-to-right
  construction; live `bench_sirds_module.py` 6/6 including the repeat check,
  contract 2/2 (`tests/logs/*-1413*-bench.log`); cost 1.7 ms a copy at
  1920 x 1080, 11.5 ms at 4K (`tests/logs/20261225-141358-bench.log`).

- [x] **T004 — live look.** The helpfile had no cords into the module, so it
  showed nothing; 2026-12-25 (Claude, not yet seen in Max) it got a moving
  noise source, a disc depth map, `depth_factor 0.15` on load and
  `vs_output`. Matt: `scratch/sirds_looks.maxpat` (local), looks 1 to 7.
  **Matt, 2026-12-25:** "all pass in that it's working but this particular
  setup isn't really doing the effect well" (see T006).
  **Matt, 2026-12-25, after T006:** "Looks right" (the look patch). Not yet
  said: whether the helpfile opens with nothing clipped and no new console
  lines (preflight's second `livelook` line). **Then, the same day:** the
  helpfile opened clean ("Yes, it's clean"). Folder moved to
  `.specify/stable/f_sirds/`.

- [x] **T003 (fixed 2026-11-22, Claude: the paths in `docs/f-reference/f_sirds.md`, `build_sirds.py` and `definition.py` now say `src/f_sirds/`) — convention/docs: `docs/f-reference/f_sirds.md`'s Build section
  points at a path that doesn't exist.** It documents the source of truth
  as `.specify/f_sirds/definition.py`, `codebox_stage0.gen`,
  `codebox_stage_n.gen`, `build_sirds.py` — but those files are actually at
  `src/f_sirds/` (confirmed: that's where they live today). Following the
  doc's own "Run:" instruction (`python3 .specify/f_sirds/build_sirds.py`)
  would fail outright. Likely predates the `src/` vs `.specify/` layout
  split; fix the paths.

- [x] **Tier-1 NumPy mirror (omp run mirror-build-3, landed 2026-10-20).** `tests/modules/sirds/{sirds_mirror,test_sirds}.py`, 10/10 offline. Checks: a per-stage scalar float64 walk over stored stage textures, the stage-0 tile by index arithmetic, the flat tiled pattern at zero or unconnected depth, bypass, strip 0 never displaced. The mirror does not wrap shift_x (review removed an unfaithful mod). Tier-2 (probe P2, run 2026-10-20): on the codebox bench `sample()` WRAPS for uv below 0 and above 1, which contradicts SKILL.md's clamp default (a 2026-06-21 scratch patch). Settled for the shipped module 2026-12-25 (T001: it wraps); at the time it was open which governs (the bench wraps code in its own genjit); the mirror clamps. Probe P6 (same day): exactly u = 1.0 and u = 0 both read the FIRST texel (0.0078), neither clamp (last texel) nor a seam blend (0.5): the bench behaves as a period-1 coordinate wrap with edge-clamped taps. Hand patch (pix-to-pix path, 2026-10-20) agrees, so a shipped chain wraps too: the mirror's clamp was wrong for strip 1's negative shifts; `sirds_mirror.py` now wraps. See `HANDOFF.md` 2026-10-20.
