# f_phasemag

Takes the **magnitude** of one picture and the **phase** of another, per bin of a 256 x 256 Fourier transform, and returns the result as one gray picture. Phase carries where edges and shapes are, magnitude carries how much of each spatial frequency there is, so with a structured picture on inlet 1 the output reads as **that picture's layout carrying inlet 0's grain**. With nothing on inlet 1 it is a gray copy of A through the transform.

Written 2026-12-10 (Claude, offline) from `src/f_phasemag/{definition.py, codebox_min.gen, codebox_swap.gen, codebox_out.gen, gen_dft.py}`, `.specify/stable/f_phasemag/{spec,tasks}.md` and the bench logs under "Status". **Not looked at in Max** (neither the panel nor the demo).

## Inputs and outputs

| Port | Type | What it is |
|---|---|---|
| Inlet 0 | texture + control | **A, the magnitude donor** (the grain). Also the dry picture for Mix and the bypass output |
| Inlet 1 | texture | **B, the phase donor** (the layout). Optional: nothing connected means B = A (the vs_inState switch `src_b`) |
| Outlet 0 | texture, float32 | the swapped picture, **gray** (R = G = B), alpha 1, clamped 0 to 1. Bypass: A |

The output is the render size (`render_dim`). The transform grid is fixed at 256 x 256: both inputs are reduced to it and the result is magnified back, so the picture is soft. Ports are counted from 0.

## Parameters

| Control | Range | Meaning |
|---|---|---|
| Hybrid (`hybrid_pct`) | 0 to 100, default 0 | 0 is the pure swap (A's magnitude with B's phase). Toward 100 the magnitude moves from A to B while the phase moves from B to A; 100 is the **reverse swap** (B's magnitude with A's phase). In terms of the mirror: `mag_mix = h`, `phase_mix = 1 - h` |
| Window | Off, Hann (default Off) | Off is the sharper result, with a seam at the frame edge. Hann multiplies both inputs by `sin^2(pi (i + 0.5) / 256)` on the grid before the transform: smoother, less ringing, darker toward the edges |
| Range (`out_range`) | Mid-gray, Keep mean (default Mid-gray) | The swapped result is signed. Mid-gray zeroes the DC bin so the mean is gone and the result is centered on 0.5 (`0.5 + gain * x`). Keep mean leaves the DC bin, so the level follows A (`gain * x`); with Hann this is dark (the window's mean is about a quarter, inferred) |
| Gain | 0 to 32, default 1 | Contrast of the signed result before the mix. On the real test pair 97.5% of pixels stay inside 0 to 1 at 1 (Mid-gray, window Off) and 77.8% at 2 (offline mirror, one pair) |
| Mix (`mix_pct`) | 0 to 100, default 100 | Dry / wet in percent; 0 is A (in color), 100 the swapped gray picture |
| Bypass | | A on the outlet; the transform stages keep running |

As control messages `window` and `out_range` take 0 or 1 (Off / Hann, Mid-gray / Keep mean). Internal, not on the panel: `src_b` (driven by vs_inState) and `bypass_gate`. `mix_pct` answers to `mix` on the control inlet. The window default (Off) follows Matt's lean that global is the sharper (2026-12-10); his live look decides it.

## How it works

Seven `jit.gl.pix` stages, a forward chain with no feedback and no frame delay, all at 256 x 256 float32 except `out`:

`min` (both inputs to luma, Rec.709, box-minified 8 x 8 taps, optional Hann, packed `vec(A, 0, B, 0)`) -> `fx`, `fy` (one forward transform for both: A is field u, B is field v) -> `swap` -> `iy`, `ix` (inverse; only the real part is kept) -> `out` (bilinear magnify, gain, range base, mix, clamp, bypass).

The `swap` stage per bin, with no `atan2`: `M = mix(|A_hat|, |B_hat|, h)`, `P = mix(A_hat / (|A_hat| + eps), B_hat / (|B_hat| + eps), 1 - h)`, `P = P / (|P| + eps)`, `out_hat = M * P`, with eps = 1e-6. In Mid-gray bin (0, 0) is zeroed.

The DFT stages are the library's direct sum, copied from `f_convolve` (itself copied from `f_vf_fluid`; ADR-1, "to be shared": a bug in the transform has to be fixed in all three until the template is factored).

## Notes and limits

- **In a chain (suggestions, none tried):** B from a camera or movie (a `vs_sources_main`); A any grainy texture, for example `f_ks` (a self-sustaining pattern from the library's inventory, which would give a living grain); the gray output into `f_blend` in Luminosity mode over B to restore B's color (that mode is in `f_blend`'s list in `module-inventory.md`; its exact behavior was not checked here).

- **Luma only.** The per-bin swap is nonlinear, so f_convolve's R + iG / B color packing does not apply. Color (Chroma-from-B or per-channel) is not built; Matt decides after the gray look.
- **The swap reads as the phase donor on structured material.** On a real pair (gravel magnitude, NASA portrait phase, public domain, 256 x 256) the portrait is recognizable with gravel-like grain: correlation with the phase donor 0.62 global, 0.32 with Hann (not comparable: the window itself lowers a correlation against an unwindowed donor); S1, offline NumPy, 2026-12-09. **Noise or stripes as B do not transfer** (0.01 to 0.14): noise has no structured phase.
- **Exact cancellation is not reproduced on the GPU.** With B equal to A shifted by half a frame and Hybrid 50 the odd-parity bins should vanish; the mirror leaves exactly 0, the GPU leaves up to 0.997 of |A_hat| (median 0.18), probably from float32 rounding in weak bins (inferred, `probe_cancel.py`, 2026-12-10). Real pairs rarely cancel exactly.
- **A 256-wide input** gets a [1 6 1]/8 blur per axis from the 8 x 8 `nearest()` taps (the same finding as f_convolve); render sizes of 512 and up are exact.
- **Cost is not resolved:** the module is within a 60 fps frame at 512 squared and 1080p (period at the bench's 16.7 ms cap), 4K at or slightly over. The transform is O(N) per bin and axis; the inferred 2.5 to 3.3 ms is neither confirmed nor contradicted.
- The tile variant (32 x 32 windows) was tried offline and dropped by Matt: washed out with a visible grid.

## Status

- Mirror: `tests/modules/phasemag/phasemag_mirror.py` and `test_phasemag.py`, 12/12 (offline, Claude, 2026-12-10, log `tests/logs/20261210-152812-offline.log`).
- Bench (live, Claude, Matt's go, 2026-12-10): `bench_phasemag.py` **9/9** (log `tests/logs/20261210-153535-bench.log`); GPU against the mirror within 4.5e-6 on every swap, hybrid and range case; scoped contract bench 2/2 (`tests/logs/20261210-153353-bench.log`).
- Cost: `bench_phasemag_module_cost.py` 2026-12-10, record only (see above).
- Demo: `package/examples/f_demo_phasemag.maxpat`, written offline, never opened in Max.
- **Not done:** Matt's live looks (T050, T051: both variants, the defaults, the hybrid dial), the panel height (150 is a guess; the width was set to 191 from the content), the helpfile look and preflight Part 2b (the helpfile is written and preflight Part 1 is 9 ok, 2026-12-10), (menu placement accepted when `G-menu` closed (Matt, 2026-12-16)).

## References

- Oppenheim and Lim (1981). "The importance of phase in signals." Proc. IEEE 69(5). The finding that a swapped image reads as its phase donor; cited from `ideas/cross_synthesis.md`, **not re-read here**.
- Hann window: standard (`sin^2`), nothing taken from an outside implementation.
- The per-bin magnitude and phase mix without `atan2`, the Hybrid dial and the Mid-gray range were designed in development (spec G3, G8, G13); no outside source.
- The DFT stages: the library's own direct sum, copied from `src/f_vf_fluid/gen_dft.py` through `f_convolve`.
