---
theme: simulation
status: research
checked: 2026-12-14
summary: Spike: a real-space explicit PDE stepper in a pix chain at 256 squared. NumPy and Max cost tiers passed for Gray-Scott; no live look yet.
axes: emergent, matter, field
---

# f_rd_stepper_spike — can a real-space explicit PDE stepper run in a pix chain?

_History: 🔵 spike plan, not run. Captured 2026-11-28 (Claude offline, docs only). It gates `f_gs`,
`f_excitable`, `f_turing` and (loosely) `f_perona`. Numbers below are **derived** from VisualPDE preset
constants, not measured. Tiers 1 (NumPy) and 2 (Max bench) run 2026-12-14, see below._

## The question

`f_ks`, `f_cgl` and `f_wave_field` are spectral solvers (DFT passes, 256² float32). The reaction-diffusion
candidates are naturally **real-space explicit**: one Laplacian stencil plus a pointwise reaction per
substep, in a ping-pong. The library has no module like that. Is it affordable, and at what grid size and
substep count does it look alive?

## What to find out

1. **Stability and resolution**: for Gray-Scott at 256², what `dt` is stable and how many substeps per
   frame make the pattern visibly evolve at 30 fps. Compare the 256² pattern scale with VisualPDE's
   330 to 700 cell grids.
2. **Stiff cases**: Brusselator, Gierer-Meinhardt and Schnakenberg sit near the explicit 2D limit
   (`Dv dt / dx^2 = 0.12` for the Gierer-Meinhardt preset, corrected 2026-12-14 from 0.2;
   the 0.2 for Schnakenberg is not re-checked); Gray-Scott does not
   (0.016 in the Pearson preset). Which of them need a smaller step than a per-frame budget allows.
3. **Float32**: do states near zero (`u` near 0 in Gray-Scott) stay stable.
4. **Edges**: periodic wrap versus clamp, and the `G-edge-wrap` hazard in pix chains.
5. **Cost per substep in a `jit.gl.pix` ping-pong**, and whether several substeps can sit in one chain or
   need a multi-stage pix chain like the one `P-confinement` mentions.

## Proposed method (per the f_ verification tiers)

- **Tier 1, NumPy mirror** (offline, no Max, no API calls): a 256² explicit stepper for Gray-Scott with the
  observed `a`, `b`, `Du`, `Dv`; sweep `dt`, substeps and seeds; record stability limits and a
  look-alive measure (for example, defect or spot count over time, or frame-to-frame change). Repeat for
  one stiff kinetic (Gierer-Meinhardt) to bound the hard case. This follows the `f_cgl_spike.py` and
  `f_nematic_spike.py` practice; see `ideas/f_cgl.md` "Spike result".
- **Tier 2, bench** (needs Max in the foreground; Matt's go, announce first): a scratch stepper patch and a
  cost measurement. Do not start before the NumPy numbers say it is worth it.
- **Tier 3, live look**: Matt's.

## Tier 1 result (2026-12-14, Claude offline, NumPy; no Max, no GPU)

Script `ideas/f_rd_stepper_spike.py`: forward Euler, 5-point Laplacian, 256², float32. Pictures and JSON
in `scratch/experiments/rd_stepper_spike/` (gitignored). `h` is the preset's `spatialStep`; larger `h`
gives smaller features and allows a larger `dt`. "Substeps" is model time divided by `dt`.

- **Grid:** 256² is enough. Spots, gliders, worm mazes and dividing spots all form. Stripe wavelength for
  the default pair: about 20, 14 and 10 texels at `h` = 2, 3, 4.
- **Stability:** every run at up to 0.95 of the diffusion limit `h²/8` stayed finite and every run at 1.1
  blew up. But a large `dt` can change the outcome: with the default pair, `h = 4, dt = 1.9` and
  `h = 5, dt = 2.97` mostly died. Keep `dt <= 1` and `<= 0.8 h²/8`. **Suggested: `h = 3`, `dt = 0.9`.**
- **Substeps to fill the frame** (80% of final cover, `h = 3`, 20 seed squares): maze about 1,100, default
  about 1,450, gliders about 900, mitosis about 9,700. At 30 fps and 8 substeps per frame the default pair
  takes about 6 s; at 16, about 3 s. Mitosis takes about 20 s at 16.
- **Still or moving:** default and maze settle into a nearly static picture (change per 100 time units
  about 0.001). Gliders keep moving (about 0.03). A module wanting constant motion needs a moving regime,
  a changing parameter map or re-seeding.
- **Float32:** matches float64 to about four decimals in the change measure, same spot counts.
- **Edges:** clamp and wrap both run; clamp draws stripes along the border.
- **Stiff case (Gierer-Meinhardt):** stable at up to 0.9 of the limit, but slow. Contrast was still rising
  at `T = 20`: about 8,400 substeps or more at `h = 1` (12-texel features; about 18 s at 16 per frame)
  and about 2,100 at `h = 2` (6-texel features). Treat it as a second step, not part of the first module.
  Brusselator and Schnakenberg were not run.
- **Stop rule:** not decided. It is a cost rule and cost per substep needs the tier 2 bench. To pass, a
  substep must cost under about 0.5 ms at 8 per frame, or 0.25 ms at 16.

## Tier 2 (run 2026-12-14, Claude, Max 9.2.0, Matt's go)

Codebox `tests/records/codebox_rd_stepper.gen` (one substep, state in RG, periodic) and bench
`tests/records/bench_rd_stepper_spike.py`: GPU against NumPy parity, cost of 8 chained substeps at 256, 512
and 1024, and an amplified per-stencil slope. No live-look patch: the codebox has no seed or feedback wiring.

- **Parity:** GPU against NumPy, max error 6e-8 after 1 substep and 1.8e-7 after 20
  (`tests/logs/20261214-071309-bench.log`).
- **Cost per substep, chain of 8, all upper bounds** (never GPU bound): 0.21 ms at 256², 0.21 to 0.27 ms
  at 512², 0.38 ms at 1024² (that log and `20261214-071252-bench.log`).
- **Stop rule: passed at 256².** 8 substeps are at most 1.7 ms. 16 are at most about 3.4 ms (inferred:
  twice the chain of 8), inside 4 ms and the 5 ms heavy-solver target. A module's seed and display passes
  are not included.
- **Amplified slope: not measured.** Its equality check failed by 6e-8 against a zero tolerance, which
  stopped the test; the tolerance is now 1e-6 and it was not rerun.

## Reuse to check before writing anything

`docs/max-reference/temporal_synthesis_architecture.md` and `intraframe_multipass_architecture.md` for the
ping-pong and multi-pass patterns; the `f_vf_lbm` and `f_vf_fluid` stepping (real-space solvers already
in the library, now in PDE) as the nearest precedent for explicit steps in a pix chain (their substep
counts and cost were not read). **Not read for this note:** how those two modules iterate.

## Stop rule

If Gray-Scott at 256² cannot reach a lively pattern in under about 4 ms per frame at a reasonable substep
count (the `f_ks` and `f_cgl` costs are 2.4 and 3.5 ms), park the real-space family and keep only the
spectral candidate (`f_swift`). Say so in `.specify/gates.md`.

## Gate

`P-pattern-gen`.

## Sources

- VisualPDE, `sim/scripts/RD/presets.js` (local clone): `GrayScott`, `GrayScottGliders`,
  `GiererMeinhardt` equations and constants. Read 2026-12-14.
- From memory, not checked: the "maze" (0.029, 0.057) and "mitosis" (0.0367, 0.0649) parameter pairs.

## History: former INDEX.md entry

Moved here 2026-12-13, as written; the header at the top is current.

Spike plan: can a real-space explicit PDE stepper run
in a pix chain at 256²? Gates the Gray-Scott, excitable and Turing notes; stop rule 4 ms. Not run. 2026-11-28.
