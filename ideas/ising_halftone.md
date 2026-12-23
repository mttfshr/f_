---
theme: simulation
status: concept
checked: 2026-12-22
summary: The image is the external field of a spin model, with temperature as the regime dial. Mostly covered: f_ca has an Ising rule whose texture inlet sets the field. Open: whether a picture-first version adds anything.
axes: derived, emergent, medium, field
---

# Ising halftone

_**Mostly covered by `f_ca`** (built 2026-12-17, after this note): its Ising rule adds `2 x luma - 1` of the texture inlet to the field, with a temperature dial (`docs/f-reference/f_ca.md`). The chain test below, "new", is out of date (2026-12-22, Claude, from the docs)._

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

The image is the external field of a spin model; a temperature dial runs from noise through critical domains at every scale to a frozen binary.

**Gap cell (axis space):** regime dial in a processor. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: No module runs a spin model against an image. `ideas/f_ca.md` lists Ising as a rule, not as an image-driven processor; `jit.fx.conway` is binary Life only.

## As a mode of `f_halftone`? (Matt's question, 2026-12-15; Claude's answer, from `docs/f-reference/f_halftone.md`, not tried)

Not cleanly. `f_halftone` is stateless and per pixel (one pix stage, no memory, no neighbor reads), and its marks come from a fixed screen at a set angle per plate. An Ising mode needs a spin state that persists, neighbor reads and a stochastic update, which would make the module temporal and change its contract bench and bypass behavior, for one of its modes. Two cleaner routes: (a) a separate generator-or-processor module (the image is the field, the output is the binary spin pattern) whose output can go through `f_halftone` or `f_vf_erode` like any picture; (b) later, a "Spin" screen type in `f_halftone` that reads a threshold texture from an inlet (it already reads a blue-noise threshold texture for its Blue mode), fed by the separate module. Recommendation: (a) first. The name "halftone" in this note describes the look, not a requirement to live in that module.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_ca.md`, `f_halftone.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
