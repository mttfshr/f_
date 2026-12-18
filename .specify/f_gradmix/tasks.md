# Tasks: f_gradmix

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. **Bench runs need Matt's go, one named test, `-q`.** Records say who observed what and when.

## Decisions

- **Matt, 2026-12-18:** gradient-domain direction; Q2 soft 256 first; "Accept all" for Q1 and Q3 to Q9 (Q8 as corrected to Color / Tone beside Blend). Q9 (the global effect) is for his live look.

## Phase 0: numbers and codeboxes (blocking)

- [x] T001 DECISION GATE, verification tiers: tier 1 (mirror) applies; tier 2 (bench: compile, GPU against mirror, bypass, cost) applies; tier 3 is Matt's look. Record "n/a because ..." for any skipped.
      _Claude, offline, 2026-12-18: all three tiers apply, none skipped (a new module with a numerical solve and a GPU cost unknown)._
- [ ] T002 NumPy mirror `tests/modules/gradmix/gradmix_mirror.py` and `test_gradmix.py` (float32): constant w gives A, B and the plain mix; the step-edge case; Mix 0 and 100; Color; Edge; range clamp; and the soft-256 route compared with the full-size rebuild on the spike's pairs (record the numbers).
      _Claude, offline, 2026-12-18: `tests/modules/gradmix/gradmix_mirror.py` and `test_gradmix.py` 9/9 (`tests/logs/20261218-141408-offline.log`, git 8b62cdf8 dirty). Observed: weight 1, 0 and a constant weight give A, B and the plain mix to 6e-8 (tol 2e-5); the solve returns a known zero-mean field to 9e-8; laplacian(output) equals the divergence of the mixed gradient to 4.6e-7 at full size and the output keeps the plain mix's mean to 5.4e-7 (the mutation without the one-cell shift leaves a residual of 0.17, about 4e5 times larger, so it is caught); the half-frame weight step cuts the jump across the edge to 0.065 against 0.247 for the plain mix (ratio 0.26) and keeps each picture's structure (gradient error 4% and 5%); Mix 0, 50 and 100 as specified; Color luma keeps the plain mix's chroma to 1.5e-7 and equals Color channel on gray pictures; Edge wrap is translation-equivariant to 1.2e-7 and mirror is not (difference 0.28; mirror against wrap 0.34 on ramps). The soft 256 route against the full-size rebuild on synthetic pictures with bars and a checker 8 texels wide: at 2 x reduction (render 512) it recovers 96% of the full correction with a step and smooth-modes weight and 87% with a patchy weight; at 4 x reduction (render 1024, patchy weight) 82%. **These are synthetic pictures with smooth weights (patches softened over 0.2 of the range); the earlier spike with sharper, noisier rivalry weights found the correction much harder to recover at 1/4 size (error 0.06 and 0.24 against an effect of 0.12 and 0.16), so how much the soft route keeps depends strongly on how sharp the weight map is. 1080p is about 4 x vertically and 7.5 x across the 256 grid, which no test here covers.** An earlier version of the soft-route test used 2 x 2 blocks of a 256 picture and measured nothing; fixed before the run above. Not yet run in Max or benched._
- [ ] T003 Codeboxes in `src/f_gradmix/`: `min`, the forward and inverse DFT stages (copy `f_phasemag`'s, ADR-1), `solve`, `out`. Decide the number of chains for Per channel and Luminance.
- [ ] T004 `bench_gradmix.py` from the template, registered in `tests/lib/benchdeps.py`: compiles, GPU against the mirror per stage, bypass, Mix 0 identity. Needs Matt's go.
- [ ] T005 Cost at 1080p (each stage an upper bound, as the phasemag record); `P-cost-over` row if over 5 ms. Needs Matt's go.

## Phase 1: module

- [ ] T006 `src/f_gradmix/definition.py`: inlets, the chain, the controls of the plan, bypass via `bypass_gate`, `vs_inState` on inlets 1 and 2, `render_dim`; build with `build/build_patcher.py`; add a `BYPASS_EXPECT` entry.
- [ ] T007 Registration: menu entry (Color / Tone, beside Blend), README Patches row and `demo_gradmix` Demos stub, launcher regenerated, `docs/f-reference/f_gradmix.md`, helpfile, credits and provenance rows.
- [ ] T008 Module contract bench (`BENCH_MODULES=f_gradmix`), drift, offline suites. Needs Matt's go.

## Phase 2: looks (Matt)

- [ ] T009 Matt's live look: the module with `f_rivalry` out1 on inlet 2 (patches without cut edges), the global shift per patch (Q9), flicker at a fast weight map, Wrap against Mirror.
- [ ] T010 Notebook cell `gradmix` (the mirror on the notebook's sources), text review, preflight, reconcile gates and plan; promote to `.specify/stable/` on Matt's go.
