# Tasks: f_rivalry Frequency mode

Spec: `spec_freq.md`. Plan: `plan_freq.md`. Commit at each checkpoint. **Bench runs need Matt's go, one named test, `-q`.** Records say who observed what and when. Readme, helpfile and notebook cell work is out of scope for now (Matt, 2026-12-18).

## Decisions

- **Matt, 2026-12-18:** per-frequency is a mode of rivalry; "Accept all" for Q1 to Q8 of the spec (D1).

## Phase 0: numbers and codeboxes (blocking)

- [ ] T001 DECISION GATE, verification tiers: tier 1 (mirror), tier 2 (bench: compile, GPU against mirror, cost) and tier 3 (Matt's look) all apply; record "n/a because ..." for any skipped.
- [ ] T002 NumPy mirror `tests/modules/gradmix/freq_mirror.py` (or beside the rivalry mirror) and `test_freq.py`: `freq_pic`, `freq_weight`, `freq_bins`, the whole chain; the checks listed in the plan; mutation check once (a wrong Hermitian index must fail).
- [ ] T003 Codeboxes in `src/f_rivalry/`: `codebox_fq_pic.gen`, `codebox_fq_wt.gen`, `codebox_fq_bin.gen`; an `equal_drive` Param on `codebox_step.gen`; the transform stages are the existing `codebox_gm_dft_*.gen` files used as separate pix instances.
- [ ] T004 `bench_freq.py` registered in `tests/lib/benchdeps.py`: compiles, GPU against the mirror per stage, the step with `equal_drive`. Needs Matt's go.
- [ ] T005 Cost at 1080p of each stage and the sum, against the 5 ms line for the extra alone. Needs Matt's go.

## Phase 1: mode in f_rivalry

- [ ] T006 `definition.py`: the mode menu (Pixels, Seamless, Frequency) replacing `seam_on`, the new stages, the state forced to 256 x 256 in Frequency, restart on mode change, draw order and spigots, out1 as the frequency map; rebuild; drift; the offline contract test.
- [ ] T007 Module contract bench for `f_rivalry` and `bench_rivalry.py` (the step codebox changed). Needs Matt's go.

## Phase 2: look (Matt)

- [ ] T008 Matt's live look: Frequency with two pictures, the dials, Rate, Coupling, Reset, out1 as the map; Luminance; whether the 128-across result is too soft. Then the notebook cell, reference doc, helpfile and README (not now).
