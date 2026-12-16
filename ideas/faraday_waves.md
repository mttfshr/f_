---
theme: simulation
status: concept
checked: 2026-12-15
summary: Standing-wave patterns (squares, hexagons, quasi-crystals) from a surface driven at audio rate; a bridge between f_chladni and the audio side. One of Matt's three first picks in the survey.
axes: emergent, matter, field
needs: P-pattern-gen
---

# Faraday waves

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Waves and interference) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: A vibrating surface forms squares, hexagons and sometimes quasi-crystalline standing patterns, driven at audio rate. Ties `f_chladni` to the audio side. (Overlap: `f_chladni` is a fixed modal figure; `f_wave_field` is linear and force-driven.)

Fit with the GPU-pix chain was not assessed in the survey.

## What already overlaps

The survey's jit.fx check (2026-11-27, offline) found nothing in jit.fx for this kind of phenomenon. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `f_wave_field.md`, `f_cymascope.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
