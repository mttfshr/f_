---
theme: utilities
status: research
checked: 2026-12-22
summary: A handful of clocks that nudge each other when they fire, drifting in and out of sync. A trigger source with a regime dial. Offline 2026-12-22: the edge is wide only when each clock hears just its neighbors. Nothing in Max.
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

## Offline test (Claude, NumPy, 2026-12-22; nothing in Max)

`ideas/firefly_clocks_spike.py`; clip with sound `scratch/experiments/look/firefly_clocks.mp4` (97 s, labeled, local). Matt has not judged it. Eight clocks at about one firing a second, worked at 60 ticks a second. Coupling is the total push a firing gives, 0 to 0.5. Spread 0.2, 0.5 and 1 make the fastest clock about 1.2, 1.6 and 2.7 times the slowest. Limits were written before the first run; six seeds.

| | Everyone hears everyone (spread 0.2 / 0.5 / 1) | Each hears two neighbors (0.2 / 0.5 / 1) |
|---|---|---|
| Share of the dial between random and locked (limit 25%) | **4 / 4 / 15%** | **15** / 42 / 73% |
| Partner changes per 10 s in that range (limit 1) | **0.5** / 2.0 / 0.7 to 5.9 | **0.2 to 0.3** / 0.5 to 1.5 / 1.6 to 4.8 |
| Locks after Coupling jumps to 0.5, median and worst (limit 4 s) | 0.0, 0.8 s at most | 0.0, 0.5 s / 0.3, 2.0 s / **does not fully lock** |
| Comes apart at 0, worst (limit 10 s) | 1.8 s | 1.8 s |

Bold misses.

- **The answer to the network question is yes, and it matters most.** With everyone connected the clocks snap from scattered to locked. In a ring, neighbors form small groups that trade members, which is the edge the idea is about. It needs clocks of clearly different speeds: Spread 0.5 or more.
- **Draw ticks are good enough** for the regime: togetherness is the same within 0.02 at 30, 60, 120 and 1000 ticks a second (everyone connected, spread 0.2; the ring was not checked). Each firing still lands on a tick, up to 17 ms late.
- **Keep Coupling under 0.4.** From 0.4 a clock can fire twice within 0.3 of its own period.
- **Negative Coupling** makes the clocks avoid each other and slows them, to about 0.6 of their rate at -0.4.
- Positive Coupling speeds them up: locked clocks run at the fastest one's rate.
- **Correction during the test:** lock time was first read from togetherness, which dips between firings even when locked, and gave about 20 s. It is now read from the firings.
- Not tested: 4 or 16 clocks, other networks, an outside pulse as one of the clocks.

## What already overlaps

- `dspless_control_modules.md` item 3 lists trigger generators (probability, Euclidean, Poisson). None has clocks that influence each other.
- `f_lfo` has no trigger outlets. `f_pendulum_field` has `coupling` and `sync` per texel, as a picture.
- jit.fx: nothing found.

## Gates touched

None directly. `G-menu` applies to any built module.

## Open questions

- How many clocks: 4, 8, or a list? (8 tested.)
- Ring or everyone: a switch, or ring only? (Groups form in the ring; see the test.)
- A module, or a mode of a general trigger generator?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `v8`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- pulse-coupled oscillators: from model memory, not checked.
