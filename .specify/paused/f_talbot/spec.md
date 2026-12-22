# Spec: f_talbot (working name; a generator of Talbot carpets)

_Created: 2026-12-20 (Claude, offline). **Status: recommendations accepted by Matt 2026-12-20 (D4). Nothing built, no plan or tasks yet.**_
_Idea note: `ideas/moire_gratings.md`, thread 2 (it carries the derivation, the offline check and the resolution limits; this spec does not repeat them). Every choice here is Claude's proposal unless it says otherwise._

A grating lit by coherent light and followed down a distance. Near the grating you see its shadow; at
regular distances it reappears, in between it breaks into a woven, self-similar pattern. The module
draws that pattern, either as a carpet (across the grating on one axis, distance on the other) or as a
single picture at one distance. Everything is a closed-form sum over the grating's Fourier orders: no
simulation, no memory, no inlet.

## What was asked for

Matt, chat 2026-12-20: flesh out the `f_talbot` idea, then start the spec (D1), with the phase grating
included (D2).

## Overlap check (2026-12-20, offline, from the idea note)

- No f_ module computes Fresnel propagation of a grating. `f_wave_field` solves a forced wave equation on
  256² (not this); `f_vf_fluid`, `f_convolve`, `f_phasemag` use the DFT machinery but none multiplies a
  spectrum by a propagation phase (same reading as `ideas/propagate.md`). Per the docs, not tried.
- `ideas/propagate.md` is the arbitrary-picture version on the DFT grid, one distance per frame. This
  module is the grating-only closed form; they share physics, not code.
- `f_quasi` is the nearest in kind: stateless, sum of waves, exact analytic vecfield outlet. This module
  copies its conventions (Gain, Z.rate-style clock, bounded vecfield) and shares no math.
- jit.fx: no wave-optics object (`docs/max-reference/jit_fx.md`). Vsynth: not checked beyond the
  idea note's reading.
- Gates: `P-pattern-gen` (tripwire "Matt wants another generator": fired by this spec, to be recorded on
  acceptance), `P-cost-over` (watch; nothing measured), `G-menu` (closed 2026-12-16; entry goes under
  Patterns beside `f_quasi`).

## Decided

- **D1 (Matt, 2026-12-20)** Build `f_talbot` as the next generator and start the spec.
- **D2 (Matt, 2026-12-20)** The phase grating ("Phase step") is in v1.
- **D4 (Matt, 2026-12-20)** "Accept all": every recommendation Q1 to Q8 below is accepted.
- **D3 (Matt delegated, 2026-12-20; Claude's judgment)** No outside-source check before the spec. The
  module defines its own coordinates (distance in Talbot lengths, phase `n²` per order), so a misremembered
  physical constant cannot change what it draws; the offline check showed the formula consistent with
  itself. A source check is open as a later nicety, not a gate.

## User stories

### 1. Drop it in, see a carpet (P1)
Nothing patched: a 50% slit's carpet fills the frame, the grating at the top, the self-image at the bottom.
**Why**: the carpet is the thing no other module draws.
**Verify**: test: mirror (closed form against an independent double-precision sum); manual: Matt looks
- **Given** nothing connected, **when** the module loads, **then** the carpet shows (not black).
- **Given** View = Carpet, Center 0.5, Span 1 (the defaults), **then** the top row is the grating, the
  middle row is the grating shifted by half a period and the bottom row is the grating again.
- **Given** Cycles, **then** that many periods run across the frame width, whole, so the left and right
  edges meet.

### 2. One distance, and a seamless loop (P1)
View = Image shows one distance over the whole frame; the Center dial (or the clock) moves it.
**Why**: the distance sweep is the animation, and it loops by construction.
**Verify**: test: mirror (distance 1 equals distance 0; distance 1/2 equals distance 0 shifted half a period)
- **Given** Image view and Center swept through one unit, **then** the last frame equals the first.
- **Given** Center at 0.5, **then** the picture is the grating shifted by half a period.
- **Given** Angle, **then** the lines rotate about the frame center and stay periodic across the frame.

### 3. Three gratings and their edges (P2)
Grating menu: Slit (an open fraction `Duty`), Phase step (a half-wave step, uniform brightness at
distance 0), Cosine (a smooth amplitude grating, three orders). `Soften` rounds the edges.
**Why**: Phase step is the picture that appears from nothing; Soften removes the hard-edge ringing.
**Verify**: test: mirror (hard Slit peak 1.187 +/- 0.01 at distance 0; Soften above 0 peak at most 1.001;
mean brightness equals the open fraction)
- **Given** Grating = Phase step at distance 0, **then** brightness is uniform apart from the edge samples.
- **Given** Soften above 0, **then** no overshoot at the edges, at any Orders.
- **Given** Cosine, **then** Duty and Soften have no effect (the dials say so).

### 4. Zoom into a distance (P2)
Center and Span together choose the window of distance a Carpet covers; a small Span dives into the
neighborhood of a fraction such as 1/3 and shows the self-similar detail.
**Verify**: manual: Matt zooms in on 1/4 and 1/6; test: mirror (the automatic Orders cap, below)
- **Given** Span 0.05 about Center 1/6, **then** finer structure than at Span 1 appears, without aliasing.
- **Given** a Span that would alias the highest orders, **then** Orders is capped automatically and the
  Orders hint says it may (no readout: Matt, 2026-12-20, tasks T016).

### 5. Looks (P2)
Look menu: Intensity (gray), Phase hue (the field's phase as hue, intensity as luma, as `f_cgl` shows
phase), Amplitude (gray, the field's magnitude).
**Verify**: manual: Matt looks at all three; test: mirror (encodings)

### 6. Light's flow, for other modules (P3)
Outlet 1 is the energy flow as an `f_vecfield`; outlet 2 is intensity as a scalar whatever the Look.
**Why**: the flow is the exact ray picture, a field that is not tied to an image, in the way `f_quasi`'s
gradient is.
**Verify**: test: mirror (flux continuity, below); manual: Matt patches outlet 1 into `f_caustic` or `f_vf_warp`
- **Given** any settings, **then** outlet 1 is finite everywhere and has length at most 1 before Gain.
- **Given** Carpet view, **then** the vectors follow the bending of the bright lines.

### 7. Bypass (P3)
Library convention for a generator: outlet 0 black, outlet 1 neutral vecfield, outlet 2 black.

## Requirements

### Functional

- **FR-001** Inlet 0: control messages and the draw bang only. Outlets: 0 look (float32, A = 1),
  1 flow (`f_vecfield`: R, G = v x Gain x 0.5 + 0.5, B = 0.5, A = 1), 2 intensity (float32 gray, A = 1).
- **FR-002** Stateless: every frame is computed from the dials alone. Animation is by a patcher-side rate
  that advances Center (the `f_quasi` precedent); Center stays a plain dial so a mod source can drive it.
- **FR-003** Field: `u(x, z) = sum over n from -N to N of c_n T_n exp(2 pi i (n x - n² z))`, with `x` in
  periods, `z` the distance in Talbot lengths, `T_n = exp(-(n Soften / 2)²)` (Soften 0 to 1; 0 leaves every order whole; reversed 2026-12-20, tasks T015a), `N` the
  Orders after the cap. Brightness is `|u|²`.
- **FR-004** Coefficients, with `a` = Duty: Slit `c_0 = a`, `c_n = sin(pi n a) / (pi n)`; Phase step
  `c_0 = 1 - 2a`, `c_n = -2 sin(pi n a) / (pi n)`; Cosine `c_0 = 1/2`, `c_(+-1) = 1/4`, others 0.
- **FR-005** The distance is reduced to its fractional part before use (`z = fract(z)`): the field has
  period 1 in `z`. Float32 accuracy comes from keeping Center and the clock phase in [0, 1) (the patcher wraps
  them), so `z` stays under about 3.5; the reduction itself is a small extra (about 2.4x at `z` 200, `tasks.md`
  T003). Corrected 2026-12-20: the offline check had converted the already-reduced value.
- **FR-006** Carpet view: `x` runs across the width with `Cycles` periods; `z` runs down the height from
  `Center - Span/2` (top) to `Center + Span/2` (bottom). Image view: one `z = Center` for the whole frame;
  Angle rotates the grating's lines about the frame center; `Cycles` counts periods across the frame width
  along the grating's normal.
- **FR-007** Automatic Orders cap: `N = floor(min(Orders, d_px / 2, sqrt(H / (2 Span))))` in Carpet view,
  `min(Orders, d_px / 2)` in Image view, where `d_px` is one period in pixels and `H` the render height.
  Never below 1. No panel readout (dropped by Matt 2026-12-20; the Orders hint says the module may use fewer).
- **FR-008** Flow (outlet 1), using `j = (1/pi) Im(conj(u) du/dx)` with `du/dx` the same sum with each
  term times `2 pi i n`. Carpet: the ray direction `(j, |u|²) / (|u|² + |j| + e)` in (x, z), turned into
  screen directions by the frame's axes. Image: `j` along the grating's normal through `tanh`. Finite
  everywhere, no NaN where brightness is near zero (Q2 for the exact form).
- **FR-009** Dials and boxes (menus, then dials, then number boxes, per the panel rules): menus Grating,
  View, Look; dials Duty, Soften, Center, Span (Carpet only), Angle (Image only); number boxes Gain,
  Cycles, Orders. Ranges are proposals (Q5). Controls that do nothing in the current mode say so on the
  panel rather than vanish.
- **FR-013** Depth and Tilt (added 2026-12-20, Matt: "ability to animate a parallax effect or somilar", preview
  accepted; tasks T017a to T017c). With a texture on inlet 0, `d` = its luminance, 0 to 1, sampled at the pixel:
  `z` becomes `z + Depth d` and `x` becomes `x + Tilt d` (Depth 0 to 1 Talbot lengths, default 0.25; Tilt -2 to 2
  periods, default 0). Both views. With nothing connected `d` is 0 and the picture is as before. This replaces
  "inlet 0: control messages and the draw bang only" in FR-001.
- **FR-010** Cycles whole numbers by default (a seam appears otherwise; allowed, see Edge cases).
- **FR-011** `bypass` and library plumbing as in `f_quasi`; a generator has no passthrough.
- **FR-012** Deliverables when built: panel, menu entry under Patterns, launcher row, helpfile,
  reference doc, README row, demo stub row, credits.

### Non-functional

- **NF-001** Cost: Constraint 7, 2 ms typical, whole chain, 1080p. Not measured. The idea note's reading
  (inferred) is that the sum over at most a few dozen orders fits; a Max cost tier decides. If it
  measures over, log it in `P-cost-over`.
- **NF-002** The shader stays inside the transformer's capture limit (`docs/f-reference/f_halftone.md`
  Notes: the "too many captures" ceiling). The sum is a loop over `n`, so it should; flow adds one more
  accumulator.
- **NF-003** No `noise()` and no state; the same dials give the same frame.

## Success criteria

1. The mirror reproduces the offline check: self-image error under 1e-4 in intensity in float32 at
   `z` = 1, 3.3 and 200.3; half-shift error under 1e-4; mean brightness equals the open fraction.
2. Codebox bench matches the mirror (Phase 1), view by view.
3. The Orders cap holds: no visible aliasing at Span 0.05 and 1080 rows (Matt, live), and the mirror shows
   the capped sum within 1e-2 of a high-order sum after area filtering.
4. Matt looks at Carpet and Image with all three gratings and finds them readable and fast.
5. Cost stated with its upper bounds, target 2 ms.

## Edge cases

- **Hard edges** ring (peak 1.187 whatever the Orders): Soften is the cure, and its default is above 0
  (Q4).
- **Duty 0.5 with a Slit** has a flat interior at distance 1/4 (the two copies fill each other's gaps); the
  carpet is still structured elsewhere. Not a bug: a note on the panel or helpfile.
- **Non-integer Cycles** leaves a seam at the frame edge; allowed.
- **Cycles so high that a period is under 4 pixels** leaves one order; the output is a plain cosine and the
  cap is 1.
- **Span near 0** is a single distance repeated down; the cap rule reaches its Orders ceiling.
- **Span above 1** shows the carpet repeating vertically (the field has period 1 in `z`).
- **Negative Center** is allowed and wraps (same field).
- **Duty at the ends** (0 or 1) gives an empty or fully open grating: clamp to 0.05 to 0.95.
- **Small Soften** (under about 2 / Orders) barely tapers: the Orders cap does the cutting and the edges ring. At 1 the grating is very soft but still has its bars.
- **Render aspect ratio** changes `d_px` and `H` and so the cap; nothing else.
- **Square or hexagonal lattices** and **non-paraxial propagation** are out (see Out of scope).

## Out of scope for v1

Square and hexagonal lattices (a square one is separable and costs two sums; later), the non-paraxial form,
round holes, arbitrary pictures (`ideas/propagate.md`), and a rotated Carpet (rotate it downstream).

## Open questions (recommendations, all accepted by Matt 2026-12-20, D4)

- **Q1 Name.** `f_talbot` for now; `f_carpet` is the only alternative worth naming, and `f_talbot` is
  searchable. Keep it.
- **Q2 Flow encoding.** The form in FR-008, with `e` about 1e-3 and the tanh scale tied to Gain. Alternative:
  `j / (|u|² + e)` clipped, which is the transverse ray speed but spikes near dark lines (reached 76 in
  the offline check). Recommendation: the bounded form.
- **Q3 Outlet 2.** Intensity, whatever the Look. Alternative: the phase as a scalar, which `f_cgl`'s Phase
  look already offers as a picture. Recommendation: intensity.
- **Q4 Defaults.** Slit, Duty 0.5, Soften 0.1, Orders 64 before the cap, Cycles 8, View Carpet,
  Center 0.5, Span 1, Gain 1, Look Intensity.
- **Q5 Ranges.** (Orders default 64 kept, Matt 2026-12-20, pending the Image-view cost in `tasks.md` T014.) Duty 0.05 to 0.95, Soften 0 to 1, Center 0 to 1 (wraps), Span 0.01 to 2, Angle 0 to 360,
  Gain 0.1 to 4, Cycles 1 to 64, Orders 1 to 128.
- **Q6 Clock.** One patcher-side rate dial advancing Center, as `f_quasi`'s Z.rate does; no second clock
  (Angle drift is not needed).
- **Q7 Source check.** Not before the spec (D3); a cheap one afterward if Matt wants it (the half-shift
  and the self-image are textbook, the n² phase is the one worth a look).
- **Q8 Where the carpet stops.** Resolution tied to the render size; no fixed internal grid, since nothing
  is simulated.

## Sources

- Model memory, not checked, 2026-12-20: light arriving at an angle shifts the propagated field sideways in proportion to distance. FR-013 applies the shift per depth-map value instead (an effect, not the physics).
- Idea note: `ideas/moire_gratings.md` (thread 2), whose `Sources` list carries over: model memory, not
  checked, for the Talbot effect, the `n²` phase, slit and phase-grating Fourier coefficients and the
  link to free Schrödinger propagation; the Gaussian-taper idea is Claude's own.
- A throwaway NumPy check, Claude, 2026-12-20 (scratchpad, not in the repo, not kept): self-image, half
  shift, energy, duty dependence, Gibbs overshoot and taper, flux continuity, float32 phase accuracy. The
  numbers in this spec's Verify lines come from it. It checks the formula against itself, not against real
  propagation or an outside source.
- Conventions only (no formulas): `f_quasi` (`docs/f-reference/f_quasi.md`: outlets, clock, bounded
  vecfield), `docs/f-reference/f_vecfield_type.md` (encoding), `docs/f-reference/f_halftone.md` (pitch floor
  and the capture limit), `ideas/propagate.md`. Read 2026-12-20, passages only.
