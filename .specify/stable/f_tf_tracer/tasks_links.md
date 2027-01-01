# Tasks: f_tf_tracer links between dots

Spec: `spec_links.md`. Written 2026-12-31 (Claude). Numbering follows `tasks_map.md`. Nothing built in the module.

- [x] T031 Script: move the linker from the scratch copy (`scratch/dots/build_links.py`) above the "Max side" line of
  `package/javascript/f_tf_tracer.js`; `bonds`, `link`, `snap` messages; call it from both modes' `draw`; matrices of
  21 corners a dot only while Link is over 0, 12 otherwise; a `links` figure in the `timing` print. Node tests in
  `tests/modules/tf_tracer/`: forms inside Link and not outside; Across refuses a dot ahead on the line; holds past
  Link and breaks past Link times Snap; goes on rebirth; at most 3 a dot; Link 0 writes no area; cleared on a change of
  Bonds. Offline.
  Done 2026-12-31 (Claude, offline, node): `tests/run.sh -q tests/modules/tf_tracer/test_tracer.py` 33/33, the link tests
  among them (`run_script.js` takes `room` 21 and reports the links). One addition to the spec's design: the neighbor
  grid's cells are at least 0.01, so a tiny Link does not make a huge grid; which links form is unchanged. Link on adds
  about 0.3 to 0.4 ms to `draw` at 3000 dots and 0.7 to 0.9 ms at 8000 (node, not Max: that is T032). In Beads with
  Across at Link 0.05 links are few at low Count (20 at 400 dots on the authored default). Not run: any Max bench, and
  the script has not been seen in Max.
- [x] T032 Cost in Max, before the panel work: 1080p, Drift, 3000 dots, Link 0 and 0.05, script time and mesh draw.
  Report the added figure to Matt and put it in `P-cost-over`. If it is large, he decides on a lower dot cap for links
  before T033. Matt's go (bench).
  Done 2026-12-31 (Matt ran it, Claude read it; `probe_cost_links_20261231.txt`). 1080p, Drift, 3000 dots, 60 fps held with
  links on. Added by Link 0.05, whole frame uncapped (script and mesh draw): Any 1.0 ms, Across 1.5 ms, Any at Motion 0
  (about 4,200 links) 1.3 ms. Of that, script time is 0.27, 0.41 and 0.55 ms; the rest is the draw (by subtraction). Link 0
  costs the tracer 1.5 ms over no tracer, so with links it is about 2.6 to 3.1 ms: under 5, over 2. Uncapped figures are
  one 15 s window each, repeatable to about 0.1 ms; why Across costs more to draw with fewer links is not known. No dot
  cap for links (Matt, 2026-12-31).
- [x] T033 `definition.py`: **Bonds** menu in the menu row, **Link** and **Snap** number boxes on the bottom row with
  Mark, glyphs, route tokens. Build; `test_drift.py`. Look at the panel in Max, and move the helpfile preview if the
  panel grows.
  Done 2026-12-31 (Claude). Bonds is a second menu line under Mode; Link and Snap sit beside Mark, with new glyphs
  `link_reach` and `link_snap` in `f_dial_glyphs.js`. The panel grew from 153 x 211 to 153 x 231; the helpfile's module
  is resized and its preview moved down (not opened since). `bonds`, `link`, `snap` added to the script controls listed
  in `test_module_contracts.py`, and the tracer's reference page regenerated. `test_drift.py` 16/16,
  `test_module_contracts.py` 9/9, `test_tracer.py` 33/33, `test_launch.py` 12/12, `test_refpages.py` 3/3. Seen in Max
  (Claude, screenshot of `scratch/dots/look_panel.maxpat`): the panel reads, and `link 0.05` sent to the module sets the
  box and draws links in Drift. Not tried: turning the controls by hand, Beads, Across, preset save and restore.
- [x] T034 Module and contract benches: with Link 0, outlets 0 and 1 pass the checks they pass now; with Link on, both
  carry more than without, bypass is still empty, and outlet 2 is unchanged.
  Done 2026-12-31 (Claude, in Max): `bench_tracer_module.py` 14/14 with a new `test_links`, and `bench_modules.py` 2/2
  for the tracer (`tests/logs/20261231-162953-bench.log`). At Link 0 the earlier checks pass. At Link 0.05, 100 still
  dots: outlet 0 lights 277 pixels with no links, 1235 Any, 553 Across; outlet 1 carries them over the picture; the
  map's squares are the same; bypass is still black, picture and empty map. The codebox bench was not rerun: no
  codebox changed.
- [x] T035 Matt looks, both modes: Any and Across; Link and Snap values that read; where Count turns to a mat; whether
  0.35 is the right width (L3); whether Link 0 should stay the default.
  Done 2026-12-31 (Matt, live, `scratch/dots/look_t035.maxpat`): Any and Across are both worth having; the Link and Snap
  values tried are all good; links change in quality at about 2000 dots (Count); 0.35 width is good (L3 stands); Link 0
  stays the default; Beads all good. Asked: Link a little above 0.2. Raised to 0.3 the same day (Claude, offline; node
  timing of `draw` at 0.3: 0.6 ms at 3000 dots, 2.1 to 2.3 ms at 8000, against 0.57 and 1.7 to 1.9 at 0.2). The new top
  has not been looked at.
- [x] T036 Docs: `f_tf_tracer.md` (parameters, notes, sources), module-inventory row, helpfile, reference pages,
  `ideas/point_readers_downstream.md` use 11. Preflight cited. `test_gates.py` with Matt's go. Commit.
  Done 2026-12-31 (Claude): reference doc, inventory row, helpfile (messages, credit, a note on links), reference page and
  the ideas note updated; the menu and search patchers' size table regenerated for the taller panel.
  `build/py.sh build/preflight.py f_tf_tracer --tests`: 10 ok, 0 RED, 1 exempt (contracts), 8 owed (`carryover` by eye,
  `demo` stub, `console` record older than the patcher, two `livelook`, three `bench` lines; the module bench passed at
  T034, before Link's top went to 0.3). `test_gates.py` 5/5. Helpfile seen in Max by Claude (screenshot): nothing clipped.
  The text review (preflight 2a) and the panel check (2c) were not run. Committed as `8a602efd`.
  Contract bench rerun after that, on the 0.3 patcher: 2/2, console clean; preflight without `--tests` 10 ok, 0 RED, 1
  exempt, 4 owed (`carryover`, `demo`, two `livelook`).
