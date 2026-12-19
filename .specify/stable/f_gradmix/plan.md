# Plan: f_gradmix

_Created 2026-12-18 (Claude, offline). Spec: `spec.md` (D1 to D3; Q1 to Q9 accepted by Matt the same day). Nothing built._

## Decision D4 (Matt, 2026-12-18): this is a mode inside `f_rivalry`, not a module

The plan below was written for a separate processor and is **superseded where it says so**; the math, the stages and the tests carry over. What changes:

- Folder: the work stays under `.specify/stable/f_gradmix/` as a feature of `f_rivalry` (a name for the work, not a module). Code goes in `src/f_rivalry/`: the solve stages are added to its `pix_chain` (`mind`, `rhs`, the four transforms, `solve`) and its `view` stage gains the correction (`codebox_out.gen`'s tail merged into `codebox_view.gen`). The codeboxes already written in `src/f_gradmix/` move or are copied there at T006.
- Weight: rivalry's `w` (the smoothstep of A - B widened by Soft) replaces the weight inlet. It is made at full size in `view`; the grid weight is its minify, so `minw` becomes a stage that reads rivalry's state texture (the same `w` formula at the 256 grid), or `view`'s w is reduced. T006 decides after reading `codebox_view.gen`.
- Show: a new view option (working name "Seamless") beside picture and dominance, plus Color and Edge controls; Mix is the dial between the plain mix and the rebuilt picture. Out0 carries the chosen view.
- Cost: the solve stages run only while Show is Seamless (a bypass of those stages when it is not, so the other views keep rivalry's cost). Cost at 1080p is measured on rivalry with Seamless on.
- Dropped: weight inlet, `src_w`, name, menu entry, README Patches and Demos rows for a new patcher, a new `BYPASS_EXPECT` entry (rivalry's stands). Added: rivalry's helpfile, reference doc and Demos note gain the mode; the existing `rivalry` notebook cell can show it.
- Chain order of the stages is unchanged: mind, rhs, fx, fy, solve, iy, ix feed `view`.

## Summary

A processor with three texture inlets: pictures A and B and a weight map. It forms the plain mix at full resolution, solves
for a smooth correction on a 256 x 256 grid with the library's direct-sum DFT stages (Q2: soft first), and adds the magnified
correction. No state, no clock. Model: `f_phasemag` (stage layout, the DFT stages copied from `f_convolve`, minify to 256,
magnify at the end) and `f_vf_fluid` (a per-bin operator in the Fourier domain).

## The math the mirror checks (from the spec's FR-003 and the spike)

With mix M = B + (A - B) w, and the correction c solving laplacian(c) = -div(D grad w) where D(i+1) = (A - B) read one cell
ahead (forward differences, as `rivalry_gradmix_check.py`), the output is O = M + c - mean(c) + (mean of the full rebuild's
offset; zero when the DC bin is dropped and the mean of M is kept). Per bin the solve is a divide by the Laplacian symbol
(2 cos(2 pi kx / n) - 2) + (2 cos(2 pi ky / n) - 2), the (0, 0) bin zeroed. This is exact at full size and a soft
approximation on the 256 grid (spec, "What the spike found").

## Stages (proposed; T003 and the cost bench decide the count)

```
min   (A, B, w at 256 x 256 by box minify, as f_phasemag's min) -> rhs packed per channel pair
fx, fy   forward transform of the right-hand side (R and G packed as one complex field; B alone in a second chain)
solve    per bin: divide by the Laplacian symbol, zero the DC bin
iy, ix   inverse transform; keep the real part
out      full resolution: plain mix + bilinear magnified correction, Mix, Color, range clamp, bypass
```

- Color Per channel: two transform chains (R with G, then B). Luminance: the right-hand side is made from luma and one chain
  solves it; the chroma follows the plain mix (spec, story 4).
- Edge Mirror: the minify stage mirrors to 512 x 512 before the transform (the mirror's `mirror` helper, as the spike); Wrap
  leaves the 256 grid periodic. Mirror costs four times the area per chain; the first build is Wrap and Mirror comes after
  the cost bench (spec Q6: Mirror default if cost allows).
- Weight inlet unpatched: constant 0.5 through `vs_inState` (Q5); B unpatched: black; A unpatched: black.

## Controls (spec FR-005, FR-006)

| Control | Range | Default | Note |
|---|---|---|---|
| `mix` (numbox) | 0 to 100 | 100 | plain mix to the full result |
| `color` (menu) | Per channel, Luminance | Per channel | |
| `edge` (menu) | Wrap, Mirror | Mirror if cost allows, else Wrap | |
| `bypass` | toggle | off | param bypass, picture A on the outlet |

Ports counted from 0. Inlet 0: A and the control messages; 1: B; 2: weight (each optional texture inlet gets its own
`vs_inState`, `vsynth-bpatcher`). Outlet 0: the picture.

## Verification tiers (constitution; numbers before eyes)

1. Tier 1: `tests/modules/gradmix/gradmix_mirror.py` float32 and `test_gradmix.py`: constant w equals A, B and the plain mix; the
   step-edge case; Mix 0 and 100; Color and Edge; range; compare the soft-256 route against the full-size rebuild (how far it is
   from `ideas/rivalry_nonmask_spike.py`'s direct result on the spike's pairs, recorded).
2. Tier 2: `bench_gradmix.py` (compiles, GPU against the mirror stage by stage, bypass), the module contract bench with a
   `BYPASS_EXPECT` entry (outlet = inlet 0, alpha 1), and cost at 1080p (`P-cost-over` if over 5 ms).
3. Tier 3: Matt's live look: patches without cut edges; the global shift per patch; flicker with a fast weight map.

## Risks

- Cost: three or more DFT chains at 256 x 256 (inferred; `f_phasemag`'s resolved cost is not known; see its doc).
- The soft correction may look washed against the sharp plain mix at patch edges; the Locality idea in Q9 is the later fix.
- The shared DFT template is still three copies (ADR-1); a fourth copy raises the cost of fixing a transform bug (the plan notes it; factoring is its own gate).

## Sources

- `.specify/stable/f_gradmix/spec.md` and its Sources; `docs/f-reference/f_phasemag.md`, `f_vf_fluid.md` (read 2026-12-18): stage layout, the copied DFT template, the per-bin operator.
- **Model memory, not checked:** the Poisson solve by a divide by the discrete Laplacian's symbol, a standard technique, not looked up.
