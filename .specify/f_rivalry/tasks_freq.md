# Tasks: f_rivalry Frequency mode

Spec: `spec_freq.md`. Plan: `plan_freq.md`. Commit at each checkpoint. **Bench runs need Matt's go, one named test, `-q`.** Records say who observed what and when. Readme, helpfile and notebook cell work is out of scope for now (Matt, 2026-12-18).

## Decisions

- **Matt, 2026-12-18:** per-frequency is a mode of rivalry; "Accept all" for Q1 to Q8 of the spec (D1).

## Phase 0: numbers and codeboxes (blocking)

- [x] T001 DECISION GATE, verification tiers: tier 1 (mirror), tier 2 (bench: compile, GPU against mirror, cost) and tier 3 (Matt's look) all apply; record "n/a because ..." for any skipped.
      _Claude, offline, 2026-12-18: all three tiers apply, none skipped._
- [x] T002 NumPy mirror `tests/modules/gradmix/freq_mirror.py` (or beside the rivalry mirror) and `test_freq.py`: `freq_pic`, `freq_weight`, `freq_bins`, the whole chain; the checks listed in the plan; mutation check once (a wrong Hermitian index must fail).
      _Claude, offline, 2026-12-18: `tests/modules/gradmix/freq_mirror.py` and `test_freq.py` 7/7 (`tests/logs/20261218-173426-offline.log`, git eed10f95 dirty). Observed: the Hermitian split of the packed spectrum equals fft2 of each picture alone (1.3e-9 and 6.0e-9 relative); w = 1 and w = 0 equal `f_phasemag`'s swap and reverse swap (2.9e-11, 3.7e-9); identical pictures cross to themselves for any weight (7.7e-7); a symmetrized weight gives a real result (imaginary part 0, against 0.277 for a raw weight); equal dominance gives the constant 0.5 weight; the weight is in 0..1 and symmetric about DC; the Gaussian keeps constants and the mean. Two mutations are caught (an off-by-one bin -k index in the split; an unsymmetrized weight). Equal drive needs no new competition code (the existing step with `ia = ib = 1` is its default; FR-003's Param is a codebox matter for T003). **On the pairs (synthetic noise/rings and gradient/bars, 256 render, 200 equal-drive steps from a reset): A leads 47 to 49% of bins, the picture changes between steps 150 and 200 (mean 0.069 and 0.016), output in 0..1. But the result is close to the plain 50/50 mix: mean luma distance from the A to B interval is 0.047 (noise/rings) and 0.009 (gradient/bars), against the 0.1 that the spec's story 1 asks for, and against 0.26 and 0.32 in the RGB spike (V4e crossed, per channel, full result rather than a correction on the average). Story 1's acceptance is NOT met in this form (the test does not assert it; it records the numbers). Inferred reasons, not tested: Luminance only (Q3), the 128-across correction added to a full-size average (the result is mostly the average), and the spread normalization. For Matt to decide before the codeboxes: show the hybrid itself rather than a correction on the average, or per channel, or accept a subtle effect and judge it live.**_
      _Claude, offline, 2026-12-18, after Matt's "per channel": `freq_mirror.py` gained `fpic_rgb`, `rgb_result`, `frequency_rgb` (forms `correction` and `hybrid`); `test_freq.py` 8/8 (`tests/logs/20261218-173730-offline.log`). Observed: the packed pipeline (R + iG and B in one inverse) equals three single-channel runs to 3e-7; mean RGB distance from the A..B segment 0.166 and 0.170 (noise/rings, correction and hybrid forms) and 0.110 and 0.111 (gradient/bars): **story 1's 0.1 is met**; change between steps 150 and 200 0.074 and 0.039; output within 0..1 and Mix 0 the 50/50 mix. The two forms differ by about 0.004, so the Seamless final stage is kept. T003 now writes `fpa`, `fpb`, `fwt`, `fbin` (and the `equal_drive` Param), six transform instances (plan_freq.md, "Per channel"); cost expected over 5 ms (inferred)._
- [ ] T003 Codeboxes in `src/f_rivalry/`: `codebox_fq_pica.gen`, `codebox_fq_picb.gen` (per channel, D2), `codebox_fq_wt.gen`, `codebox_fq_bin.gen`; an `equal_drive` Param on `codebox_step.gen`; the transform stages are the existing `codebox_gm_dft_*.gen` files used as separate pix instances.
- [ ] T004 `bench_freq.py` registered in `tests/lib/benchdeps.py`: compiles, GPU against the mirror per stage, the step with `equal_drive`. Needs Matt's go.
- [ ] T005 Cost at 1080p of each stage and the sum, against the 5 ms line for the extra alone. Needs Matt's go.

## Phase 1: mode in f_rivalry

- [ ] T006 `definition.py`: the mode menu (Pixels, Seamless, Frequency) replacing `seam_on`, the new stages, the state forced to 256 x 256 in Frequency, restart on mode change, draw order and spigots, out1 as the frequency map; rebuild; drift; the offline contract test.
- [ ] T007 Module contract bench for `f_rivalry` and `bench_rivalry.py` (the step codebox changed). Needs Matt's go.

## Phase 2: look (Matt)

- [ ] T008 Matt's live look: Frequency with two pictures, the dials, Rate, Coupling, Reset, out1 as the map; Luminance; whether the 128-across result is too soft. Then the notebook cell, reference doc, helpfile and README (not now).
