# Tasks: f_sirds

Reopened 2026-10-09 by a maintenance pass (`.specify/maintenance/SKILL.md`);
no `.specify/f_sirds/` folder existed anywhere (root/`stable/`/`paused/`) —
this module graduated straight to `docs/` and was never revisited. Task IDs
are per directory: `f_sirds/T001`.

---

- [ ] **T001 — 13 stages in step, and cost.** The chain is 13 `jit.gl.pix`
  stages; same-frame drawing had been confirmed at 4 only, and no cost figure
  exists. Benches written 2026-12-25 (Claude), **not run yet**:
  `tests/modules/sirds/bench_sirds_module.py` (shipped patcher; pattern and
  depth swapped on a known frame; also the edge-sampling question below) and
  `bench_sirds_module_cost.py` (1080p and 4K). `bench_module.js` now honors
  `"wait": 0`, so a snapshot can open on the frame the inputs change.

- [ ] **T002 — contract bench and drift.** Read against the files 2026-12-25
  (Claude): the 2026-10-09 text was stale. `tests/contracts/bench_modules.py`
  runs every shipped module, and `f_sirds` is a processor, so it already
  asserts outlet 0 equals inlet 0 exactly under the bypass toggle; no
  `BYPASS_EXPECT` entry is needed. No `drift_baseline.json` entry is needed
  either: `build/drift.py f_sirds` rebuilds from `build_sirds.py`, `[script] ok`.
  The bypass toggle is Max's own `@bypass` on all 13 pix, not the stage
  codebox's `Param` (`G-bypass-native`). **Left:** run it for this module.

- [x] **T003 (fixed 2026-11-22, Claude: the paths in `docs/f-reference/f_sirds.md`, `build_sirds.py` and `definition.py` now say `src/f_sirds/`) — convention/docs: `docs/f-reference/f_sirds.md`'s Build section
  points at a path that doesn't exist.** It documents the source of truth
  as `.specify/f_sirds/definition.py`, `codebox_stage0.gen`,
  `codebox_stage_n.gen`, `build_sirds.py` — but those files are actually at
  `src/f_sirds/` (confirmed: that's where they live today). Following the
  doc's own "Run:" instruction (`python3 .specify/f_sirds/build_sirds.py`)
  would fail outright. Likely predates the `src/` vs `.specify/` layout
  split; fix the paths.

- [x] **Tier-1 NumPy mirror (omp run mirror-build-3, landed 2026-10-20).** `tests/modules/sirds/{sirds_mirror,test_sirds}.py`, 10/10 offline. Checks: a per-stage scalar float64 walk over stored stage textures, the stage-0 tile by index arithmetic, the flat tiled pattern at zero or unconnected depth, bypass, strip 0 never displaced. The mirror does not wrap shift_x (review removed an unfaithful mod). Tier-2 (probe P2, run 2026-10-20): on the codebox bench `sample()` WRAPS for uv below 0 and above 1, which contradicts SKILL.md's clamp default (a 2026-06-21 scratch patch). Unresolved (checked next by `bench_sirds_module.py`) which governs the shipped module (the bench wraps code in its own genjit); the mirror clamps. Probe P6 (same day): exactly u = 1.0 and u = 0 both read the FIRST texel (0.0078), neither clamp (last texel) nor a seam blend (0.5): the bench behaves as a period-1 coordinate wrap with edge-clamped taps. Hand patch (pix-to-pix path, 2026-10-20) agrees, so a shipped chain wraps too: the landed mirror's clamp is wrong for strip 1's negative shifts and the author's original `mod(., 1)` was right. See `HANDOFF.md` 2026-10-20.
