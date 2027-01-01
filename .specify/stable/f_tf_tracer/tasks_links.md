# Tasks: f_tf_tracer links between dots

Spec: `spec_links.md`. Written 2026-12-31 (Claude). Numbering follows `tasks_map.md`. Nothing built in the module.

- [ ] T031 Script: move the linker from the scratch copy (`scratch/dots/build_links.py`) above the "Max side" line of
  `package/javascript/f_tf_tracer.js`; `bonds`, `link`, `snap` messages; call it from both modes' `draw`; matrices of
  21 corners a dot only while Link is over 0, 12 otherwise; a `links` figure in the `timing` print. Node tests in
  `tests/modules/tf_tracer/`: forms inside Link and not outside; Across refuses a dot ahead on the line; holds past
  Link and breaks past Link times Snap; goes on rebirth; at most 3 a dot; Link 0 writes no area; cleared on a change of
  Bonds. Offline.
- [ ] T032 Cost in Max, before the panel work: 1080p, Drift, 3000 dots, Link 0 and 0.05, script time and mesh draw.
  Report the added figure to Matt and put it in `P-cost-over`. If it is large, he decides on a lower dot cap for links
  before T033. Matt's go (bench).
- [ ] T033 `definition.py`: **Bonds** menu in the menu row, **Link** and **Snap** number boxes on the bottom row with
  Mark, glyphs, route tokens. Build; `test_drift.py`. Look at the panel in Max, and move the helpfile preview if the
  panel grows.
- [ ] T034 Module and contract benches: with Link 0, outlets 0 and 1 pass the checks they pass now; with Link on, both
  carry more than without, bypass is still empty, and outlet 2 is unchanged.
- [ ] T035 Matt looks, both modes: Any and Across; Link and Snap values that read; where Count turns to a mat; whether
  0.35 is the right width (L3); whether Link 0 should stay the default.
- [ ] T036 Docs: `f_tf_tracer.md` (parameters, notes, sources), module-inventory row, helpfile, reference pages,
  `ideas/point_readers_downstream.md` use 11. Preflight cited. `test_gates.py` with Matt's go. Commit.
