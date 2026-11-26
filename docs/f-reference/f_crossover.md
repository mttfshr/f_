# f_crossover

Splits an image by spatial frequency, the way an audio crossover splits a signal: a **high** band (fine detail), a **mid** band and a **low** band (broad shapes). In **Split** mode the processed outlet is their sum, which equals the input; in **EQ** mode it is the three bands scaled by a gain each, clamped to 0 to 1. It is a forward chain with no frame delay.

Written 2026-11-25 (Claude, offline) from `src/f_crossover/{definition.py,stages.py,codebox_blur.gen,codebox_split.gen}`, `.specify/f_crossover/` and the bench logs under "Status". Not looked at in Max yet.

## Inputs and outputs

| Port | Type | What it is |
|---|---|---|
| Inlet 1 | texture + control | the source. With nothing connected the module sees black |
| Outlet 1 | texture, float32 | **processed**. Split: high + mid + low (= the input). EQ: `gain_high*high + gain_mid*mid + gain_low*low`, clamped 0 to 1. Bypass: the source |
| Outlet 2 | texture, float32 | **high**: source minus the first blur. **Signed**, unclamped. Bypass: the source |
| Outlet 3 | texture, float32 | **mid**: first blur minus second blur. **Signed**, unclamped. Bypass: the source |
| Outlet 4 | texture, float32 | **low**: the second (coarsest) blur itself. Bypass: the source |

Output is the render size. R, G and B are filtered separately; alpha is 1 on every outlet (the source's alpha in bypass). **Outlets 2 and 3 hold negative values**: downstream `@type char` modules (`vs_vca`, `vs_mixer_3`, `vs_3bandsplit`) clip them, so use outlet 1 to rejoin the rest of Vsynth and the band outlets for float32 (f_) chains.

## Parameters

| Control | Range | Meaning |
|---|---|---|
| Mode | Split, EQ | what outlet 1 carries |
| Low X | 4 to 128, default 8 | crossover between low and mid, **cycles per frame width** (a pattern with this many stripes across the frame splits half and half). Same value, same look at any render size and aspect |
| High X | 4 to 128, default 32 | crossover between mid and high, same units. If the two cross they are ordered; equal values leave the mid band empty |
| Low, Mid, High | 0 to 2, default 1 | EQ gains, linear (1 unchanged, 0 removed, 2 doubled) |
| Bypass | | source on every outlet; the blur stages skip their work |

## How it works

A blur ladder, then differences: level 1 = blur(source, s_hm), level 2 = blur(level 1, extra) so the total is s_ml; high = source - level 1, mid = level 1 - level 2, low = level 2. The sum telescopes to the source whatever the blur (outlet 1 in Split is the source to about 6e-8, bench). The crossover maps to a Gaussian sigma in pixels, `s = sqrt(ln 2 / 2) / (pi f)` with `f = cycles / width_px` (about 0.187 / f): the half-amplitude (-6 dB) point, where the low-pass and its complement are equal. Sigma is clamped to at least 1 px and is the same in x and y, so the blur is round at any aspect.

Each level is a doubling Gaussian cascade (spike scheme A2): passes of sigma 2, 4, 8, ... and one pass for the remainder, 15 taps per wide pass. The patcher has **28 blur pix** (2 levels x 7 passes x horizontal and vertical) and one split pix; each blur pix computes its own pass sigma in closed form from the dials and the render width, so a pass with nothing left to do copies its input. Capacity: sigma up to about 147 px per level (4 cycles are fine up to about 1570 px wide; beyond that the lowest crossover is effectively raised, inferred). The edge is mirrored by hand reflection read with `boundmode="clamp"` (native mirror wraps on y, bench 2026-11-25).

## Status

- Mirror: `tests/modules/crossover/` (21 exact-Gaussian tests plus the A2 mirror in `crossover_mirror.py`).
- Bench (live, Claude, 2026-11-25): `bench_crossover.py` 11/11 including 1920x1080 (`tests/logs/20261125-192121-bench.log`). GPU chain against the A2 mirror 2.9e-6, one stage 1.3e-4, low band against the exact Gaussian 9.5e-5; high + mid + low = the input to 6e-8; impulse spread equals sigma_ml within 0.11% and is round at 640x360 and 1920x1080; a cosine at the low crossover is split 0.4996 / 0.5004 at the two sizes (expected 0.5). Contract bench for f_crossover 2/2 (`tests/logs/20261125-193018-bench.log`).
- Cost (`bench_crossover_cost.py`, `tests/logs/20261125-192945-bench.log`, inferred upper bounds): a blur pix at 1080p is at most about 0.8 ms (the bench floor), the split pix 1.1 ms (resolved), so the codebox-bench sum was up to about 23 ms, but **the real module measures 30 to 65 ms at 1080p, bypass included (module bench, 2026-11-25), over the 16 ms target**; the cost is the 29 full-frame passes, not the blur math (inferred). The sum was (28 blur + split; idle stages cost the same as active ones as far as measured) and about 0.2 to 0.35 ms per pix at 512 squared. Not resolved below the bench floor; the real figure needs a module-level cost run. This may be too slow for 60 fps at 1080p: see the gates row.
- Not done: Matt's live look (T052, T060), helpfile (T062).
