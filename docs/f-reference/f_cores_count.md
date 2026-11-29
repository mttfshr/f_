# f_cores_count

**Type:** Processor: temporal (one 1x1 state loop), seven `jit.gl.pix` stages. One texture in (a signed 2-vector field), four 1x1 float32 textures out (count, went up, went down, rate).
**Status:** Built 2026-11-29 (Claude, offline, then benched). Tier 1 mirror 13/13, codebox bench 7/7, module contract bench 2/2 (logs below). **No live look yet:** nothing has been seen in Max, so the shipped patcher's size network, timer and feedback loop are checked only by the contract bench's load and bypass checks, not by a number. No warning mark has been earned or needed yet. Menu category provisional (`G-menu`).

_Reference written 2026-11-29 from `src/f_cores_count/` (definition and three codeboxes), `.specify/f_cores_count/{spec,plan,tasks}.md` (decisions D1 to D9) and the module's tests._

---

## What it does

In plain terms: `f_cores` puts a dot on each point a pattern swirls around. This module **counts** those points, every frame, and gives you the number as a control you can patch into anything that reads a texture: a dial's modulation input, a threshold, a mixer. A busy, many-whirlpool pattern reads high; a calm or smooth one reads zero.

It also tells you when the number changes:

- **went up** is 1 for one frame whenever the count rose since the last frame, otherwise 0.
- **went down** is 1 for one frame whenever it fell.
- **rate** is how fast the count is changing, smoothed, so a slow control can follow a busy pattern.

It reads the same field `f_cores` does: `f_cgl` outlet 1, `f_nematic` outlet 1, or any `f_vf_*` vecfield. It counts the same points `f_cores` marks, plus and minus together.

Technically, it runs the `f_cores` detector (one texel per core) and adds the marks up exactly with four block-sum passes, so the count is an exact integer at any frame size. The count and the pulses come from the net change against the previous frame, held in a 1x1 feedback state.

---

## Signal Flow

Inlet 0: the field plus control messages. Outlet 0: count. Outlet 1: went up. Outlet 2: went down. Outlet 3: rate. Every outlet is a 1x1 float32 texture with R, G and B equal and A = 1 (the `f_lfo` convention: a control signal is a texture).

```
field -> detect -> s1 -> s2 -> s3 -> s4 -> count -> outlets 0 to 3
                                            count -> hold -> count (inlet 1, last frame's state)
```

- **detect** is a pinned copy of `f_cores`' detector (`src/f_cores_count/codebox_detect.gen`, byte for byte; a test fails if the two drift apart). It runs at the render size and writes R = plus marks, G = minus marks.
- **s1 to s4** are one codebox used four times. Each sums an 8 by 8 block of the previous stage into one texel, so 1920 x 1080 goes to 240 x 135, 30 x 17, 4 x 3, then 1 x 1. Reads past an edge count as 0. A sum, never an average: that is what makes the count exact at odd sizes. Four stages cover frames up to 4096 on a side.
- **count** is a 1x1 stage that compares the count with last frame's, writes the four outputs and its own state.
- **hold** passes the state back; it is the one frame of delay.
- A small patch of Max objects turns Vsynth's render-size broadcast into each stage's size, and a `timer` between draws supplies the time since the last frame.

The input must be at the render size (the `f_` solvers' outlets are).

---

## Parameters

| Name | Type | Range | Default | Description |
|---|---|---|---|---|
| `rate_ms` (Smooth) | float dial | 0 to 2000 | 250 | Smoothing time for the rate outlet, in milliseconds. 0 follows every change at once. |
| `full_scale` (Scale) | float numbox | 1 to 1000 | 64 | The count that reads as 1 on the count and rate outlets. Not clamped: more cores read above 1. |
| `bypass` | toggle | 0/1 | 0 | All four outlets go black (alpha 1). The counter keeps running underneath. |

Internal, never set by hand: `width`, `height`, `dt`, and `in_w`, `in_h`, `out_w`, `out_h` on each sum stage.

---

## Algorithm

1. **Detect** (as `f_cores`): the winding of the field around each 2 x 2 loop, counted as signed crossings of the positive real axis, no `atan2`.
2. **Sum**: `s_n(ox, oy) = sum over i, j in 0..7 of s_(n-1)(8 ox + i, 8 oy + j)`, with reads past the input edge as 0. Float32 sums of whole numbers are exact up to 2^24, far above any frame's core count.
3. **Count**: `cnt` is the 1x1 total. With `prev` from the held state, `d = cnt - prev`; `up = 1` if `d > 0.5`, `down = 1` if `d < -0.5`, both 0 on the first frame after load.
4. **Rate**: `rate += a * (abs(d) - rate)` with `a = 1 - exp(-dt / tau)`, `dt` the seconds since the last draw clamped to 0.25 (as `f_lfo`), `tau = rate_ms / 1000`. `a = 1` when `rate_ms` is 0.
5. **Outputs**: count and rate are divided by `full_scale`.

---

## Notes and limits

- **Counts the net change.** A birth and a death on the same frame cancel, so neither pulse fires. In dense defect turbulence the count changed on about 65% of steps by about 2, so the pulses are frequent. Per-core births and deaths, and tracking, are not done (they need the previous frame's marks).
- **One frame late.** The pulses and the rate come from last frame's state, so they lag the field by a frame.
- **A resize does not reset the state.** The first frame after load pulses nothing; a frame-size change can cause at most one stray pulse.
- **4096 cap.** Frames larger than 4096 on a side need a fifth sum stage and are not supported.
- **Count scale.** The raw count is unbounded (thousands in a busy frame). Scale picks what reads as 1; nothing clamps it.
- **Rate is scaled too,** by Scale like the count (the spec only named the count; the doc follows the shipped codebox). Its unit is counts per frame, smoothed.
- **Render-size input over-counts a little.** A field upsampled to the render size can show up to 3% more cores than the solver grid (`f_nematic` at scale 192); the count inherits that, as `f_cores` does.
- **Exact zero vectors** have no defined winding, as in `f_cores`.
- **Plus and minus are not separated** in v1. A net charge or per-charge count would be a second channel.
- **Why not `jit.fx.an.mean`.** It averages pairs of texels per stage and is inexact when a stage has an odd size (1080 and 1920 both reach one). Read in its source, not run (`docs/max-reference/jit_fx_vs_ideas.md`).

---

## Verification

- **Tier 1:** `tests/modules/cores_count/test_cores_count.py`, 13/13 (`tests/logs/20261129-122529-offline.log`): the block sum equals the plain sum exactly at nine sizes including 255 x 129, 1001 x 563 and 1 x 7; the stage ladder; the count equals the detector's marks and the float64 reference on 12 saved spike states; the counter pulses and the closed-form rate; a model of `an.mean` that is inexact at 1080 x 1920 (inferred); a mutation check (an averaging stage and an edge-dropping stage are both caught); the detector copy byte for byte; the built patcher's stage ids.
- **Tier 2:** `tests/modules/cores_count/bench_cores_count.py`, 7/7 (`tests/logs/20261129-132833-bench.log`): all three codeboxes compile on the GPU; the detector and every sum stage equal the mirror exactly at five sizes; the ladder equals the plain sum exactly; detector to count end to end is exact (22054 on noise 256, 187642 on noise 1001 x 563, 132 on an upsampled `f_cgl` state at 1080 x 1920); the counter over a 12-frame scripted sequence at three settings matches (up and down exact, rate within 2e-8 against a 1e-5 tolerance); bypass is black with alpha 1 on all four; the first frame pulses nothing.
- **Cost** (`bench_cores_count_cost.py`, `tests/logs/20261129-132902-bench.log`; ms per pass; a record; every row an upper bound at the bench's per-frame floor, which repeats in each row, so the sums overstate): 256 x 256, detect 0.236 and four sum stages 0.20 to 0.21 each, sum 1.06 ms per frame; 1920 x 1080, detect 0.745 and sum stages 0.34 to 0.45, sum 2.37 ms per frame.
- **Contract bench:** `tests/contracts/bench_modules.py` with `BENCH_MODULES=f_cores_count`, 2/2 (`tests/logs/20261129-133349-bench.log`): the shipped patcher loads in `vs_render`, four outlets captured, bypass black on each.
- **Live (Matt):** none yet. Owed: the count and pulses on a real `f_cgl` or `f_nematic` field, the rate's feel, and the helpfile.

---

## Related

`f_cores` (the same detector, marks as a picture), `f_cgl` and `f_nematic` (the fields), `f_lfo` and `f_util_profile` (other control-texture sources), `vs_op2`, `vs_comparator` and `vs_vca` (modules that process a 1x1 control texture). `ideas/cores_next_steps.md` item 3 and `.specify/f_cores_count/` (the decisions). `ideas/field_object_bridge.md` (why: fields and the objects inside them).

---

## References

The count is the number of topological cores, each a nonzero winding of the field around a 2 x 2 loop (the same facts as `docs/f-reference/f_cores.md`, textbook, not looked up for this module).

- **The detector:** derived in development, no outside source; shared with `f_cores` (`ideas/f_defects_spike.md`).
- **The block-sum reduction:** a standard parallel reduction, written here from scratch; checked against the plain sum at odd sizes.
- **The rate smoothing:** a one-pole filter with a time-based coefficient and a 250 ms clamp on the step, the approach of `f_lfo`.
- **`jit.fx.an.mean`:** read in its Jitter Tools source (`code/fx/js/jit.fx.an.mean.js`) to decide not to use it; not run.
