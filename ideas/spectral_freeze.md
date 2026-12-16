---
theme: simulation
status: concept
checked: 2026-12-15
summary: Hold a moment's magnitude spectrum while the phase advances or smears, so the image freezes into its own texture and drifts. State in the DFT domain, which no module has.
axes: derived, signal-time, field
---

# Spectral freeze

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

Hold a moment's magnitude spectrum while the phase advances or smears; the image freezes into its own texture and drifts.

**Gap cell (axis space):** frame memory in the spectral domain. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: State lives in the DFT domain, which no module has. `f_dynamics` holds per-pixel state in the spatial domain only. Related drafts under `G-cross-synth` (`f_freqshift`, `f_vocoder`).

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `cross_synthesis.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
