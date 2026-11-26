# Implementation Plan: f_freqshift

**Date**: 2026-11-25
**Spec**: .specify/f_freqshift/spec.md

Written offline by Claude from the spec and the idea note. **Speculative:** the plan is a spike plus a conditional build. No gate is decided by Matt. Nothing was run in Max. The build half depends on `f_convolve` Phase 1 (shared DFT template) and on Matt's answer to overview Q5.

---

## Summary

Phase 0 is a NumPy spike only: two-stripe image, ring modulation versus single sideband by half-plane masking, and Matt's look. If Q5 is answered build, the module is a luma processor: minify, optional Hann, forward pair, a shift-and-mask stage (spectrum index offset by `(shift_x, shift_y)` bins with the kept half-plane), inverse pair, Real or Magnitude, magnify. About 5 passes (inferred), the same chain as `f_phasemag` with a different middle stage.

**The risk is value, not feasibility**: the note ranks it lowest, the 2D analytic signal is ambiguous (a direction must be chosen), and a ring modulator already exists. The plan therefore stops after the spike unless Matt says build.

---

## Technical Context

- **Runtime (if built)**: Max 9, `jit.gl.pix`, float32, `nearest()` with a mod-256 index offset, `@adapt 0`, stages from the shared DFT template.
- **Shift is integer bins** on the 256 grid (spec FR-002); sub-bin shifts would need a phase ramp and are out of v1.
- **Half-plane mask**: for `sideband` Upper or Lower, keep bins whose frequency component along the shift direction is positive or negative; bins that would alias past Nyquist are dropped (spike confirms the exact rule).
- **Tooling**: mirror `tests/modules/freqshift/freqshift_mirror.py` on `np.fft.fft2`; `tests/run.sh -q tests/modules/freqshift`.

## Constitution Check

`.specify/constitution.md` was not re-read.

✅ Numbers before eyes: the spike and the peak-frequency test precede any codebox.
✅ Float32, `nearest()` on the DFT stages; bypass via `bypass_gate` (if built).
⚠️ Value: gated on Q5 and the spike's pictures; the build phases are conditional.
⚠️ Direction choice (G4) is a design decision, not a bug; helpfile says so.
⚠️ Real-part output is signed (G7).

## Project Structure

```
tests/modules/freqshift/
  freqshift_spike.py         # Phase 0: stripes, ring mod, SSB by half-plane masking, figures
  freqshift_mirror.py        # (if built) shift + mask + real/magnitude, float32
  test_freqshift.py          # peak-frequency tests, shift 0 identity, Both = ring mod
  bench_freqshift.py  bench_freqshift_module_cost.py   # (if built)
src/f_freqshift/   (if built)
  definition.py  codebox_dft_*.gen (shared template)  codebox_shift.gen  codebox_in.gen  codebox_out.gen
package/patchers/f_freqshift.maxpat   docs/f-reference/f_freqshift.md   package/help/f_freqshift.maxhelp   (if built)
src/f_modules/menu.py (entry)   README.md (Patches row; demo_freqshift stub)   (if built)
```

## Phases

0. **Spike (offline, NumPy).** Gates, spike, Matt's look, build or close.
1. **Mirror and tests** (only if build).
2. **Build** after `f_convolve` Phase 1.
3. **Looks, docs, preflight.**

## Risks

| Risk | Handling |
|---|---|
| SSB does not read differently from the ring mod | close the idea; park as `P-freqshift` with the tripwire "a periodic-input use case appears" |
| Natural images give mush | helpfile says periodic inputs; not a blocker |
| Aliasing past Nyquist at large shifts | dial range limited at the spike |
| Integer-bin shifts feel steppy when animated | recorded at Matt's look; phase-ramp variant is a later gate |
