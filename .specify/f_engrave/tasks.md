# Tasks: f_engrave

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-08 (Claude, with Matt). No module code yet.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention for this list:** a gate marked **PRELIMINARY** was decided by Claude's own recommendation on Matt's instruction (2026-11-08), not by Matt. It stays unticked until Matt confirms it or a measurement settles it. **Phase 1 onward is conditional:** it is written generically here and is rewritten at the decision gate (T030) once the method is chosen. If the gate says stop, Phases 1 to 3 are not done.

## Expected source layout

```
tests/modules/engrave/spike/{fields.py, metrics.py, cand_a_lic.py, cand_b_iso.py, cand_c_dist.py, cand_d_phase.py, cand_e_gabor.py, spike_report.md}
(after the decision) src/f_engrave/{definition.py, codebox_*.gen}
tests/modules/engrave/{engrave_mirror.py, test_engrave.py, bench_engrave.py, bench_engrave_module.py}
package/patchers/f_engrave.maxpat    docs/f-reference/f_engrave.md    package/help/f_engrave.maxhelp
```

## Phase 0: the spike (BLOCKING for everything else)

- [x] T001 [GATE] DECIDED (Matt, 2026-11-08): the line-field method is a Phase 0 gate; the three candidates are tried and chosen by looking and by measured criteria.
- [x] T002 [GATE] DECIDED (Matt, 2026-11-08): `f_engrave` is separate from `f_tf_hatch`; hatch stays as it is.
- [ ] T003 [GATE G1] PRELIMINARY: the spike is part of tier 1; tiers 2 and 3 apply to the winner.
- [ ] T004 [GATE G3] PRELIMINARY: lengths in frame heights, shared with `f_vf_erode` and `f_halftone`.
- [x] T005 [GATE G4] DECIDED (Matt, 2026-12-07, by taking E, which was offered as needing state): state is accepted. Reason: without it E is ragged on curves (spike report). Bypass per plan ADR-6.
- [ ] T006 [GATE G7/G8] PRELIMINARY: tone-to-width by `|s| < tone/2`, per-line tone read, hairlines by a texel-wide antialiasing ramp (plan ADR-4).
- [x] T007 Read `docs/f-reference/f_tf_hatch.md` and `docs/f-reference/f_tensor_type.md` again for the exact raw-tensor encoding and decode idiom; write the decode into `tests/modules/engrave/spike/fields.py` so the fields are real encoded tensors, not angles.
- [x] T008 [US1] Write `tests/modules/engrave/spike/fields.py`: F1 uniform (0, 45, 90 degrees and one other), F2 concentric rings, F3 gentle bend, F4 radial rays, F5 a wedge and a saddle; each with a flat-tone image, a ramp, and a small-perturbation copy (plan ADR-2).
- [x] T009 [US1] [US2] [US3] Write `tests/modules/engrave/spike/metrics.py`: area law, tone extremes, spacing coefficient of variation along a transect, angle error between the drawn lines and the axis in high-coherence regions, continuity (longest unbroken line as pitches), stability under perturbation (spec SC-001 to SC-005). Test the metrics on a hand-drawn ideal image (parallel lines at `pitch`) so they give 0 error there.
- [x] T010 [P] [US1] Candidate A, `cand_a_lic.py`: LIC over a stripe seed. Run on F1 to F5; record the metrics. Prediction to check (inferred): it fails F2 and F3.
- [x] T011 [P] [US1] Candidate B, `cand_b_iso.py`: iso-lines of smoothed tone, with and without gradient normalisation. Prediction (inferred): spacing fails.
- [x] T012 [P] [US1] Candidate C, `cand_c_dist.py`: distance-from-previous-line placement, with a jump-flooding-style multi-pass approximation noted. Prediction (inferred): exact near the seed, drifts elsewhere.
- [x] T013 [P] [US1] Candidate D, `cand_d_phase.py`: a global phase solve on a coarse grid in the style of "Stripe Patterns on Surfaces" (recalled from memory, not read; fetch the paper first if Matt allows, or note that the implementation is from memory). Record iterations to converge, working grid size and how the solved field is interpolated.
- [x] T014 [P] [US1] Candidate E, `cand_e_gabor.py`: oriented Gabor or phasor-style kernels (recalled from memory, not read); record taps per pixel and the line-break statistics.
- [x] T015 Write `tests/modules/engrave/spike/spike_report.md`: the numbers for every candidate on every field, the shader-limit feasibility of each (statements, reads per stage, state, cost against `f_tf_hatch`), and the images saved as PNGs next to it. No thresholds are chosen before the numbers are in.
- [x] T016 [US2] [US3] Check the geometric caveat of the plan (spacing between streamlines depends on the field's divergence) against the F4 numbers; record whether the spec's SC-002 should apply only to F1 to F3.

## Decision gate

- [x] T030 [GATE G2] DECIDED (Matt, 2026-12-07): candidate E ("Take E forward"), and the proposed limits ("Yes, accept them"), written into spec SC-001 to SC-005. Stop rule passed: E's spike figures are inside SC-001 to SC-003 and SC-005 (offline).
- [ ] T031 [GATE G5] Record the singularity policy chosen from the F5 numbers (converge, fade, or leave a gap).
- [ ] T032 [GATE G6] Choose the fallback blend and `coh_floor` default from the seam visible in the numbers.
- [ ] T033 [GATE G9/G10] Record `sample()` behaviour and the cost estimate for the winner; decide whether it fits (spec NF-001, NF-002).

- [ ] T033a [GATE G-plate] Plate toggle Channels / Single (Matt, 2026-11-08; spec "Plates from `f_separate`"). Phase 0: add Single to the NumPy mirror (tone `max(r,g,b)`, colour `rgb/t`, black stays black, one angle) and test: a teal plate gets one set of marks with equal channels' pattern; Channels mode unchanged. Settle which angle param Single reads and the default (PRELIMINARY: `offset_r`).
- [ ] T033b Phase 1: `plate` Param in the codebox and `definition.py`; bench Single against the mirror (read `skills/bench-test-authoring` first).

## Phase 1: build E (rewritten 2026-12-07 for aligned phasor kernels)

Shape (inferred until built): an **align** stage on a small phase grid (one texel per kernel, cells of one pitch; state fed back; one sweep per frame; reads own and 8 neighbor kernels) and a **draw** stage (9 kernels plus the pixel's own tensor). `spike/cand_e_gabor.py` is the reference.

- [x] T040 Mirror at shader scale: `tests/modules/engrave/engrave_mirror.py` and `test_engrave.py` (SC criteria, plate independence, render-size scaling, determinism of the draw stage, non-finite zap). The kernel jitter and starting phase need a hash that the GPU reproduces, not NumPy's generator. Includes the phase grid at non-square sizes and the pitch-change case (the grid size follows `pitch`).
- [x] T041 Settle before the codebox: how the phase state holds one phase per plate (three plates, three offsets), and whether phase is stored as cos and sin (it must not be interpolated or quantized as an angle).
- [x] T042 `src/f_engrave/codebox_align.gen` and `codebox_draw.gen`. Follow the `jit-gen-codebox` skill; temporal feedback per `docs/max-reference/temporal_synthesis_architecture.md`.
- [x] T043 `src/f_engrave/definition.py` (stages, `render_dim`, Params, `bypass_gate`), build, drift check, JSON validate, `tests/contracts/test_module_contracts.py` (offline only).
- [ ] T044 `bench_engrave.py` and `bench_engrave_module.py`, including a temporal case (`bench-test-authoring` skill). Run only with Matt's go, `-q`. Record cost (NF-001).
- [ ] T045 [US5] Fallback direction and `coh_floor`; [US6] `softness`, `min_width`; width by tone read at the line (T006).

## Dependencies and order

T007 to T009 (fields and metrics) block all candidate tasks; T010 to T014 are parallel (separate files); T015 follows all of them; the decision gate T030 blocks Phases 1 to 3. T031 to T033 are decided from the report.

## Record

- 2026-11-08 (offline, Claude): spec drafted, then this plan and task list written from it. The plan's predictions about the five candidates are inferred; D and E are recalled from the literature and not read. Gates marked PRELIMINARY are Claude's recommendations, taken on Matt's instruction; nothing here has been run.
- 2026-12-07 (offline, Claude; Matt: "Do f_engrave"): T007 to T009 done: `tests/modules/engrave/spike/{fields,metrics,test_metrics}.py`, test 5/5. Measured at 512 px with pitch 0.03 frame heights (about 15 px), not the 0.012 default, which is about 6 px there. No candidate written yet. The preliminary gates (T003 to T006) are used as written and stay unticked.
- 2026-12-07 (offline, Claude; Matt: "Yes, fetch it"): T013 done. Paper read (sections 3, 4, Alg. 3, 4, 6, 7), so D is no longer from memory: `cand_d_phase.py`, numbers in `spike/out/d_phase.txt`, sheet `out/d_phase.png` (columns: exact solve on a 65 grid, then local relaxation 50, 200, 2000 sweeps; rows F1 0/45/90/23, F2 to F5). Exact solve: clean even lines on F1 to F3 at grids 33, 65 and 129 (cv 0.02 to 0.06, gap95 0); F4 has a broken square at the center on the 65 grid (cause not established); a fresh solve of a moved field often re-phases (stability up to 1.8), a warm start from the previous solution mostly does not (under 0.23). Local relaxation (a shader-style stand-in, not the paper's) keeps line ends scattered over uniform fields after 2000 sweeps (gap95 up to 5 pitches). The paper's special interpolation for zeros and branch cells is not implemented. Found and fixed a `metrics.continuity` bug (a walk could start between two lines); `test_metrics.py` 6/6 (`tests/logs/20261207-221049-offline.log`).
- 2026-12-07 (offline, Claude; Matt: "Yes, do all four"): T010 to T012 and T014 to T016 done. Report `tests/modules/engrave/spike/spike_report.md`: aligned phasor kernels (E) and the global solve (D) follow every field; A, B and C do not. Claude recommends E, which needs state. Waiting on T030.
- 2026-12-07 (offline, Claude; Matt: "Take E forward"): `spike/e_check.py` at 1080 px, pitch 0.012, 9 taps (`out/e_check.txt`, `out/e_photo.png`): CV 0.03 to 0.09; line ends remain (gap95 up to 5 pitches, rings 0.8 after 300 sweeps); with one sweep per frame and about a texel of drift, 90 frames, frame-to-frame change 0.02 to 0.06 with no jumps; a photograph (skimage `camera`) reads as engraving-like. Phases 1 on rewritten for E.
- 2026-12-07 (Matt: "Yes, accept them"): SC limits set; T030 closed; `G-engrave-method` removed from `gates.md`. Next T040.
- 2026-12-07 (offline, Claude; Matt: "proceed"): T041 settled: one float32 state texel per kernel, R, G, B = phase per plate, A = line axis (read with nearest at texel centers, so a scalar phase is safe); align reads 10, draw 14. T040: mirror `tests/modules/engrave/engrave_mirror.py` written, `test_engrave.py` 10/12 (`tests/logs/20261207-223622-offline.log`), so **not ticked**: ring spacing CV 0.13 against SC-002's 0.10 (0.12 to 0.17 over three kernel layouts; longer settling and denser kernels did not fix it), and the pitch-change case misses the same limit (0.128). The spike's ring figures (0.07 to 0.09) depended on its layout. Neighbor weights by distance (`ALIGN_SIGMA` 0.7) brought ring motion from 0.14 to 0.035. Waiting on Matt: the ring limit.
- 2026-12-07 (Matt: "Yes, use 18%"): SC-002's limit for rings is 0.18. T040 done: `test_engrave.py` 12/12 (offline, `tests/logs/20261207-223748-offline.log`). Next T042, the codebox.
- 2026-12-07 (offline, Claude; Matt: "continue"): T042, T043: `src/f_engrave/` (align, hold, draw codeboxes and definition) built to `package/patchers/f_engrave.maxpat`. **Never loaded or compiled in Max.** State is a fixed 320 x 180 texture (pitch is floored so the grid fits); mirror updated to match, 12/12 (`tests/logs/20261207-224021-offline.log`). JSON valid; `test_render_dim` 13/13; f_engrave raises nothing in the contract or drift checks, which fail on other modules (`f_a_decorrelate`, `f_a_purr`, `f_util_vary_row`, `f_wavetable`; `f_search` has no definition), log `tests/logs/20261207-224120-offline.log`. README Patches row added, marked unverified, and the launcher regenerated. Not yet: menu entry, reference doc, helpfile (T060), bench (T044), fallback look and softness (T045).
- 2026-12-07 (live, Matt): first look: loads with no console errors; "a good effect", but not finished: reads more like hatching than engraving, and he wants it refined. Claude's guesses at why (inferred, none checked live): the three plates cross at 0/90/45 by default; direction and tone not smoothed; no taper or line-weight controls yet (T045).
- 2026-12-07 (live, Matt): the lines need more form to follow; camera was going straight into `f_tf_tensormap`. (offline, Claude): `spike/chain_check.py`, `out/chain_check.png`: its radius tops out at 16 px, so flat areas get noise directions; a 12 to 30 px blur before the tensor map gives contour-like lines. Try live: camera -> `f_crossover` outlet 1 (low, Low X 12 to 30) -> `f_tf_tensormap` (radius 16, strength about 1000) -> in0; camera -> in1. Candidate feature if wanted: direction spreading inside `f_engrave` or upstream.
- 2026-12-07 (Matt): explore line character, and line segments on a ground. (offline, Claude): `spike/character_check.py`, `out/character_check.png`: swell with hairline, tapered long and short segments (second phase field at 90 degrees, longer pitch, noise stagger), over paper, a tone wash and a dark ground. Mock only. Segments need one of the three plate phases, so they fit a one-ink mode. Waiting on Matt: which looks.
- 2026-12-07 (Matt): engravings mix lines, short strokes and dotted lines; the lines must exist to define the areas of the photo, not sit on top of it as a pattern. (offline, Claude): `spike/areas_check.py`, `out/areas_{segmented,bands}.png`: per-area line systems that stop at area edges, mark type by tone (blank, dots, strokes, lines, cross), outlines. Mock only; per-area direction uses whole-area measurements (principal axis, distance transform) that a shader does not have directly. This would replace the single tensor-driven field as the module core. Waiting on Matt.
- 2026-12-07 (Matt): loves the short flicks and swell-and-hairline looks; the area-defined set is "excellent"; try tone levels, with controls for the earlier looks. (offline, Claude): `spike/levels_check.py`, `out/levels_*.png`: tone levels with only shader-able steps (level mask blur for direction), three phases (across, along, cross), dots/dashes/lines as whole multiples of the one along phase; controls length, mix, swell, hairline. Three looks rendered. Approximation: per-level lines settle over the whole frame, then are cut. Implied redesign (waiting on Matt): one ink only, input is the picture (no tensor map), levels computed inside.
- 2026-12-07 (offline, Claude; Matt: "yes rebuid, it", plus an option to remove the area outlines): Revision 2 built (spec). New mirror `engrave_mirror.py`, test 9/9 (`tests/logs/20261207-230429-offline.log`); the old flow mirror is `spike/flow_mirror.py`. Nine shaders (pre, mask, field, align, hold, phase, draw) in `src/f_engrave/`; draw was split in two ahead of the compiler's statement budget (estimate, untested). Build checks: `test_render_dim` 13/13, `test_launch` 10/10, nothing raised for f_engrave by contracts or drift, which still fail on other modules (`tests/logs/20261207-230637-offline.log`). **Not compiled or seen in Max**; the shaders have not been compared with the mirror (T044 bench).
- 2026-12-07 (offline, Claude; Matt: "Yes, build all three"): vecfield inlet 1 with a Field amount, Areas up to 8 (masks in two textures), Length 0 to 3 on all marks. `test_engrave.py` 12/12 (`tests/logs/20261207-231456-offline.log`); build checks raise nothing for f_engrave, same failures elsewhere (`tests/logs/20261207-231602-offline.log`). **Not compiled or seen in Max.**
- 2026-12-07 (live, Matt): console "invalid message bend". Cause (inferred from the skill's rule, not confirmed in Max): the field shader assigned to `phi`, a built-in constant, so it did not compile. Renamed; a test now scans the shaders for reserved names.
