---
theme: simulation
status: concept
checked: 2026-12-15
summary: Chua's double scroll, Lorenz and Duffing as modulation sources, a bridge between analog video synthesis and dynamical systems. Not a field; the ceyron notes called Lorenz a stretch. Sibling of the pendulum LFO.
axes: emergent, signal-control
---

# Chaotic circuits as modulation sources

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Nearer the analog end) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: Chua's double scroll, Lorenz, Duffing. Analog circuits that are chaotic: a bridge between the two ends. The ceyron notes called Lorenz a stretch because it is not a field.

Fit with the GPU-pix chain was not assessed in the survey.

## What already overlaps

Not checked individually against jit.fx; the survey's jit.fx check found no pattern-forming solver there. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `pendulum_lfo.md`, `f_lfo.md`, `ceyron_simulation_scripts_notes.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
