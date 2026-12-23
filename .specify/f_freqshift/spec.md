# Spec: f_freqshift (single-sideband spatial frequency shifter), spike-first

_Created: 2026-11-25_
_Status: **Speculative.** Draft spec so the idea is on record; no build before overview Q5 is answered and the NumPy spike below has been looked at. **Resolved with Matt: nothing yet.** Nothing was tried in Max or run. Shares the DFT pair with `f_convolve` and `f_phasemag` (overview S3, Q6)._
_Origin: `ideas/cross_synthesis.md` section 4b, extracted 2026-11-25 (offline, Claude). Overview and shared decisions: `.specify/cross_synthesis/overview.md`._

In audio a frequency shifter moves every partial by a constant number of Hz, not a ratio, so harmonics become inharmonic. It works on the analytic signal (Hilbert transform) times a complex exponential, keeping one sideband; a ring modulator keeps both. On images: shift every spatial frequency by a constant vector k0, so stripes of 8 px and 4 px periods move by the same additive amount in cycles per pixel and their ratio changes. The look is beating, moiré-like drift against the original, not zoom (zoom is multiplicative). A phase-only offset is translation (Fourier shift theorem); a phase ramp over time is a drift.

The two-sideband version, a ring modulator (`vs_op2` mult against `vs_wfg_3`), already exists in Vsynth per `audio_inspired_visual.md`; the new thing here is the single sideband. The note ranks this idea lowest: the idea is a stretch from audio, 2D has no unique analytic signal, and the cheap version exists.

## Phase 0 spike (2026-12-22)

_Claude, offline NumPy: `ideas/spectral_spike.py`; limits written before the first run. Matt has not looked. Stills: `scratch/experiments/spectral/freqshift_*.png` (local)._

- **The math works:** stripes at 20 and 40 shifted by 7 land at 27 and 47 only; the ring modulator gives 13, 27, 33 and 47.
- **It differs from the ring modulator by the numbers** (0.34 to 0.67 of contrast is unexplained by it, limit 0.20), **but not much to the eye:** both read as stripes laid over the picture. The single sideband bends its stripes around edges where the ring modulator cuts them.
- **Lean (Claude):** park it. `vs_op2` with `vs_wfg_3` gets most of the look. Matt's call, from the stills.

---

## Clarifications

### Resolved with Matt

None yet.

### Proposed by Claude, not decided

- **G1 Name.** `f_freqshift` (gate N1).
- **G2 Spike first (overview Q5).** Phase 0 is a NumPy spike, not a module: stripes at two frequencies, ring-modulate, then do the single sideband by half-plane masking in `fft2`, and look: does the single sideband read as "drifting inharmonic stripes" and the ring mod as "two copies"? Is the extra machinery worth it? If not, close the idea (a gates row `P-freqshift`, parked with this tripwire: a periodic-input use case appears).
- **G3 Route.** Spectral (the repo's 256² DFT): forward transform, shift the spectrum by k0 with a mod-256 index offset (`nearest()` with an offset), mask the half-plane that would alias, inverse. The spatial route (Gabor quadrature, `ideas/f_gabor.md`: about 169 taps for the 13x13 disc loop per orientation, per that note) shifts only a band, not the whole image, and is not specified here.
- **G4 Direction choice.** 2D has no unique analytic signal; the half-plane to keep is a design choice: `sideband` menu: Both (a ring modulator, for comparison), Upper, Lower, where "upper" is the half-plane on the positive side of the shift direction. Not a bug; it must be in the helpfile.
- **G5 Controls.** `shift_x`, `shift_y` in cycles per frame width and height (signed; default 0 and 0 = identity), `sideband`, `output` menu (Real part, Magnitude), `window` toggle (as `f_phasemag` G6), `mix_pct`, `bypass`. A time ramp is an external `f_lfo` driving the shift dials (dials only in v1).
- **G6 Luma only.** The operation is nonlinear in practice (half-plane masking and taking the real part), so the R+iG packing is out for the same reason as `f_phasemag` G5; v1 is luma in, gray out.
- **G7 Output.** The inverse is complex; Real part is signed and can leave 0 to 1; Magnitude is nonnegative and looks different (no beating, an envelope). Clamp 0 to 1 at the outlet; a Mid-gray encoding is a later gate (as `f_phasemag` G8).
- **G8 Cost.** Same chain as `f_convolve` minus the IR: forward (2), shift-and-mask (1), inverse (2), about 5 passes, roughly 2.5 to 3.3 ms at the documented 0.5 to 0.65 ms per pass (inferred; unmeasured).
- **G9 Menu category** (`G-menu` open) and helpfile (`f-helpfile` skill), only if the spike passes.

---

## User Stories

### User Story 1 - The spike decides (Priority: P1)

**Why**: the note's own risk list puts this idea last; a free offline look settles whether to build.

**Independent Test**: stripes at periods p1 and p2 shifted by k0 appear at frequencies f1 + k0 and f2 + k0 (the difference f2 - f1 is unchanged), where a ratio change would give a different difference.

**Verify**: test: `tests/modules/freqshift/test_freqshift.py` (NumPy mirror): peak frequencies of a two-stripe image before and after, SSB versus ring mod; manual: Matt looks at the two NumPy figures (SSB and ring mod) and answers Q5.

**Acceptance Scenarios**:
1. **Given** two stripe frequencies, **When** shifted by k0 in Upper, **Then** the output has energy at f1 + k0 and f2 + k0 only (within one bin) and none at f - k0.
2. **Given** `sideband` Both, **When** run, **Then** the output has both sidebands (the ring modulator).
3. **Given** shift 0, **When** run, **Then** the output equals the input within the tolerance.

### User Story 2 - Shift by a constant vector on a periodic input (Priority: P2, only if the spike passes)

**Independent Test**: a periodic grating shifted along its own axis changes frequency by exactly k0; shifted across its axis it gains an orthogonal component.

**Verify**: test: mirror on a grating at both shift directions; bench: `tests/modules/freqshift/bench_freqshift.py` GPU against the mirror; manual: Matt, live, a `vs_wfg_3` grating in, a drifting shift out.

### User Story 3 - Bypass, empty inlet, no frame delay (Priority: P3)

**Verify**: contract bench; a changed frame appears in the same frame; inlet 0 empty gives no error.

---

## Requirements

### Functional Requirements (apply only after the spike passes)

- **FR-001**: The module MUST shift every spatial frequency of the luma by `(shift_x, shift_y)` cycles per frame, keeping one half-plane per `sideband` (G3, G4).
- **FR-002**: The shift MUST be by an exact integer bin offset on the 256 grid, so fractional cycle values are rounded to the nearest bin (stated in the helpfile); continuous shifting would need a phase ramp and is out of v1.
- **FR-003**: `output` MUST offer Real part and Magnitude (G7).
- **FR-004**: The DFT stages MUST be float32, `nearest()` at texel centers, from the generator shared with `f_convolve` and `f_phasemag` (overview S3).
- **FR-005**: The module MUST be a forward chain with no frame delay; `bypass` is inlet 0 on the outlet.
- **FR-006**: Built from `src/f_freqshift/definition.py` by `build/build_patcher.py`.

### Non-Functional Requirements

- **NF-001**: Cost measured on the bench, no target before the first run (G8 is inferred).
- **NF-002**: Codebox matches the mirror; contract bench passes.

## Success Criteria

1. The NumPy spike's two figures exist and Matt has answered Q5 (build or close), with the date.
2. If built: the peak-frequency test of User Story 1 passes on the mirror and the GPU.
3. Matt, live, on a periodic input: the shift reads as drifting inharmonic stripes, recorded with the date.

## Edge Cases

- Natural photos: mush, nothing for the eye to track (the note's "Bad"); the helpfile says to use periodic inputs.
- Half-plane choice: shifting along the image's dominant stripe direction versus across it.
- A shift past Nyquist wraps in the 256 grid: aliasing; the dial range is limited below it (set at the spike).
- Result leaves 0 to 1 in Real part; clamped.
- The cheap ring-mod version already exists, so the module must show a visible difference from it (User Story 1, scenario 2 against 1), or it is not worth shipping.

## Out of Scope

- The spatial (Gabor) route, a time-ramped shift inside the module, a color path, a spectrum texture type (overview Q6).
- Anything per-bin and content-adaptive (`f_phasemag`).

## Provenance and verification state

- Design: Claude, offline, 2026-11-25, from `ideas/cross_synthesis.md` section 4b, whose own ranking is "low-medium value, high effort, high risk". Matt has not seen these gates.
- The ring-modulator coverage is the idea note's reading of `audio_inspired_visual.md`; the Gabor tap count is that note's reading of `f_gabor.md`; neither was reopened for this spec.
- The costs are inferred. Nothing ran.
