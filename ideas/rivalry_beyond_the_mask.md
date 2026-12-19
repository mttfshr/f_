---
theme: simulation
status: research
checked: 2026-12-18
summary: What f_rivalry could do beyond a self-switching mask. 2a is f_blend's Color mode. Non-mask options run in NumPy: gradient-domain looks best, per-frequency tamed to a workable recipe, bistable palette needs retuning. Nothing built or seen in Max.
axes: derived, emergent, percept, field
---

# Rivalry beyond the mask

_History: 2026-12-18, Claude with Matt in chat, after Matt looked at the `rivalry` notebook cell and said `f_rivalry` reads as a masking composite, not as showing one pixel or the other. Matt asked for adjacent terrain, picked direction 1 (hybrids) as most interesting, and asked about a vecfield and a tensor outlet. Written offline from the mirror (`tests/modules/rivalry/rivalry_mirror.py`), `docs/f-reference/f_rivalry.md` and `module-inventory.md`. Nothing here was built or seen in Max; the view options in direction 1 were then run in NumPy the same day (section "NumPy spike"); the rest is inferred, not tried._

## Question

`f_rivalry` mixes picture B and A per point by who is dominant (`mix`, a smoothstep of A - B, widened by Soft). On a screen that is a masked composite, and its mask is a running system (mutual inhibition, slow adaptation, neighbor coupling, noise). Is there nearby ground where the two pictures interact in more than the mask, and what would an extra outlet add?

## Answer / Gist

Matt's reading is right: as a picture, rivalry here is a mask by construction. A display cannot do the real thing (a different image per eye, mixing in perception), so a per-point selection is the only form it can take. The module's own content is the mask's dynamics, and its dominance outlet (out1) is the cleanest view of it. How sure: high for the mask reading (it follows from `view()` in the mirror, which blends by one weight per point); the designs below are sketches.

### Direction 1: the pictures interact (Matt's pick)

1. **Adaptation that changes the picture (cheapest).** The state is already `[A, B, hA, hB]` (activity and adaptation per picture), and the view stage reads only A - B (inferred from `view()` in the mirror). The tired winner could lose contrast or saturation in proportion to its adaptation, so the picture shows the fatigue and the loser returns from rest, closer to an afterimage than to a switch. Change is in the view codebox only; no new state, no stepper change.
2. **PARKED by Matt 2026-12-18 (spec_hybrid.md; use `f_blend` Color). Hybrid percept in the mixed zone. (Correction 2026-12-18, Matt: "this reads like a blend mode": 2a is `f_blend`'s Color mode, W3C, with the leader as the base; the part `f_rivalry` would add is only the dominance gate. See `.specify/stable/f_rivalry/spec_hybrid.md`.)** Where neither picture dominates (|A - B| small) the output uses a hybrid operator instead of the linear mix: A's luminance with B's chroma, or A's low spatial frequencies with B's high. Plain rivalry papers describe fused and piecemeal percepts; this is the picture-side version. View codebox only; the split can reuse the `f_crossover` blur-ladder idea. Overlaps `f_phasemag` (magnitude of one picture, phase of the other) in spirit, not in code.
3. **Competition per channel or band (heavier).** Run separate dominance states for luminance and chroma, or per spatial-frequency band, so A's edges can beat B's color at one point. Needs more state (an extra texture per channel or band) and more steps, so a stepper change and a new bench. Cost is inferred to scale with the number of states.
4. **Orientation-selective competition (heavier).** Competition between oriented features, tied to the gratings. Parked as a thought, not a design.

### Direction 2: dominance as a signal for other modules

- **Gradient of dominance as a vecfield:** available today by patching out1 into `f_vf_fieldmap` (any scalar texture to a vecfield by central difference). An outlet that only did this would duplicate a chain.
- **Wave-direction vecfield: also available by a chain, correcting what I said in chat earlier.** I first said nothing downstream could recover the direction of travel from the picture. That was wrong for a temporal consumer: `f_vf_lk` (Lucas-Kanade motion between frames, module-inventory row) takes a moving texture and returns a per-pixel motion field and confidence, and the dominance map is a moving texture. So out1 into `f_vf_lk` should give the direction the patch edges travel. Inferred, not tried in Max: patch edges are smooth, which suits Lucas-Kanade, but the aperture problem and the speed of flips may limit it (the module handles the aperture problem and reports confidence).
- **Where a built-in wave vecfield would still earn an outlet:** only if the chain proves too noisy, or if the step knows which neighbor caused a flip (exact, free of estimation error). That is a stepper change (an extra state channel) and needs a spec and a bench. Not recommended until the chain has been tried.
- **Tensor outlet: little added.** A structure tensor of the dominance map is what `f_tf_tensormap` computes from any scalar texture (raw and packed outlets, with `f_tf_glyph` as the debug view). A built-in outlet would only save a patch cord. It would matter only if the model kept its own anisotropy (neighbor coupling stronger along one axis, so patches stretch into stripes); that is a model change, and a tensor would be how to steer it.

### Directions 3 and 4 (set aside for now, with reasons)

- **N-way competition (3 or more pictures):** the same math extends to a winner-take-all among N; it reads less like a composite because there is no single "other" picture. Set aside: Matt chose direction 1.
- **Competition inside one picture (a picture against its own rotated or displaced copy):** lands in the interference and moire family. Set aside.
- **Stereo pair of outputs (one picture per eye):** the only way to give a viewer real rivalry, for a two-projector or headset setup; an output mode, not a new module. Set aside.

**Order if any of it is built:** 1 (adaptation shows in the picture) and 2 (hybrid in the mixed zone) first, both in the view stage; then try `f_vf_lk` on out1 before considering any wave outlet.

## NumPy spike (2026-12-18, Claude offline, Matt: "numpy first")

`ideas/rivalry_hybrid_spike.py` steps the mirror unmodified for 400 steps (128 cells, default dials, two picture pairs at
192 x 192: smooth noise against rings, gradient against bars) and then draws five variants from the same state: the
baseline mask, the tired winner (1), a luminance and chroma hybrid (2a), a low and high spatial frequency hybrid (2b,
Gaussian sigma 6 texels), and 1 + 2b. Outputs in the gitignored `scratch/experiments/rivalry_hybrid/` (`sheet.png`, `results.json`).
Measure: each output color's distance from the straight line between the two source colors at that point (a mask or plain
blend lies on it, distance 0). Observed (offline, numbers from one run, one seed, 400 steps):

| Variant | Mean distance (noise/rings, gradient/bars) | Share of points > 0.05 | Outside 0 to 1 |
|---|---|---|---|
| baseline mask | 0, 0 | 0, 0 | no |
| 1 tired winner | 0.078, 0.132 | 0.67, 0.81 | no (0.09 to 0.9) |
| 2a luma and chroma | 0.063, 0.052 | 0.46, 0.38 | yes (-0.14 to 1.19) |
| 2b low and high freq. | 0.032, 0.019 | 0.27, 0.13 | yes (-0.17 to 1.17) |
| 1 + 2b | 0.084, 0.135 | 0.71, 0.81 | no |

At default dials 45 to 67% of the frame is in the mixed zone (weight between 0.1 and 0.9), because Soft 0.3 makes wide
edges; the baseline still reads as a mask because even there it is a straight mix.

What the run says (observed numbers, with the reading inferred):

- **The tired winner is mostly a global dulling, not a local effect.** Adaptation settles to nearly the same level everywhere
  (hA mean 0.09, 99th percentile 0.19), so the fade scaled to that range dulls the whole picture to 0.1 to 0.9 and the
  distance is large and uniform. It does not say "this patch is tired". A local version would scale by how far a point's
  adaptation is above its neighbors, or only during a flip; not tried.
- **2a is visibly stronger than 2b at the same mixed-zone weight.** Luma from the leader and chroma from the other
  gives clear color-shifted patches; the frequency hybrid at sigma 6 is subtle (mean 0.02 to 0.03) on these pictures and
  depends on the pictures having detail at different scales (the bars and the gradient give it little).
- **Both hybrids overshoot 0 to 1** (down to -0.17, up to 1.19): the added detail or chroma needs a clamp or a
  soft limit in the codebox, or the module's outlet range is exceeded.
- **None of them remove the mask.** Patch edges still show where dominance flips; the hybrids add color inside and along
  the edges. A still cannot show whether they feel less like a composite over time (flips, fades resetting); that is a look
  in Max or a clip.

Recommendation (inferred): if one is built, take 2a (luma and chroma, clamped), with the fade made local or dropped; test
2b only with pictures that have detail at two scales. All of it is view-stage work (the `f_rivalry` stepper is unchanged).

## NumPy spike 2: rivalry that never selects a pixel (2026-12-18, Claude offline; Matt: "the ideas here that seem most unique are the ones not related to masking", then "include bistable palette")

`ideas/rivalry_nonmask_spike.py` (outputs in the gitignored `scratch/experiments/rivalry_nonmask/`: `sheet_freq.png`,
`sheet_grad.png`, `sheet_palette.png`, `results.json`) steps the mirror's `step` unmodified on a different grid, on the same two
picture pairs. One run, one seed, still frames and a few snapshots; none seen in Max. The off-line distance is as above (0 for any
mask or plain blend).

| Idea | What competes | Output | Mean off-line distance | Share > 0.05 | Range |
|---|---|---|---|---|---|
| per-frequency, mask in frequency | the 192 x 192 Fourier bins of A and B | inverse transform of the winning bins | 0.14 to 0.22 (noise/rings), 0.06 to 0.29 (gradient/bars) | 0.9 to 0.99 (one early frame 0.31) | -0.6 to 1.7 |
| per-frequency, magnitude and phase crossed | the same bins; magnitude follows dominance, phase follows the other | inverse transform | 0.26 to 0.40, 0.55 to 0.59 | 0.97 to 1.0 | down to -5.9, up to 13.9 |
| gradient-domain winner | pixels (128 cells); dominance weights the two pictures' gradients | periodic Poisson solve of the mixed gradient | 0.11 to 0.12, 0.17 to 0.20 | 0.84 to 0.98 | -0.28 to 1.54 |
| bistable palette (K = 5) | K palette colors per pixel, K-way inhibition with adaptation | the winning color | not on a line (one picture) | n/a | 0 to 1 |

What the run says (numbers observed; the reading of the sheets is inferred, from my own look):

- **Per-frequency rivalry does leave pixel space**: the output changes a lot between snapshots (mean absolute change 0.11
  to 0.18) and no pixel is chosen from a picture. It also rings: the sheet shows ghosted checker and star artifacts on the
  gradient and bars pair, and the crossed magnitude and phase variant leaves the 0 to 1 range by a wide margin (-5.9 to 13.9),
  so it needs normalizing before it is anything but noise. On the rings pair the early frames are the more interesting
  ones: the picture drifts between a ring structure and a blurred hybrid, which reads as a change of scale, not of place.
  Bins where A leads: 27% and 7% at the last snapshot (one picture wins most of the spectrum under the default dials,
  because the log magnitude of its strong low bins drives harder; the drive scale is an untuned choice).
- **Gradient-domain is the cleanest look.** Seam-free, no patches; the edges come from whichever picture leads and the color
  fields relax smoothly between them (so colors shift, e.g. the bars' hues take on tints of the other picture). Hard (Soft 0)
  and soft edges give nearly the same distance (0.124 against 0.111), because the solve smooths them. It overshoots a little
  (-0.28 to 1.54; clamp). Cost shape (inferred, not measured): one forward transform per color channel to take the
  divergence and one inverse after dividing, per frame, at the render size; `f_phasemag`'s 256 x 256 transform shows the
  infrastructure exists.
- **Bistable palette needs retuning before it is rivalry.** At the module's default dials the K-way version is mostly a
  posterized copy of the picture (12 to 17% of pixels change winner in 20 steps, concentrated at region edges and in speckled
  contested zones; the dials barely change this because the picture-closeness drive dominates). Weakening that drive
  (0.25, then 0.1 of the module's own input sensitivity) raises the flip share to 27 to 33% and then 59 to 61%, but the flips are
  salt-and-pepper speckle, not coherent patches: the neighbor coupling (the module's, 0.3 in model units) is too weak for five
  competitors. It would need stronger coupling or a different update. As it stands it is not a convincing generator.

Order, inferred: gradient-domain first (a clean look with one extra FFT pair), per-frequency second if the ringing and range
can be tamed (a window on the transform, as `f_phasemag` has a Hann option), the palette last (it needs a model change, and it
is a generator more than a mixer, so a new module and not a view option). None of this touches the existing step.

## NumPy spike 3: taming per-frequency rivalry (2026-12-18, Claude offline; Matt: "Tame per-frequency first")

`ideas/rivalry_freq_tame_spike.py` (gitignored outputs in `scratch/experiments/rivalry_freq_tame/`: `sheet_plain.png`,
`sheet_crossed.png`, `results.json`) adds one change at a time to spike 2's per-frequency rivalry and measures each on both
picture pairs at the last snapshot (one run, one seed; not seen in Max):

| Step | What changes | What the run showed (noise/rings, gradient/bars) |
|---|---|---|
| V0 | baseline (spike 2) | crossed range -0.7 to 1.8 and -5.3 to 12.2; A leads 27% and 7% of bins |
| V1 | mirror the picture to 2N x 2N before the transform | edge-cross artifacts fade; A leads 37% and 8%; crossed range still -8.6 to 21 on the bars pair |
| V2 | drive per bin = each picture's share of the two log magnitudes | not enough: the louder picture still wins; on the bars pair A leads 0% (plain output is B, distance from the line 0.002) |
| V2e | **equal drive** (the content is ignored; the competition decides) | A leads 35% of bins on both pairs; the picture still changes (0.20 and 0.30 between snapshots) |
| V3 / V3e | weights over frequency widened (Soft 0.8) and Gaussian-smoothed (3 bins) | with V2 the plain version collapses to a copy of one picture or a crossfade (distance 0.007 to 0.036, change 0.05); with V2e the crossed version keeps change 0.21 to 0.28 and the range narrows (-0.26 to 1.21 on the rings pair) |
| V4 / V4e | spread of each color channel set to the mean spread of the two pictures, then clipped | the shown picture is in 0 to 1 by construction; crossed distance from the A to B line 0.26 and 0.32, change between snapshots 0.25 and 0.30 |

What this says (numbers observed; the reading of the sheets is inferred):

- **The recipe that works is crossed magnitude and phase, equal drive, mirror padding, smoothed weights, normalized and clipped
  (V4e crossed).** The rings pair gives a soft hybrid image where ring structure and color blobs trade places without edge
  crosses; the bars pair keeps recognizable colored bands with a checker ghost, much closer to the pictures than V0's
  mess. Some star-shaped leakage and diagonal hatch remain on the bars pair (inferred: periodic structure that the
  phase of one picture and the magnitude of the other do not cancel).
- **The plain version (a mask in frequency) is not worth it once tamed.** Smoothing the weights turns it into an average:
  distance from the line 0.03 to 0.07, change 0.05 to 0.08. The crossed version is the interesting one.
- **Equal drive is the key fix for balance.** A bin's picture-dependent drive made the louder picture win nearly
  everywhere (the same reason as in spike 2); the competition decides only when the content's pull is removed. The cost is
  that the picture's own spectrum no longer steers anything except through magnitude and phase in the mix.
- **Cost shape (inferred, not measured):** with padding the transform is 2N x 2N per color channel, two forward (A and B) and
  one inverse per frame, plus the competition on a 2N x 2N grid (384 x 384 here; larger than the module's 256 cells). A coarser
  competition grid, upsampled, is a way to cut the step cost and was not tried.
- **Not tested:** real photographs (the pairs are the library's synthetic sources), a different seed, a different Gaussian width
  or Soft, and the effect of the dials (Rivalry, Adapt, Coupling) on this grid.

Order, inferred: gradient-domain first, tamed per-frequency second; either would be a new module, since the module's
step is on the picture grid and these run on a different grid.

## Decision (Matt, 2026-12-18): both are modes of `f_rivalry`

Matt said the gradient-domain rebuild is "a mode inside rivalry" (spec `.specify/stable/f_gradmix/spec.md` D4) and then that per-frequency "is also a mode of rivalry". Neither becomes a separate module. Consequence worth keeping: **both modes need the same 256 x 256 transform chain** (forward pair, a per-bin stage, inverse pair), so the stages written for the gradient-domain mode (`src/f_gradmix/gen_dft.py` output) are the shared part, and the per-bin stage is the only thing that differs (a divide by the Laplacian symbol for gradient-domain; the crossed magnitude/phase competition of the tamed recipe for per-frequency, which also needs mirror padding to 2N x 2N and a smoothing of the weights over bins). Per-frequency's competing state would live on the 256 grid in Fourier space, a second state texture beside rivalry's cell grid; that is a larger change than the gradient mode (state, not only a view) and is not specced. Not built; per-frequency has no task yet. Recorded by Claude, 2026-12-18.

## What already overlaps

Checked in `docs/f-reference/module-inventory.md` on 2026-12-18; `jit_fx.md` was searched for rivalry, hybrid and blend words and has nothing that does this (its blends are fixed mixes: `alphablend`, `tr.xfade`). `jit_fx_vs_ideas.md` was not changed: no grade moves.

- `f_rivalry`: the mask and dominance outlet this builds on.
- `f_phasemag`: magnitude of A with phase of B (a Fourier hybrid); the closest "hybrid of two pictures", but a one-shot transform, not a dynamic one.
- `f_crossover`: splits a picture by spatial frequency (the band split in directions 1.2 and 1.3).
- `f_blend`: 18 modes **including Hue, Saturation, Color and Luminosity (modes 14 to 17, W3C)**; 2a is Color with the leader as the base. It has no dominance state, so the gate is the only new part. The first version of this note listed it as having "no dynamic dominance" and missed that the operator itself is there (corrected 2026-12-18 on Matt's observation).
- `f_vf_fieldmap`, `f_vf_lk`, `f_tf_tensormap`, `f_tf_glyph`: the chain that already turns out1 into a gradient field, a motion field and a tensor.
- `f_gs`, `f_fn`, `f_cgl`: other self-running media on a grid; dominance here is a near-binary choice with a slow variable, theirs is a continuous state.
- `f_vf_advect`, `f_vf_warp`, `f_vf_prism`: consumers of a vecfield (content flowing with dominance waves).
- Earlier note: `rivalry.md` (the built module); `f_adapt.md` (temporal adaptation, the sibling idea).

## Gates touched

None. A change to the step (direction 1.3, a built-in wave outlet) would reopen `f_rivalry`, which is built and closed; a view-only change (1.1, 1.2) would need a rebuild and the module's benches re-run. `P-pattern-gen` (further generators) is the nearest row; its tripwire (Matt wants another generator) has not fired for this.

## Open questions

- Does `f_vf_lk` give a usable wave direction from out1 in Max? (Inferred only.) A one-minute patch tests it before any outlet is designed.
- For 1.2, which hybrid reads best: luminance and chroma, or low and high spatial frequency? Needs a NumPy look, as the `f_rivalry` constants were chosen in its mirror.
- Does 1.1 (the tired winner fading) fight the existing balance dial, or make Rivalry's "stuck" end look broken? The spike shows it would dull the whole frame, so a local form is needed first.
- The rivalry model itself is from memory (mutual inhibition, adaptation, noise, coupling) and was not checked against a source; whether anyone has built the same combination was not checked.

## Sources

- Matt, chat 2026-12-18: the mask observation, the direction pick (1), the vecfield and tensor questions.
- `ideas/rivalry_freq_tame_spike.py` (our own, run 2026-12-18; imports `rivalry_nonmask_spike.py`). Took: nothing outside the repo.
- `ideas/rivalry_nonmask_spike.py` (our own, run 2026-12-18; imports `rivalry_hybrid_spike.py`, the mirror and `sources.py`). Took: nothing outside the repo.
- `ideas/rivalry_hybrid_spike.py` (our own, run 2026-12-18; imports the mirror and `build/notebook/runtime/sources.py` for the pictures, scipy's Gaussian filter for 2b). Took: nothing outside the repo.
- `tests/modules/rivalry/rivalry_mirror.py` and `docs/f-reference/f_rivalry.md`, read 2026-12-18 (our own code and doc). Took: the state layout and how the view mixes.
- `docs/f-reference/module-inventory.md`, read 2026-12-18 (our own doc). Took: the overlap list above.
- Model memory, not checked: gradient-domain compositing as a Poisson solve of a mixed gradient field (the idea of Perez, Gangnet and Blake, "Poisson image editing", 2003, recalled, not opened; the periodic Fourier solve is a standard technique), and k-means for the palette. That rivalry papers describe fused and piecemeal percepts and travelling dominance waves; the Lucas-Kanade aperture-problem behavior as it bears on patch edges; that a different image per eye is what makes rivalry perceptual. No outside source was opened.
