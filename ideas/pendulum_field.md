---
theme: simulation
status: concept
checked: 2026-12-15
summary: A double pendulum in every pixel (angles and velocities in one RGBA ping-pong); neighbors start together and drift apart. With a coupling dial it is a lattice of chaotic oscillators. Fills the self-sustaining by pointwise cell.
axes: emergent, matter, field
needs: P-pattern-gen
---

# Pendulum field

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. Matt chose it for development the same day; draft spec `.specify/stable/f_pendulum_field/spec.md`. The grade below is inferred from module descriptions, not tried._

## Gist

Each pixel holds a double pendulum (θ1, θ2, ω1, ω2 in one RGBA float32 ping-pong, the pattern `f_particles` uses for position and velocity). Initial angles vary across the image, so neighbors start in phase and drift apart; the distance over which they stay coherent shrinks with time (the Lyapunov exponent made visible). Display options: angle to hue, time to first flip (the known flip-time map of regular islands and chaotic regions, from memory), a trail layer. A **coupling** dial (springs between neighbors) makes a lattice of coupled chaotic oscillators: independent at 0, synchronized when strong, with room for chimera-like states between; `phenomena_survey.md` says no module covers coupled map lattices. The field could also feed a mod inlet, so every pixel is a different chaotic LFO. Matt, 2026-12-15.

**Gap cell (axis space):** self-sustaining by pointwise; a spatially varying modulation source. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: A pointwise ODE with state; no module holds per-pixel chaotic state. Cost per substep is expected to be low (no neighbor reads) but is not measured (inferred). Cautions: chaos amplifies float32 rounding, so a GPU run will not match a CPU run exactly (fine artistically, awkward for tests), and the integrator must conserve energy well enough that drift does not change the look.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `pendulum_lfo.md`, `twin_run.md`, `f_particles.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
