---
theme: simulation
status: concept
checked: 2026-12-15
summary: Snowflakes (Reiter model), diffusion-limited aggregation, viscous fingering, lightning-style breakdown. DLA needs scatter, which the survey calls awkward; the Reiter model is a cellular automaton. Frost has its own note.
axes: emergent, matter, field
needs: P-pattern-gen
---

# Dendrites and fractal growth

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Growth and aggregation) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: Snowflakes (the Reiter model is a cellular automaton), diffusion-limited aggregation, viscous fingering, dielectric breakdown (lightning), frost.

The survey's practical filter calls this kind awkward for the GPU-pix chain (scatter or agents).

## A route: branches seeking light (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

Scatter target points where a picture is bright. Each frame the nearest branch tips take a step toward their targets, and a target is removed once reached. The result is a branching network that fills the bright areas and avoids the dark. It avoids the scatter problem this note names, because the branches are a list in `v8` and not a crowd of particles.

Drawing uses the shared renderer described in `beyond_pix.md`. Leaf veins, listed in `morphogenesis_growth.md`, come from the same method.

**First question:** what happens when the picture moves: do old branches die back?

## What already overlaps

Not checked individually against jit.fx; the survey's jit.fx check found no pattern-forming solver there. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `frost.md`, `f_ca.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
- space colonization growth: from model memory, not checked.
