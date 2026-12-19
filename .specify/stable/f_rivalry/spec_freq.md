# Spec: f_rivalry Frequency mode (competition between Fourier bins; a second mode beside Seamless)

_Created: 2026-12-18 (Claude, offline). **Status: draft, Q1 to Q8 accepted (D1), Per channel chosen (D2); mirror done (tasks_freq T002); nothing built.** Matt, chat 2026-12-18: per-frequency "is also a mode of rivalry", then "skip the readmes etc and work on per-frequency". Idea note: `ideas/rivalry_beyond_the_mask.md` ("NumPy spike 2" and "NumPy spike 3: taming per-frequency rivalry"; spike script `ideas/rivalry_freq_tame_spike.py`). Sibling spec: `.specify/stable/f_gradmix/spec.md` (Seamless, built, D4). Module spec: `spec.md` (this folder)._

Today `f_rivalry` is a mask by construction: at every point the picture is a straight mix of A and B. Seamless rebuilds the same mix without hard edges. **Frequency** changes what competes: the competing cells are the Fourier bins of the two pictures, not pixels. A bin that A wins takes A's magnitude with B's phase (and the reverse where B wins), so the picture is never a pixel selection: structure from one picture is carried by the other's detail, and the arrangement slowly changes as dominance flips from bin to bin.

## Decided

- **D2 (Matt, 2026-12-18), after the Luminance mirror result** (mean luma distance from the A..B interval 0.047 and 0.009, below story 1's 0.1): "per channel". **This supersedes Q3's Luminance-first recommendation.** Per channel is the first build: the three color channels compete through ONE weight over frequency (shared) and are crossed separately. Mirror result (offline, Claude, 2026-12-18, `tests/logs/20261218-173730-offline.log`): mean RGB distance from the A..B segment 0.166 (noise/rings) and 0.110 (gradient/bars), so story 1's 0.1 is met on both pairs; the "correction on the 50/50 mix" form (the Seamless final stage) and the "hybrid itself" form differ by about 0.004, so the final stage stays the Seamless one. Cost grows: two forward passes (three packed fields), one inverse (two), so six transform stages instead of four; the NF-001 estimate moves from about 5 ms to roughly 6 to 7 ms, **likely over the 5 ms line (inferred; the bench decides)**. Luminance stays available as a Color setting, the cheap one, with its weaker effect.
- **D1 (Matt, 2026-12-18)** "Accept all": Q1 to Q8 as recommended (state reused as a 256 x 256 spectrum with an equal-drive Param; the 128-across mirrored grid; Luminance first; one `mode` menu Pixels / Seamless / Frequency replacing the Seamless on/off menu; out1 the frequency weight picture; Soft 0.8 and sigma 3 fixed; the existing seed; menu item "Frequency"). The notebook cell, helpfile and README stay out of scope for now (Matt, same day).

## What was asked for

Matt, 2026-12-18, on the non-mask options: "the ideas here that seem most unique are the ones not related to masking"; then "Tame per-frequency first"; then, after Seamless was settled as a rivalry mode, "per-frequency is also a mode of rivalry" and to work on it next.

## Overlap check (2026-12-18, offline)

- f_: `docs/f-reference/module-inventory.md` (read earlier the same day). `f_phasemag` is the one-shot version: A's magnitude with B's phase, per bin, gray, no dynamics (its reference doc and spec are the source of the "crossed" idea). `f_crossover` splits by frequency band with fixed bands. `f_convolve`, `f_vf_fluid` use the same DFT stages. Nothing in f_ makes the *choice* between pictures per frequency by a competition that changes over time. The operator "crossed magnitude and phase" exists (`f_phasemag`); what is new is its weight from rivalry's dynamics.
- jit.fx: no row (`jit_fx_vs_ideas.md` unchanged). Paused modules left out.

## What the spike found (offline, Claude, 2026-12-18; one run, synthetic noise/rings and gradient/bars pairs, never seen in Max)

The recipe that worked ("V4e crossed", `ideas/rivalry_beyond_the_mask.md`): **equal drive** (every bin gets the same input, the competition alone decides; a picture-dependent drive made the louder picture win nearly everywhere), **mirror padding** to twice the size before the transform (no edge crosses), **weights over frequency widened (Soft 0.8) and Gaussian-smoothed (3 bins)**, crossed magnitude and phase, then each color channel's spread set to the mean spread of the two pictures and clipped to 0 to 1. Result: distance from the A to B line 0.26 and 0.32 (a mask is 0), change between snapshots 0.25 and 0.30, A leads 48% of bins. The plain version (a mask in frequency) collapses to a crossfade once tamed, so only the crossed version is specified. Not tested: real photographs, other seeds, the dials' effect on a frequency grid, a coarser competition grid.

## Proposed shape (recommendations; Q1 to Q8 below)

- **State.** The mode reuses rivalry's one state texture, **square, 256 x 256**, read as the spectrum with DC at the centre (fftshifted) instead of as picture cells. The step stages run unchanged except that **the drive is equal** (new Param on the step codebox), so Rivalry, Adapt, Coupling, Noise, Balance and Rate keep their meanings, over frequency instead of space. Coupling spreads dominance to neighboring bins (it makes the weight smooth, which the spike needed).
- **Pictures in.** A new stage reads A and B at the 256 grid **mirrored** (the picture reduced to 128 across, then mirrored to 256), as luma first (Q3), packed A + iB in one complex field.
- **Per bin.** One forward chain (fx, fy). A per-bin stage separates the two spectra by Hermitian symmetry (reads bin k and bin -k), makes the weight from the state (widened, smoothed), and forms crossed magnitude and phase: `|F| = w |A| + (1 - w) |B|`, phase = the normalized mix `(1 - w) A/|A| + w B/|B|`. One inverse chain (iy, ix) returns the real picture.
- **Out.** The seam stage's magnify reads the inner 128 x 128 quarter of the result, the spread is normalized to the pictures', clamped, and out0 is that picture (soft by construction, 128 across). out1 is the weight over frequency as a picture (the spectrum map), labeled as such (Q5).
- Frequency mode and Seamless are exclusive (a menu `mode`: Pixels, Seamless, Frequency; Q4).

## User stories

### 1. A picture that is neither pixel's choice (P1)

With two pictures patched and Frequency on, out0 is a picture whose structure comes from one picture and whose detail from the other, changing slowly. **Independent test:** the mirror: mean distance from the A to B line is well above a mask's (0) on the spike's pairs, and over 200 steps the picture changes (mean change above a floor) and is not stuck on one picture (A leads between 20% and 80% of bins). **Verify:** test: `tests/modules/rivalry/` mirror for the frequency step; manual: look in Max.

1. **Given** Frequency on and two patched pictures, **When** it runs, **Then** out0 is not a pixel mix of the two (distance from the line above 0.1 on the test pairs).
2. **Given** Rivalry at 0 (a steady blend), **When** it runs, **Then** the weight is 0.5 everywhere and out0 is the 50/50 crossed picture, constant.
3. **Given** Rate 0, **When** time passes, **Then** the picture holds.

### 2. Dials mean what they do now (P1)

Rivalry, Adapt, Coupling, Noise, Balance, Rate and Reset act on the competition between bins as they do between pixels. **Verify:** test: the mirror's step with equal drive equals today's step at luma 1; manual: dial sweep in Max.

### 3. No picture edges, no leaking range (P2)

The mirrored grid removes edge crosses; the result is normalized and clamped. **Verify:** test: seam energy ratio near 1 (the spike's measure), range inside 0 to 1.

### 4. Leaves everything else alone (P1)

With the mode off nothing changes: the stages do not run and the other views are the same. **Verify:** test: `bench_rivalry.py` and the module contract bench stay green; command: `tests/bench.sh -q tests/contracts/bench_modules.py` with `BENCH_MODULES=f_rivalry`.

## Requirements

- **FR-001** A menu `mode` (Pixels, Seamless, Frequency) replaces the Seamless on/off menu; Pixels is today's behavior (message `mode`; Seamless's own `seamless` message may stay as an alias). Color (Per channel, Luminance) and Mix apply to Seamless and Frequency alike where they make sense.
- **FR-002** In Frequency mode the state grid is 256 x 256 regardless of Cells and the render aspect; a change of mode restarts it (as a change of Cells does).
- **FR-003** The step with equal drive: the picture-luma term is ignored (a Param on the step codebox); the rest of the step is unchanged, so with `src_a = src_b = 0` the existing step is the equal-drive step and the mirror needs no new competition code.
- **FR-004** The weight over frequency is `smoothstep` of A - B widened by a fixed 0.8 (Soft's own value is for pixels) and Gaussian-smoothed with sigma 3 bins, made Hermitian (symmetrized about DC) so the output is real.
- **FR-005** Crossed magnitude and phase per bin as above, with `eps` guards on both normalizations (the `f_phasemag` G3, G4 values) and the DC bin kept (the mean follows the weight).
- **FR-006** Pictures enter reduced to the grid and mirrored to a square; the result's inner quarter is the picture. Alpha 1.
- **FR-007** Normalization: per color channel, the result's spread is set to the mean spread of the two reduced pictures, its mean kept, then clamped 0 to 1.
- **FR-008** out1 in Frequency mode is the weight over frequency (DC centered), white where A leads, labeled in the reference doc and helpfile; bypass blacks both outlets as today.
- **NF-001** The extra stages are reported at 1080p. The line is 5 ms for the extra alone (D5 of `.specify/stable/f_gradmix/spec.md`, Matt). Inferred: about 4 DFT stages (one forward pair, one inverse pair) at about 0.5 ms, up to 4 step stages at about 0.25, the picture stage (about 0.8 as `gmd`), the per-bin stage (about 0.3), the final stage (about 0.8): about 5 ms, close to the line.
- **NF-002** No state beyond the existing; no new inlets.

## Edge cases

- A and B identical: the weight is irrelevant, the crossed picture is the picture (checked in the mirror).
- One picture unpatched: it is the built-in grating, as now.
- Cells below 256 or above: ignored in this mode (the grid is 256), documented.
- A flat picture (no spectrum): the phase normalization's guards give zero, not NaN.
- Fast Rate with Coupling 0: bin-level speckle becomes grain across the picture (inferred; to look at).

## Open questions (all accepted as recommended, D1, 2026-12-18)

- **Q1 State.** Recommend reusing rivalry's state texture as the spectrum (square 256, DC centered) with an equal-drive Param on the step codebox. Alternative: a second state loop (eight more stages) so the picture-space state stays alive: more cost and wiring, no benefit unless both run at once.
- **Q2 Padding and resolution.** Recommend the 128-across mirrored picture on the 256 grid, so the result is soft (128 across), because a 512 padded grid costs about 8 times the transform stages (inferred from the direct-sum cost). Alternative: a smaller render of the result only. A sharper result needs a different solver.
- **Q3 Color.** (Superseded by D2: Per channel first.) Recommend Luminance first: the frequency competition runs on luma, the chroma is the plain 50/50 mix's, so one forward and one inverse chain serve (about half the cost of per channel). Per channel (the spike's look) needs three channels packed, about twice the transforms, and would likely pass the 5 ms line.
- **Q4 Mode control.** Recommend one `mode` menu (Pixels, Seamless, Frequency), replacing the Seamless on/off menu (a rename of a control just added; the `seamless` message stays).
- **Q5 out1.** Recommend the frequency weight picture (the spectrum map) as out1 in this mode. Alternative: black, or the pixel dominance of the plain mix (there is none; inferred meaningless).
- **Q6 Fixed constants.** Recommend Soft 0.8 and sigma 3 fixed for this mode, as the spike chose; Soft keeps its pixel meaning. A dial later if they matter.
- **Q7 Seed.** Recommend the existing random seed (small random dominance); for Frequency a structured start (low frequencies to A, high to B) is a later option.
- **Q8 Name.** "Frequency", menu item; the notebook cell's `show`/mode option is a later step.

## Out of scope

Per-channel color first build (Q3); a sharper result than 128 across; a separate module; the plain mask-in-frequency version (collapses to a crossfade once tamed, per the spike); the notebook cell, helpfile and README (Matt, 2026-12-18: skip them for now).

## Gates

- `P-cost-over`: touched if the measured extra passes 5 ms (NF-001; the estimate is near it).
- `G-menu`: no new module, no new entry.

## Sources

- Idea note: `ideas/rivalry_beyond_the_mask.md` (its Sources list carries here); spike script `ideas/rivalry_freq_tame_spike.py` (own, read 2026-12-18).
- `.specify/stable/f_gradmix/spec.md`, `plan.md`, `tasks.md` (own, 2026-12-18): the transform stages, the seam stage, the cost line.
- `docs/f-reference/f_phasemag.md` (own, read earlier in this session): crossed magnitude and phase, the eps guards.
- **From model memory, not checked:** that two real signals can be carried in one complex transform and separated by Hermitian symmetry; the Gaussian smoothing and mirror padding as standard remedies for edge leakage and ringing.
