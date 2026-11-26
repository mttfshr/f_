# Implementation Plan: f_phasemag

**Date**: 2026-11-25
**Spec**: .specify/f_phasemag/spec.md

Written offline by Claude from the spec and the idea note. No gate is decided by Matt. Nothing was run in Max. **Depends on `f_convolve` Phase 1** for the shared DFT stage template (`.specify/f_convolve/plan.md` ADR-1), and on the shared offline experiment (overview S1) for whether to build at all.

---

## Summary

A processor with two texture inlets: A (magnitude donor) and B (phase donor). Both go to a 256² grid, optionally Hann-windowed, and through one forward pair with A in the real part of field 1 and B in the real part of field 2. A per-bin stage forms `out_hat = M * P` (no `atan2`), then one inverse pair, then range handling and magnify. Luma only in v1.

**The risks are the per-bin eps behavior and whether the swap reads on Matt's material.** The second is answered by the NumPy experiment before any GPU work; the first is tuned in the mirror.

---

## Technical Context

- **Runtime**: Max 9, `jit.gl.pix`, float32, `nearest()`, `@adapt 0`, stages from the shared DFT template.
- **Packing**: A and B each real: field 1 = A + 0i, field 2 = B + 0i, so a single forward pair transforms both (the two fields per pass of `gen_dft.py`'s header). The nonlinear per-bin stage reads A_hat and B_hat as separate complex values with no conjugate separation needed.
- **Per-bin stage**: `M = mix(|A_hat|, |B_hat|, mag_mix)`; `P = normalize(mix(A_hat/(|A_hat|+eps), B_hat/(|B_hat|+eps), phase_mix))`; the second `eps` guards phasor cancellation (spec G3, G4).
- **Passes** (inferred): forward 2, swap 1, inverse 2 = 5, plus minify and magnify, roughly 2.5 to 3.3 ms at the documented per-pass cost.
- **Tooling**: mirror `tests/modules/phasemag/phasemag_mirror.py` on `np.fft.fft2`; `tests/run.sh -q tests/modules/phasemag`.

## Constitution Check

`.specify/constitution.md` was not re-read.

✅ Numbers before eyes: the NumPy swap on a real pair decides the build (mechanical: experiment script, mirror test).
✅ Float32, `nearest()` on the DFT stages (FR-005).
✅ Bypass via `bypass_gate`.
⚠️ Eps and edge seam (G4, G6): tuned offline, recorded.
⚠️ Result is signed (G8): the `range` menu default comes from the experiment.
⚠️ Depends on an unbuilt shared generator: if `f_convolve` stalls, this module copies the template under the same ADR-1 caution.

## Project Structure

```
tests/modules/phasemag/
  phasemag_experiment.py     # shared Phase 0 script, part ii: swap, Hann, per-tile; figures on Matt's pair
  phasemag_mirror.py         # float32 mirror: window, fft2, per-bin M*P, ifft2, range
  test_phasemag.py           # US1-US3 cases
  bench_phasemag.py  bench_phasemag_module_cost.py
src/f_phasemag/
  definition.py  codebox_dft_*.gen (shared template)  codebox_swap.gen  codebox_in.gen  codebox_out.gen
package/patchers/f_phasemag.maxpat   docs/f-reference/f_phasemag.md   package/help/f_phasemag.maxhelp
src/f_modules/menu.py (entry)   README.md (Patches row; demo_phasemag stub)
```

## Phases

0. **Offline.** Gates, shared experiment (part ii), mirror, tests. Stop/go on the pictures.
1. **Build** after `f_convolve` Phase 1: swap stage, in and out stages, patcher, bench, cost bench.
2. **Looks.** 3. **Docs and preflight.**

## Risks

| Risk | Handling |
|---|---|
| Swap does not read as the phase donor on Matt's pair | stop at Phase 0; record; park with that tripwire |
| Speckle or wash from `eps` | tuned in the mirror, recorded at the first run |
| Seam cross | Hann window default on (G6); mirror test on a gradient |
| Signed output leaves 0 to 1 | `range` menu; helpfile says which |
| Whole-frame swap not enough (small-patch caveat) | tiled version is a different module; out of scope until the experiment says so |
