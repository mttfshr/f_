# Spec: f_vf_resonate

_Created: 2026-11-24_
_Status: Draft, not yet built. Name, module-vs-mode, walk, no-field behavior, kernels, output type, chromatic scope and modulation inlets decided by Matt 2026-11-24 (G1 to G8); the rest are still open (listed below). Nothing here was run in Max._
_Origin: `ideas/audio_inspired_visual.md` section D (resonant and comb taps along a field), raised with Matt 2026-11-24. Grounded in offline reads of `src/f_vf_glow/` and `src/f_vf_streak/` (definitions and codeboxes), their reference docs, `f_vecfield_type.md`, `f_vf_prism.md`, `library-characteristics.md`, and the `jit-gen-codebox` and `vsynth-bpatcher` skills. See "Provenance"._

A vecfield consumer that filters the source along the field direction with the weights of an
audio filter: a **resonant** kernel (a decaying cosine, so edges shed fading ripples with a Q)
or a **comb** kernel (evenly spaced, fading copies of an edge: an echo in space). It is the
spatial twin of a resonant lowpass and a feedforward comb filter, run along a direction instead
of in time. Straight-line or streamline-following walk, bidirectional or one-way, with the
glow-style composite and isolated-layer outlets. In a uniform field it is an exact 1D FIR
filter along a line, so its impulse and frequency responses are known in closed form.

---

## Clarifications

### Resolved with Matt (2026-11-24)

- **G1 Name: `f_vf_resonate`** (prefix `f_vf_`: it consumes a vecfield). `f_a_ripple` is an existing audio module, so "ripple" was avoided.
- **G2 A new module, not a mode of `f_vf_glow` or `f_vf_streak`.** Shipped modules, their drift baselines, contract-bench rows, docs and helpfiles are untouched. The tap loop is duplicated on purpose.
- **G3 Both walks, a `walk` menu:** Straight (glow-style, one field read per pixel) and Streamline (streak-style, the field is re-read at every step).
- **G4 No field on in1: an `angle` dial supplies a uniform direction.** The module works as a plain directional resonator with nothing patched. (This differs from `f_vf_glow`, where no field means no spread.)
- **G5 Both kernels in v1, a `kernel` menu:** Resonant and Comb, same tap loop; only tap spacing and the weight function differ. The comb is feedforward only (see G10).
- **G6 Output type: float32, signed layer.** The composite is clamped 0 to 1; the layer outlet carries the unclamped signed response so negative lobes survive. The cost of float32 against `char` is unmeasured (G18).
- **G7 Chromatic: `color_mix` only** (full color to luma-only, as `f_vf_glow`). A per-channel frequency detune ("rainbow ringing") is a P3 story below, not v1.
- **G8 Modulation inlets: radius mod and frequency mod,** each behind its own `vs_inState`. The radius mod is additive and scales with `radius`, as in `f_vf_glow`; the frequency mod sets the resonant frequency per pixel (spatially varying Q).

### Proposed by Claude, not yet decided (the remaining Phase 0 gates)

- **G9 Resonant kernel definition.** Taps `i = 0 .. N-1` along the walk, `N = taps`. Envelope `e_i = exp(-decay * i / N)`, weight `h_i = e_i * cos(2*pi * freq * i / N + phase)`. `freq` is in **cycles per reach** (so changing `radius` rescales the ripples with the reach; cycles per tap in UV would instead hold the ripple pitch fixed). `decay` is in e-folds per reach. The quality factor is then `Q = pi * freq / decay` (derived from `Q = omega / (2 d)` for a damped cosine, with `N` cancelling; high-Q approximation, inferred, not run). Proposed dials: `freq`, `decay`, `phase`; Q is shown in the doc, not as a dial. Alternative: a `q` dial with `decay` derived (it has no meaning at `freq` 0, so not preferred). Nyquist: more than 0.5 cycles per tap aliases, so `freq` is clamped to `taps / 2`.
- **G10 Normalization and safety (the central safety rule).** Output `y = sum(h_i * s_i) / sum(e_i)`, the **envelope** sum, never the signed weight sum. The denominator is at least 1 (the center tap has `e_0 = 1`), so there is no divide by zero, and `|h_i| <= e_i` gives `|y| <= max(|s|)`: the response cannot blow up however the cosine lobes cancel. The DC gain `sum(h)/sum(e)` lies in `[-1, 1]` and is a known, plottable number. Contrast `f_vf_streak`: its weights sum to `8 - 4 * falloff`, divided unguarded, which is why its dial stops at 1.99 (`docs/f-reference/f_vf_streak.md`, read, not run). Bidirectional: the center tap counts once and each side's taps `i >= 1` once, so the denominator is `1 + 2 * sum_{i>=1} e_i`.
- **G11 Comb kernel definition.** Echo `m = 0 .. M-1` (`M = echoes`) at distance `m * spacing * radius_eff * |field|` along the walk, weight `g^m` with `g = echo_decay` in `[-1, 1]` (negative `g` alternates sign: a comb with odd teeth). Normalized by `sum(|g|^m)`, at least 1 (safe, same reason as G10). **Feedforward only:** a feedback comb needs the output fed back into itself, and a single pass reads the source, not its own output. A recursive echo would need a frame-feedback stage, out of scope. Spacing is in units of `radius` steps. In a uniform field, `H(theta) = (1 - (g * exp(-j*theta*S))^M) / (1 - g * exp(-j*theta*S))` for spacing `S` in samples (standard geometric-series result).
- **G12 Tap count and loop limit.** A `taps` Param (loop bound), proposed 4 to 64, default 32; `echoes` shares the same loop with its own bound. The skill says loop iteration count does not count toward the compiler's statement budget (about 250 per function, about 450 per program), and that a `Param`-bounded loop compiles and runs (`jit-gen-codebox` `references/numerics-and-limits.md`, benches 2026-09-22 and 2026-10-06, not rerun here). The Streamline walk adds one field read per tap. Cost is unmeasured (G18); the 64 maximum and 32 default are placeholders until the first bench.
- **G13 Jitter and banding.** `f_vf_glow` perturbs each tap by up to `+-0.05` step with a per-pixel `fract(sin(...))` hash. Proposed: a `jitter` dial (0 to 1, scaling that amplitude), default placeholder 1, and 0 for every closed-form test (jitter breaks the exact FIR). At long reach the tap spacing can exceed a pixel and the source is undersampled; jitter dithers the resulting banding but smears the phase of a high-`freq` ripple by about `omega * 0.05` rad per tap (inferred, not seen).
- **G14 `direction`.** Same numbering as `f_vf_glow` for cross-module consistency: 0 = both sides (symmetric, a zero-phase filter), 1 = forward only (causal, a trail), 2 = backward only (anticausal, a lead). Forward means `+field` as in glow's doc (streak walks `-field`; the sign convention is checked at build time). One-way kernels give an asymmetric, causal "ring-down" like an audio resonator; two-way ones ring on both sides of an edge.
- **G15 Edge handling at the frame border.** Out-of-frame taps. Proposed: clamp-to-edge via `boundmode="clamp"` (works on both axes, `tests/records/bench_boundmode_probes.py` B1 per `G-edge-wrap`), not `clamp()` on the coordinate, which protects only two of four edges (`jit-gen-codebox` `references/sampling.md`). Alternatives: zero-fill (dark borders) or renormalize over in-frame taps (breaks the fixed denominator of G10).
- **G16 Field decoding and the `vs_black` trap.** `vs_black` is all zeros and decodes to a full (-1, -1) field. Proposed: the `vs_inState` flag (`src_vecfield`, lags about 180 ms at load and disconnect) plus the value test `step(0.02, raw_x + raw_y)` used by `f_vf_glow` and `f_vf_prism`, which also drops a real full-strength (-1, -1) vector (known quirk, `f_vf_prism.md`). Either one routes the pixel to the `angle` fallback of G4. A B-channel test (real fields have B = 0.5, `vs_black` has B = 0, as `f_vf_fluid` uses) is not proposed: whether every producer sets B is unchecked. A genuine zero vector (0.5, 0.5) collapses the taps onto the pixel, so `y = DC gain * source`, which can darken: the layer is then not black there (compare glow's documented "regions still gain `gain` x source"). Open: follow glow's quirk, or zero the layer where the field magnitude is 0.
- **G17 Dial set, ranges, defaults.** Proposed dials: `kernel`, `walk`, `direction`, `radius`, `taps`, `freq`, `decay`, `phase`, `spacing`, `echoes`, `echo_decay`, `angle`, `jitter`, `color_mix`, `gain`, `mix_pct`, `bypass`. That is more than a 122 px glow panel holds; the primary / secondary split in `ideas/ui_design_concepts.md` and the kernel-dependent dial groups (resonant: `freq`, `decay`, `phase`; comb: `spacing`, `echoes`, `echo_decay`) are a panel decision after the first look (`G-ui-density`). `gain` and `mix_pct` follow the library names (`vsynth-bpatcher`); `mix_pct` default proposed 100 (glow and streak default 0 for historical reasons), so the module does something at load. All numeric defaults and ranges are placeholders until the Phase 0 mirror numbers exist.
- **G18 Cost target.** None measured. First bench: 512 squared and 1080p, both walks, `taps` 16, 32 and 64, active and bypassed, float32 against `char`; the target is set from those. For orientation only: `f_vf_glow` measured 0.0573 ms active and 0.0582 bypassed per pass at 512 squared (`docs/f-reference/f_vf_glow.md`, tasks T036a); that is glow's 48 straight taps, not this module, and the number does not transfer. Bypass: a shader-side early-exit guard is parked (`P-bypass-guard`); proposed to bypass like glow (mixed at the end, loop still runs) and record the bypassed cost.
- **G19 Impulse-response outlet.** Proposed: none in v1. The impulse response is checked by feeding an impulse texture (Verify lines below); a user can look at it the same way. A third outlet would be a different size (N x 1) from the render size and needs its own stage. `f_vf_prism`'s third outlet is a precedent for extra outlets, but it is 8-bit and not size-different.
- **G20 Bypass.** Source on both outlets (`bypass_mode: "param"`, `Param bypass_gate`, never native `@bypass`; `vsynth-bpatcher`, the 2026-10-05 all-outlets rule). Adds a `BYPASS_EXPECT` row to `tests/contracts/bench_modules.py` at build.
- **G21 Inlet order.** Proposed: in0 source (with control messages, the only trigger, processor archetype), in1 vecfield (`vs_inState`, `src_vecfield`), in2 radius mod, in3 frequency mod, each optional one behind its own `vs_inState`. Unconnected mods read `vs_black` = 0 = no modulation. Whether frequency mod is additive in `freq` units or multiplicative is open (proposed: `freq_eff = freq * (1 + mod)`, as radius).
- **G22 Verification tiers.** Tier 1: a NumPy float32 mirror of both kernels and both walks, checked against independent closed forms (the FIR impulse response and the geometric-series frequency responses above). Tier 2: a codebox bench diffing the shipped `.gen` on the GPU against the mirror, plus the contract bench. Tier 3: Matt's live looks. Per `.specify/constitution.md` "Verification Tiers" (read); "numbers before eyes".
- **G23 Menu category and helpfile.** `G-menu` stays open. Proposed: `∇ Effects`, beside the other vecfield consumers (the menu lists `∇ Fields` and `∇ Effects`, `src/f_modules/menu.py:78` and `:90`; where glow and streak sit was not read in detail). Helpfile through the `f-helpfile` skill, written in a Claude session, not by an API call from a script. A README Patches row (110 characters) and a `## Demos` `unbuilt` stub row `demo_vf_resonate` are due in the same change as the patcher (`CLAUDE.md`).
- **G24 Overlap and relatives.** Checked offline: `f_vf_glow` is a Gaussian-weighted straight accumulation (weights `exp(-i*i*falloff)`, no signed lobes, no center tap, 48 fixed steps); `f_vf_streak` has 8 unrolled streamline steps, which can hold at most about 4 cycles before aliasing (inferred); `f_tf_aniso_blur` integrates a 49-tap kernel along the structure *axis* of a tensor (axis, not direction, and a blur family); `f_tf_hatch` marches 16 steps per direction to add noise. None has a cosine or comb weight. The streak doc's negative tail weights (a boosted leading edge) are the nearest existing behavior. `f_vf_glow`'s pending T039 (an anisotropy mod inlet) is unrelated to this spec and unaffected by G2.

---

## User Stories

### User Story 1 - Resonant ripples along a uniform direction (Priority: P1)

A performer patches a source into in0 and nothing else, sets `angle`, `freq` and `decay`, and
edges in the source shed fading ripples along that direction, each side or one way.

**Why this priority**: the primitive. It works with no field (G4), and in a uniform field the
walk is a 1D FIR, so this story carries the closed-form checks everything else rests on.

**Independent Test**: a single-pixel impulse with the step set to a whole number of pixels
gives, along the line, `h_i` at offset `i` pixels times the step (jitter 0). A sinusoid along
the line comes out with the amplitude and phase of `H(theta)`.

**Verify**: test: `tests/modules/vf_resonate/test_vf_resonate.py` (NumPy mirror, float32) -> impulse response equals `exp(-decay*i/N) * cos(2*pi*freq*i/N + phase) / sum(e)` and the frequency response matches the geometric-series closed form; bench: `tests/modules/vf_resonate/bench_vf_resonate.py` GPU against the mirror. Neither file exists yet. The tolerance is set at the first mirror and bench runs and recorded (proposed starting point: 1e-5 for the float32 mirror; about 1e-3 for the GPU, since `sample()` interpolation weights are 8-bit, error about 1e-3 at general fractions per `sampling.md`; both inferred, to be calibrated).

**Acceptance Scenarios**:
1. **Given** no field, `angle` 0, `kernel` Resonant, `freq` 4, `decay` 2, `taps` 32, `jitter` 0 and a one-pixel impulse, **When** run, **Then** the row through the impulse shows the damped cosine of G9 at the tap offsets, normalized by `sum(e)`.
2. **Given** `freq` 0 and `decay` 0, **When** run, **Then** the response is a box average (a uniform blur along the line) and its DC gain is 1.
3. **Given** `direction` 1, **When** run on the impulse, **Then** the ripples appear on one side only; `direction` 2 puts them on the other; `direction` 0 is their symmetric sum.

---

### User Story 2 - A comb: echoes of an edge along the field (Priority: P1)

A performer selects Comb, sets `spacing`, `echoes` and `echo_decay`, and every edge gets
repeated, fading copies along the field.

**Why this priority**: the second half of the idea; shares the loop, so it is cheap and checks the same machinery with a different weight function.

**Independent Test**: an impulse gives `echoes` copies at multiples of `spacing` steps with weights `g^m / sum(|g|^m)`.

**Verify**: test: mirror impulse response and the comb frequency response closed form (G11); bench: GPU against the mirror. Files do not exist yet.

**Acceptance Scenarios**:
1. **Given** `echoes` 4, `echo_decay` 0.5, `spacing` 3 and an impulse, **When** run, **Then** copies sit at 0, 3, 6, 9 steps with weights 1, 0.5, 0.25, 0.125 (before normalization).
2. **Given** `echo_decay` -0.5, **When** run, **Then** the copies alternate sign and the output stays within `[-1, 1]` of the source range (layer outlet; composite clamped).
3. **Given** `echo_decay` 1 and `echoes` 8, **When** run, **Then** the normalization keeps the output bounded (no blow-up) and the comb has deep teeth at the expected spatial frequencies.

---

### User Story 3 - It follows a real field (Priority: P1)

With a vecfield on in1, the walk direction and reach at each pixel come from the field, in
either walk mode, and the module stays bounded however the lobes cancel.

**Why this priority**: it is a vecfield consumer first; the field is the shape, this module is the character (`library-characteristics.md`).

**Independent Test**: a uniform-field texture gives the same result as the `angle` fallback of the same direction and magnitude; Streamline equals Straight in a uniform field; both stay finite and within the bound of G10 on a vortex field.

**Verify**: test: mirror equivalence cases (uniform field against the dial, Streamline against Straight); bench: GPU against the mirror on a uniform field and a vortex field, plus a boundedness check; manual: feed `f_vf_vortex` and look. Files do not exist yet.

**Acceptance Scenarios**:
1. **Given** a uniform field of the same direction as `angle` 30 and the same magnitude, **When** run, **Then** the output equals the no-field output within tolerance.
2. **Given** a vortex field, **When** `walk` is Streamline against Straight at a long reach, **Then** the ripples bend with the arms in Streamline and run along tangents in Straight (look, Matt).
3. **Given** a field producing a signed sum near zero at some pixels, **When** run, **Then** no output texel is non-finite and none exceeds the bound of G10.

---

### User Story 4 - Modulate reach and frequency by texture (Priority: P2)

A radius-mod texture changes the reach per pixel (as glow). A frequency-mod texture changes
the resonant frequency per pixel, so Q and ripple pitch vary across the picture.

**Why this priority**: the frequency mod is the doorway into spatially varying filters, but the module works without it.

**Independent Test**: a constant frequency-mod value equals the same `freq` set by the dial; a left-to-right ramp gives a ripple pitch that changes across the frame.

**Verify**: test: mirror closed forms for `freq_eff = freq * (1 + mod)` and `radius_eff = radius + mod * radius` (clamped as glow's 0 to 0.3, to be confirmed); bench: GPU against the mirror with constant and ramp mods; manual: patch a ramp and look.

**Acceptance Scenarios**:
1. **Given** both mod inlets unconnected, **When** run, **Then** the output equals the output with no modulation (`vs_black` = 0 adds nothing).
2. **Given** a constant frequency mod of 0.5 and `freq` 4, **When** run, **Then** the response equals `freq` 6 on the dial.

---

### User Story 5 - Composite, layer, mix and bypass (Priority: P2)

Outlet 0 is the composite, outlet 1 the isolated signed layer; `gain` and `mix_pct` follow the library names; bypass passes the source on both.

**Why this priority**: the library's output conventions; needed for use in chains.

**Independent Test**: at `mix_pct` 0 the composite equals the source; at bypass both outlets equal the source exactly; the layer carries negative values the composite clamps.

**Verify**: test: contract bench `tests/contracts/bench_modules.py` -> outlets, size, bypass row for both outlets; mirror of the composite formula; bench: float32 readback of the layer showing values below 0.

**Acceptance Scenarios**:
1. **Given** `mix_pct` 0, **When** run, **Then** out0 equals the source.
2. **Given** bypass on, **When** run, **Then** out0 and out1 each equal the source texture.
3. **Given** a hard edge and Resonant, **When** run with `gain` 1, **Then** out1 has negative texels next to the edge and out0 is clamped to 0 to 1.

---

### User Story 6 - A per-channel detune: rainbow ringing (Priority: P3)

R, G and B resonate at slightly different frequencies, so edges ring in colored fringes.

**Why this priority**: an expressive extra (the prism / chroma family), not v1 (G7). Listed so the dial set leaves room.

**Independent Test**: with detune 0 the three channels equal the plain response; with detune nonzero the channel impulse responses show the three closed-form frequencies.

**Verify**: none yet (P3, not in v1).

**Acceptance Scenarios**:
1. **Given** detune 0, **When** run, **Then** the output equals v1.
2. **Given** detune above 0, **When** an impulse is run, **Then** the three channels' ripples differ in pitch by the detune.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST take a source texture on in0 (with control messages; only this inlet triggers the pix) and a vecfield on in1 behind its own `vs_inState`; in0 unconnected outputs nothing, as the processor archetype in `f_vf_glow` (G21).
- **FR-002**: With no usable field the module MUST walk along a uniform direction set by `angle` (G4); a field pixel that decodes as `vs_black` MUST take the same fallback (G16).
- **FR-003**: A `kernel` menu MUST offer Resonant and Comb with the weight functions of G9 and G11, and a `walk` menu Straight and Streamline (G3).
- **FR-004**: Resonant output MUST be `sum(h_i * s_i) / sum(e_i)` and Comb output `sum(g^m * s_m) / sum(|g|^m)`; the denominator MUST be at least 1 and MUST NOT be a signed sum (G10, G11).
- **FR-005**: Streamline MUST re-read the field at each step; in a uniform field it MUST equal Straight within tolerance.
- **FR-006**: A `direction` of 0, 1 or 2 MUST give both sides, forward or backward, as in `f_vf_glow` (G14).
- **FR-007**: The radius mod MUST be additive and scale with `radius`; the frequency mod MUST scale `freq`; unconnected mods MUST be a no-op (G8, G21).
- **FR-008**: Out-of-frame taps MUST follow the edge rule of G15 on all four borders.
- **FR-009**: The module MUST output a composite on outlet 0 and the isolated signed layer on outlet 1, as float32, with the composite clamped to 0..1 (G6). `gain` and `mix_pct` MUST follow the library formula `driven = clamp(src + layer * gain)`, `comp = mix(src, driven, mix_pct / 100)`.
- **FR-010**: `color_mix` MUST blend the layer from full color to Rec. 709 luma (as `f_vf_glow`) (G7).
- **FR-011**: Bypass MUST pass the source on both outlets, driven by a codebox `bypass_gate` Param (G20).
- **FR-012**: The module MUST stay finite for every dial value, every field and every source: no division by a signed sum, `freq` clamped to the Nyquist limit of G9, `taps` and `echoes` clamped to their loop bounds.
- **FR-013**: The module MUST be built from `src/f_vf_resonate/definition.py` by `build/build_patcher.py`, registered in `src/f_modules/menu.py` (G23), with a `parameters` block, `autopattr` and the library panel conventions (`vsynth-bpatcher`).
- **FR-014**: The module MUST add no change to `src/f_vf_glow/`, `src/f_vf_streak/`, their docs, specs or baselines (G2).

### Non-Functional Requirements

- **NF-001**: The impulse response and frequency response in a uniform field MUST match the closed forms within the tolerance recorded at the first mirror and bench runs (G22).
- **NF-002**: Cost per frame at 512 squared and 1080p MUST be measured on the bench for both walks and three tap counts, and the target set from it (G18).
- **NF-003**: The bench MUST show the shipped codebox matches the NumPy mirror (tiers 1 and 2) and the contract bench MUST pass for both outlets and bypass.
- **NF-004**: The output size MUST follow the render size (`render_dim`), as the other consumers.
- **NF-005**: Dial names, units and ranges, including `freq` in cycles per reach and `decay` in e-folds per reach, MUST be recorded in `docs/f-reference/f_vf_resonate.md` so the Q formula is stated once.

---

## Success Criteria

1. In a uniform field, the measured impulse response matches the closed form for both kernels, and the frequency response matches `H(theta)` at three or more frequencies, within the recorded tolerance (mirror first, then bench log path).
2. For every combination of `kernel`, `walk` and `direction`, and a dial sweep including extremes, no output texel is non-finite and none exceeds the G10 bound (the mirror and bench both check).
3. Streamline equals Straight in a uniform field, and bends with the arms on a vortex field (the second by Matt's look, live, recorded with the date).
4. Cost at 512 squared and 1080p is reported from the bench with the log path; the target is set from it.
5. Matt, live: an edge on a real image visibly rings with a pitch that follows `freq`, and a comb gives countable echoes.

---

## Edge Cases

- `freq` above the Nyquist limit of G9: clamped to `taps / 2`; the doc says so.
- `decay` 0 with `freq` 0: all weights 1, a box blur; `decay` 0 with `freq` above 0: an undamped ripple (infinite Q), bounded by G10.
- DC gain near zero at some `freq`: no divide by it (G10); the layer is then near black on flat areas, as an audio resonator has no DC.
- `taps` 1: only the center tap; the output equals the source.
- A zero-vector pixel inside a real field: taps collapse onto the pixel (G16).
- Tap spacing above a pixel at long reach: the source is undersampled; banding and aliasing are expected; `jitter` hides, not fixes, them.
- Streamline walk leaves the frame: out-of-frame taps follow G15.
- `vs_inState` lag of about 180 ms when the field is connected or removed: the value test covers `vs_black` (G16); the direction may pass through the fallback for that time.
- Alpha: the composite takes the source alpha; the layer alpha is 1, as `f_vf_glow`.
- `char` upstream source: the source is quantized to 256 levels, so a faint ripple tail is visible only above that floor; the module's own output is float32.
- NaN in the source or field: the float math does not clamp on the way in; whether to contain it is open (not in the sibling modules either).

---

## Out of Scope

- Feedback combs and recursive resonators (an IIR needs a frame or multi-pass feedback stage); a feedback echo is a temporal-module question (`ideas/audio_inspired_visual.md` E).
- Changes to `f_vf_glow`, `f_vf_streak` or their docs, specs and baselines (G2); a negative-lobe mode on either stays an idea.
- Tensor-axis versions (`f_tf_aniso_blur`, `f_tf_hatch` cover the axis family).
- Spatial EQ and crossover (section C, a separate spec) and per-pixel dynamics (section A, `.specify/stable/f_dynamics/`); this module's output could feed them, nothing here depends on them.
- A kernel-impulse-response outlet (G19) and the per-channel detune (User Story 6) in v1.
- An FFT or large-kernel convolution; `vs_convolve` is 3x3 only.
- Any `src/` or `package/` file; this spec only.

---

## Provenance and verification state

- Design: Claude and Matt, chat 2026-11-24. No code, formula or module copied from outside. The damped-cosine FIR, the geometric-series frequency responses, `Q = omega / (2 d)` and the feedforward comb are standard signal-processing results.
- **Read offline by Claude, 2026-11-24:** `CLAUDE.md`; `HANDOFF.md` START HERE; `.specify/plan.md`; `.specify/gates.md`; `.specify/constitution.md` ("Verification Tiers"); `ideas/audio_inspired_visual.md`; the sibling specs `.specify/stable/f_dynamics/spec.md` and `.specify/stable/f_wavetable_wfg/spec.md` (shape only); `src/f_vf_glow/codebox_v1.gen` and `definition.py`; `src/f_vf_streak/codebox_v1.gen`; `docs/f-reference/f_vf_glow.md`, `f_vf_streak.md`, `f_caustic.md` (opening), `f_vf_prism.md` and `f_vf_chroma.md` (grepped for taps, loops and field handling), `f_vf_warp.md` (grepped), `f_vecfield_type.md`, `f_tf_aniso_blur.md` and `f_tf_hatch.md` (grepped), `library-characteristics.md` ("one field, five characters"); the `jit-gen-codebox` skill (`references/numerics-and-limits.md` and `sampling.md`, partial reads) and the `vsynth-bpatcher` skill (grepped). Glow's 48-step loop and its jitter hash, and streak's unrolled 8 steps with weights `mix(1, 1 - n/7, falloff)` and a divide by the weight sum, were read in the codeboxes; streak's `w_sum = 8 - 4 * falloff` matches its doc.
- **Not read:** `docs/vsynth-reference/patterns.md` beyond grepped lines; the installed Vsynth package (`~/Documents/Max 9/Packages/Vsynth/patchers/`), which this spec did not need (the module reuses `vs_inState` as the shipped consumers do); the stable specs `.specify/stable/f_vf_glow` and `f_vf_streak` (only grepped for bench and contract rows).
- **From the docs, not re-verified:** glow's 0.0573 ms active and 0.0582 ms bypassed at 512 squared (its doc, T036a); `boundmode="clamp"` working on both axes (`G-edge-wrap` row, bench 2026-11-14); `sample()`'s 8-bit interpolation weights and nearest-like reads at jumpy coordinates (`sampling.md`, benches 2026-09-22 to 2026-10-06); the loop and statement budget (skill benches); the `vs_inState` lag (`vsynth-bpatcher`).
- **Inferred, not observed:** that 8 streak-style taps hold at most about 4 cycles (Nyquist for 8 samples); the Q formula in the high-Q regime; the jitter phase smear; that float32 costs more than `char` here; the test tolerances; the walk sign convention (glow's doc says forward is `+field`, streak's code walks `-field`; which one this module copies is checked at build time).
- Nothing was run in Max. No mirror, bench or cost exists; every behavior above is a requirement, not an observation.
