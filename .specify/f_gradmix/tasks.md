# Tasks: f_gradmix

Spec: `spec.md`. Plan: `plan.md`. Commit at each checkpoint. **Bench runs need Matt's go, one named test, `-q`.** Records say who observed what and when.

## Decisions

- **Matt, 2026-12-18:** gradient-domain direction; Q2 soft 256 first; "Accept all" for Q1 and Q3 to Q9 (Q8 as corrected to Color / Tone beside Blend). Q9 (the global effect) is for his live look.

## Phase 0: numbers and codeboxes (blocking)

- [ ] T001 DECISION GATE, verification tiers: tier 1 (mirror) applies; tier 2 (bench: compile, GPU against mirror, bypass, cost) applies; tier 3 is Matt's look. Record "n/a because ..." for any skipped.
- [ ] T002 NumPy mirror `tests/modules/gradmix/gradmix_mirror.py` and `test_gradmix.py` (float32): constant w gives A, B and the plain mix; the step-edge case; Mix 0 and 100; Color; Edge; range clamp; and the soft-256 route compared with the full-size rebuild on the spike's pairs (record the numbers).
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
