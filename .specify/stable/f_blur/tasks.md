# Tasks: f_blur

Spec: `spec.md`. Written 2026-12-31 (Claude). Nothing built. The design is inferred until T001 and T003.

- [x] T001 NumPy mirror and tests in `tests/modules/blur/`: shrink by area average, small separable Gaussian, smooth
  enlarge, Gain, Charge. Pick the shrink factor and tap count for each Width. Tests: one dot against the exact Gaussian
  within 5% at Width 0.005, 0.05 and 0.2, at 16:9 and an odd size; a single pixel is not lost; color channels stay
  apart; no jump as Width crosses a change of factor; Width 0 returns the input; the Charge formula. Offline.
  **If 5% and no jumps cannot both be met, stop and bring Matt the choice.**

  **T001 record (2026-12-31, Claude, offline NumPy; `tests/modules/blur/blur_mirror.py`, `test_blur.py` 10/10, log
  `tests/logs/20261231-173135-offline.log`).**

  **Stages.** Halve `L` times, Gaussian across, Gaussian down, one cubic B-spline enlarge to render size (Gain and
  Charge there). `L` is the largest count with `sigma / 2^L >= 2`, where `sigma = Width * render height` (0 below 4 px).
  **25 taps** per blur pass at every level (13 reads if taps are paired on the GPU, inferred). At `L = 0` there is no
  enlarge. Sigma left for the small Gaussian, in small texels, `f = 2^L`:
  `sqrt(sigma^2 - (f^2 - 1) / 4 - f^2 / 3) / f`.

  **Sizes.** For `L >= 1` the textures extend past the bottom and right edges: after `l` halvings the size on an axis is
  `ceil(n / 2^l) + 15 * 2^(L - l)`. The first halving fills the extra from the source, read mirrored.

  | L (shrink 2^L) | Width at 1080p | Blur size at 1080p |
  |---|---|---|
  | 0 (1) | under 0.0037 | 1920 x 1080 |
  | 1 (2) | 0.0037 to 0.0074 | 975 x 555 |
  | 2 (4) | 0.0074 to 0.0148 | 495 x 285 |
  | 3 (8) | 0.0148 to 0.030 | 255 x 150 |
  | 4 (16) | 0.030 to 0.059 | 135 x 83 |
  | 5 (32) | 0.059 to 0.119 | 75 x 49 |
  | 6 (64) | 0.119 to 0.2 | 45 x 32 |

  At 2160 render height the top Width needs `L = 7`. The extra size costs most in the early stages at the top Width: the
  first halving at `L = 6`, 1080p, writes 1440 x 1020 (960 x 540 without it). T004 measures.

  **Not a plain area average.** A 2 x 2 average moves a dot by up to half a small texel: 14 to 24% error. Halving with
  weights 1, 3, 3, 1 (4 bilinear reads, center kept) has under 1% in the same trial.

  **Edges: mirrored (Matt, 2026-12-31; changes B3).** Repeating the edge pixel stepped up to 12% near the border as
  Width changed `L` (the border pixel repeats unshrunk, a block average shrunk). Mirroring fixed that, but folding taps
  at `n / 2^L` put a corner dot 54% off where that number ends in .25 or .75; hence the extra size at the far edges.
  Top and left fold exactly.

  **Measured** against the exact Gaussian of the mirrored picture, over two 16:9 and two odd sizes: one dot in the
  middle at most 0.4% of its peak over 60 widths, on the border or in a corner at most 0.9% (limit 5%). A single pixel
  keeps its light (within 2e-7) wherever it sits. Across a change of `L`, the whole frame: one dot steps at most 0.7%,
  a noise picture at most 0.1% (limit 2%, set by Claude). Channels, Width 0, Gain, Charge and a flat picture pass.

- [x] T002 Stage plan from T001: which pix stages, their sizes and formats, and how a stage's size follows Width
  (a fixed set of sizes chosen between, or `@dim` set by message). Offline; read
  `docs/max-reference/intraframe_multipass_architecture.md` first.

  **T002 record (2026-12-31, Claude, offline): `plan.md`.** Ten pix, gated so only `L + 3` render; a `v8` script sets
  gates, sizes and Params from `r dim` and Width. The mirror now folds every read at the stored texture edge, as the GPU
  will; `test_blur.py` 10/10, same numbers (`tests/logs/20261231-173344-offline.log`).

- [x] T003 Codeboxes and codebox bench (`tests/modules/blur/`): GPU against the mirror, non-square and odd sizes.

  **T003 record (2026-12-31, Claude, live in Max): `src/f_blur/codebox_{down,blur,out}.gen`, `bench_blur.py` 5/5
  (`tests/logs/20261231-173629-bench.log`).** At 321x180 and 639x359: halving within 1.8e-7 of the mirror, blur pass
  within 4.8e-7, whole chain within 1.2e-4 at five widths (0 to 5 halvings); the enlarge alone on noise 1.7e-3 (the
  hardware's 8-bit blend weights). Charge with Gain and bypass pass. Not run: 6 and 7 halvings, 1080p, cost, the
  patcher (sizes there come from messages, not from a bench job).

  Changed from `plan.md`: both shader passes use point reads (`sample()` reads like `nearest()` when shrinking, and
  is not relied on at 1:1), so a halving is **16 reads**, not 4, and a blur pass **25**, not 13.

- [x] T004 Cost in Max at 1080p, Width 0.005, 0.05 and 0.2, before any panel work. Over 2 ms goes to Matt.

  **T004 record (2026-12-31, Claude, live in Max): under 2 ms.** `bench_blur_chain_cost.py`,
  `tests/logs/20261231-174245-bench.log`: scratch chains of the real pix in `vs_render` at 1920 x 1080, 0, 4, 8 and 12
  copies, twice; each chain's output matched the mirror (within 3.3e-5).

  | Width | Halvings, pix | ms a copy, fit | ms a copy, 8 to 12 copies |
  |---|---|---|---|
  | 0.002 | 0, 3 | 1.34 | 1.56 |
  | 0.005 | 1, 4 | 0.49 | 0.53 |
  | 0.05 | 4, 7 | 0.54 | 0.52 |
  | 0.2 | 6, 9 | 0.72 | 0.86 |

  Runs lie up to 1.7 ms of frame time off the fitted line, so read each figure as about +- 0.3 ms (inferred). The dearest
  case is no halving (Width under 0.0037: two full-size 25-point passes). Resizing the halving textures by one pixel every
  100 ms at Width 0.05 added 0.18 ms to the average. Not measured: a single slow frame on a real change of level, the
  script and gates, 4K (about four times the no-halving figure, inferred), or the built module.

- [x] T005 `src/f_blur/definition.py`: Charge menu, Width dial, Gain number box, bypass passes the input. Build;
  `test_drift.py`. Menu entry (`src/f_menubar/bar.py`, `src/f_modules/menu.py`) and README row, then the generators.
  Look at the panel in Max.
  Record (Claude, 2026-12-31): built (`src/f_blur/definition.py`, `package/javascript/f_blur.js`). The Width dial
  reaches the script through `prepend width` from the dial's outlet; the script resizes a stage only when its size
  changes. Bar group Filter, menu and README under Space & Optics, demo stub row, generators run. The contract test
  needed `KNOWN_ISSUES` entries for the script-set Params. Offline: `test_blur_js.py` 2/2, `test_drift.py` 16/16,
  `test_module_contracts.py` 9/9, `test_pix_names.py`, `test_layout.py`. Live in Max: the shipped patcher against the
  mirror in 16 cases (641 x 359 and 1920 x 1080; Width 0 to 0.2 sent as messages, 0.2 then 0.005, Charge with Gain 20)
  within 2.4e-3 (the Charge cases; the rest within 1.5e-4), from a one-off script, not a bench file. Panel seen in Max.
  Not checked: the bypass toggle, the dial turned by hand, an unpatched inlet (all T006 or T007).
- [x] T006 Module and contract benches: color at a non-square size, unpatched inlet, bypass, Charge.
  Record (Claude, live in Max, 2026-12-31), `bench_blur_module.py` 3/3 and
  `BENCH_MODULES=f_blur tests/bench.sh -q tests/contracts/bench_modules.py` 2/2. At 641 x 359 and 1280 x 720: color
  against the mirror within 3.5e-4, Charge within 5.6e-4, bypass exact and back; the first frame after Width 0.2 to
  0.005 is already the new picture; a resize settles right. Cable removed: black. Turning Charge
  on with nothing patched redraws nothing, so it stays black; a module never patched shows an empty
  texture. `f_crossover` does the same on both cable cases (one-off script). Matt accepted this
  (2026-12-31) and the spec now says it; the bench notes these cases and does not check them. Bypass gates only the last stage, so the other nine keep rendering.
- [x] T007 Test patch, then Matt looks: a picture at several widths; the dots chain with both dot sources; edges (B3);
  the starting Width and Gain.
  Patch handed to Matt 2026-12-31: `scratch/blur/look.maxpat` (`scratch/blur/build_look.py` writes it; not in git),
  six numbered questions. Seen running by Claude with tracer dots: the picture, the blurred hills, the field arrows
  and the warp. Not tried by Claude: singularity dots, the rotate menu. On the first load the source picture showed
  black; after a reload it was there (cause not found). **Passed, live by Matt, 2026-12-31** ("All six look good"):
  smooth across Width, borders, arrows with tracer dots, the two kinds at swirl, the panel; opening Width 0.02 and
  Gain 1 stay.
- [x] T008 Docs: `docs/f-reference/f_blur.md` with sources, `docs/INDEX.md` line, module-inventory row, helpfile
  (including the fieldmap Thresh note, B5), reference pages, demo stub row, `ideas/point_readers_downstream.md`.
  Preflight cited. `test_gates.py` with Matt's go. Commit.
  Record so far (Claude, 2026-12-31): reference doc, INDEX line, inventory rows, provenance level row, the ideas note,
  `package/help/f_blur.maxhelp` (from `f_crossover`'s layout; opened in Max, nothing clipped), reference page and
  launcher. `build/py.sh build/preflight.py f_blur`: 10 ok, 0 RED, 1 exempt (the 42 script-set Params in
  `KNOWN_ISSUES`), 4 owed (sources without a link, confirm by eye; demo stub only; Matt's open of the module and of
  the helpfile). Panel checked by Claude from the definition: menu row, Width dial with glyph, Gain bottom right; no
  mismatch. `test_refpages.py` 3/3, `test_launch.py` 12/12. Not run: the fresh-context text review (preflight 2a),
  `test_gates.py` (needs Matt's go). Not committed.
  **Helpfile passed, live by Matt, 2026-12-31** ("Helpfile is OK").
  `test_gates.py` 5/5 (Matt's go, log `tests/logs/20261231-181738-offline.log`). Preflight after the last edits: 10 ok, 0 RED, 1 exempt, 4 owed
  (carryover by eye; demo stub; the two live looks it always lists, which Matt's T007 and helpfile passes cover).

- [x] T009 Matt, 2026-12-31: motion is a little jittery while the Width dial turns. Offline (Claude): a 181-step sweep
  of the mirror on a 640-row test picture shows no jump in the picture at any halving level (each step there is within
  1.5x of its neighbors), so the cause looks like timing, not values. Suspected, not measured: the stages' textures are
  resized each time Width crosses a level (at 640 rows: 0.0065, 0.0125, 0.025, 0.05, 0.1). Next: frame intervals in
  Max while Width sweeps, inside one level and across levels.
  Measured (Claude, live, 2026-12-31, one-off scripts; Matt's helpfile and look patch were also open): one `width`
  message a frame with vs_render asked for 1000 fps. No frame over 20 ms at 640 x 640 or 1920 x 1080; at level
  changes the mean rises 1 to 2 ms. The first frame after a step across each level boundary up to Width 0.1, up and
  down, was the new picture in 20 of 20. So the resize guess above is not supported. Not measured: the dial itself
  (its own drawing and the glyph while dragged, how finely a drag steps). Matt then said it was the knob, and on the
  comparison patch (`scratch/blur/knob.maxpat`): **none jitter now, live by Matt, 2026-12-31**, possibly computer load
  (not established). Closed with no change.
  reviewed offline by Claude (fresh context), 2027-01-01: R1 pass, R2 pass, R3 pass, R4 concern (helpfile names the methods, not the two citations), R5 fail (README row says hills come with Charge on; white dots need Charge Off); advisory, Matt decides. Not covered: Max behavior, patcher contents.
  README row reworded for R5 on Matt's ask (the review predates the fix). R4 left as is. Moved to `.specify/stable/f_blur/` on Matt's ask, 2027-01-01.
