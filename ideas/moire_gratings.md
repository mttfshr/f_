---
theme: simulation
status: building
checked: 2026-12-20
summary: Two threads. Layer moiré only earns a module as an encoder plus matching revealer (hidden image, barrier animation, magnifier); the Talbot carpet (f_talbot) is checked offline and has a draft spec, `.specify/paused/f_talbot/spec.md`. Nothing built.
axes: authored, derived, light, field
---

# Moiré and Talbot carpets

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Waves and interference) so it shows on the idea map; the survey keeps the framing and the comparison. **2026-12-20, Claude with Matt in chat:** Matt asked to develop it, steered thread 1 toward encoded layers (slit and zoetrope animation, hidden images; see "Direction"), then asked to flesh out `f_talbot` (thread 2); its facts were checked offline in a throwaway NumPy script. Done offline: the repo notes and reference docs named below were read; the mechanism sections are worked out from model memory in my own words. Nothing was built, run or seen in Max. The only numbers computed are the ones under "Checked offline" in thread 2. Everything marked (inferred) is reasoning, not observation._

## Gist

The note holds two phenomena that the survey filed together because both are "patterns from periodic structure". They have different mechanisms, different overlaps and probably different answers, so the useful move is to treat them as two threads:

1. **Layer moiré**: two periodic layers (lines, dots, rings) combined by a nonlinear step show a coarse beat pattern that neither has alone. The plain two-stripe beat is a recipe today (`beat_heterodyne.md` already says so). Matt's direction (2026-12-20): a module is only worth it for what mixing two textures cannot do, namely layers computed from content and registered to each other (hidden images, barrier or zoetrope animation, the moiré magnifier). Two of those are probably recipes too (see the chain test); the magnifier and a still-to-animation encoder are not.
2. **Talbot carpet**: a periodic grating propagated through free space reproduces itself at regular distances and forms a woven pattern between them. Plotted with distance as one image axis it is a picture no current module makes, and it needs no FFT.

How sure: the mechanisms below are standard and I am confident in the algebra. The module judgments are inferred from module descriptions, not tried.

## Thread 1: layer moiré

### Mechanism (from memory, derived in my own words)

Write each layer as a periodic function of a phase field, `f(phi)` with `phi` counting cycles, so a straight grating has `phi = k . x` for a frequency vector `k`.

- **Only a nonlinear combine shows it.** Multiply two cosines and you get components at `k1 + k2` and `k1 - k2`; the difference is a slow pattern. A plain sum has no component at `k1 - k2` (inferred, simple algebra; it shows a beat envelope in contrast but no luminance pattern at the difference frequency). So the combine matters: multiply, min, threshold, XOR. This is the same fact as ring modulation versus mixing in audio, and the reason `beat_heterodyne.md` says "multiplied".
- **Fringe period.** For two gratings of equal pitch `p` rotated by `theta`, the fringe period is `p / (2 sin(theta/2))`, about `p/theta` for small angles; the fringes run nearly perpendicular to the lines. For parallel gratings of pitches `p1`, `p2` it is `p1 p2 / |p1 - p2|`. Both follow from `|k1 - k2|`.
- **Fringes are contour lines.** The product has a term in `phi1 - phi2`, so the bright fringes sit where `phi1 - phi2` is an integer. If one layer is a straight grating and the other follows a scalar field `S`, the fringes are the contour lines of `S` tilted by a ramp: the old moiré-topography trick. This is why `f_quasi`'s potential outlet and `f_vf_potential` are natural inputs (inferred).
- **Magnification.** Sliding one layer by `d` slides the fringes by about `d * P / p` (`P` the fringe period). Slow motion of a fine grating becomes fast motion of coarse fringes. This is where the animation interest is: two slowly drifting gratings give a fast, large pattern.
- **Hard edges add families.** A binary grating has harmonics, so the product has components at `m k1 - n k2` for integers `m`, `n`. The visible ones are the combinations with small magnitude, which is why rational pitch ratios give a superlattice and why a thresholded product looks richer than a sinusoidal one.
- **The pixel grid is a third layer.** A grating above half a cycle per pixel aliases: it folds to `|f - round(f) |` cycles per pixel and shows as moiré against the raster. The shader's own sampling produces this for free. It is the same mechanism as the lattice moiré recorded in `docs/f-reference/f_caustic.md` and `f_wc.md` ("kept on purpose"), and it is the interference half of `recapture_moire.md`.
- **Dots and rings.** Two concentric ring sets with offset centers give a family of hyperbolas; two dot lattices give a pattern with the symmetry of the beat vectors. All are the same `phi1 - phi2` rule with different `phi`.

### Overlap with what exists: plain gratings

- `f_wavetable`: stripes with `freq` and `rotation`, a waveform from a table, optional FM and PM textures (module-inventory, per the docs; not looked at in Max for this purpose). Two instances through `f_blend` Multiply (or the Vsynth mixer's mult, per `docs/f-reference/f_blend.md`) is the recipe `beat_heterodyne.md` names. Whether `f_wavetable`'s built-in waveform can be a hard-edged square is not checked.
- `f_weave`: line-and-mark generator whose lines can follow an across scalar, so a straight second layer over a scalar-driven one gives the contour reading above. `ideas/optics_map.md` already says "two `f_weave` instances" for its Interference / moire row (Compose or Build).
- `f_quasi`: sum of plane waves with a banded look. The band step is nonlinear, but the waves share one scale, so it makes quasicrystal contours, not two-layer moiré. `P-quasi-nwaves` left a spectrum texture on its free inlet parked; with arbitrary wave vectors it could host a pair (inferred, not checked).
- `f_halftone`: its default screen angles 15 / 75 / 45 are chosen "30 degrees apart to limit moire" (`docs/f-reference/f_halftone.md`). Moiré between plates is therefore a known thing there, as a defect to avoid; `f_print_styles.md` lists "moiré for free" for offset. A layer-moiré module would be the same mechanism wanted on purpose.
- `f_rivalry` draws two built-in gratings in competition; that is a competition, not a product.
- jit.fx: no grating or moiré generator. `docs/max-reference/jit_fx.md` has `ge.pattern` (Voronoi and Delaunay only); the `media_artifacts_map` row in `jit_fx_vs_ideas.md` mentions none. No grade changes.
- `ideas/scratchpad.md` ("Low-frequency drift moiré → f_moire concept") is the origin of the `f_moire` name: moiré found as an unwanted artifact while building `f_masonry` (hash field with low frequency multiplier and a non-orthogonal angle). Its parameter sketch: two frequency fields, their angle, a phase offset, animation.

### Direction (Matt, chat 2026-12-20)

Plain mixing is not the point. Two stripe textures through `f_blend` Multiply already give the beat pattern, so a moiré module earns its place only by computing what two independent textures cannot: layers that are **made from content and registered to each other**, so the optical trick works. His examples: slit and zoetrope-style animation, and hidden images. That reframes thread 1 from "a stripe generator" to "an encoder plus a matching revealer".

### What a module adds: encoding, and registration

Two independent stripe textures differ from an encoded pair in two ways (inferred):

- **The print layer is a function of a picture.** A stripe generator takes only numbers. The tricks below need a layer whose lines, phase or sampling depend on an input picture or frames.
- **The two layers share one lattice.** The reveal only works if both layers have exactly the same pitch, angle and phase origin. Two generators can match by typing the same numbers; one module that owns the lattice cannot drift out of register, and it can move the reveal by a fraction of a period with a single dial.

The tricks (from memory, own words; each is a way to hide content in a layer that looks like noise or plain lines until the reveal is laid over it):

1. **Hidden image by phase or duty encoding.** Draw a line grating, then let a picture shift each line sideways (phase) or thicken it (duty) in proportion to brightness, or give two regions a half-period phase offset. Alone it reads as lines with a faint texture; overlaid with a plain grating of the same pitch, regions in phase come out bright and regions half a period off come out dark, and the picture appears. Sliding the reveal moves bright and dark through the picture. Gray levels come from partial shifts.
2. **Barrier-grid animation (the scanimation / kinegram family).** Cut `N` frames into strips of one period and interleave them, strip `i` of frame `k` at position `i * p + k * p/N`. The reveal is a barrier with slits `p/N` wide; sliding it by `p/N` steps shows the next frame. The animation lives in one still plus a moving mask. A parallax barrier is the same construction with `N` = 2 views (left, right), so a stereo version could use a depth map the way `f_sirds` does (not explored).
3. **Slit zoetrope (phenakistoscope).** The polar version: frames around a ring, a slotted disc in front, rotation of the disc against the ring animates. Same interleave, angle in place of `x`. Caveat for any display: the physical effect depends on slits passing the eye at high speed and the viewer integrating; on a 60 Hz screen it works when the strips are fine enough that the eye fuses them spatially (as with a lenticular), and as a slow comb sweep otherwise. That is a perceptual claim, inferred, to be looked at live before it is believed.
4. **Moiré magnifier.** Tile a picture at pitch `p1` and look through an array of small holes (or lenses) at pitch `p2`, slightly different: each hole shows a slightly different part of its tile, so the holes together rebuild an enlarged copy of the picture, magnified by about `p1 / |p1 - p2|` and rotated if the lattices are rotated. This is the content-bearing version of the fringe-period formula above. It is live-video friendly (tile and sample) and nothing in two plain stripe textures can do it.
5. **Fringes as measurement.** The straight grating over a scalar-driven one gives the contour map of the scalar (the contour reading above): a depth or height map becomes topographic fringes. Registration again, plus the scalar.

### Overlap with what exists: encoded layers (checked from the docs only)

- **`f_timemap` is the nearest thing to trick 2 and changes the answer for live video** (`docs/f-reference/f_timemap.md`, read 2026-12-20, not tried). It keeps the last 121 frames and a time-map texture picks, per pixel, how old a frame to show, with a `Step` interpolation menu. A map that is a staircase of `N` levels repeating with period `p` (a stripe texture from `f_wavetable`) would interleave the last `N` frames into strips, which is the print layer of a barrier animation of live video; a second stripe texture is the barrier, and `f_blend` Multiply combines them (inferred; whether `f_wavetable`'s table can hold a clean staircase is not checked). So barrier animation of video may be a recipe, not a module. What the chain does not do: build the animation from a single still (frames synthesized by transforming one picture: shift, rotate, zoom, morph, loopable by construction), or keep the print and barrier in register by construction.
- **`f_weave` can already carry some of trick 1**: its line `weight` can be modulated by a texture tagged `weight_tex` (`weight_m` sets the depth), which is duty encoding, and the across scalar can bend the lines, which is phase encoding (`docs/f-reference/f_weave.md`, read 2026-12-20, not tried). A second `f_weave` with plain lines is the reveal. Whether that registers well enough (same `freq`, `angle`, `phase` in both) and gives clean gray levels is unchecked. So hidden-image may also be a recipe, with a registration burden on the user.
- **Tiling for trick 4:** `P-wavetable-tile` records that `vs_displacement` bound mode with wrap can tile and warp by chaining, and `f_poincare`, `f_ngon` and `f_sirds` are the nearest modules. A hole or dot lattice reveal is the other half; no module draws one as a mask (`f_stipple` and `f_halftone` make marks from tone, not a free lattice; `f_halftone` Dot at a fixed angle is the nearest, inferred).
- **`f_splitscreen`** takes four pictures into regions (Rect, Angle, Ring, Spiral, Stripes). Its Stripes mode interleaves the four in scrolling bands (corrected 2026-12-21; this line used to say a stripe split was not offered), up to 24 per frame height, or as fine as a profile picture on inlet 4 draws them. Four frames is a limit for an input-picture version of trick 2 (inferred; any more has to come from `f_timemap` or from transforms of one picture).

### Chain test (inferred, revised 2026-12-20)

- **Layer moiré of two plain stripe sets: recipe.** Two `f_wavetable` stripes into `f_blend` Multiply. Real gaps only in analytic edge filtering (each stripe is quantized before the multiply), three or more mixed layers, and the combine menu.
- **Barrier animation of live video: probably a recipe** (`f_timemap` with a staircase map, a barrier stripe, Multiply). Gap: nothing synthesizes `N` frames from one still.
- **Hidden image by duty or phase: partial recipe** with `f_weave` as both layers. Gap: registration and gray levels, unverified.
- **Moiré magnifier and zoetrope (polar) mode: no recipe found.** These are the strongest case for a module, because they need a lattice that both tiles content and samples it.
- **Beat-vector readout** (fringe period and direction as numbers or a vecfield): no chain gives it; the derivative is closed form (inferred).

### Candidate shapes, if one were built

Not a decision, and none of it is specced. Revised after Matt's direction (2026-12-20).

| Shape | What it is | Verdict (mine, inferred) |
|---|---|---|
| A. Recipes only | A demo patch for each of: two-stripe beat; `f_timemap` barrier animation; `f_weave` pair hidden image | Cheapest, and it settles which gaps are real. Do first |
| B. `f_moire`, an encoder with its revealer | One lattice (pitch, angle, phase, duty) shared by two outlets: **Print** (made from the picture or pictures: Interleave `N` pictures or `N` transforms of one; Phase or Duty hidden image; Tile) and **Reveal** (Barrier, Dots, Rings), plus **Composite** (Print x Reveal at a sliding offset) and optionally a fringe vecfield. Modes Linear, Polar. | Worth it if the recipes in A fall short on registration, synthesized animation or the magnifier. The separate outlets keep it chainable: warp one layer with a vecfield before combining and the moiré is the shear |
| C. A mode of `f_wavetable` | A second layer inside the stripe generator | Not recommended: it is a stateless stripe generator with several modulation inlets, and these tricks need picture inlets (inferred) |

## Thread 2: the Talbot carpet (`f_talbot`, working name)

### Mechanism (from memory; the checkable parts were checked, see below)

A grating of period `d` lit by a coherent plane wave is a sum of Fourier orders `n`. In the paraxial form, order `n` picks up a phase proportional to `n^2` times the distance `z`. Measuring `z` in Talbot lengths (`z_T = 2 d^2 / wavelength`), `zeta = z / z_T`, the field is

`u(x, zeta) = sum over n of c_n * exp(2 pi i (n x/d - n^2 zeta))`

and the picture is `|u|^2` with `x` across and `zeta` down: the **carpet**. The coefficients `c_n` are the grating's Fourier coefficients: a slit of open fraction `a` has `c_0 = a` and `c_n = sin(pi n a) / (pi n)`; a binary phase grating (open fraction shifted by half a wave, so intensity is uniform at `zeta = 0`) has `c_0 = 1 - 2a` and `c_n = -2 sin(pi n a) / (pi n)`.

### Checked offline (Claude, 2026-12-20; a throwaway NumPy script in the session scratchpad, not in the repo and not kept; double precision unless stated; nothing run in Max)

- **Self-image.** At `zeta = 1` the intensity equals the `zeta = 0` intensity to rounding (mean error 0.000 for a 50% slit, 200 orders; 7e-41 for the phase grating). `zeta` is periodic with period 1 in the formula for any grating, so a sweep of `zeta` loops seamlessly.
- **Half-length shift.** At `zeta = 1/2` the pattern equals the `zeta = 0` pattern shifted by half a period (mean error 0.000), for any grating (odd orders flip sign).
- **Energy.** Mean intensity stays at the open fraction (0.499 for a 50% slit at `zeta = 0.137`).
- **Fractional images depend on duty.** At `zeta = 1/4` a 25% slit gives a pattern with period `d/2` (the spectrum is at the second harmonic and its odd multiples). A 50% slit gives a nearly flat interior (0.49 to 0.51), because the two displaced copies exactly fill each other's gaps. So "fractional Talbot images" is true but duty-dependent; the carpet for a 50% slit has structure at other fractions (for example `1/6` peaks at about 1.45 in intensity, `1/8` swings 0.14 to 0.87).
- **Hard edges ring; softening removes it.** Truncating the sum overshoots the edge by the Gibbs amount: peak intensity 1.187 at `zeta = 0`, the same for 8, 16, 32, 64 or 128 orders. More orders narrow the ringing, they do not lower it. A Gaussian taper on the coefficients (`exp(-(n/sigma)^2)`) with `sigma` of 10, 20 or 40 orders gives a peak of 1.000: a smooth edge, no overshoot. So a "Soften" dial is better than relying on the order count.
- **Phase grating.** Uniform intensity at `zeta = 0` (apart from the edge samples) that develops strong structure with distance (standard deviation 0.8 over `zeta` 0.1 to 0.9): a picture that appears from nothing, a look no amplitude grating gives.
- **Energy flow is exact and cheap.** The transverse flux `j = (1/pi) Im(conj(u) * du/dx)` obeys `d(I)/d(zeta) + d(j)/dx = 0` (residual 3e-3 against a derivative scale of 25 on a fine grid, 8 orders; finite differences at 60 orders were too coarse to test and are not evidence). `du/dx` is the same sum with each term multiplied by `2 pi i n`, so the flux costs one more accumulator. The rays are the curves along which `j / I` is the transverse speed. This is the same kind of exact derivative `f_quasi` ships as a vecfield.
- **float32 accuracy.** Computing the phase `n x - n^2 zeta` directly in float32 loses accuracy as `zeta` grows (intensity error 2.97e-05 at `zeta` 0.5, 1.85e-04 at 3, 4e-03 at 20, 64 orders). Reducing `zeta` to its fractional part first gives 3.1e-05 at `zeta` 0.3, 3.3, 20.3 and 200.3: `n^2 * floor(zeta)` is a whole number of turns and drops out exactly. Rule: use `fract(zeta)` (the period is 1 anyway).

Not checked: the paraxial approximation against real wave propagation; fractional images for duties other than 25% and 50%; anything about the Gauss-sum weights themselves (not needed by the formula above).

### Resolution limits (derived from the formula, inferred, not run)

- **Across (x).** An order `n` has `n` cycles per period, so the order count is capped by `d_px / 2`, where `d_px` is a period in pixels (at 120 px per period, 60 orders).
- **Down (zeta).** An order's phase turns `n^2` times per unit of `zeta`. If the frame covers a `Span` of `zeta` over `H` rows, the phase advances `n^2 * Span / H` turns per row, which must stay under half a turn: `n_max = sqrt(H / (2 * Span))`. At 1080 rows and `Span = 1` that is about 23 orders, a tighter limit than the across one. Zooming into a short `Span` (for example 0.05) allows about 104 orders. So the module should cap Orders by `min(d_px / 2, sqrt(H / (2 Span)))` automatically, the way `f_halftone` holds a pitch floor, and show the cap; otherwise the carpet aliases into moiré, which is a fine look to offer deliberately but not by accident.

### Why it is not the Propagate note

`propagate.md` takes any picture as an aperture and moves it a distance with an angular-spectrum phase on the 256² DFT (`tests/lib/dft_mirror.py`). That gives one distance per frame and works for arbitrary content, with the periodic-domain wrap as a constraint. The carpet needs only a handful of known coefficients, so a closed-form per-pixel sum over `N` orders works with no FFT and no resolution cap, and its interesting output is the **whole distance axis in one image**, which a distance dial can only show by sweeping. They share physics, not machinery. If both are built, the carpet could also be an output mode of Propagate (an x-z slice of a row), but that is a choice, not a need.

### Overlap

- No module computes it. `f_wave_field` is a spectral wave field on 256² with forcing; it solves the wave equation, not Fresnel propagation of a grating (per module-inventory; not checked in detail). `f_vf_fluid`, `f_convolve` and `f_phasemag` use the DFT machinery but none multiplies a spectrum by a propagation phase (same reading as `propagate.md`).
- `f_cgl` shows phase as hue and amplitude as luma; the same look can carry the complex field's phase here (a design idea, not shared code).
- jit.fx: none (no wave-optics object in `jit_fx.md`).

### Cost (inferred, unmeasured)

In Carpet view the structure helps: for a symmetric grating `u = c_0 + 2 * sum_n c_n cos(2 pi n x) * exp(-2 pi i n^2 zeta)`, so the phasor `c_n exp(-2 pi i n^2 zeta)` depends only on the row and `cos(2 pi n x)` only on the column. The frame is a matrix product, an `N` by `H` table of row phasors times an `N` by `W` table of cosines. Even without exploiting that, `N` around 23 to 64 at 1080p is roughly 50 to 130 million complex multiply-adds a frame, which I would expect to fit the 2 ms typical target on the M3 Max (`P-cost-over` is the row to watch), but the number is a guess and a Max cost tier is the test. A recurrence in place of trig is possible; the float32 rule above (reduce `zeta` first) is what keeps the phase honest.

### Design sketch (not a spec; names and ranges are proposals)

Generator, stateless, no inlet. Panel order per the library's rules (menus, then dials, then number boxes):

- **Menus:** Grating (Slit, Phase step, Cosine); View (Carpet: `x` across, `zeta` down; Image: one `zeta` over the frame); Look (Intensity; Phase as hue with intensity as luma; Amplitude).
- **Dials:** Duty (open fraction), Soften (Gaussian taper in orders; 0 is the hard cut at Orders), Center (`zeta` at the frame middle; in Image view it is the distance), Span (`zeta` covered by the frame; Carpet only), Angle (rotates the lines or the carpet axis), Gain (intensity peaks above 1 clip).
- **Number boxes:** Cycles (whole periods across the frame, so the frame tiles and the self-image is exact; a non-integer value makes a seam, which could be allowed), Orders (capped automatically, see above).
- **Outlets (like `f_quasi`):** look (float32 texture); flow vecfield (the transverse ray velocity `j / I`, bounded and encoded the way `f_quasi`'s gradient is; inferred to suit `f_caustic` and `f_vf_warp`, not tried); intensity as a scalar.
- **Clock:** a patcher-side rate that advances Center (`f_quasi`'s Z.rate is the precedent). In Image view the sweep is a seamless loop at `zeta` 0 to 1, with the half-period shift at 1/2; in Carpet view it scrolls the window.
- **Zooming a rational.** Center and Span together let you dive into the neighborhood of `zeta = p/q` and watch the self-similar structure, which is the carpet's main wonder. No separate control needed.
- **2D later.** A square lattice is separable: the field is a product of an `x` field and a `y` field, so intensity is the product of two 1D intensities and costs two sums (inferred from the algebra, not run). A hexagonal lattice is not separable and is left out.
- **Not in v1:** the non-paraxial form (orders past `d / wavelength` fade out instead of being self-imaging), round holes (Bessel coefficients), arbitrary pictures (that is `propagate.md`).

### Spec

Matt said go 2026-12-20 (and Phase step in v1); a draft is at `.specify/paused/f_talbot/spec.md`, with the `Sources` list carried into it. Its recommendations (Q1 to Q8) are not yet accepted. A Phase 0 mirror would extend the check above: the closed form in float32 against the double-precision sum, the aliasing cap, and the soften taper, in `tests/modules/f_talbot/`.

## Where the work stops and the siblings begin

- `propagate.md`: arbitrary-image Fresnel propagation on the DFT grid (Talbot self-images of a picture, far-field spikes, speckle).
- `beat_heterodyne.md`: the multiply-two-stripes recipe; thread 1 here is its fuller version, and the two could be merged (Matt's call).
- `recapture_moire.md`: grating over content, pixel grid against sensor; thread 1's aliasing bullet is its mechanism.
- `f_timemap` (built): the per-pixel frame delay that makes barrier animation of live video a recipe candidate.
- `quantum_wavepackets.md`: the same propagation equation as a wavepacket story.

## Gates touched

- `P-pattern-gen` (tripwire: Matt wants another generator). This note is a candidate for it: thread 2 is a new generator; thread 1 would be one only if the recipes fail on registration, synthesized animation or the magnifier. Not fired; it would fire if Matt picks either.
- `P-quasi-nwaves`: its parked spectrum-texture idea overlaps thread 1's wave pair (inferred).
- `P-wavetable-tile`: a lattice with a matrix phase is the kind of thing the magnifier's tile and dot lattice would need; its tripwire (a `vs_displacement` wrap chain falls short and Matt wants it) is about tiling, not moiré, so it does not fire. If the magnifier is tried by that chain first, this is the row it would report on.
- `P-feasibility`: `f_timemap` is cited there; the barrier-animation recipe leans on its 121-frame ring and adds no new claim about GPU-resident frames.
- `P-cost-over` is the one to watch for thread 2's sum over orders (see Cost); nothing is measured.
- `G-menu` applies to any built module (it needs a family).
- `G-print-prelim` / `f_halftone`: moiré between plates is a known behavior of the screen angles; no change to that gate from this note.

## Open questions

Decisions for Matt are in the reply, not here. Facts still unknown:

- Does `f_wavetable` give a hard-edged square stripe at an arbitrary frequency, and does Multiply of two such stripes look good at 1080p? Can it hold a clean staircase to drive `f_timemap`'s map (barrier animation of live video)? Can two `f_weave` instances register for a hidden image, with usable gray levels? Looks in Max would settle thread 1's recipe-or-module question.
- Does barrier animation read on a 60 Hz display at pitches a screen can show, or only as a comb sweep? Only a live look answers it.
- How many frames, and from where: four pictures (the `f_splitscreen` limit), `f_timemap`'s ring, or `N` transforms of one picture?
- Is the per-pixel sum over orders cheap enough in Max, with trig or a recurrence or the row-phasor table? A Max cost tier would answer it (the `f_rd_stepper_spike` route).
- The Talbot formula was checked against itself (self-image, half shift, energy, flux continuity), not against an outside source or against real wave propagation. Is a source check wanted before a spec?
- Which Look should be the default, and should Phase step be offered in v1 or held for later?
- Keep as one note, split into two, or merge thread 1 into `beat_heterodyne.md`? (Matt keeps everything for now.)

## Sources

- `ideas/scratchpad.md`, "Low-frequency drift moiré → f_moire concept" (repo, read 2026-12-20). License: the project's own. Took: the origin of the `f_moire` name and its parameter sketch.
- `phenomena_survey.md`, `propagate.md`, `beat_heterodyne.md`, `recapture_moire.md`, `optics_map.md` (Interference / moire row), `media_artifacts_map.md` (repo, read 2026-12-20). Took: the existing framing, grades and overlaps cited above.
- `docs/f-reference/f_halftone.md` (screen angles and moiré), `f_caustic.md`, `f_wc.md`, `f_quasi.md`, `f_rivalry.md`, `f_blend.md`, `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md`, `jit_fx_vs_ideas.md`, `.specify/gates.md` (repo, read 2026-12-20; only the passages cited, not whole files). Took: the overlap statements above, not any formula.
- `docs/f-reference/f_timemap.md`, `f_weave.md`, `module-inventory.md` rows for `f_splitscreen`, `f_stipple`, `f_vf_warp` (repo, read 2026-12-20, passages only). Took: what each can do, for the recipe claims; nothing else.
- Matt, chat 2026-12-20: the direction that a moiré module must compute effects two separate textures cannot (slit and zoetrope animation, hidden images).
- Model memory, not checked, added 2026-12-20: hidden image by phase or duty encoding, barrier-grid animation and parallax barriers, the slit zoetrope, the moiré magnifier and its magnification and rotation formula, moiré topography. Technique names are generic; no product name is relied on.
- Model memory, not checked: the beat-vector and fringe-period algebra, the contour (moiré topography) reading, displacement magnification, harmonic combination `m k1 - n k2`, aliasing of a grating against the pixel grid, the Talbot length `2 d^2 / wavelength`, the `n^2` phase, the equivalence to free Schrödinger propagation on a ring, the Gauss-sum weights of fractional images, and the separability for square lattices. Described in this note's own words from recollection; no source was opened. Of these, the `n^2` phase form, the half-length shift, self-image and slit and phase-grating coefficients were then checked for self-consistency in the NumPy script (next line); the rest was not run.
- Throwaway NumPy check, Claude, 2026-12-20 (session scratchpad, not kept in the repo; run with `uv` as `tests/run.sh` does). Own derivation from the formula in thread 2, no outside source. Took: nothing; it checked self-image, half shift, energy, duty dependence, Gibbs overshoot and Gaussian taper, flux continuity, and float32 phase accuracy. It checks the formula against itself, not against real propagation.
