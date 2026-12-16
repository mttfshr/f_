---
theme: simulation
status: concept
checked: 2026-12-15
summary: Wavepacket spreading and quantum-billiard scars, reusing the spectral solver machinery of the existing PDE modules. Concept, from memory.
axes: emergent, matter, field
needs: P-pattern-gen
---

# Quantum wavepackets and billiard scars

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Waves and interference) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: Would reuse the spectral solver machinery.

The survey's practical filter lists this kind as fitting the GPU-pix chain (a local stencil or a spectral step).

## What already overlaps

Not checked individually against jit.fx; the survey's jit.fx check found no pattern-forming solver there. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `propagate.md`, `f_wave_field.md`, `f_ks.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
