---
theme: simulation
status: research
checked: 2026-12-22
summary: A draining soap film you can stir, tilt, blow on and pop: thick film sinks, thin film rises, and color comes from thickness. Offline 2026-12-22: passes every limit and does what a flow plus a color map cannot; Matt likes the clip. Draft spec, plan and tasks in .specify/f_soap/ (2026-12-23); D1 to D6 decided by Matt; nothing built.
axes: emergent, medium, field
---

# Thin film

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

A draining soap film: thickness is advected, drains and evaporates; color comes from interference thickness.

**Gap cell (axis space):** emergent at the medium stage. See `axis_placements.md`.

**Chain test: partial (inferred).** What a chain covers, what is missing: `f_vf_fluid` and `f_vf_advect` move a field. Missing: the thickness-to-spectrum color map (`spectral_rainbow_colormap.md`; no jit.fx object does it) and the drain and burst dynamics.

## Offline test (2026-12-22)

_Script: `ideas/soap_film_spike.py`, by a subagent, offline. Clip: `scratch/experiments/look/soap_film.mp4` (local). Numbers below are the subagent's last run; Claude repeated them 2026-12-23, offline: all limits pass and the numbers match. **Matt, 2026-12-22, on the clip: "looks good to me -- write that spec plan and tasks".**_

- **It keeps moving by itself.** A minute after the last gesture it changes about 3 times as much as the same film without weight. A flow that only carries the thickness has nearly stopped by then (about 2% change), so beating that one says little.
- **Weight is the main gain:** thick drops sink, thin plumes rise, and tilting the frame means something. **Pop** is the strongest gesture: a black hole with a thick rim that drips, then closes, and the new gray film rises.
- **Gestures show fast** (10% / 40% different): stir .10 / .20 s, tilt .20 / .45, blow .05 / .10, pop .05 / .35 (tilt .15 / .40 and pop .05 / .40 after the fixes).
- **A picture can thin the film** where it is bright: likeness .62 to .95 on held pictures, .37 to .74 on moving video. It reads as contours; people are hard to recognize.
- Bounded for five minutes at 16 dial corners. Frame to frame 7 to 9% (limit 15). Thickness spread passes narrowly (.163 against .15).
- **How far to trust it:** six rounds of changes, limits never moved. The first full run missed three limits. Five gaps were tested 2026-12-23 (Claude): draining alone, 30 fps, tall and square frames, ten starts for the hole, a smaller color table. Two needed fixes; all pass now (`.specify/f_soap/tasks.md` T002 to T006).
- **Weak by eye (subagent):** tilt reads slowly; untouched it is busy, a little lava lamp; white light can look like a stock soap picture. One yellow lamp (black and amber) looks least so.
- **Cost:** 12 passes by count, against 8 for `f_vf_fluid`. Not measured; the main risk for a spec.
- **Try first in Max:** weight may be possible by feeding carried thickness back into `f_vf_fluid`'s force inlet. Pop would still be missing.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `spectral_rainbow_colormap.md`, `phenomena_survey.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Is a chain really not enough? Offline the existing chain nearly stops when left alone; not tried in Max.

## Sources

- Papers and pages read by the subagent on 2026-12-22, with licenses and what was taken: the header of `ideas/soap_film_spike.py`.
- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
