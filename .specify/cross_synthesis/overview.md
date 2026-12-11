# Cross-synthesis: spec overview (five modules from one idea note)

_Created 2026-11-25 (Claude, offline). Extracted from `ideas/cross_synthesis.md`. Nothing here was built, run or measured. **Resolved with Matt: nothing yet**: every Clarifications entry in the five specs is Claude's proposal until Matt answers the gate list below._

One idea note, five modules. Each has its own `spec.md` in its own folder, in the library's usual shape. This file holds only what is shared: the module table, the shared decisions, the questions that cut across specs, and the order.

| Module (name is a proposal, gate N1) | Spec | What it does | Domain | Needs | Rank in the note |
|---|---|---|---|---|---|
| `f_midside` | `.specify/f_midside/spec.md` | encode two textures to mid and side, decode back | spatial, per pixel | nothing new | 1 (cheapest, usable now) |
| `f_vocoder` | `.specify/f_vocoder/spec.md` | one texture's per-band local energy gains the other's bands | spatial, band split | `f_crossover`-style bands | 2 (best value by the note) |
| `f_convolve` | `.specify/f_convolve/spec.md` | convolve a texture with an impulse-response texture | frequency, 256² DFT | the DFT pair | 3 |
| `f_phasemag` | `.specify/stable/f_phasemag/spec.md` | magnitude of one image with the phase of the other | frequency, 256² DFT | the DFT pair | 4 |
| `f_freqshift` | `.specify/f_freqshift/spec.md` | single-sideband shift of every spatial frequency by a constant vector | frequency, 256² DFT | the DFT pair | 5 (speculative, spike first) |

The note ranks by value to Matt as vocoder, then convolve and phasemag together, then midside, then freqshift; by effort as midside, vocoder, convolve and phasemag, freqshift. Both orders are the note's, not a decision.

## Overlap check (CLAUDE.md "ideas note to spec")

Docs used: `docs/max-reference/jit_fx_vs_ideas.md`, `docs/max-reference/jit_fx.md` (grep, not a full read), `docs/f-reference/module-inventory.md` (grep), `docs/f-reference/f_crossover.md` (head). All jit.fx text is an offline read, not verified in Max.

- **jit.fx:** nothing in it is spectral. `cf.gaussian` / `blur` (two separable passes, one `amt`) could supply an envelope blur but exposes no sigma in pixels (`jit_fx.md`); the blend family has `difference` and `average` (`jit_fx.md` lines 100 to 107) but not signed float32 encode/decode (not checked, per the doc's attribute lists). `jit_fx_vs_ideas.md` has no row for this note; it lists `cross_synthesis` only as a source (line 13). No grade changes.
- **Library:** `f_crossover` (built, `docs/f-reference/f_crossover.md`) is the spatial band split the vocoder wants: three bands, signed float32, 13 pix, about 16.5 ms at 1080p per the doc. `f_dynamics` has a sidechain inlet but works per pixel in time, not per band. `f_ks`, `f_vf_fluid` and `f_wave_field` own the only GPU DFT (`src/f_vf_fluid/gen_dft.py`, N = 256 baked in). `f_adapt` (an idea, not built) has a Novelty mode equal to the temporal case of mid/side. No module does anything in the table above.
- **Vsynth:** per the idea note's offline read (not reopened here): `vs_op2`, `vs_blendmode_mixer`, `vs_convolve` (3x3), `vs_filter_hp4x` and `vs_frame_delay` exist and are mostly `@type char`. None is a float32 signed encode, a per-band gain-and-sum, or an FFT.

## Shared decisions (all proposed)

- **S1 Shared Phase 0, offline NumPy, one script (the note's "Suggested first experiment").** (i) spatial vocoder, 3 bands, gain and normalized forms; (ii) phase/magnitude swap with and without a Hann window and per 32x32 tile; plus the mid/side round trip (a few lines). Mirrors land in `tests/modules/<module>/` as the library's tier 1. It needs Matt's go and one real image pair; he picks the pair (Q1). The vocoder and phasemag specs are not worth building until it shows structure transfer on Matt's material.
- **S2 Signed values.** `f_crossover` decided true signed float32 on band outlets (its G6); `f_midside` proposes a menu (signed or mid-gray) because its middle stage is usually a `char` Vsynth chain. A float32-everywhere note (which Vsynth pix are float32 end to end) is shared homework and is not started.
- **S3 The DFT pair (note's Q6).** `f_convolve`, `f_phasemag` and `f_freqshift` all need forward and inverse transforms at 256². Options: (a) each module carries its own chain as `f_ks` / `f_vf_fluid` do, from the shared generator `gen_dft.py`; (b) two modules with a spectrum texture type between them; (c) a shared codebox generator only. The three specs are written to option (a) with the generator shared, because it adds no new texture contract; the choice is Matt's (gate G-cross-synth, Q6) and decides whether the specs' passes become one library function. If (b), a spectrum contract spec (complex, float32, centered or not, which fields are packed) is needed first, like `f_vecfield_type.md`.
- **S4 Grid.** 256² fixed, minify in, magnify out, as in `f_vf_fluid`; a 512² grid is roughly 8 times per pass (inferred from the O(N) loop per axis, unmeasured), so it is out of v1.
- **S5 Packing facts (derived by Claude, checkable in NumPy).** A complex transform is linear. (a) With a **real** kernel shared by all channels (`f_convolve`), two real images can ride one complex field (R in real, G in imaginary) and come back separated, because convolution with a real kernel keeps the real and imaginary parts apart. (b) A per-bin **nonlinear** operation (`f_phasemag`, `f_freqshift`) cannot use that packing without a conjugate-symmetry separation (`X_a(k) = (F(k) + conj(F(-k))) / 2`), so those two are specified luma-only in v1: one real image per complex field.
- **S6 Bypass and conventions.** Every module: `bypass_gate`, source on every outlet, `render_dim` output size, `vs_inState` optional inlets, the Vsynth gain / mix naming, built from `src/<module>/definition.py` (`vsynth-bpatcher` skill). Menu category for all five is a `G-menu` question; not placed.

## Questions that cut across the specs (Matt)

These are the idea note's Q1 to Q6, restated with what each decides. The row for them is `G-cross-synth` in `.specify/gates.md`.

| Q | Decides | Specs affected | Claude's proposal |
|---|---|---|---|
| Q1 | which material (camera, generator, noise, photo) the first experiment uses; band count; envelope widths | vocoder, phasemag | Matt supplies one pair for S1 |
| Q2 | does the vocoder reuse `f_crossover`'s split | vocoder | **Partly answered by the repo**: `f_crossover` now exists (float32, three bands, signed). Proposal: Phase 0's Max look builds from two shipped `f_crossover` instances; the module decides after the first cost figure (two splits are about 33 ms at 1080p by the doc's per-instance figure, inferred) |
| Q3 | mid/side as a mode of `f_adapt` or its own module | midside | its own module, pair-in only; the previous-frame case is a `vs_frame_delay` tap into inlet 1, so no temporal state and no `f_adapt` dependency |
| Q4 | soft 256² convolution acceptable, or render-size crisp | convolve | accept 256², say so in the helpfile |
| Q5 | is the frequency shifter worth a spike | freqshift | spike only, no module until the NumPy result is looked at |
| Q6 | DFT pair shape (a, b or c above) | convolve, phasemag, freqshift | (a) per-module chains from one shared generator |
| N1 | the five module names | all | as in the table |

## Order (Claude's lean; Matt decides)

1. S1 (offline NumPy, no Max). It orders everything else.
2. `f_midside`: cheapest, no dependency, one or two pix.
3. If S1 favors the vocoder: Phase 1 of `f_vocoder` on top of the shipped `f_crossover`. If S1 or Matt favors the reverb look: the shared DFT pass chain for `f_convolve` first, then `f_phasemag` with a different middle stage ("cheap to add once the first exists", per the note).
4. `f_freqshift` only after Q5 and its spike.

One module per Claude Code session, one at a time (one Max, one bench), as with the four earlier modules.

## Corrections made while extracting

- `ideas/cross_synthesis.md` section 2 gave the mid/side decode as `A' = M + 2*(S' - 0.5)` with `S' = 0.5 + (A - B)/2`. That does not invert the encode (A = 1, B = 0 gives M = 0.5, S' = 1.0, A' = 1.5). The correct decode is `A' = M + (S' - 0.5)`, `B' = M - (S' - 0.5)`. Fixed in the note with a dated line; the `f_midside` spec uses the corrected form. Derived by hand here, not yet checked in NumPy (the S1 round-trip test will).

## S1 results (2026-12-09, Claude, offline NumPy; Matt's go; synthetic material, NOT Matt's pair)

Script: `tests/modules/cross_synthesis/spike/s1_cross_synthesis.py`; montages in `scratch/cross_synthesis_s1/` (gitignored). A = shapes, discs and strokes at several scales; B = white grain, or fine stripes plus noise; 256², fixed seed. The numbers are proxies; the "does it look right" judgment is Matt's and is still owed on his own pair (Q1).

- **Vocoder (3 bands, DoG sigmas 1/3/9, envelope blur at 2x sigma): structure transfer holds on this pair.** Envelope correlation with A goes from about 0 (B alone) to 0.98 to 0.99 (gain form) and 0.91 to 0.99 (normalized, eps 0.02) in all three bands. By eye (`vocoder_0.png`), B's grain appears only on A's discs and strokes and is flat gray elsewhere. Findings: the gain form (gain = env_A / mean env_A, clamp 8) overshoots to about -1.8 .. 2.8 on a 0..1 input, so a real module needs a gain scale or output clamp (inferred design consequence). The normalized form is bounded (0.34 to 0.66) but low in contrast and blotchy. Fine detail of B is kept (band correlation with B 0.57 to 0.85).
- **Phase/magnitude swap: no structure transfer shown.** Correlation with the phase source B is 0.01 to 0.14, and with the magnitude source A is -0.14 to 0.48 (global, Hann, 32x32 tiles). By eye (`phasemag_1.png`), the global and Hann versions give blotchy texture with A's stroke direction but not A's layout. The 32x32 tiles version shows A's discs faintly with a visible tile grid. Caveat: B here is noise or stripes, the worst case for phase carrying structure; the classic result (phase dominates structure) is for natural photos, so this says nothing against the idea yet. **A real photo pair is needed before judging phasemag.**
- **Mid/side:** float round trip exact (1e-16). 8-bit M and S' round trip is within 1/255 (max error exactly 1.00/255). Scaling S by 0 gives A' = B' = M. Scaling S by 3 pushes 82% of pixels outside 0..1 (this pair), so an S gain needs a clamp or headroom note in the spec. The note's original decode is confirmed wrong (max error 0.46); the corrected decode in the spec is right.

Gate effect: touches `G-cross-synth` (S1 half done on synthetic material; the Q1 pair and the look are still Matt's). Vocoder and `f_midside` are justified to proceed to Phase 1 if Matt agrees; phasemag, convolve and freqshift wait on a real pair.

### S1 addendum: real pair (2026-12-09, Matt's OK for "nasa and gravel"; Claude, offline)

Inputs, downloaded by hand into `scratch/cross_synthesis_s1/inputs/` (gitignored), both from Wikimedia Commons, both marked Public domain there: "Commander Eileen Collins - GPN-2000-001177.jpg" (NASA portrait, 2615x3269, 1.2 MB) and "Bluemetal coarse granite gravel texture.jpg" (2560x1920, 1.1 MB). Gray, square-cropped, 256². Montages: `vocoder_real.png`, `phasemag_real_*.png`.

- **Phase/magnitude swap works on real material** (the synthetic result above was the worst case). Magnitude of gravel with the phase of the portrait: the portrait is clearly recognizable (face, helmet ring, shuttle) with gravel-like grain. Correlation with the phase source is 0.62 (global), 0.32 (Hann), 0.09 (32x32 tiles); with the magnitude source about 0. The phase source carries the structure, as expected. By eye the Hann version has the best look (smooth fall-off, no tile grid); global is the sharpest; the 32x32 tiles version is washed out with a visible tile grid (inferred: per-tile DC removal; needs another design if tiles are wanted).
- **Vocoder on the real pair is weaker than on the synthetic pair.** Envelope correlation with A rises from about 0 to 0.87 (gain) and 0.87 to 0.92 (normalized), against 0.9 to 0.99 before. By eye the portrait's layout shows only as a fade of stone detail with soft blur patches; the gravel's coarse structure (the residual and the sigma-9 band, both kept from B) dominates. Normalized form has a usable range (-0.09 to 1.05). Inferred: more bands or a larger top sigma would let A's layout through; not tried.
- **Mid/side on the real pair:** float exact; 8-bit round trip within 0.50/255; a 0.9% "outside 0..1" count at S x1 is float noise on saturated pixels (portrait whites), not a decode error (inferred); S x3 pushes 52% outside.

Effect on the order: phasemag is now justified to spec further (single global or Hann variant, not tiles); the vocoder needs a look at more bands before Phase 1. `f_midside` is unaffected.

### Decisions and S1b (2026-12-10)

- **Matt, on seeing the labeled S1 pictures:** `f_phasemag` offers **global and Hann** (not tiles). The module is mixer-shaped: two texture inlets (A magnitude, B phase), one outlet. Whether it also has an A-to-B hybrid amount control is not yet decided.
- **S1b, more vocoder options (Claude, offline; script `tests/modules/cross_synthesis/spike/s1b_vocoder_variants.py`, montage `scratch/cross_synthesis_s1/vocoder_variants_real.png`, gitignored).** Real pair, portrait A / gravel B. Six bands (sigma 1 to 32) instead of three changed the look very little (envelope correlation with A 0.70 to 0.88 per band, against 0.87 for three bands). Taking the lowpass residual from A instead of B raised correlation of the output with A from -0.05 to +0.25 (gain) and +0.40 (normalized), and with B it falls from 0.83 to 0.54 to 0.70; by eye the portrait is still not recognizable in any variant. Inferred, not tested: the vocoder transfers A's local contrast (edge energy), and a face is mostly smooth tone, so band count is not the lever; a tonal transfer (A's luma modulating B's detail) would be a different operation, close to a masked blend. Vocoder stays parked unless Matt picks a direction.
- **Matt, later 2026-12-10:** the vocoder reading as a lowpass mask is useful. A new module `f_blend` (Photoshop/Affinity blend modes missing from `vs_blendmode_mixer` and jit.fx `co.*`, float32) is wanted, per `ideas/blend_modes.md`; band-split-then-blend belongs with these cross-synthesis specs. Neither is specced yet.
