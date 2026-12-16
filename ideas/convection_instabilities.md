---
theme: simulation
status: concept
checked: 2026-12-15
summary: Rayleigh-Benard cells, Rayleigh-Taylor and Kelvin-Helmholtz instabilities, marbling and ink in water. Mostly advection, so the fluid modules may already cover part. Concept.
axes: emergent, matter, field
needs: P-pattern-gen
---

# Convection and interfacial instabilities

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Fluids and thin layers) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: Rayleigh–Bénard cells, Rayleigh–Taylor, Kelvin–Helmholtz; marbling and ink in water (mostly advection).

Fit with the GPU-pix chain was not assessed in the survey.

## What already overlaps

Not checked individually against jit.fx; the survey's jit.fx check found no pattern-forming solver there. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `f_vf_fluid.md`, `f_vf_advect.md`, `f_vf_ch.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
