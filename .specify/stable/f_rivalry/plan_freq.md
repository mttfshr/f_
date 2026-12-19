# Plan: f_rivalry Frequency mode

_Created 2026-12-18 (Claude, offline). Spec: `spec_freq.md` (D1: Q1 to Q8 accepted by Matt). Nothing built._

## Summary

A third mode for `f_rivalry`: the competing cells are Fourier bins. The module's one state texture becomes a square 256 x 256
spectrum (DC centered); the existing step stages run on it with an equal-drive Param; a picture stage mirrors and reduces A and B to
the grid and packs A + iB; one forward pair of the Seamless transform stages (copied instances, below) gives the spectra; a per-bin
stage separates them by Hermitian symmetry, makes the weight from the state and forms the crossed magnitude and phase; one inverse
pair gives the luma picture; the final stage reads its inner quarter, normalizes and clamps. Seamless's `seam` stage becomes the final stage of
both modes (its input is a correction in Seamless and the finished luma picture in Frequency, selected by `mode`).

## Per channel (D2, Matt, 2026-12-18) supersedes the Luminance-first stage list below

Stages instead: `fpa` and `fpb` (A and B reduced to 128, mirrored to 256, packed per channel: `fpa` writes u = A_R + iB_R in R,G and v = A_G + iB_G in B,A; `fpb` writes u = A_B + iB_B), two forward chains (`ffx1 ffy1` on `fpa`, `ffx2 ffy2` on `fpb`; four DFT stages), `fwt` (one shared weight over frequency), `fbin` (reads both spectra, separates each channel by Hermitian symmetry, crosses, and writes the result spectra packed R + iG in R,G,B,A of u and B in v), one inverse chain (`fiy fix`: real part of u is R, imaginary part G, real part of v is B), then `seam` adds the correction to the 50/50 mix. Six DFT stages in all. The mirror (`freq_mirror.rgb_result`, `frequency_rgb`) is the arithmetic, tested equal to three separate single-channel runs. Luminance stays as the Color setting (the one-channel path, cheaper, weaker).

## Stages (proposed; the mirror and the cost bench decide)

```
state (spectrum, 256 x 256)  s3 / seed -> fwt (weight over frequency: widen 0.8, Gaussian sigma 3, Hermitian symmetrize)
fpic (A, B mirrored + reduced, luma; vec(A, B, 0, 0))  -> ffx -> ffy -> fbin (needs fwt, cold) -> fiy -> fix -> seam
fwt out also feeds the out1 picture (the frequency map) through seam
```

- `fpic`: the picture reduced to 128 across and mirrored to 256; luma of each; A in R, B in G (one complex field u = A + iB).
- `ffx`, `ffy`, `fiy`, `fix`: **separate pix instances of the same codebox files** (`codebox_gm_dft_*.gen`), not the Seamless stages, because the
  modes are exclusive but a shared stage would also feed `gsv` in Frequency mode and render it for nothing. Costs four more pix.
- `fwt`: the weight from the state: dominance difference A - B, smoothstep widened by 0.8, then a separable Gaussian (sigma 3 bins,
  wrapped) with taps computed in the stage (about 19 taps per axis, two passes: a second stage or a fixed 2-D loop; the cost bench decides),
  then symmetrized (`w(k) = (w(k) + w(-k)) / 2`) so the output is real.
- `fbin`: reads the packed spectrum U at k and at -k, separates `F_A = (U(k) + conj(U(-k))) / 2`, `F_B = (U(k) - conj(U(-k))) / (2i)`, then
  `|F| = w |A| + (1 - w) |B|`, phase = normalize((1 - w) A/|A| + w B/|B|), out = |F| phase. Guards as `f_phasemag` (1e-6).
- Step stages: `codebox_step.gen` gains a Param `equal_drive` (default 0); at 1 the picture-luma term is 1 for both. The mirror's step with
  luma 1 is already today's equal drive, so no new competition math. The state grid is forced to 256 x 256 in this mode (Cells and aspect ignored; the dim box takes the mode).
- Mode change restarts the state (as a Cells change does).

## Controls

`mode` menu (Pixels, Seamless, Frequency) replaces `seam_on`; `seam_color` and `mix_pct` stay (Frequency uses Luminance; Color Per channel is out of scope for the first build). The `seamless 0/1` message stays an alias.

## Verification tiers

1. Tier 1, a NumPy mirror in `tests/modules/rivalry/` (or `tests/modules/gradmix/`): `freq_pic`, `freq_weight` (widen, Gaussian, symmetrize), `freq_bins` (Hermitian split and crossed mix) and the whole chain on the spike's pairs; checks against the spike (`ideas/rivalry_freq_tame_spike.py`, V4e crossed luma version), A = B returns the picture, Rivalry 0 gives the 50/50 crossed picture, the output is real, the equal-drive step equals the existing step at luma 1, the distance-from-the-line and A-leads measures within ranges.
2. Tier 2, `bench_freqmode.py`: each new stage on the GPU against the mirror; cost at 1080p, **read against the 5 ms line for the extra alone** (D5).
3. Tier 3, Matt's look: soft hybrid picture, how it moves, out1 as the frequency map, Luminance.

## Risks

- Cost near the line (spec NF-001, inferred about 5 ms).
- The result is 128 across; a look may find it too soft.
- Real photographs are untested (spike pairs were synthetic).
- The Hermitian separation needs bin -k read from the packed field; an off-by-one at the DC row and the Nyquist row is the likely error (mirror test).

## Sources

- `spec_freq.md` and its Sources; `ideas/rivalry_freq_tame_spike.py`; `.specify/stable/f_gradmix/plan.md` (the stages and the final stage reused).
- **From model memory, not checked:** the Hermitian separation formulas for two real signals packed in one complex transform.
