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
- [x] T028 Module and contract benches: outlet 2's format at a non-square size, empty with no tensor, on bypass and at
  Mark 0; outlets 0 and 1 unchanged.
  Done 2026-12-31 (Claude): `bench_tracer_module.py` 13/13 (`tests/logs/20261231-070556-bench.log`): the map at 640 x 640
  and 1280 x 720 (each pixel under its own square, centers where outlet 0 has dots), empty at Mark 0, with a zero tensor,
  with inlet 0 unpatched and on bypass with Mark on; outlets 0 and 1 pass their old checks with Mark on. Contract bench
  for the tracer 2/2, `bench_tracer.py` 4/4. In Beads the map passes
  the same checks; some centers sit just past the frame edge (measured up to 0.017 of the frame), as Beads traces lines
  0.05 frame heights beyond it. `bench_module.js` gained a
  segment key `bypass` (0 or 1 clicks the module's bypass jsui).
- [x] T029 Matt looks: `f_vf_seeds` on outlet 2 in both modes; ring and dash shapes; Count and Mark values that read;
  whether the cuts bother (D4).
  Done 2026-12-31 (Matt, live, `scratch/dots/look4.maxpat`): each dot reads as its own mark in both modes; arrow is the shape;
  the starting values are good (Drift Count 120, Beads 150, Mark 0.07); the cuts at Mark 0.15 bother a little; marks follow a
  dragged Beads point; Mark 0 removes them and they come back. D4 stands as built.
- [x] T030 Docs: `f_tf_tracer.md`, `f_vf_seeds.md` ("Center map" names both sources), module-inventory rows, helpfile
  recipe, reference pages. Preflight cited. Commit.
  Done 2026-12-31 (Claude): references, inventory rows, a "Marks" note and the `mark` message in the helpfile (opened in
  Max, nothing clipped), reference pages regenerated. Preflight `f_tf_tracer`: 10 ok, 0 RED, 1 exempt, 4 owed (carryover
  sources to confirm by eye, the unbuilt demo stub, and the two live looks: module defaults and helpfile console).
