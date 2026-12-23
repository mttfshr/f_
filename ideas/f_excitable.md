---
theme: simulation
status: built
checked: 2026-12-22
summary: Excitable-media generator (FitzHugh-Nagumo) with a stimulus inlet. Built as f_fn, renamed from f_excitable 2026-12-18.
axes: emergent, matter, field
---

# f_excitable — excitable-media generator (working name)

_**Built as `f_fn`** (named `f_excitable` until 2026-12-18): `docs/f-reference/f_fn.md`, seen live by Matt 2026-12-18, `.specify/stable/f_fn/`. "Not built" below is out of date (corrected 2026-12-22, Claude)._

_History: 🔵 NumPy spike run 2026-12-17: see `ideas/f_excitable_spike.md` (recommendation: build only as the stimulus-driven module; not specced). ⚪ concept only before that. Captured 2026-11-28 (Claude offline, docs only) from `ideas/visualpde_survey.md`.
Equations are **observed** in VisualPDE's `presets.js`; behavior in Max is **inferred**. Nothing tried.
Priority 3 in the survey: the novelty is lower than it first looks because `f_cgl` and `f_wc` already give
spirals._

## Why this one

An excitable medium has a resting state, a threshold and a recovery period. A kick above threshold sends a
wave; waves annihilate on collision and curl into spirals at broken ends. The look is distinct from the
continuous oscillator waves of `f_cgl`: sharp fronts, a refractory tail, no overlap. It reacts to a
stimulus, which suits a texture inlet.

## Kinetics VisualPDE carries (observed)

| Preset | Kinetics | Parameters |
|---|---|---|
| `FitzHugh-Nagumo` | `du/dt = u - u^3 - v`, `dv/dt = e_v (u - a_v v - a_z)` | `e_v = 0.5`, `a_v = 1`, `a_z = -0.1`; `v` diffuses 20; `dt 0.001`; spatial step 1.4; domain 280 |
| `FitzHugh-Nagumo-Spirals` | `du/dt = u - u^3/3 - v`, `dv/dt = eps (u + a - b v)` | `eps = 0.02`, `a = 0.5`, `b = 0.6`; `v` diffuses `eps^2`; `dt 0.01`; domain 400; seeded `3 (cos(x/10) cos(y/10) + RANDN)` |
| `FNWaves` (Allee-type) | `dv/dt = v (1 - v)(v - a) - w`, `dw/dt = eps (gamma v - w)` | `a = 0.2`, `gamma = 2`, `D = 0.01`, `eps = 0.001`; `dt 0.02`; spatial step 0.1 |

Related presets by name only (not opened): `FitzHugh-Nagumo-Hopf`, `FitzHugh-Nagumo-3`, `NoisyFHN`,
`FHNBeatingHeart`, `FHNGrowingHeart` (the same kinetics on a heart-shaped domain), `TuringWaveFHN`,
`TuringWaveFHN2D`, `bistableTravellingWave`, `travellingWave`.

## What f_ would offer

- **Stimulus inlet**: a texture's luma adds to `u` as a kick, so a camera or a moving shape launches waves.
  The precedent is `f_wc`'s pulse inlet.
- **Excitability dial** (a distance from threshold), **recovery rate** and **front width**; from the
  parameter tables above that is `a` or `a_z` and `eps`, but which dials survive a panel review is open.
- **Seeds**: a broken wave that curls into a spiral (the `FitzHugh-Nagumo-Spirals` seed is the recipe),
  noise, or a stimulus-only start. Excitable media do not self-sustain from a flat start, unlike `f_ks`;
  that needs an explicit "keep alive" (a periodic pulse, as `f_wc` does) or a seed that is a spiral.
- Outlets: look (u), recovery variable (v) as a second scalar, and a wavefront mask.

## Overlap

- `f_cgl`: spirals again, but a different mechanism (an oscillating medium, not an excitable one).
- `f_wc`: Wilson-Cowan is an excitatory-inhibitory neural field and can form spirals and waves. The
  character differs (a retinal map, a pulse-fed web) but the family overlap is real. Decide whether this
  module is distinct enough once both exist.
- `f_ca` (`ideas/f_ca.md`, concept): forest-fire and Greenberg-Hastings automata are discrete excitable
  media. This is their continuous cousin.

## Solver and cost [inferred, unchecked]

The same explicit real-space stepper as `f_gs` (`ideas/f_rd_stepper_spike.md`). The `FNWaves` preset has a
very fast and a very slow species (`eps = 0.001`), so the timescale spread is large; that argues for a
`rate` dial that scales model time per frame, not a fixed substep count.

## Open questions

1. How to keep it alive without becoming a pulsed generator in disguise.
2. Which kinetics to ship: a single FitzHugh-Nagumo form with a regime menu, or Barkley, or both.
3. Overlap with `f_wc` after both are used in Max.
4. Boundary: reflecting walls are what makes spirals persist; periodic wrap is a different look.

## Spike result (2026-12-17, Claude offline, NumPy; full record in `ideas/f_excitable_spike.md`)

- **Open question 1 (keep alive):** a spiral-pair seed persisted in 16 of 16 long runs (periodic and walls); a slow noise driver also works (Barkley self-organizes into spiral turbulence). With a stimulus connected no keep-alive is wanted.
- **Open question 2 (kinetics):** FitzHugh-Nagumo first (excitability dial `a` about 0.45 to 0.7, `eps` 0.01 to 0.1); Barkley as a possible sharper second regime. The `eps` 0.001 spread of 1000 is not usable in FHN form and 8 times the substeps in Barkley form.
- **Open question 3 (overlap):** as an unforced spiral generator it overlaps `f_cgl` and `f_wc`; what differs is a true rest state and a threshold response to a kick.
- **Open question 4 (boundary):** periodic gives a clean spiral pair; walls give a busier field.
- **Correction:** the `FitzHugh-Nagumo-Spirals` constants listed above describe an oscillatory medium (unstable rest state, inferred), not an excitable one.
- **Cost:** inferred at most about 0.32 ms per substep at 640 x 360 from `f_gs`; simulate at that grid, not at 1080p.

## Gate

`P-pattern-gen`. Menu home: PDE (`G-menu`).

## History: former INDEX.md entry

Moved here 2026-12-13, as written; the header at the top is current.

Excitable-media generator (FitzHugh-Nagumo and Barkley forms):
waves, spirals, stimulus inlet; overlaps `f_cgl` and `f_wc`. 2026-11-28.

_2026-12-18: built as `f_fn` (FitzHugh-Nagumo; renamed from `f_excitable` on Matt's word). This note keeps its name as the record of the idea. Module records: `.specify/stable/f_fn/`, `docs/f-reference/f_fn.md`._
