---
theme: utilities
status: concept
checked: 2026-12-21
summary: A handful of clocks that nudge each other when they fire, drifting in and out of sync. A trigger source with a regime dial. Concept.
axes: emergent, signal-control
---

# Firefly clocks

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

Each clock fills up and fires a bang. Each firing pushes the others a little closer to firing. With weak coupling you hear and see independent pulses; turn it up and they fall into step. The useful part is the edge between the two.

## How it might work (inferred)

- Message-rate `v8` or `js` with a `tick` on `r draw`, as `f_lfo` does, with no DSP.
- Dials: rate, spread of rates, coupling. Outlets: a bang per clock, and a 1xN texture of phases.
- Events land on draw ticks, so they can be up to a frame late.

## What already overlaps

- `dspless_control_modules.md` item 3 lists trigger generators (probability, Euclidean, Poisson). None has clocks that influence each other.
- `f_lfo` has no trigger outlets. `f_pendulum_field` has `coupling` and `sync` per texel, as a picture.
- jit.fx: nothing found.

## Gates touched

None directly. `G-menu` applies to any built module.

## Open questions

- How many clocks: 4, 8, or a list?
- Can the coupling be a small network, so groups form?
- A module, or a mode of a general trigger generator?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `v8`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- pulse-coupled oscillators: from model memory, not checked.
