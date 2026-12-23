---
theme: simulation
status: concept
checked: 2026-12-22
summary: Dendritic frost growth on glass, with a luminance-derived temperature map steering nucleation. Offline 2026-12-22: slowing the picture first lets the ferns survive busy motion. Spec drafted. Not built.
axes: emergent, medium, field
needs: P-pattern-gen
---

# Frost

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

## Gist

Dendritic growth on glass, seen through; a luminance-derived temperature map steers nucleation.

**Gap cell (axis space):** emergent at the medium stage. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: Growth fronts need their own state. `ideas/f_ca.md` has a river and growth rule in its menu: nearest note.

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_ca.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/picture_materials_spike.py`, 320 x 180, one made-up clip (no real video); limits written before the first run. Clip, picture left and result right: `scratch/experiments/picture_materials/frost.mp4` (local, gitignored). Equations from model memory. Nothing in Max; Matt has not judged the look._ `frost2.mp4` is the retry.

- **Looks like frost, and is not a filter** (8 to 10% explained): six-armed ferns grow in the dark, a moving light melts a path, and ice grows back over several seconds.
- **Fails the contrast limit both times** (0.00, then 0.12, limit 0.25): panning gravel melts everything. Melting where the picture is lighter than its surroundings, instead of above a fixed level, helped only a little. Growth is slower than the motion.
- **Method:** Reiter's snowflake automaton (from memory) plus melting and rare new seeds, on a hex grid, two steps per frame. Neighbor reads only, so it suits a pix.
- **Next question:** drive it with something slow (a blurred or lagged picture, or a mask) instead of the raw picture.

## Second offline test (2026-12-22)

_Claude, offline NumPy, 2026-12-22: `ideas/picture_materials_followup.py`; limits written before the first run. Method from model memory. Nothing in Max; Matt has not judged the look._ Spec: `.specify/f_frost/spec.md`.

- **Slowing or blurring the drive picture fixes the wipe-out:** lowest contrast over median 0.40 to 0.56 (limit 0.25), against 0.07 raw.
- **A still picture freezes over** (95% ice). Ice that ages keeps moving but turns into a maze. Two slow warm spots keep it regrowing for five minutes.
- **Ferns fill in to white within about a minute** unless the constant gain on icy cells is off; then gaps hold at about 49%.

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
