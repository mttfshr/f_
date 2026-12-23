---
theme: simulation
status: concept
checked: 2026-12-22
summary: Agent systems beyond Physarum: boids, ant trails. Offline 2026-12-22: boids through blurred shared fields do not flock; they form one ball or an even fog. A pairwise list would be needed.
axes: emergent, matter, object
---

# Agent systems (boids, ant trails)

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Biology and morphogenesis) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: Physarum, boids, ant trails. The scatter problem above.

The survey's practical filter calls this kind awkward for the GPU-pix chain (scatter or agents).

## What already overlaps

Not checked individually against jit.fx; the survey's jit.fx check found no pattern-forming solver there. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `physarum.md`, `f_particles.md`, `point_readers_downstream.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Offline test: flocking without neighbor search (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/point_field_spike.py`; limits written before the first run. Nothing in Max._ 6,000 agents steer by three blurred maps of themselves (density wide, density narrow, average velocity), 10,000 steps, one seed.

- **It does not make flocks.** With all three pulls equal, 90% of the agents end in the densest 1% of the frame (limit under 25%). More separation only makes the ball bigger (1.5x: 67%, 2x: 51%, 3x: 26%), and at 4x it dissolves into an even fog (6%, passes the limit but has no groups).
- **Heading does work:** agents agree on a direction (0.80 to 0.99 of full agreement).
- **Reading (inferred):** cohesion through a shared map has no upper size, so groups merge into one. A cap on density, or real neighbors in a list, might fix it; neither was tried.

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
