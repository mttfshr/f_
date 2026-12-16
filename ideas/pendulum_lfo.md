---
theme: simulation
status: concept
checked: 2026-12-15
summary: An f_lfo-style 1x1 control source whose 0 to 1 value comes from a double pendulum, so the modulation is deterministic but never repeats. Two copies started a hair apart diverge. Concept.
axes: emergent, signal-control
---

# Pendulum LFO

_History: 2026-12-15, Claude with Matt in chat. Split out of `gap_area_module_ideas.md` the same day so each idea shows on the idea map (Matt). Written offline from model memory; nothing was built, run or seen in Max. The grade below is inferred from module descriptions, not tried._

_Spec drafted 2026-12-15 (Claude, offline): `.specify/stable/f_pendulum_lfo/spec.md`; status stays concept until Matt answers its Open questions._

## Gist

A double pendulum integrated each frame on the CPU (fixed step, a few substeps, as `f_lfo` does with `js`); the 0 to 1 value comes from a wrapped angle (sin or cos of an angle) or the angular velocity. Outlets as `f_lfo`: a 1x1 float32 texture and a float. RGBA could carry several correlated channels (both angles, both velocities) as separate modulation sources. Two instances started a hair apart track each other, then diverge (the Twin run idea as a stereo pair). Matt, 2026-12-15, after a video on double-pendulum chaos.

**Gap cell (axis space):** a control source with deterministic chaos. See `axis_placements.md`.

**Chain test: new (inferred).** Why a chain does not do it: `f_lfo`'s random shapes (Wobble, Drunk) are seeded from the clock and never repeat; a pendulum is reproducible from its start angles and `reset`. `f_lfo` has one value on three equal channels, not several correlated sources. Open: a `waveform` choice in `f_lfo`, or its own module (the multi-channel output argues for its own).

## What already overlaps

See the chain-test line above, and the "What already overlaps" section of `gap_area_module_ideas.md` for what was checked in `jit_fx.md`, `jit_fx_vs_ideas.md` and `module-inventory.md`. Related notes: `f_lfo.md`, `twin_run.md`, `pendulum_field.md`.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)
- Is a chain really not enough? The grade is inferred, not tried in Max.

## Sources

- Matt, chat 2026-12-15: the spitball rounds and the chain-test bias. Origin of the idea list: `gap_area_module_ideas.md`.
- Model memory, not checked: the physical or mathematical mechanism named above, described in this note's own words from recollection.
