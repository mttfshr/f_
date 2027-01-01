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

- [ ] T002 Stage plan from T001: which pix stages, their sizes and formats, and how a stage's size follows Width
  (a fixed set of sizes chosen between, or `@dim` set by message). Offline; read
  `docs/max-reference/intraframe_multipass_architecture.md` first.
- [ ] T003 Codeboxes and codebox bench (`tests/modules/blur/`): GPU against the mirror, non-square and odd sizes.
- [ ] T004 Cost in Max at 1080p, Width 0.005, 0.05 and 0.2, before any panel work. Over 2 ms goes to Matt.
- [ ] T005 `src/f_blur/definition.py`: Charge menu, Width dial, Gain number box, bypass passes the input. Build;
  `test_drift.py`. Menu entry (`src/f_menubar/bar.py`, `src/f_modules/menu.py`) and README row, then the generators.
  Look at the panel in Max.
- [ ] T006 Module and contract benches: color at a non-square size, unpatched inlet, bypass, Charge.
- [ ] T007 Test patch, then Matt looks: a picture at several widths; the dots chain with both dot sources; edges (B3);
  the starting Width and Gain.
- [ ] T008 Docs: `docs/f-reference/f_blur.md` with sources, `docs/INDEX.md` line, module-inventory row, helpfile
  (including the fieldmap Thresh note, B5), reference pages, demo stub row, `ideas/point_readers_downstream.md`.
  Preflight cited. `test_gates.py` with Matt's go. Commit.
