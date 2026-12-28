---
theme: utilities
status: research
checked: 2026-12-22
summary: A handful of clocks that nudge each other when they fire, drifting in and out of sync. A trigger source with a regime dial. Offline 2026-12-22: when neighbors pull and farther clocks push, groups form over most of the dial and never lock. Matt: useful, hears shifting groups. Spec drafted: .specify/stable/f_firefly/. Nothing in Max.
axes: emergent, signal-control
---

# Firefly clocks

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

Spec: `.specify/stable/f_firefly/spec.md` (2026-12-22, decided by Matt; also holds the outside-beat and silence-guard tests).

## Gist

Each clock fills up and fires a bang. Each firing pushes the others a little closer to firing. With weak coupling you hear and see independent pulses; turn it up and they fall into step. The useful part is the edge between the two.

## How it might work (inferred)

- Message-rate `v8` or `js` with a `tick` on `r draw`, as `f_lfo` does, with no DSP.
- Dials: rate, spread of rates, coupling. Outlets: a bang per clock, and a 1xN texture of phases.
- Events land on draw ticks, so they can be up to a frame late.

## Offline test (Claude, NumPy, 2026-12-22; nothing in Max)

`ideas/firefly_clocks_spike.py`; clip with sound `scratch/experiments/look/firefly_clocks.mp4` (97 s, labeled, local). **Matt, 2026-12-22, on the clip: "yes it's useful"** (the separate questions, ring against everyone and the playing moves, were not answered one by one). Eight clocks at about one firing a second, worked at 60 ticks a second. Coupling is the total push a firing gives, 0 to 0.5. Spread 0.2, 0.5 and 1 make the fastest clock about 1.2, 1.6 and 2.7 times the slowest. Limits were written before the first run; six seeds.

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

## Relation to `f_wc` (raised by Matt, 2026-12-22)

_Claude's reading of `docs/f-reference/f_wc.md` and `codebox_nl.gen`; nothing run. The link between the two models is from model memory, not checked._

- **Same subject, two scales.** The clocks are close to a simple model of single nerve cells: fill, fire, nudge the others. `f_wc` (Wilson-Cowan) models how active whole patches of such cells are. It keeps the average and drops who fired when, which is exactly what the clocks add.
- **Same two forces.** `f_wc` has exciting and calming cells; here they are positive and negative Coupling. `f_wc` runs both at once, with calming reaching farther (blur widths 2 and 1). The clocks have used one at a time.
- **Same lesson about reach.** Both couple mainly to what is near, and that is where the clocks' groups came from.
- **Difference:** each clock has its own rhythm. `f_wc` needs an outside pulse to stay alive.
- **Not a reason to build a field of clocks:** `f_cgl` (a field of oscillators) and `f_fn` (cells that fire past a threshold) are the nearer picture modules, and `f_pendulum_field` has `sync`.

Two things this suggests; the first was tried the same day (next section), the second not:

1. **`f_wc`'s wiring for the clocks:** near neighbors pull together while farther ones push apart. It might hold groups that never fully lock.
2. **Clocks as `f_wc`'s pulse:** eight flashing spots into its pulse inlet, so the web beats in groups. Its own pulse is slow (147 frames, about 2.5 s) and the field dies under about 100 frames, so the clocks would have to run slowly too, or be blended in with P.Mix.

## Near pull, far push (Claude, NumPy, 2026-12-22; nothing in Max)

`ideas/firefly_nearfar_spike.py`; clip with sound `scratch/experiments/look/firefly_nearfar.mp4` (92 s, labeled, local). **Matt, 2026-12-22, asked whether pull and push sounds like shifting groups or just loose timing: "Shifting groups".** Balance as a dial to play, and switching it on the beat, were asked and not answered. The two neighbors pull; the five farther clocks push. **Balance** is the total push as a share of the total pull. Coupling 0 to 0.38, six seeds, limits written before the first run. "Grouped" means neighbors land together at least 35% of the time, all eight in under 20% of rounds, and links make or break at least once per 10 s.

| At spread 0.2 / 0.5 / 1 | Pull only (Balance 0) | Pull and push (Balance 1) |
|---|---|---|
| Share of the Coupling dial that is grouped (limit 40%) | **20** / 45 / 60% | 80 / 80 / 75% |
| Neighbors together against far clocks (limit 3 times) | **2.8** / **2.9** / **2.6** | 20 / 12 / 10 |
| Most rounds with all eight together (limit 5%) | **100** / **100** / **27%** | 0 / 0 / 0% |
| Longest silence of a clock, in its own periods (limit 4) | 1.0 | 1.4 / 2.0 / **4.01** |
| Rate at Coupling 0.3 | 1.11 / 1.29 / 1.47 times | 0.94 / 0.96 / 0.99 times |

Bold misses. The one at Balance 1 is at Coupling 0.36 and up.

- **It does what was hoped:** groups form over most of the dial, keep trading members, and never lock, even when the clocks have nearly the same speed.
- **The average speed holds.** The push cancels the speeding up that pull alone causes.
- **Balance is a second playing dial:** 0 locks, 0.5 is in between (all eight together in up to 67% of rounds at spread 0.2), 1 keeps groups.
- **Too much push silences clocks.** At spread 0.5 the longest silence is 3.3 periods at Balance 1.5 and 10.6 at 2; at spread 1 a clock stops for good at 1.25 and high Coupling. A dial of 0 to 1.25 is reasonable, with a guard at wide spreads.
- **"Together" is measured differently here:** by pairs, where unrelated clocks score 11%. The earlier test counted any notes close in time, which scored about 56% with no Coupling, so its landing-together figures overstate grouping.
- One shortest gap at Balance 1.25 was 0.28 of a period (limit 0.3).
- Not tested: other clock counts, a different reach, draw rates other than 60.

## What already overlaps

- `dspless_control_modules.md` item 3 lists trigger generators (probability, Euclidean, Poisson). None has clocks that influence each other.
- `f_lfo` has no trigger outlets. `f_pendulum_field` has `coupling` and `sync` per texel, as a picture.
- jit.fx: nothing found.

## Gates touched

None directly. `G-menu` applies to any built module.

## Open questions

- How many clocks: 4, 8, or a list? (8 tested.)
- Controls: is Coupling plus Balance enough, with everyone-to-everyone left out?
- A module, or a mode of a general trigger generator? (The draft spec makes it a module.)

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `v8`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- pulse-coupled oscillators: from model memory; checked 2026-12-23 against Mirollo and Strogatz 1990 (`.specify/stable/f_firefly/spec.md`, Sources).
- `docs/f-reference/f_wc.md` and `src/f_wc/codebox_nl.gen`, read in part 2026-12-22. Took: the comparison and idea 1's wiring (idea only; `f_wc` is a GPLv3 port, so no code or constants).
