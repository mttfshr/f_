---
theme: simulation
status: concept
checked: 2026-12-15
summary: Clifford and de Jong attractor density plots: nonrepeating shapes built by accumulation, not a field. The survey notes that f_caustic accumulates splats; whether that generalizes is unchecked.
axes: emergent, matter, object
---

# Strange-attractor density plots

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Criticality and discrete systems) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: Clifford and de Jong attractors: nonrepeating shapes by accumulation, not a field.

The survey's practical filter calls this kind awkward for the GPU-pix chain (scatter or agents).

## A route: collect it from gen~ (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

Compute the attractor in `gen~`, collect the points with `jit.catch~`, and add them into a float texture. At 48 kHz that is 800 points per frame at 60 fps for each channel (arithmetic), so the figure builds up over seconds, and a slow fade lets it follow dial moves. The generator is described in `chaotic_circuits.md`.

Adding points into a texture needs the mesh route that `f_caustic` and `f_particles` use. `vector_audio2tex` in Vsynth already collects a signal and draws it as a line, and is the quickest first look.

_Offline test 2026-12-22 (Claude): a density with a slow fade, drawn from three chaotic circuits; see `chaotic_circuits.md`. Clifford and de Jong were not tried._

## What already overlaps

Not checked individually against jit.fx; the survey's jit.fx check found no pattern-forming solver there. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `f_caustic.md`, `pendulum_lfo.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
