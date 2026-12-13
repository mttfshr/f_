---
theme: simulation
status: concept
checked: 2026-12-13
summary: Turing kinetics menu (Brusselator, Gierer-Meinhardt, Schnakenberg), probably on the f_gs stepper. Not built.
axes: emergent, matter, field
needs: f_rd_stepper_spike
---

# f_turing — Turing kinetics menu (working name)

_History: ⚪ concept only. Captured 2026-11-28 (Claude offline, docs only) from `ideas/visualpde_survey.md`.
Kinetics and parameters are **observed** in VisualPDE's `presets.js`; the stability figures are **derived**
from them (marked) and nothing was run. Priority 4: probably a kinetics menu that rides on the `f_gs`
stepper, not a module of its own._

## Why this one

The classic two-species activator-inhibitor systems (Brusselator, Gierer-Meinhardt, Schnakenberg) make
spots, stripes and labyrinths when the inhibitor diffuses much faster than the activator (a Turing
instability). They share one stepper and differ only in two reaction terms and a few constants, so one
module with a kinetics menu is cheaper than three modules. Visually they are close to Gray-Scott, which is
why this ranks below it.

## Kinetics (VisualPDE, observed)

| Preset | `du/dt` (reaction) | `dv/dt` (reaction) | Constants | Notes |
|---|---|---|---|---|
| `brusselator` | `a + u^2 v - (b + 1) u` | `b u - u^2 v` | `a = 2`, `b = 3`, `Dv = 8` (slider 7 to 9), `Du = 1`; `dt 0.001`; colors 1 to 4 | starts at the steady state `u = a`, `v = b/a`; a Turing-wave variant exists (`BrusselatorTuringWave1D`, `...2D`) |
| `GiererMeinhardt` | `a + u^2 / v - b u` | `u^2 - c v` | `a = 0.5`, `b = 1`, `c = 6.1`, `Dv = 100`; `dt 0.0003`; spatial step 0.5; domain 100 | stripe, spot and heterogeneous variants exist (`GiererMeinhardtStripe...`, `GMHeterogeneous2D`) |
| `Schnakenberg` | `a - u + u^2 v` | `b - u^2 v` | `a = 0.01`, `b = 2`, `Dv = 100` (slider 0 to 100); `dt 0.0005`; spatial step 0.5; domain 100 | starts at the steady state `u = a + b`, `v = b / (a + b)^2`; growing-disk and Hopf variants exist |

Also by name: `chemicalBasisOfMorphogenesis`, `TuringNotEnoughRD` and its Keller-Segel and biharmonic
variants ("Turing conditions are not enough", `_mathematical-biology/`), `crossDiffusionSchnakenberg`.

## What f_ would offer

- A **kinetics menu** (Brusselator, Gierer-Meinhardt, Schnakenberg) on the same panel and outlets as
  `f_gs`; or, if `f_gs` takes this menu, a **regime menu** inside it. That is the open structural question.
- One **ratio dial**, `Dv / Du`, which is the Turing control: below a threshold nothing forms, past it
  stripes or spots appear. That is a better "how wild" dial than raw diffusion constants.
- Seeds at the homogeneous steady state plus small noise (the Brusselator and Schnakenberg presets do
  this): the pattern grows from nothing, which is slow and a good "reset" to watch.

## Overlap

`f_gs` (same mechanism, other kinetics), `f_ks` and `f_swift` (a different instability, no Turing
requirement). Heterogeneous variants (a parameter varying across the domain) overlap with the parameter-map
inlet idea in `f_gs`.

## Solver and cost [inferred, unchecked]

Same explicit real-space stepper as `f_gs`. The constants hint at a hard case: with `Dv = 100`, `dx = 0.5`
and `dt = 0.0005` the ratio `Dv dt / dx^2 = 100 * 0.0005 / 0.25 = 0.2` (derived), close to the usual explicit
2D limit of about 0.25. These presets sit near the edge of stability, so a texture-sized stepper may need
more substeps or a smaller step than Gray-Scott does. Whether that fits per frame is a stepper-spike item
(`ideas/f_rd_stepper_spike.md`).

## Open questions

1. Own module or a menu inside `f_gs` (naming then follows: `f_rd`?).
2. Which dials from the three kinetics survive into one panel (`G-ui-density`).
3. Whether the Turing-wave (oscillatory Turing) variants earn a place; they need a time-dependent view.

## Gate

`P-pattern-gen`. Menu home: PDE (`G-menu`).

## History: former INDEX.md entry

Moved here 2026-12-13, as written; the header at the top is current.

Turing kinetics menu (Brusselator, Gierer-Meinhardt, Schnakenberg) on the
`f_gs` stepper; a `Dv / Du` ratio dial. 2026-11-28.
