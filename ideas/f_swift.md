---
theme: simulation
status: concept
checked: 2026-12-22
summary: Swift-Hohenberg generator for stripes, hexagons and localized patches, maybe a mode of f_ks. Offline 2026-12-22: a picture does carve where the pattern exists, but dark pictures empty it. Not built.
axes: emergent, matter, field
---

# f_swift — Swift-Hohenberg generator (working name)

_History: ⚪ concept only. Captured 2026-11-28 (Claude offline, docs only) from `ideas/visualpde_survey.md`.
Equation forms are **observed** in VisualPDE's `presets.js`; the reuse of the `f_ks` and `f_cgl` machinery
is **inferred**. Nothing tried, specced or benched. Priority 2 in the survey, the cheapest to build._

## Why this one

Swift-Hohenberg is the standard model of stripe and hexagon pattern onset: a stationary instability with a
preferred wavelength, capped by a nonlinearity. It is the real-valued sibling of the amplitude equations
behind `f_cgl` (the Ginzburg-Landau envelope of an SH pattern, `pattern_formation_orientation.md`, from the
Wikipedia page per its own tag). It is also fourth-order and stiff, which is why `f_ks` is solved
spectrally; SH is the same kind of problem.

    du/dt = r u - (1 + lap)^2 u + N(u)         (N a quadratic-cubic or cubic-quintic nonlinearity)

(That form is the textbook equation, from memory, not read in the clone.) VisualPDE writes it as a
**second-order system** to keep the stencil small: an auxiliary field `v` with cross-diffusion terms
`diffusionStr_1_2: -D`, `diffusionStr_2_1: D`, reaction `(r - 1) u - 2 v + a u^2 + b u^3 (+ c u^5)`,
`dt = 0.0005` (observed in `swiftHohenberg` and `swiftHohenbergLocalised`). A spectral solver does not need
that rewrite.

## Regimes VisualPDE already carries (observed names)

`swiftHohenberg` (the default), `swiftHohenbergLocalised` (isolated patches that neither spread nor shrink),
`swiftHohenbergRight`, `swiftHohenbergLocalisedDirectedAdvection`, `swiftHohenbergLocalisedRotationalAdvection`
(the pattern advected by a drift), `Heterogeneous-Swift-Hohenberg` (a spatially varying `r`), `SuperlatticeDynamic`
and `Superlattice*` (two-wavelength lattices; the `_nonlinear-physics/superlattice-patterns.md` page). The
parameter values of these were not tabulated here.

## What f_ would offer

- Stripes, hexagons (with a quadratic term) and squares or quasi-patterns; localized "snaking" patches.
- **`r` map by texture** (the Heterogeneous preset): an image sets where the pattern exists, so a mask or
  image carves the stripe field. A cheap, striking input mode.
- **Drift** (the advected presets): a vecfield inlet that moves the pattern. That would couple to the
  f_ vecfield family, which no spectral generator here does today.
- Outlets: look, exact gradient vecfield (stripe direction) and a tensor of the local orientation are the
  natural faces, since the pattern has a clear local axis. A tensor from the state is `f_nematic`
  territory (`ideas/f_nematic.md`); only mention it, do not scope it here.

_2026-12-22: `faraday_waves.md` tested a close relative played by pitch and loudness, with dials for squares and hexagons. It is to be its own module, `f_faraday` (Matt, 2026-12-22; `.specify/stable/f_faraday/spec.md`); what it leaves out stays here._

## Overlap

- `f_ks`: a different instability (KS has a band of growing modes with chaos; SH has a sharp preferred
  wavelength and, near onset, ordered stripes). The two feel different but share a solver.
- `f_quasi`: also makes stripes and quasi-patterns, but it is a stateless generator; SH is dynamical and
  can show defects and grain boundaries.
- Maybe a **mode of `f_ks`** rather than a module: `P-quasi-nwaves` records Matt calling a related idea
  "maybe a mode of f_quasi". That is Matt's call.

## Solver and cost [inferred, unchecked]

Spectral split-step, like `f_ks` (2.39 ms per frame) and `f_cgl` (about 3.47 ms, an upper bound, per
`docs/f-reference/f_cgl.md`). The linear operator `r - (1 - k^2)^2` is exact per Fourier bin; the
nonlinearity is pointwise. If `f_ks` and `f_cgl` share a stepper, SH is a new kernel and a new dial set,
not a new solver class. This was not checked against `src/f_ks/` or `src/f_cgl/`.

## Offline test: a picture on `r` (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/picture_materials_spike.py`, 320 x 180, one made-up clip (no real video); limits written before the first run. Clip, picture left and result right: `scratch/experiments/picture_materials/swift.mp4` (local, gitignored). Equations from model memory. Nothing in Max; Matt has not judged the look._

- **It works as described:** bright areas grow stripes, middle grays grow dots, dark areas are blank, and a moving light drags a patch of stripes with it. Filters explain 2%, which mostly says the fine pattern is its own.
- **Fails the contrast limit** (0.11, limit 0.25) because a dark scene leaves it nearly empty. A floor on `r` would change that; not tried.
- **Open:** how different it is from `f_gs` with a picture on its map inlet. Not compared.

## Open questions

1. Module or `f_ks` mode.
2. Which nonlinearity: quadratic-cubic (hexagons), cubic-quintic (localized states), or a menu.
3. Whether a vecfield drift inlet is worth the panel space (`G-ui-density`).
4. Edge behavior is periodic by construction in a spectral solver; clamped edges would need a different
   method.

## Gate

`P-pattern-gen`. Menu home: PDE (`G-menu`).

## History: former INDEX.md entry

Moved here 2026-12-13, as written; the header at the top is current.

Swift-Hohenberg generator: stripes, hexagons, localized patches; spectral,
likely reuses the `f_ks` and `f_cgl` stepper; maybe a mode of `f_ks`. 2026-11-28.
