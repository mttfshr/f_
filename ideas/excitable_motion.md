---
theme: simulation
status: built
checked: 2026-12-22
summary: Moving things in a picture trigger waves that annihilate and leave refractory tails. Built as f_fn (Stimulus: Difference) and looked at live by Matt.
axes: emergent, matter, field
---

# Excitable media, motion-driven

_**Built as `f_fn`** (named `f_excitable` until 2026-12-18): `docs/f-reference/f_fn.md`, seen live by Matt 2026-12-18, `.specify/stable/f_fn/`. "Not built" below is out of date (corrected 2026-12-22, Claude)._

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried. 2026-12-17: the NumPy spike in `ideas/f_excitable_spike.md` tried a synthetic moving disc as the stimulus (rings when slower than the front, a V-shaped wake when faster); plain frame difference was enough there; real video not tried._

## Gist

`f_excitable`'s FitzHugh-Nagumo or Barkley kinetics with motion energy (from `f_vf_lk` or a frame difference) as the stimulus: moving things trigger waves that annihilate and leave refractory tails.

**Gap cell (axis space):** motion as a driver; emergent. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: The kinetics are new; `f_wave_field` takes a force texture but has no threshold and no refractory period. Existing note: `ideas/f_excitable.md`, which this gives a distinct reason to exist.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_excitable.md`, `f_rd_stepper_spike.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
