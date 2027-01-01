# Tasks: f_blur

Spec: `spec.md`. Written 2026-12-31 (Claude). Nothing built. The design is inferred until T001 and T003.

- [ ] T001 NumPy mirror and tests in `tests/modules/blur/`: shrink by area average, small separable Gaussian, smooth
  enlarge, Gain, Charge. Pick the shrink factor and tap count for each Width. Tests: one dot against the exact Gaussian
  within 5% at Width 0.005, 0.05 and 0.2, at 16:9 and an odd size; a single pixel is not lost; color channels stay
  apart; no jump as Width crosses a change of factor; Width 0 returns the input; the Charge formula. Offline.
  **If 5% and no jumps cannot both be met, stop and bring Matt the choice.**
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
