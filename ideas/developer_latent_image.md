---
theme: simulation
status: concept
checked: 2026-12-15
summary: A picture sets an initial concentration that develops with its own kinetics: solarization, the Eberhard effect, and with a precipitation term Liesegang banding. Needs the Gray-Scott stepper. Concept.
axes: derived, emergent, medium, field
needs: P-pattern-gen
---

# Developer

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

The picture sets an initial concentration that develops with its own kinetics (solarization, the Eberhard effect); a diffusion versus precipitation dial gives Liesegang banding (`phenomena_survey.md`, chemical banding). Needs the Gray-Scott stepper.

**Gap cell (axis space):** emergent at the medium stage, derived and self-sustaining. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: `f_gs` has a map inlet (feed and kill) but no image-as-initial-condition mode and no precipitation term.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_gs.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
