# f_meander offline tests (Claude, 2026-12-22; Node and Python only, nothing in Max)

## Limits (written before the first run; not loosened afterwards)

### Test A, drift (D2)
Setup: growth settings of the Max patch (R 36, L 12, stiff 0.3, rate 0.03, shrink 0.05, cap 3000), light read from a
64 x 36 readback with the patch's sampler (Level 0.5); 36 x 64 for the portrait frame. Three seeds (1, 2, 3).
Density ratio = the one in breathe.js (share of points per bright area over share per dark area). "Regrown" = ratio >= 3
AND at least 200 points at the same moment.

- A1 cut: with each light held 3,600 steps (60 s), every one of 3 successive jumps ends in "regrown". All seeds. (900-step holds are reported, not judged.)
- A2 bars (original speed, 12,000 steps): after step 1,200, "regrown" is met at least once in every 1,800-step lap. All seeds.
- A3 no self-crossing and no point outside the frame, checked every step.
- A4 no jump: the largest per-point move in one step is <= that of the unmodified code on the same picture. Drift speed reported in frame heights/s.
- A5 light jumps again mid-drift: the drift velocity changes by <= 10% of its full speed in any one step.
- A6 fully dark: over the last 1,000 of 3,000 dark steps the point count is constant, ring mean radius varies < 1%, center moves < 1 px; light returning elsewhere ends in "regrown" within 3,600 steps.
- A7 orbit, breath, still pass breathe.js's limits (change >= 20% per 300 steps after step 1,200, ratio >= 3, no crossing, nothing outside, <= 3,000 points).
- A8 a well-lit line is not altered: on the still picture, positions are bit-identical with drift on and off.
- A9 portrait 720 x 1280: A1 to A4 hold.
- Added cost per step in node is reported (no limit).

### Test B, inside mask (D3), 1280 x 720, 60 consecutive steps at about 500, 1,500, 3,000 points
Reference: exact even-odd test at pixel centers.
- B1 zero wrong pixels farther than 1 px from the center line.
- B2 no connected (8-neighbor) region of more than 4 px flips between frames where the reference did not flip and the line is farther than 1 px.
- At most 6 design variations per test.

## Results, test A (drift)

| Limit | Verdict | Numbers (seeds 1 / 2 / 3) |
|---|---|---|
| Baseline | failure reproduced | `breathe.js` unmodified: bars ratio min 0.0, cut 0.0 (orbit, breath, still pass). In this harness, cut with 3,600-step holds: first jump never regrown in any seed |
| A1 cut, 60 s holds | pass | steps to regrown after jumps 1-3: 840,240,120 / 780,480,120 / 780,180,120. With 900-step holds (not judged) all 11 jumps x 3 seeds regrew, worst 720 steps (12 s); unmodified regrew 4-6 of 11 |
| A2 bars | pass, but the limit is weak | met in all 6 laps; **the unmodified code also meets it.** Share of time regrown after step 1,200: .62 / .61 / .59 (unmodified .43 / .40 / .42). Longest stretch not regrown: 900-960 steps (unmodified 1,260-1,320) |
| A3 crossings, outside | pass | 0 and 0 in every drift and unmodified run, every step |
| A4 no jump | pass on 5 pictures, **fail as written on 3** | cut, bars, orbit, breath, still: 3.000 px both. turn, dark, portrait cut: 3.000 vs 0.43-0.55, because the unmodified ring never reaches light there and so never grows. 3.000 is the step's own speed limit (L/4), which drift is added inside |
| A4 drift speed | reported | set to 0.1 frame heights/s (1.2 px/step at 720); ring center measured 0.09-0.12 |
| A5 turning | pass | largest change in one step 5.7% of full speed; a full reversal takes under 1 s |
| A6 dark | pass | 40 points throughout, radius 75 px, variation 0.002%, center moves 0.0001 px; light elsewhere: regrown in 540 / 600 / 600 steps |
| A7 earlier passes | pass | orbit: change >= 78%, ratio >= 5.5, <= 1,197 points; breath: 45%, 6.7, 2,160; still: 46%, 8.5, 1,220 |
| A8 well-lit unaltered | pass | still and breath bit-identical on/off (all seeds). Orbit is not identical: its start ring is in the dark, so it drifts for 250 steps at the start |
| A9 portrait 720 x 1280 | A1-A3 pass; A4 as above | cut regrown: 480,480,60 / 420,420,60 / 540,480,60 (unmodified: never). Bars laps all met, worst 420 steps; share regrown .51 (unmodified .44-.48) |
| Added cost | reported | 0.003 ms mean per step while starved, 0.0001 otherwise (Node). Not measured in Max |

### Method ("room") and constants
- Starve weight `w = clamp((0.2 - litShare)/0.1) * clamp((160 - n)/80)`; `litShare` = share of points with light > 0.5 in the
  previous step. So full drift needs <= 10% of points lit and <= 80 points; none at >= 20% or >= 160.
- Target: nearest readback cell above Level whose 5 x 5 neighborhood also averages above Level (room for the ring);
  if there is none, the nearest cell above Level; if none, no target.
- Velocity: `v += 0.03 * (target_velocity - v)`; speed 0.1 frame heights/s at 60 steps/s, eased inside 40 px of the target;
  snapped to 0 below 0.01 px/step when there is no target. Added to every point's force before the L/4 limit.
- Drift is per growth step, so Speed 2 would drift twice as fast.
- Variations tried (5): all lit cells' center; lit cells weighted by 1/distance^4; nearest lit cell; nearest with wider gates
  and 0.15 speed; "room". All regrew on cut and bars. "room" kept for the largest share regrown on bars (.62, nearest .59).

Sheets: `sheet_a_drift.png`, `sheet_a_portrait.png` (looked at). In the bars rows the ring is carried to the right edge
with the departing bar and waits in the corner before drifting back; drift shortens that, it does not remove it.

## Results, test B (inside mask)

Summed wrong pixels farther than 1 px from the line over 60 frames / largest unexplained flip region (px).
Lines: 443-599, 1,460-1,599, 2,956-3,099 points, growing, R 36, L 12, full-white picture, from the unmodified `grow.js`.

| Method | 500 | 1,500 | 3,000 | B1 | B2 |
|---|---|---|---|---|---|
| Parity triangle fan, anchor at frame center | 0 / 0 | 0 / 0 | 0 / 0 | pass | pass |
| Parity fan, anchor at line centroid | 0 / 0 | 0 / 0 | 0 / 0 | pass | pass |
| Nearest segment side, naive tie (ideal distances) | 64 / 38 | 40 / 7 | 1341 / 34 | fail | fail |
| Nearest segment side, vertex rule (ideal distances) | 0 / 0 | 0 / 0 | 0 / 0 | pass | pass |
| Tent mesh writing the side, cones of 12 | 60 / 4 | 108 / 13 | 62 / 2 | fail | fail at 1,500 |
| Tent mesh writing the side, cones of 48 | 40 / 1 | 75 / 2 | 178 / 2 | fail | pass |

- Fan cost: 0.21 / 0.90 / 2.2 frames of fragments; at most 5 / 6 / 9 triangles of one orientation on a pixel.
- Tent mesh (FAN 12): most wrong pixels (52, 76, 23) are at the rim of the 64 px radius; 8, 32, 39 are inside it, as
  close as 1.3 px to the line (cause inferred: near-collinear vertices whose cone color is arbitrary, winning near-ties).
- Every nearest-segment method needs a radius at least as large as the deepest inside pixel. It was 23 px in these packed
  lines, but the starved 40-point ring has radius 76 px and a 100-point ring 191 px (computed, not rendered), so a 64 px
  tent leaves holes there. At radius 64 the tents rasterize about 47 frames of fragments at 3,000 points (computed from
  triangle areas; the "overdraw" printed by `mask.js` for tents counts only depth-passing writes).

**Recommended: the parity fan.** One triangle (anchor, p_i, p_i+1) per link; the CPU writes orientation into R or G;
additive blend; a pix takes `mod(r + g, 2)`. No radius, no vertex case, no depth test. The mask edge is hard (no soft edge);
the drawn line would cover it if mixed with outlet 0 (inferred).

### What each needs from Max that is not proven
- Fan: `jit.gl.mesh` triangles with additive blending (`blend_enable 1`, `blend_mode 1 1`), depth test off, no culling, into a
  float32 `jit.gl.node` capture; float blending working there; one sample per pixel (multisampling would give gray edge pixels);
  one extra render pass plus one pix. An 8-bit target would hold these counts (max 9) by arithmetic, not tried.
  The capture's y direction needs the same check as the line renderer's.
- Nearest side with vertex rule: neighbor points per pixel, so a second capture or render target; depth-tested tents
  (seen working for the line renderer) with a radius in the hundreds of px; cone facets add distance error not modeled in
  the ideal version.
- Tent mesh writing the side: depth test only, but it failed here.

Sheet: `sheet_b_mask.png` (looked at; wrong pixels are too few to see except where circled or zoomed).

## Rerun (from scratch/meander_tests)

    for p in orbit breath still bars cut; do node breathe.js $p; done   # baseline
    node final_a.js                                                     # test A, about 1 min; a_results.json, a_frames/
    node extra_a.js                                                     # identity, turn probes, counter check, cost
    uv run --no-project --with numpy --with pillow python3 sheet_a.py
    node export_b.js && node mask.js && FAN=48 node mask.js             # test B, about 3 min each
    node small_ring.js; node diag.js; node maxcount.js
    uv run --no-project --with numpy --with pillow python3 sheet_b.py

Files: `grow_d.js` is the spike's `grow.js` with the drift hook (frame size from options, velocity added before the limit,
two measurements); `lib.js` holds pictures, readback, `drifter` and checks. `grow.js`, `breathe.js`, `gl_max_side.js` are
unchanged copies.

## Not tested

- Nothing in Max or on a GPU. The rasterizer is a model (float32 vertices, 1/256 px snapping, top-left rule, pixel centers).
- The readback's one-frame or longer delay; Speed other than 1; Level other than 0.5; noisy or live pictures.
- Test A starts the ring at the frame center (as `breathe.js`), not at the brightest spot as the Max patch's restart does.
- Test B: moving or shrinking lines, portrait, 1080p, lines touching the frame edge, spacing other than 36.
- Whether drift looks right: speed and smoothness are Matt's call.
