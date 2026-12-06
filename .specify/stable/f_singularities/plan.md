# Implementation Plan: f_singularities

**Date**: 2026-11-28
**Spec**: .specify/stable/f_singularities/spec.md

---

## Summary

A stateless processor: one texture in (a signed 2-vector field, R, G with 0.5 = zero), two textures out (white marks, signed marks). Three stages: **detect** (the spike's codebox, at the input's resolution), **hdist** (each row's nearest mark, a loop of up to ±16 texels) and **shade** (the vertical combine into an exact Euclidean distance, then the soft disc, the charge filter and the two outlets). Nothing carries over frames.

---

## Technical Context

- **Runtime**: Max 9, `jit.gl.pix` GPU path.
- **Type**: `@type float32` throughout (the detector reads exact 0.5-offset values; the signed marks are 0/1).
- **Archetype**: processor (meaningless without an input; `vsynth-bpatcher`, "Two Patcher Archetypes"). Output size follows the render size via `render_dim` (FR-005); the input must be at the render size, and the stages read the frame size from `width` and `height` Params because `dim` reads 1 in a live pix.
- **Build**: `build/build_patcher.py` from `src/f_singularities/definition.py`, a multi-stage pix chain. The multi-stage builder keys (`build/spec.md`, lines 171 onward) and a multi-stage precedent (`f_vf_fluid`, `f_vf_erode` or `f_caustic`) were **not read for this plan**; Phase 1 starts there.
- **Test harness**: the codebox bench takes up to four inputs and all four outputs; a chain is host-sequenced stage by stage (the `f_cgl` method).

---

## Architecture Decisions

### ADR-1: The detector is the spike's, unchanged

`codebox_detect.gen` is `tests/records/codebox_defects_spike.gen` made a shipped stage, with the FR-007 guard added and **the loop order flipped** (this texel, the next column, the next row and column, the next row), so a plus mark is a +1/2 defect on `f_nematic`; the scratch codebox walks the opposite order and its signs are swapped (spec FR-002; pinned in tier 1 against `nematic_mirror.winding()`). The GPU parity bench re-confirms it. It was exact against NumPy on 16 inputs. Mirror: `tests/modules/singularities/singularities_mirror.py` (done, T009), whose `winding_xy` is `w_cross` of `tests/records/spike_defects.py` with `first=1`; the scratch files in `tests/records/` stay as the record.

### ADR-2: Spread by an exact separable distance (D5, recommended)

`hdist` writes, per texel, the smallest horizontal distance to a mark in its row within ±R (and which charge). `shade` takes the minimum over rows within ±R of `sqrt(hdist² + dy²)`, which is the exact Euclidean distance to the nearest mark. The disc is `1 - smoothstep(size - soft, size + soft, d)`. Two loops of about 33 taps instead of one 33 × 33 square. The cap on R (16 texels) bounds the cost and is the module's one stated limit (D4).

### ADR-3: Stateless

No feedback texture. Persistence, if wanted, is downstream (`f_vf_advect` keeps what a stamp deposits).

### ADR-4: Charge travels in two channels

`hdist` carries the nearest + mark's distance in one channel and the nearest − mark's in another, so `shade` can apply `charge` and write out1 without a second search. (R, G = the two distances; B, A unused.)

### ADR-5: Bypass and neutral input

`bypass_gate` mixes both outlets to (0, 0, 0, 1) on the final stage; `BYPASS_EXPECT` gets `("const", (0.0, 0.0, 0.0, 1.0), 1e-6)`. A uniform or zero field produces no marks by construction (D8), so no `vs_inState` flag gate is planned; confirm at Phase 1.

### ADR-6: Verification tiers (`.specify/constitution.md`)

- **Tier 1** (math): `tests/modules/singularities/test_singularities.py`: the spec's closed forms (one vortex, conjugation, phase rotation, periodic roll, net charge zero, neutral and uniform fields) and the spread's closed forms (a single mark gives a disc of the stated radius; distance exact against a brute-force NumPy distance).
- **Tier 2** (bench): `bench_singularities.py` stage by stage (detect, hdist, shade) against the mirror, the spike's inputs reused; `bench_singularities_cost.py` with the **amplified** per-pass measurement (bench-test-authoring 9: a Param-bounded repeat loop whose coordinates shift per repeat), because the spike's cost was an unresolved upper bound; module contract bench for the shipped patcher.
- **Tier 3**: Matt's live looks (Phase 2).

---

## Files

```
src/f_singularities/definition.py
src/f_singularities/codebox_detect.gen   codebox_hdist.gen   codebox_shade.gen
tests/modules/singularities/singularities_mirror.py   test_singularities.py   bench_singularities.py   bench_singularities_cost.py
package/patchers/f_singularities.maxpat           (generated)
docs/f-reference/f_singularities.md               (Phase 3)
package/help/f_singularities.maxhelp              (Phase 3, through the f-helpfile skill)
```

## Risks

- **Spread cost at 1080p.** Two loops of up to 33 taps over 2 M texels: unmeasured; the cap exists for this. Measure resolved before tuning.
- **Mark-size units (D4).** A frame-relative size with a texel cap means the dial saturates at high resolution; the range text has to say so.
- **Dense-field overcount.** Render-size input in dense nematic fields showed up to +3% extra ± pairs; the module marks what it finds and does not claim a count (the count outlet, Story 5, would inherit this).
- **A module that follows the render size needs an `INPUT_SIZE` entry** in the contract bench (`bench-test-authoring`, last section).
