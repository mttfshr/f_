---
theme: simulation
status: concept
checked: 2026-12-22
summary: Drops nucleate, grow, coalesce and run down a pane, each refracting the scene as a small lens. Offline 2026-12-22: a list of 1,000 to 1,600 drops settles into a steady rhythm and checks contacts cheaply. Concept.
axes: emergent, camera, object
---

# Rain on glass

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

Drops nucleate, grow, coalesce and run down; each drop refracts the scene as a small lens.

**Gap cell (axis space):** emergent objects at the camera stage, with state. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: Needs object state with coalescence. `f_particles` moves a fixed crowd under a field and has no merging; `f_lens` is static.

## A route: drops as a list (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

Keep the drops as a list in `v8`: position, size, speed. Each frame they grow, and two that touch become one with their combined volume. A drop over a certain size runs, collecting others on its way. That supplies the object state with merging this note asks for.

Drawing uses the shared renderer described in `beyond_pix.md`. Draw each drop as a small height bump, take the gradient with `f_vf_fieldmap`, and let `f_vf_warp` do the refraction, so only the list is new.

**First question:** how many drops `v8` can check for contact per frame.

## Offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/moving_dots_spike.py`; limits written before the first run. Method from model memory. Nothing in Max; Matt has not judged the look._ Ten minutes at three rain rates. Still: `scratch/experiments/moving_dots/rain.png` (local).

- **It settles by itself:** 60 new drops a second gives 418 to 676 drops, 250 gives 1,028 to 1,606. Cover varies 12 to 15% around its mean (limit 20%), and 3 to 4 drops are running at any moment, so there is always something happening.
- **800 a second goes over the 2,000-drop limit** (up to 2,808).
- **The first question is answered in part:** about 94,000 contact tests a frame at 250 a second take 0.18 ms compiled. `v8` should be slower; not timed.
- **Refraction** as a height bump and its gradient reads as drops in a still. No trails, and drops are perfect circles, which looks a little like bubbles (Claude's reading).

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_lens.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
