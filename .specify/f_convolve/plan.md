# Implementation Plan: f_convolve

**Date**: 2026-11-25
**Spec**: .specify/f_convolve/spec.md

Written offline by Claude from the spec, `src/f_vf_fluid/gen_dft.py` (head read this session) and the idea note. No gate is decided by Matt. The DFT cost figures are the docs' (per `ideas/cross_synthesis.md`), not re-measured. Nothing was run in Max. This module is the **first consumer of the shared DFT generator**; `f_phasemag` and `f_freqshift` plans depend on its Phase 1.

---

## Summary

A processor with a source inlet and an IR inlet. Both are minified to a 256² grid, transformed (forward x then y), multiplied bin by bin as complex numbers, inverse-transformed (y then x), and the real part is magnified to render size. The R and G channels share one complex field (R real, G imaginary) and B takes another, with one monochrome IR shared by all channels; this is valid because the kernel is real (overview S5a, derived, to be confirmed in NumPy at T011).

**The risks are cost and the grid.** The documented DFT is a direct O(N) per texel per axis at N = 256 baked in, about 0.5 to 0.65 ms per pass; with the IR transformed every frame the chain is about 6 to 7 passes, roughly 3 to 4.5 ms (inferred, unmeasured). The 256² grid makes the output soft by design (spec G3). Circular wrap is the third risk (spec G7).

---

## Technical Context

- **Runtime**: Max 9, `jit.gl.pix`, `@type float32`, `nearest()` at texel centers, `@adapt 0`; stages generated from one template as in `src/f_vf_fluid/gen_dft.py` (N asserted to appear exactly twice per file).
- **Packing**: float32 RGBA carries two complex fields per pass (R,G and B,A), per the `gen_dft.py` header. Here: source field 1 = (R, G), field 2 = (B, 0); the IR needs its own field: three complex fields exceed one pass, so the IR transform is a separate pass pair (or rides the imaginary part of field 2 with a conjugate separation; plan choice at T014, spec leaves it).
- **Tooling**: mirror `tests/modules/convolve/convolve_mirror.py` on `np.fft.fft2` and, independently, a direct circular convolution as the reference. The DFT stage mirror in the repo is `tests/modules/fluid/fluid_mirror.py` (per `gen_dft.py`'s docstring); the `tests/math/test_fft_separable.py` it also names was not found by `ls tests/math` this session (the directory listing had no fft file): to be checked at T010.
- **No frame delay**: forward chain; every stage runs every draw (inferred), so the IR transform is per frame (spec G8).

## Constitution Check

`.specify/constitution.md` was not re-read.

✅ Numbers before eyes: the NumPy convolution and its two references precede any codebox (mechanical: `test_convolve.py`).
✅ Float32 and `nearest()` on every DFT stage (FR-005) (mechanical: the generator's assert and the bench).
✅ Bypass via `bypass_gate` (mechanical: contract bench).
⚠️ Cost: measured at the first bench, no target before (NF-001).
⚠️ Fixed 256 literal (NF-003): no size choice without regenerating; accepted by the spec.
⚠️ Shared generator (FR-009): the module must not fork the DFT template; ADR-1.

## ADR-1: where the shared DFT generator lives (proposed, Matt confirms with overview Q6)

`gen_dft.py` today writes four stages for `f_vf_fluid` only (stage names, titles and the NaN/Inf guard in `ix`). Proposal: factor the template into a shared script that takes a stage list and a packing and writes `.gen` files into the consuming module's folder; `f_vf_fluid` keeps its output byte-identical (drift and its bench are the check). Location of the shared script is open (candidates: `src/_shared/` or `build/`); decided at T014. Refactoring `f_vf_fluid`'s generator is **not** part of this module's first phase: Phase 1 may copy the template into `src/f_convolve/gen_dft.py` marked "to be shared", and the factoring is a gated task, because touching `f_vf_fluid`, `f_ks` and `f_wave_field`'s generator risks three shipped modules.

## Project Structure

```
tests/modules/convolve/
  convolve_mirror.py         # float32 mirror: grid minify, fft2, IR normalize, multiply, ifft2, packing R+iG / B
  test_convolve.py           # US1-US3 cases (impulse, Gaussian IR, packing leak, normalize, Wrap vs Pad)
  bench_convolve.py  bench_convolve_module_cost.py
src/f_convolve/
  definition.py  gen_dft.py (template, see ADR-1)  codebox_dft_*.gen  codebox_mul.gen  codebox_in.gen  codebox_out.gen
package/patchers/f_convolve.maxpat   docs/f-reference/f_convolve.md   package/help/f_convolve.maxhelp
src/f_modules/menu.py (entry)   README.md (Patches row; demo_convolve stub)
```

## Phases

0. **Offline.** Gates, mirror, packing check, tests.
1. **Build.** Minify-in, forward chain, multiply, inverse chain, magnify; patcher; bench; cost bench.
2. **Looks.** Matt: bold IRs on sparse sources; Wrap versus Pad.
3. **Docs and preflight.**

## Risks

| Risk | Handling |
|---|---|
| Cost above budget with the per-frame IR transform | measured first; route d (precomputed IR spectrum) is a later gate tied to Q6 |
| R+iG packing leaks | the mirror test; fall back to one real image per field (cost: one more pair) |
| Wrap artifact objectionable | Pad mode, default chosen by Matt after looking at both |
| Touching the shared generator breaks shipped modules | ADR-1: copy first, factor under a gate with their benches as the check |
