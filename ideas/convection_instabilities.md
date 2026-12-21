---
theme: simulation
status: building
checked: 2026-12-20
summary: Rayleigh-Benard cells, Rayleigh-Taylor and Kelvin-Helmholtz instabilities, marbling and ink in water. Buoyancy is the missing loop; a Rayleigh-Taylor test patch grows curling caps in Max with a smooth dye step. f_rt built 2026-12-20 (with a picture mode), live look passed.
axes: emergent, matter, field
---

# Convection and interfacial instabilities

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Fluids and thin layers) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

_2026-12-20, Claude with Matt in chat: Matt had been reading about Rayleigh–Taylor. Added the split by
mechanism, the Rayleigh–Taylor section and sources. Read: the module and idea docs, and a subagent's
summary of the Wikipedia article. Nothing was run or seen in Max._

## Gist

From the survey: Rayleigh–Bénard cells, Rayleigh–Taylor, Kelvin–Helmholtz; marbling and ink in water (mostly advection).

Short answer (2026-12-20, inferred): these need different things. Ink in water and Kelvin–Helmholtz look patchable now; Rayleigh–Taylor and Rayleigh–Bénard need buoyancy feeding back into the flow, and Rayleigh–Taylor is the cheaper first test.

## The family, split by what it needs

Claude's reading of the module docs; none of it tried.

| Phenomenon | What it needs | Where f_ stands |
|---|---|---|
| Ink in water | stirring plus carried dye | `f_vf_fluid` into `f_vf_advect` should largely do it |
| Kelvin–Helmholtz | two streams moving opposite ways, slightly disturbed | probably a patch: two opposed force bands, dye to show the rolls |
| Rayleigh–Taylor, Rayleigh–Bénard | a carried material that also pushes the flow (buoyancy) | the missing loop |
| Marbling | direct combing warps with no solver (mathematical marbling, from memory) | a different idea; not checked against jit.fx beyond a keyword search |

## Rayleigh–Taylor

A heavy fluid over a light one. Bumps on the boundary grow into falling spikes and rising bubbles,
which get mushroom caps and at late times roll up and mix. In our terms:

- **A flat boundary does nothing** in the ideal case: growth starts from bumps already there. So an
  image could be the perturbation: dense material in the top half, the source wrinkling the boundary.
- **Finger size.** Ideal linear growth rate is √(A·g·k) (k: ripple wavenumber, A: Atwood number,
  the density contrast), so the finest ripples grow fastest. Surface tension γ cuts off ripples
  above k_c = √(Δρ·g/γ) and picks a fastest one at k_c/√3 (Claude's derivation from the article's
  dispersion relation). Here `viscosity` and advection blur may set finger width (inferred).
- **Spin comes from misaligned density and pressure gradients**, so sideways density changes drive
  it. Inferred: vertical edges in a picture would move the most.
- **Only the symmetric version.** Boussinesq (density enters only as a force) holds for small A,
  where fingers both ways look alike. Round bubbles against thin spikes (A near 1) needs variable
  density, which `f_vf_fluid`'s spectral solve cannot do (`f_vf_emulsion.md`).
- **It runs once.** After overturning and mixing it is over. To keep it going: feed dense material
  at the top and drain it at the bottom, or re-seed on a trigger. A one-shot drop on the beat could
  also be the point.

## Patch test, before any module

Turn the `f_vf_advect` output into a vertical force and feed it back into `f_vf_fluid`: a small
converter to a vecfield (0.5 neutral), no new solver. Rayleigh–Taylor first: no walls or heat source.
Watch whether caps curl before the blur eats them. Things that could spoil it (inferred):

- `f_vf_fluid` wraps at the edges and `f_vf_advect` clamps. With no floor or ceiling, heavy material
  falling out of the bottom matters too.
- A net buoyancy force would set the whole frame drifting; `drift` 0 should cancel it.
- Rayleigh–Bénard in a wrapping frame would likely give endless vertical jets, not cells. Mirroring
  the heating into a second half of the frame should act as walls; crop to one half.

If the fingers read, decide between a module and a later stage of `f_vf_ch` (its stage 2 already
lists buoyancy and surface tension). If they turn to mush, that was found cheaply.

**2026-12-20, NumPy movie** (Claude, offline; `scratch/rt/rt_movie.py`, gitignored): 256² velocity,
512² dye, the steps in the `f_vf_fluid` doc, not the GPU code. Caps curl, both with gravity down and
with a heavy ring whose fingers grow inward. `viscosity` 0.08 curls, 0.18 gives blunt round fingers,
0.45 barely moves in 16 s. Matt wants to watch fingers grow more than the painted Crab picture.
Not covered: GPU dye precision, and how to load the starting picture into `f_vf_advect` (inferred:
raise `injection` for a few frames, then set it to 0).

**2026-12-20, in Max** (seen by Claude on screen with Matt; `scratch/rt/rt_patch2.maxpat`, gitignored):
`f_vf_fluid` plus a test dye step that blends four `nearest()` taps grows colored mushroom caps. The
first patch, with `f_vf_advect`, stayed still at first and later broke into blocky streaks (Matt: crude).
Inferred cause, not probed: its `sample()` reads nearest at displaced coordinates, so dye moves in
whole-pixel steps. Worth a check on `f_vf_advect` itself.

**2026-12-20, continuous pour** (`scratch/rt/rt_patch3.maxpat`; seen by Claude on screen): a rippled
source at the top and a drain at the bottom keep it going at least 45 s. The tidy caps give way to
large marbled plumes as big swirls take over. Radial pour (ring source, central drain) not tried.

**2026-12-20, Matt:** likes both the clean caps and the marbled churn; a module should give both.

**2026-12-20:** spec written and accepted by Matt as `f_rt`, `.specify/stable/f_rt/spec.md`.

## What already overlaps

- `f_vf_emulsion.md` and `f_vf_ch.md` already describe buoyancy as a force proportional to the
  carried material. `f_vf_ch` is built without it.
- Modules: `f_vf_fluid`, `f_vf_advect`, `f_vf_ch` (see `module-inventory.md`). No buoyancy loop in them.
- jit.fx: a keyword search of `jit_fx.md` and `jit_fx_vs_ideas.md` found no fluid or buoyancy solver.
  The survey's Vsynth check (2026-11-27) found no field-dynamics generator.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Which look is wanted: cells, fingers, rolls or marbling?
- Does the patch test give curling caps?
- Rayleigh–Bénard, Kelvin–Helmholtz and marbling are still from memory: look up before specifying.
- Keep as one idea or split marbling out? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
- Rayleigh–Taylor instability (Wikipedia contributors), https://en.wikipedia.org/wiki/Rayleigh%E2%80%93Taylor_instability, read 2026-12-20 (a subagent's summary reached Claude, not the page). License: not checked. Took: idea, formula.
- Boussinesq approximation; mirroring a periodic domain to make walls; Jaffer's mathematical marbling: from model memory, not checked.
