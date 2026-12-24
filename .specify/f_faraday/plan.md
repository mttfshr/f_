# Plan: f_faraday

Spec: `spec.md` (D1 to D5, Matt 2026-12-22). Created 2026-12-22 (Claude, offline). The decisions below are Claude's and have not been reviewed. *Probe* marks what is inferred until run in Max.

## Summary

A solver on a 256 x 256 grid in the style of `f_wave_field`: the same transform codeboxes, a new spectral step and a new nonlinear
step. Everything is in codeboxes. The open question is cost, so an offline test of a cheaper step comes first.

## Chain, per frame (one step)

```
hold -> pass (last state, or restart) -> spec (exact linear step; makes u and its two slopes)
     -> iy -> ix -> real (nonlinear terms, picture's loudness, jolt noise) -> fx -> fy -> hold
picture (inlet 1) -> vs_inState -> real
ix -> enc (render size): height -> outlet 0; slope -> outlet 1; bypass black and neutral
```

## Decisions

**P-1. The state stays in the spectrum,** so a step needs one inverse and one forward transform. Each transform pass carries two complex fields. Going back: height and two slopes. Going forward: one scalar and two fluxes. Three real fields fit in two complex ones, so each direction is one pair of passes. **Corrected 2026-12-24 (Claude, offline, T006):** going forward there are four real fields, because the height has to travel with the scalar and the two fluxes (it gets a different factor in `spec`). `spec` separates each pair by also reading the opposite bin. Going back, height and its slope across share one complex field, so `ix` must keep its imaginary parts; the shared `ix` in `f_ks` and `f_wave_field` drops them.

**P-2. Cost, worked out and not measured.** `f_ks` takes 2.39 ms a frame with four passes of about 0.5 ms (`docs/f-reference/f_ks.md`). One step here is also four passes, so about 2.5 ms. The mirror's two steps are eight passes, so about 4.5 ms, close to the 5 ms limit.

**P-3. Aim for one step a frame.** The linear part is exact at any step length, so only the nonlinear part limits it. Phase 0 runs the mirror at one step per frame against the same limits. If it fails, two steps stay and the bench decides. **Settled 2026-12-23 (Claude, offline): one step,** with the squared slope in the nonlinear step capped at 3, and a picture's dark parts damped 8 times harder (T002, T004).

**P-4. Slope from the solver.** The two slopes are already made in `spec`, so outlet 1 needs no extra pass, only encoding as an `f_vecfield`.

**P-5. Frame shape.** The grid is always 256 x 256. The spectral step scales one direction by the frame's aspect, so waves are the same size across and down (FR-004). The top of Pitch is 880 Hz (T003): patterns mix types above about 200 Hz, accepted by Matt 2026-12-23.

**P-6. Seconds.** Growth uses measured time, with a frame counted as at most 1/30 s. The two exponentials per bin are computed in the codebox from the step length.

**P-7. The jolt** is noise on the pitch's own ring in the mirror, made in the spectrum. In the codebox it is a hash per bin, weighted by the ring, added in `spec`. Real pictures need matching pairs of bins; ~~the transform keeps only the real part, which does that (inferred)~~. **Corrected 2026-12-24 (T006):** `ix` keeps both parts (P-1), so `spec` makes the pairs itself, averaging each bin's hash with its opposite's. In the mirror the slopes then match the height to 1e-5. The jolt follows the Loudness control only: a shader cannot know a picture's mean, so a picture getting brighter does not jolt. The patcher sends the rise for one frame. Probed in Max 2026-12-24: passes (T011).

**P-8. Sway** is a multiplier on the way out, in `enc`, so it never touches the solver.

**P-9. Unpatched** (D5): held low note, Square high enough for squares, gentle Sway. `note` 0 or `amp` 0 is silence.

## Constitution check

- Codebox-first: met. No script draws or computes anything.
- Cost, Constraint 7 (heavy, 5 ms): P-2 and P-3.

## Files

```
src/f_faraday/definition.py, gen_dft.py, codebox_{pass,spec,real,enc}.gen, codebox_dft_{fx,fy,iy,ix}.gen (generated)
tests/modules/faraday/: faraday_mirror.py, test_faraday.py, bench_faraday.py, bench_faraday_module.py
package/patchers/f_faraday.maxpat (built)   package/help/f_faraday.maxhelp   docs/f-reference/f_faraday.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Offline tests | one step a frame, frame shapes, top of Pitch, picture limit | numbers recorded |
| 1 Mirror | the module's own stages in NumPy | tests pass |
| 2 Codeboxes | the chain | bench against the mirror, cost |
| 3 Module | definition, messages, panel | Matt plays it |
| 4 Close-out | docs, helpfile, menu, README | preflight report |

## Risks

- One step a frame may change which pattern wins, not only how fast it forms. The square and hexagon counts are part of the test.
- 32-bit floats on the GPU against the mirror's own: patterns that start from noise will differ in place, so the bench compares single steps and pattern counts, not long runs.
- The equation is a generic pattern model; the sources read 2026-12-23 do not contradict it for squares, and do not support Skew for a single tone (`spec.md`, Sources).

## Sources

- `spec.md`; `ideas/faraday_spike.py`; `src/f_ks/definition.py` and `gen_dft.py`, `src/f_wave_field/definition.py`, `docs/f-reference/f_ks.md` (each in part), read 2026-12-22. Took: code, chain, measured cost.
