# Tasks: f_tf_tracer center map outlet

Spec and plan: `spec_map.md`. Written 2026-12-31 (Claude). Numbering follows `tasks.md`. No outlet yet.

- [x] T025 Probe cost in the scratch copy: script time and mesh draw with the second mesh, 3000 dots at 1080p, Drift;
  the capture's cost. Settles D2; a whole-module total over 5 ms needs a `gates.md` row (Constraint 7). Max, Matt's go.
  Run by Matt 2026-12-31 (`probe_map_cost_20261231.txt`): 0.65 to 2.2 ms added, so **Mark defaults to 0 (off)**.
- [x] T026 Script: the second matrices from both modes' `paint`, and the `mark` message. Node tests: center, radius,
  y down, radius follows fade, Mark 0 writes no area, later dot wins. Offline.
  Done 2026-12-31 (Claude, offline): `test_tracer.py` 24/24, `tests/logs/20261231-065247-offline.log`. The script now has
  outlets 5 and 6 (map corners, colors); `definition.py`'s v8 box still says 5 until T027. Not loaded in Max.
- [x] T027 `codebox_map.gen` and `definition.py`: outlet 2, mesh, capture, **Mark** number box and its panel glyph.
  Codebox bench (pass-through, bypass value). Build.
  Done 2026-12-31 (Claude): `bench_tracer.py` 4/4 with `test_map` (cost test skipped), module contract bench for the tracer
  2/2 (bypassed outlet 2 is empty), `test_module_contracts.py` 9/9 and `test_gates.py` 5/5
  (`tests/logs/20261231-065503-offline.log`), `test_drift.py` 16/16, `test_tracer.py` 24/24. Live in Max,
  `scratch/dots/look3.maxpat`: squares on outlet 2 and a mark per dot from `f_vf_seeds` (Claude, screen; Drift only, not
  Beads). Panel is 211 high; helpfile preview moved down to fit.
- [ ] T028 Module and contract benches: outlet 2's format at a non-square size, empty with no tensor, on bypass and at
  Mark 0; outlets 0 and 1 unchanged.
- [ ] T029 Matt looks: `f_vf_seeds` on outlet 2 in both modes; ring and dash shapes; Count and Mark values that read;
  whether the cuts bother (D4).
- [ ] T030 Docs: `f_tf_tracer.md`, `f_vf_seeds.md` ("Center map" names both sources), module-inventory rows, helpfile
  recipe, reference pages. Preflight cited. Commit.
