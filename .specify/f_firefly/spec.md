# Spec: f_firefly (eight clocks that nudge each other into shifting groups)

_Created: 2026-12-22 (Claude, on Matt's "Write the spec"). **Status: all questions answered by Matt (D1 to D6). Plan and tasks written the same day (Claude's, not reviewed). The two offline tests that come first (`nudge`, the silence guard) passed the same day. Nothing built or run in Max; Matt has judged offline clips only.**_
_Idea note: `ideas/firefly_clocks.md` (tests and numbers, not all repeated here). Form of a control module: `docs/f-reference/f_lfo.md`._

Eight clocks each fill up and fire a trigger. Every firing pulls the two neighboring clocks closer to firing and pushes the
five farther ones back. The result is a rhythm of small groups that form, trade members and never settle.

## Seen so far (offline, NumPy, 60 ticks a second; clips with sound in `scratch/experiments/look/`, local)

- **Matt, 2026-12-22:** "yes it's useful" (`firefly_clocks.mp4`, pull only); "Shifting groups" (`firefly_nearfar.mp4`, asked whether pull and push sounds like shifting groups or loose timing).
- **Pull and push** (Balance 1) gives groups over 75 to 80% of the Coupling dial at every Spread tested, and never locks. The average speed stays within 6% of normal at Coupling 0.3.
- **Pull alone** (Balance 0) gives groups over 20 to 60% of it, then locks, except when speeds differ most.
- **Everyone pulling everyone** is a cliff: 4 to 15% between random and locked. Left out here.
- **Lock and release are fast** with pull only: usually under a second to lock (2.0 s at worst, except at the widest Spread, which does not fully lock), under 2 s to come apart.
- **Too much push silences clocks:** at Spread 1 one stopped for good at Balance 1.25 and Coupling 0.26 or more.
- **Not tested:** other clock counts, Rates other than about 1 a second, tick rates other than 60 with pull and push.

## Offline tests of the nudge and the guard (2026-12-22)

_Claude, NumPy: `spike/nudge_guard.py`; clip with drums `scratch/experiments/look/firefly_beat.mp4` (99 s, labeled, local). **Matt, 2026-12-22, asked whether the clocks start playing with the drum at 0.1: "Yes, with the drum".** The riff at 0.2 and 0.5, and the strong nudge every fourth beat, were asked and not answered. Limits written before the first run. Coupling 0.3, Balance 1, Spread 0.5 unless said._

**Guard: passes.** Each clock tallies how far it has been pushed back since it last fired; pushes past a budget are ignored. With a budget of 2 of its own periods, silence can never exceed 3, by construction.

| | No guard | Budget 2 |
|---|---|---|
| Longest silence, in own periods, over the dials (limit 4) | a clock stops for good | 2.8 |
| Dial share with groups, Balance 1, Spread 0.2 / 0.5 / 1 (limit 40%) | 80 / 80 / 75% | 80 / 80 / 75% |
| Neighbors together at the defaults (limit: within 5 points) | 56% | 56% |

**Nudge: passes at 0.1.** Beats at 0.8, 1 and 1.25 times the clocks' rate:

| Nudge | Firings on the beat, against chance (limit 3 times) | All eight together (limit 20%) | Neighbors against far clocks (limit 2 times) | Shortest gap (limit 0.3) |
|---|---|---|---|---|
| 0 | 0.9 to 1.1 | 0% | 8 | 0.54 |
| 0.05 | **2.3 to 3.2** | 1% | 5 to 7 | 0.38 |
| **0.1** | 4.0 to 4.5 | 4 to 9% | 2.8 to 3.3 | 0.33 |
| 0.2 | 5.0 to 5.9 | 14 to **28%** | **1.8** to 2.1 | **0.21** |
| 0.5 | 6.6 to 7.0 | **53 to 81%** | **1.1 to 1.4** | **0.12** |

- Bold misses. After the beat stops, firings are back near chance (0.9 to 1.3 times, from 5 s on, at 0.1).
- At half and twice the rate, 0.1 also follows (4.2 and 3.1 times chance); at twice, the shortest gap is 0.29.
- **Strength is the control:** 0.1 leans toward the beat, 0.5 marches. In the clip, 0.2 and 0.5 settle into a repeating figure with a few clocks landing just ahead of the beat (Claude, stills; one start only).
- Not tested: an uneven or human beat, other Rates, nudging with Balance 0. A nudge of 0.5 on every fourth beat is in the clip but was not measured.

## Overlap check

- `f_lfo`: one oscillator, no triggers. Same form: a script ticked once per drawn frame, no audio engine.
- `ideas/dspless_control_modules.md`, trigger generators (chance, Euclidean, Poisson): not built, and in none do the triggers affect each other.
- `f_wc`: the same two forces, as a picture of average activity; no single firings (raised by Matt; see the idea note). `f_cgl`, `f_fn` and `f_pendulum_field` are pictures too.
- `f_singularities` sends bangs, but from a picture's defects.
- Vsynth has no clock or trigger generator (its inventory, "Control signals in Vsynth"). jit.fx: nothing found.

**What can take the triggers today** (per the docs, not tried): `vs_s&h`, `vs_envelope`, `f_vf_stamp` (`stamp`), `f_wave_field` (`strike`), `f_util_vary` (`roll`). Planned: `f_branch` (`cut`).

## User stories

### 1. A rhythm of shifting groups (P1)
**Why**: this is what Matt heard and called useful.
**Verify**: test: the grouped measure of `ideas/firefly_nearfar_spike.py`, run on the module's own script (neighbors together at least 35% of the time, all eight in under 5% of rounds, links changing at least once per 10 s); manual: Matt patches eight sounds or pictures
- **Given** the defaults, **then** triggers come in small groups whose members change, starting within two seconds of loading.
- **Given** it runs for ten minutes, **then** it neither locks nor falls silent.
- **Given** a clock fires, **then** its own trigger goes out once, on that frame.

### 2. Play it between loose, grouped and locked (P1)
**Why**: the change between them is the instrument.
**Verify**: test: togetherness at the corners of Coupling and Balance matches the mirror; manual: Matt sweeps both dials
- **Given** Coupling 0, **then** the clocks run on their own.
- **Given** Balance 0 and Coupling 0.3 at Spread 0.5 or less, **then** all eight lock.
- **Given** Balance goes from 0 to 1, **then** the lock breaks into groups within two seconds (measured 2026-12-23: 1.4 s at worst).
- **Given** any dial moves, **then** no clock jumps or restarts.

### 3. Throw it off (P2)
**Verify**: test: `scatter` leaves the clocks evenly spread at random; manual: Matt hits it on a beat
- **Given** `scatter`, **then** every clock moves to a random place in its cycle and the groups form again.
- **Given** `nudge` on a beat, **then** every clock is pulled closer to firing and the groups lean toward the beat (D5). `nudge` alone uses 0.1; `nudge 0.5` sets the strength.

### 4. Drive pictures without triggers (P2)
**Verify**: test: texture values equal the clocks' own; manual: Matt patches it into a module that reads a texture
- **Given** the texture outlet, **then** each of its eight pixels holds how full one clock is, and a flash that fades after it fires.

## Requirements

- **FR-001** Inlet 0: control messages and the frame tick. No other inlet.
- **FR-002** Outlets (D3): 0 an N x 1 float32 texture, N the Clocks menu (R fill 0 to 1, G flash 1 fading to 0, B 0, A 1); 1 to 8 a bang for each of clocks 1 to 8; 9 how many clocks fired on this frame, sent only when at least one did; 10 the number, 1 to N, of every clock that fired. With N above 8 the far pull is shared by N - 3 clocks, and each count has its own fixed speed order. Clocks added while running start at random places; the others keep theirs. The panel stories below are written for eight.
- **FR-003** On each frame the count goes out first, then the bangs, then the texture, so a patch can use the group size to decide what a bang does.
- **FR-004** Clocks sit in a ring: 0 and 7 are neighbors.
- **FR-005** A firing can set off its neighbors in the same frame. A clock fires at most once per frame.
- **FR-006** Controls (first proposal; roles by the panel rules at plan time):

| Control | Range | Default | What it does |
|---|---|---|---|
| Rate | 0.05 to 4 Hz | 1 | Average speed of a clock |
| Spread | 0 to 1 | 0.5 | How different the speeds are: at 0.5 the fastest runs about 1.6 times the slowest, at 1 about 2.7 |
| Coupling | 0 to 0.38 | 0.3 | How hard a firing pulls the neighbors |
| Balance | 0 to 1.25 | 1 | How hard it pushes the rest, as a share of the pull |
| Scatter | button | | Story 3 |

- **FR-007** The panel shows the ring: eight dots that flash, so groups can be seen as well as heard.
- **FR-008** Speeds depend on elapsed time, not frame count, with a stall counted as at most 250 ms, as in `f_lfo`. After a stall there is no burst of triggers.
- **FR-009** Which clock is fast and which is slow is fixed, so a saved preset has the same character each time. Starting positions are random.
- **FR-010** **Guard:** no clock stays silent for more than 4 of its own periods, at any setting. Method tested offline: a budget of 2 periods of push-back per cycle.
- **FR-011** Bypass holds everything and sends no triggers, as `f_lfo` does; on release it carries on.
- **FR-012** Two instances in one patch do not affect each other.
- **NF-001** The script takes at most 0.2 ms per frame. Eight clocks are very little work; not measured.
- **NF-002** No audio engine needed. A trigger lands on a drawn frame, so it can be up to 17 ms late at 60 fps. The doc says so.

## Success criteria

1. The Max script gives the same firings as the mirror from the same start and settings.
2. Stories 1 and 2 pass at the shipped defaults.
3. Matt uses it to trigger something in a real patch and wants to keep it.

## Edge cases

- **High Rate:** at 4 Hz a clock has 15 frames per cycle, so groups are coarser. Tested 2026-12-23: groups hold.
- **Low frame rate:** checked at 30 ticks only for the version where everyone pulls everyone.
- **Spread 0:** equal speeds, so pull alone locks and stays. Pull and push at Spread 0 groups (2026-12-23); at .02 and .1 the groups hold but seldom trade members.
- **Double firing:** the shortest gap seen at Balance 1 was 0.33 of a period, and 0.28 at Balance 1.25.
- **Rate at 0 or rendering stopped:** use bypass; nothing is sent.

## Out of scope for v1

A choice of network, drawing the links by hand, other clock counts, BPM and note values, notes or MIDI, audio-rate timing, a
picture made of clocks, chance or Euclidean triggers.

## Decided

Matt, 2026-12-22, on Claude's six proposals: "Agree with all six".

- **D1** The name is `f_firefly`, panel name Firefly.
- **D2** Eight clocks by default; a Clocks menu gives 8, 12 or 16 (Matt, 2026-12-27; was eight, fixed). 24 and 32 were left out: offline, groups settle at those counts whatever Balance and Coupling do (Claude, 2026-12-27: 0.3 to 1.0 group changes per clock per 10 s, against 1.4 at eight).
- **D3** Eleven outlets: the texture, a bang for each of clocks 1 to 8, the group size, and the number of each clock that fired (the last added 2026-12-27, Matt).
- **D4** Balance reaches 0, so the clocks can lock.
- **D5** An outside beat can nudge the clocks (`nudge`), if the offline test works. That test comes before the plan.
- **D6** No everyone-hears-everyone wiring.

## Sources

- Idea note: `ideas/firefly_clocks.md`, with its Sources. Tests: `ideas/firefly_clocks_spike.py`, `ideas/firefly_nearfar_spike.py`. Ours.
- `docs/f-reference/f_lfo.md`, `ideas/dspless_control_modules.md`, `docs/f-reference/module-inventory.md` and `docs/vsynth-reference/module-inventory.md` (search), the vsynth-bpatcher skill's `references/signal-model.md`, read 2026-12-22. Took: conventions, overlap, trigger consumers.
- Synchronization of Pulse-Coupled Biological Oscillators (Renato E. Mirollo, Steven H. Strogatz, SIAM J. Appl. Math. 50, 1990), https://www.iasi.cnr.it/~vbonifaci/semcn/Mirollo1990.pdf, read in part 2026-12-23. License: SIAM copyright. Took: formula. Our curve is their equation 2.15, and the pull (add a fixed amount, or fire if that reaches the top) is their rule. They prove all-to-all pull ends locked; near pull with far push is ours. **To be credited in the module's docs.**
- Pulse-coupled relaxation oscillators (Samuele Bottani, 1995), https://arxiv.org/abs/cond-mat/9503079, read 2026-12-23 (subagent). License: arXiv's assumed license. Took: nothing.
- Near pull and far push: idea from `f_wc` (a GPLv3 port of Michael Rule's page). No code or constants.
