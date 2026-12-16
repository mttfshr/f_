---
theme: simulation
status: research
checked: 2026-12-15
summary: Agents deposit and follow their own trail, forming networks. Tried as a recipe in Max (Matt, live, 2026-12-15): f_particles Ascend, a feedback trail and a blur in a loop works roughly. Tuning and a closer look owed.
axes: emergent, matter, object
---

# Physarum

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

Agents deposit and follow their own trail, forming networks.

**Gap cell (axis space):** emergent objects. See `axis_placements.md`.

**Chain test: recipe (inferred).** Chain to try: `f_particles` in Ascend mode (it climbs a scalar's gradient), fed its own blurred density through a feedback loop. Tried 2026-12-15, see the result section below; it works roughly (Matt, live).

## Result of the recipe test (Matt, live, 2026-12-15)

Chain, built by Claude offline as `scratch/physarum_recipe.maxpat` (gitignored; the chain is recorded here): `f_particles` in Ascend mode, density outlet (1) into `vs_mixer_fdbk` input 1 (a decaying trail through its feedback control), a `vs_noise_3` into input 2 as a weak driving texture so the first frames have a gradient, the mixer output through `vs_convolve` (3x3 Gaussian, width 3) into `f_particles` inlet 1. Starting messages: `push_mode 2, speed_pct 0.3, inertia 0.7, respawn_pct 0.5, ease 0, size 1`; mixer `in1 1, in2 0.2, fdbck 0.95`.

First version (rejected by Matt before running): `f_vf_advect` as the trail with no vecfield, and no driving texture. Matt: advect needs a vecfield and particles needs a driving texture. Both were right: a uniform crowd makes a uniform trail with no gradient.

Matt's report: "yes that works roughly". That is all that was reported; what the look is, whether it sustains with the noise driver off (`in2 0`), and how it compares with Physarum networks were not recorded. Not benched. The 8-bit blur (`vs_convolve` is `@type char`) and the sharp, undiffused trail are untried variables. Grade: partial evidence for the recipe grade in `gap_area_module_ideas.md`.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_particles.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
