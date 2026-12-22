---
theme: utilities
status: superseded
checked: 2026-12-21
summary: Closed 2026-12-21 (Matt), not built. Steering a solver dial toward a set level of activity, whole frame or per area, showed no look that needs it on f_cgl, f_gs, f_fn or f_wc. Kept: recipes for f_gs and f_wc with modules that exist.
axes: derived, signal-control
---

# Homeostat

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Closed (Matt, 2026-12-21)

Not built. Tested offline as a whole-frame controller, against made-up video, and per area; nothing it did needs a new module. Spec kept in `.specify/superseded/f_util_homeostat/`. What it left, none of it tried in Max yet:

- **`f_gs`, shaped regions:** a two-color picture into inlet 1 with Mix at 100. R 0.14, G 0.233 gives gliders; R 0.29, G 0.283 gives maze. Stripes, rings or a slow scroll (about 10 solver texels per second was tried) give ribbed maze with gliders between.
- **`f_gs`, whole frame:** `f_lfo` outlet 1 through `prepend regime` into inlet 0, Sine, Freq 0.03 to 0.08, cycles gliders into a maze and back. Jumping straight from a settled maze to gliders kills the pattern.
- **`f_wc`, steady drive:** a flat gray of about 0.42 into the pulse inlet with pulse depth 0.6 (a drive of 0.25). Bright and dark patches drift through the maze on their own.

## Gist

Many f_ solvers are most alive in a narrow band of one dial. This module watches a measure of activity and adjusts the dial to hold it there. When you disturb the picture, it recovers in its own way, and the recovery is the performance.

## How it might work (inferred)

- **Measure:** one number from the texture, such as mean change between frames, or the count from `f_singularities`.
- **Compare** it with a target and move the dial slowly, with limits.
- **Send** `<param> <value>` to the solver's control inlet.
- The readback adds about a frame of delay and solvers respond slowly, so a fast controller will swing back and forth. That may be a look worth having on a dial.

## Spike result (2026-12-21, Claude, offline NumPy; nothing run in Max)

Script `homeostat_spike.py`; output in `scratch/experiments/homeostat/` (gitignored). `f_cgl` at its defaults (256 x 256, Scale 200, Rate 0.1, `c1` 2), counting defects as `f_singularities` does. The controller moves `eps` at `speed * (count - target) / 100` per second, within -1.5 to 0.5, on a count 2 frames old (the 2 is a guess at the live delay). Seconds assume 60 fps. Two seeds per row unless noted.

**The dial steers the count, but the field remembers.**

| `eps` | Count from noise, held 90 s | Slow sweep up (120 s) | Slow sweep back down |
|---|---|---|---|
| -1.5 | 210 | 180 to 216 | 192 to 209 |
| -1.0 | 143 to 150 | 127 to 150 | 10 to 14 |
| -0.5 | 102 to 107 | 91 to 113 | 14 to 18 |
| 0 | 13 to 20, still settling | 85 to 92 | 18 to 26 |

- Once calm, the field stays sparse until about -1.25 to -1.5, then fills in a burst.
- Between -0.5 and -1.5 the count settles in 1 to 4 s. Going calm (-1 to 0.25) takes about 30 s.
- A defect-free start stays at zero for the full 90 s at `eps` -0.5 and above.

**What the loop does, by target:**

| Target | Behavior |
|---|---|
| 100 to 190 | Holds: the mean is within about 2 of the target at speeds 0.3 and 2. At speed 0.05, target 100 swings widely |
| 60 | **Pulses.** Drains, then refills in a burst. At speed 2 it kept going for all 5 minutes on 3 of 3 seeds, a burst about every 12 to 15 s, uneven in size. At speed 0.3 the first swings are large, then after about 2 minutes they become a weaker, irregular wobble (bursts 24 to 33 s apart, 3 seeds). At speed 0.05 it had only drained by 2 minutes |
| 20 | Out of reach within 2 minutes: `eps` sits at 0.5 and the count at 25 to 31 |

**After a disturbance at 60 s** (speed 0.3, one seed each):

- **Reseed with noise:** near target 150 again in about 20 s.
- **Wiped to zero defects:** the loop drives `eps` down, and defects burst back between 5 and 10 s later. No dead end was seen.
- **`c1` jumped from 2 to 3:** `eps` stuck at -1.5 about 90% of the time and the target was missed (124 of 150, 18 of 60).

**Reading:** at busy targets a fixed `eps` gives much the same count, so there the loop only earns its place in the recovery. The pulsing at sparse targets is new: no fixed `eps` tried does it. The memory in the field is the likely cause (inferred).

**Against an LFO on `eps`** (NumPy, 3 minutes each with the first left out, 3 seeds; `homeostat_spike.py lfo`; count at the 5th, 50th and 95th percentiles, range over seeds):

| Source | Count low / middle / high |
|---|---|
| The loop, target 60, speed 2 | 36 to 42 / 51 to 57 / 92 to 113 |
| Sine, 13 s, full range (-1.5 to 0.5) | 72 to 79 / 114 to 121 / 207 to 215 |
| Sine, 13 s, held calm for longer (`f_lfo` Curve -0.5) | 2 / 2 / 18 to 69 |
| Wobble | 16 to 70 / 84 to 129 / 146 to 197 |

Nine settings of the 13 s sine (three lower limits, three curves) either kept the field busier than the loop or let it nearly die; at a lower limit of -1.2 it differed by seed. None matched the loop's emptying and refilling around a sparse target. Curves between 0 and -0.5 were not tried. The full-range sine does pulse, and with a larger swing than the loop, so which one looks better is still Matt's call.

**Matt on the pairing (chat, 2026-12-21):** `f_cgl` may not be the right solver: it is an overall field effect, and no state of it is clearly more interesting than another. So the loop needs a solver whose states differ to the eye. Candidate (Claude, from the docs, nothing run): `f_gs`, steering `regime` between Gliders (sparse, moving) and Maze (dense, nearly still) by how much of the frame the pattern covers. Next: `f_wc`, whose Depth can fade or kill the field.

**Gray-Scott test (2026-12-21, Claude, offline; `homeostat_gs_spike.py`, one seed; stills in `scratch/experiments/homeostat/gs_*.png`).** `f_gs` at its defaults, `regime` between 0 (Gliders) and 1 (Maze), measured by coverage (texels with u above 0.1):

- **The states do look different:** gliders cover about 18% and move; the maze covers 64% and is nearly still. A switch fills the frame within 10 s.
- **The loop only holds.** At targets 30, 45 and 60% and speeds 0.5 to 8 it settles on one `regime` value (about 0.22, 0.58, 0.84) and stays. That is the same as setting the dial by hand. No pulse.
- **A plain sine LFO on `regime` does the interesting thing:** gliders knit into a maze and break up again, every cycle, at 13 s and 30 s, alive for the 100 s run. It needs only `f_lfo` and `f_gs`.
- **A sudden jump kills the field:** in all four paths that went from a settled Maze or Worms straight back to Gliders, Chaos or Mitosis, coverage was 0 within 10 s and stayed there. The two paths that used 0.5 instead of Maze survived.

**Reading:** with nothing pushing on the field, the loop adds nothing on `f_gs`. The LFO pairing is worth keeping as a recipe either way.

**Matt's image (chat, 2026-12-21): a sailboat autopilot.** It holds a course against wind and waves, so a test with no disturbance says little. It also suggests the control: steer until you like the picture, press Hold, and that look becomes the target.

**Wind test (2026-12-21, Claude, offline; `homeostat_gs_spike.py wind` and `gusts`; stills `gs_wind.png`).** Regime set by hand, Hold at 20 s, then 60 s of made-up video (fades, a cut every 9 s, moving blobs) on the `f_gs` map inlet as a gray map at 15, 30 or 50% mix. Autopilot trimming Regime within 0 to 1, against the same run with the dial left alone. "Miss" is the mean distance from the held coverage, in points.

| Start, wind | Miss, locked dial | Miss, autopilot (speed 8) | Autopilot at the end of its dial |
|---|---|---|---|
| 0.25, 15% | 4.2 | 1.2 | 1% |
| 0.25, 30% | 8.7 | 4.0 | 50% |
| 0.25, 50% | 25.0, died at 18 s | 7.8, nearly died, came back | 67% |
| 0.75, 15% | 2.2 | 1.4 | 4% |
| 0.75, 30% | 6.5 | 2.9 | 15% |
| 0.75, 50% | 10.5 | 6.9 | 58% |

- **By number it works:** on five more clips at 0.25 and 50%, the miss fell by about a third (8.1 to 9.9, down to 5.3 to 6.6).
- **By eye it changes little:** in the stills the two versions mostly look alike (Claude's reading). A cut still nearly empties the frame, and one dial cannot stop it.
- **It saved the pattern in 1 clip of 6;** in the other five neither version died.
- In strong wind it runs out of dial for more than half the time.

**Reading:** better as a rescue than as a way to keep a look, and a rescue could be simpler: reseed or Drop when coverage gets close to zero (not tried). Matt decides.

**A different idea, kept here so it is not lost: self-regulating regions** (Claude, from Matt's mention of `f_vf_potential`, 2026-12-21; nothing run). Each point keeps a fading memory of how busy it has been, and a texture made from it calms busy spots and stirs quiet ones through a solver's map inlet (`f_gs` inlet 1). All textures, no readback. Question: do the regions keep changing, or settle into a fixed pattern?

**Regions test (2026-12-21, Claude, offline; `homeostat_gs_spike.py regions` and `apart`; stills `gs_regions.png`, `gs_apart.png`).** `f_gs` at its defaults, 90 s runs. Each area remembers its recent coverage (a fading average over its neighborhood) and sets its own Regime between Gliders and Maze.

- **Lean** (busy areas calmed in proportion; 4 settings): looks like a fixed Regime of 0.5.
- **Tire, all areas starting alike** (an area is pushed toward maze until its memory passes 0.52, then toward gliders until it falls below 0.30; 5 settings): they stay in step, so the whole frame pulses between gliders and maze, much as an LFO does.
- **Tire, areas started out of step or with uneven speeds** (10 of 10 runs): the cycling stops and the layout settles within about 45 s. It does not keep changing at large scale.
- **What it settles into is new to these tests:** ribbons of ribbed maze, side by side or in rings, with gliders in the dark lanes between. The reach of the memory sets the ribbon width (reach 24 texels: many thin ribbons; 60: a few broad ones). At reach 10 there were only faint patches.
- **Why it stops (inferred):** a ribbon and its lane average out to a level between the two thresholds, so neither side is told to switch.

**Stripes and drift (2026-12-21, Claude, offline; `homeostat_gs_spike.py ribbons`; stills `gs_ribbons.png`; one seed each).**

- **The memory is not needed for the look.** Plain stripes or rings of Regime, 0 to 1, give the same ribbed maze with gliders between. This should work today through the `f_gs` map inlet at Mix 100 (not tried in Max): a picture blending R 0.14, G 0.233 (gliders) with R 0.29, G 0.283 (maze).
- **Ribbons resist a flow.** Wind of 10 texels per second and a vortex or four cells at 15 left the layout nearly in place, slightly bent. Wind at 25 did move it, with the ribbons broken up.
- **Plain stripes do move:** scrolled at 10 they stay clean and travel. Wound by a vortex they shred into fine swirls.

**Two other solvers, asked for by Matt (2026-12-21, Claude, offline; `homeostat_others_spike.py levels` and `regions`; stills `others_levels.png`, `others_regions.png`; one seed each).** Solver steps match the mirrors (`check`).

- **`f_fn`, Excite set per area** (it has no inlet for this today): with reach 60, spirals share the frame with dark holes that shift about. It keeps changing, but so does a fixed Excite. Plain stripes give spirals beside dark holes too. At reach 24 it is just busier.
- **`f_wc`, drive set per area** (512 grid; its pulse inlet can do this): islands with glowing edges that blink against each other, but the fine maze is mostly lost. The blinking is the solver's own: a fixed drive blinks too. Held at a steady 0.2 to 0.3 with no memory, `f_wc` already keeps its maze while bright and dark patches drift across it. The blocky edges in the stills come from the test's 8 texel control grid.

**Reading:** no solver of the three showed a look that needs the memory. A picture on the knob does the work.

**Not tested:** other `c1` or Scale values from the start, other solvers, other measures, and whether any of it looks good.

**Scratch patch (built 2026-12-21 by Claude, not yet opened in Max):** `scratch/homeostat/homeostat_look.maxpat` (gitignored; made by `build_patch.py` there): `f_cgl`, `f_singularities` with Scale set to 1 so outlet 2 is the raw count, and `homeostat_ctl.js`. An LFO side (`f_lfo` on a second `f_cgl`) was added the same day for comparison. The js matches the spike's controller exactly on the 38 recorded runs of `loop` (offline, node).

**Spec:** `.specify/superseded/f_util_homeostat/spec.md` (draft, 2026-12-21, on Matt's request; closed the same day).

## What already overlaps

- `f_util_analysis.md` describes a patch aware of its own output; this closes that loop.
- `f_deflicker.md` (idea) holds brightness steady inside a picture, not a solver's dial.
- `reader_closed_loop.md` has objects writing into the field, a different loop.
- jit.fx: `an.mean` and `co.difference` could do the measuring; `an.mean` returns a 1x1 texture that still needs a readback.

## Gates touched

None directly. `P-cores-sibling-reader` does not block it: `f_singularities` already sends a count.

## Open questions

- Which solver after `f_cgl`? The pulse needs a field with memory (inferred), so solvers without it may only hold.
- Is the pulse worth watching at 12 to 15 s per cycle? Matt's look, in Max.
- Is mean frame change a good measure of "alive"?
- Does it depend on `f_util_envelope.md` for smoothing, or carry its own?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `jit.gl.asyncread`, `v8`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- `tests/modules/cgl/cgl_mirror.py`, `tests/modules/singularities/singularities_mirror.py`, `docs/f-reference/f_cgl.md` and `f_singularities.md`, read 2026-12-21. Took: the solver step, the winding count and the defaults, for the spike.
- feedback control toward a set point: from model memory, not checked.
