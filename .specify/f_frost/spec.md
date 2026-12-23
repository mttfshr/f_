# Spec: f_frost (ice that grows in a picture's dark and melts in its light; working name)

_Created: 2026-12-22 (Claude, on Matt's "write the spec for all three"). **Status: draft, with a plan and tasks written the same day (`plan.md`, `tasks.md`). Nothing built or run in Max; Matt has judged one offline clip (Playing it). D1 to D6 are Claude's proposals.**_
_Idea note: `ideas/frost.md`. Offline tests: `ideas/picture_materials_spike.py`, `ideas/picture_materials_followup.py`._

Six-armed ferns grow across the frame by drinking vapor from the air around them. Where the picture is lighter than its surroundings
the ice melts, and when the light moves on, new ferns creep in from the edges.

## Aim (Matt, 2026-12-22)

"the appeal of the frost module isn't perfect looking frost per se, it's frostlike growth that hopefully feels expressive or performable"

So looking like real window frost is not a test. Claude's reading: what counts is whether moving a control or the light visibly changes the growth, soon enough to play. Story 3 moves from P2 to P1 for that reason.

## Seen so far (Claude, offline NumPy, 320 x 180, one made-up clip)

- **Not a filter:** simple filters explain 8 to 10% (limit 80%).
- **A busy picture used to wipe it out. Slowing the picture first fixes it.** Lowest contrast against the median (limit 0.25): 0.07 raw, 0.56 with blur alone, 0.40 to 0.55 with blur and lag. The slower the picture, the more ice survives.
- **On a still picture it freezes over** and barely changes: 95% ice with Fill on, about half ice and half gaps with it off (corrected 2026-12-22).
- **Ageing the ice is a dead end:** it keeps moving, but the ferns become a fine maze.
- **Drifting warmth works better:** two slow warm spots kept it changing for five minutes at 65 to 87% ice (Fill on; 42 to 49% with it off), with ferns regrowing along each melted path.
- **Ferns filled in to solid white within about a minute.** Turning off the small constant gain that every icy cell gets keeps the arms open: gaps hold at about 49% of the cold part of the frame for five minutes, against 3 to 13% with it on. The ice is then an even gray, so brightness has to come from somewhere else (D6).

## Playing it (2026-12-22, Claude, offline, `spike/play.py`, `spike/thin_branches.py`)

One move at a time against an untouched twin. Playable, set before the run: first seen within 0.5 s and 40% different within 3 s.

| Move | First seen | Difference at 3 s | |
|---|---|---|---|
| Clear | 0.03 s | 146% | playable |
| Strike: melt a disc, seed its middle (new) | 0.03 s | 41% | playable |
| Light, Slowness 0 / 0.2 s | 0.03 / 0.07 s | 42% | playable |
| Growth 1 to 4 / to 2 / to 0 | 0.10 / 0.27 / 0.13 s | 58 / 48 / 69% | playable |
| Light, Slowness 1.1 s (planned default) | 0.37 s | just under 40% | just misses |
| Vapor top-up .02 to .002 (new) | 0.70 s | 39% | slow alone |
| Vapor to .65 / to .35 | 0.80 / 1.20 s | 49 / 31% | slow alone |
| Seeds x 20 | 2.03 s | 21% | slow alone |

- Vapor, top-up and Seeds only shape ice that has not grown yet. They show once a strike, a light or Clear opens space.
- **Vapor top-up is the strongest character control found:** from packed ferns (.02) to separate six-armed stars (.001). Five minutes unpatched: ice 42 to 49% at .02, 38 to 47% at .005, 30 to 44% at .002, 27 to 40% at .001. Half the ice is back 4.1, 7.0, 10.8 and 16.0 s after a light leaves.
- **Thinning the side branches** (limit: hatching at most two thirds of the plan's 0.294): no usable setting passes; best are top-up .005 (0.216) and that with Vapor .35 (0.205). Letting only new ice sprout stops growth; blurring side branches in the drawing makes the stripes stronger.
- **Proposed by Claude, not decided:** add a Top-up control (name open) and a Strike message with a position; default Slowness 0.2 s with Melt 0.12, instead of 1.1 s with 0.06 (below).

**Low Slowness on busy video** (same day, `spike/busy.py`; limits written first: lowest contrast at least 25% of median, never under 15% ice). Lowest ice, top-up .02 / .005; bold misses the limit:

| Video | Slowness 1.1 s, Melt .06 | 0.4 s, .06 | 0.2 s, .06 | 0 s, .06 | **0.2 s, Melt .12** |
|---|---|---|---|---|---|
| Camera clips, hard cuts | 41 / 38% | 32 / 29% | 28 / 25% | 21 / 19% | 44 / 42% |
| The same, recut every half second | 41 / 39% | 35 / 29% | 28 / 23% | 19 / 16% | 42 / 40% |
| Handheld, fast motion | 31 / 26% | 19 / **14%** | **5 / 3%** | **0 / 0%** | 32 / 26% |
| The first tests' made-up clip | 32 / 24% | 16 / **9%** | **9 / 4%** | **3 / 1%** | 31 / 23% |

- **Matt, 2026-12-22, watching `frost_busy.mp4` (offline clip, not in Max):** "Feels connected", asked about Slowness 0.2 s with Melt 0.12 on handheld video.
- Large, fast movement wipes the ice out, not cuts. Raising Melt to .12 fixes it on all four; doubling Growth instead does not (9 and 11% at top-up .005).
- Cost of Melt .12 at Slowness 0.2 s: a bright light is still first seen in 0.10 s (0.07 at .06) but opens a smaller hole (34% difference, was 42%), so it misses the 40% set for "playable". A light under half as bright: 0.37 s and 22% (was 0.17 s and 32%). At Melt .2 the dim light barely registers.
- Runs start from 15 s of grown ice; the first try measured while ice was still growing in and was thrown out.

## Overlap check

- `f_gs`, `f_ks`, `f_wc`: patterns with a set spacing. None grows arms from a point.
- `f_ca`: has growth rules, no vapor to compete for, so no ferns (per the idea note; not compared side by side).
- `ideas/dendrites_fractal_growth.md`, `ideas/bismuth.md`: ideas in the same family, not built.
- jit.fx: no pattern-forming solver found (per `ideas/phenomena_survey.md`).

## User stories

### 1. Ice grows in the dark and melts in the light (P1)
**Why**: this is the effect.
**Verify**: test: mirror, the contrast limit on the spike's clip; manual: Matt, with a slow live picture
- **Given** a light that moves slowly, **then** it melts a path and ferns grow back into it within several seconds.
- **Given** a busy moving picture, **then** ice survives: contrast stays over 25% of its median.
- **Given** a flat picture, **then** ferns cover the frame.

### 2. It stays alive with nothing patched (P1)
**Verify**: test: ice between 30 and 95% through a five-minute run; manual: Matt loads it unconnected
- **Given** no input, **then** two slow warm spots melt it and it keeps regrowing.
- **Given** five minutes, **then** ferns are still visible as ferns, with dark gaps between their arms.

### 3. Play it (P1; was P2 until Matt's aim above)
**Why**: growth that can be performed is the appeal.
**Verify**: test: both ends of every control for five minutes, all finite; manual: Matt plays it
- **Given** Slowness is high, **then** only what stays put melts the ice.
- **Given** Vapor changes, **then** growth speeds up or slows down, with spiky stars near the top.
- **Given** Fill rises at low Vapor, **then** ferns close into full plates.
- **Given** Seeds is 0, **then** no new crystals start and only existing ice spreads.
- **Given** `clear`, **then** all the ice goes and new seeds start.

### 4. See through it (P2)
**Verify**: test: outlet 1 is 1 on ice and 0 off it; manual: Matt uses it to mix or bend a picture
- **Given** outlet 1 into a mixer, **then** ice masks one picture over another.
- **Given** outlet 0 into `f_vf_fieldmap` and `f_vf_warp`, **then** the picture bends through the ice, with no refraction built in.

## Requirements

- **FR-001** Inlet 0: control messages. Inlet 1: picture (optional), read as brightness.
- **FR-002** Outlets: 0 the ice, gray, shaded as D6 says, and brighter where Fill has thickened it; 1 the ice mask, with an edge about one pixel soft.
- **FR-003** State: water at each cell, on a grid where every cell has six equal neighbors, float32. Arms must come out six-fold in pixels at any frame shape.
- **FR-004** Each step: vapor spreads between unfrozen cells; a cell that touches ice keeps what reaches it; a cell with enough water freezes; far vapor is slowly topped up.
- **FR-005** The picture is blurred and slowed before it drives anything. Ice melts where it is lighter than its surroundings, not above a fixed level.
- **FR-006** Rare new seeds start at random in the cold.
- **FR-007** Controls (first proposal): Slowness (lag of the drive picture), Vapor, Growth (steps per second), Melt (how much lighter counts as warm), Seeds, Fill (how fast ice thickens and closes its gaps), Size (cells down the frame), Clear.
- **FR-008** Growth is timed in seconds, not frames.
- **FR-009** Bypass passes the picture through on outlet 0 and black on outlet 1.
- **NF-001** At most 5 ms at 1080p (constitution, Constraint 7, heavy). Not measured. The grid is separate from the render size and enlarged to it. Its size sets how fine the ferns are, so it is a control (plan P-6).

## Success criteria

1. Mirror passes stories 1 and 2 at the shipped defaults.
2. Codebox bench matches the mirror from the same start and seeds.
3. Matt watches five minutes unconnected and a slow clip, and wants to keep it.

## Edge cases

- Fast cuts: with high Slowness the ice ignores them.
- Very wide blur needs a cheap method on the GPU (a small copy of the picture); a plan question.
- Enlarging a fixed grid could soften the arms. Not tested.
- A change of frame shape starts over.

## Out of scope for v1

Built-in refraction, color, wind direction, ice that ages.

## Proposed, for Matt

- **D1** Name: `f_frost`, panel name Frost.
- **D2** With nothing patched, two slow warm spots, as in `f_meander`.
- **D3** On a still picture it freezes over and rests. Something slow has to be patched in to keep it moving.
- **D4** Refraction is left to `f_vf_fieldmap` and `f_vf_warp`.
- **D5** Two outlets, ice and mask.
- **D6** Fill is a control, off by default, so ferns stay ferns. With Fill off, shade the ice by age or by distance from the arm's edge; Matt picks by eye.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator). It also needs a menu family (Matt's); Cells is proposed.

## Sources

- Idea note: `ideas/frost.md`, with its Sources list. Took: mechanism, measurements.
- "A local cellular model for snow crystal growth" (C. Reiter), Chaos, Solitons and Fractals 23 (2005), 1111 to 1119; preprint https://webbox.lafayette.edu/~reiterc/mvp/sfn/sfn_pp.pdf. Text of pages 1 to 10 read by Claude (a planning subagent) 2026-12-22, figures not seen; it agrees with the version recalled from memory. License: not checked. Took: method (vapor spreading, cells that touch ice, a constant gain, six neighbors). Credit by name if built.
- The melting, seeding, slowed picture and all constants: ours, set by eye offline.
