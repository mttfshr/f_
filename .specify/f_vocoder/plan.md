# Implementation Plan: f_vocoder

**Date**: 2026-11-25
**Spec**: .specify/f_vocoder/spec.md

Written offline by Claude from the spec, `docs/f-reference/f_crossover.md` and `.specify/stable/f_crossover/`. No gate is decided by Matt; "proposed" marks a lean on a spec proposal. The `f_crossover` figures are that doc's statements, not re-measured. Nothing was run in Max.

---

## Summary

A processor: carrier on inlet 0, modulator on inlet 1. Both are split into three spatial bands; the modulator's bands are rectified and blurred into envelopes; the carrier's bands are scaled by those envelopes (Gain form) or by envelope over carrier envelope (Normalized form); the bands are summed. All float32.

**The central risk is cost, not math.** One `f_crossover` is about 16.5 ms at 1080p per its doc (13 pix). A direct reuse needs two splits plus three envelope blurs, about 33 ms before the envelopes (inferred). So the plan is deliberately experiment-first: offline NumPy (shared Phase 0, overview S1), then a scratch Max patch from two shipped `f_crossover` instances, then a cost-driven structure decision (ADR-1) before any module code.

---

## Technical Context

- **Runtime**: Max 9, `jit.gl.pix`, float32 on every stage from split to output (NF-001), `@adapt 0` with `render_dim`.
- **Band split**: the `f_crossover` mirror (`tests/modules/crossover/crossover_mirror.py`) is the test's reference; the shipped `f_crossover` patcher is the scratch patch's split. Units, mapping `s = sqrt(ln2/2)/(pi f)` and mirror-by-reflection edge (read with `boundmode="clamp"`, bench 2026-11-25) are inherited.
- **Envelope blur**: a purpose-built Gaussian stage reusing `f_crossover`'s doubling-cascade scheme (its `codebox_blur.gen`, per the doc); not `vs_2xblur` (its pix type was not verified here, and `char` is forbidden on the path).
- **Tooling**: mirror `tests/modules/vocoder/`; `tests/run.sh -q tests/modules/vocoder`.
- **No frame delay**: forward chain, no state.

## Constitution Check

`.specify/constitution.md` was not re-read.

✅ Numbers before eyes: NumPy experiment and mirror precede any Max work (mechanical: mirror test, experiment script).
✅ Float32 on the whole path (NF-001) (mechanical: bench reads back a negative band-times-envelope intermediate through a probe, or the structural test lists pix types).
✅ Bypass via `bypass_gate` (mechanical: contract bench).
⚠️ **Cost** (above): ADR-1 gate before the build; no cost target until the first measurement (as `f_dynamics` G8).
⚠️ Normalized form division: `eps` and `gain_max` tuned offline, recorded at the first run.
⚠️ Edge wrap in the envelope blurs (`G-edge-wrap`): use the hand reflection.

## ADR-1 (open): structure of the band path

| Option | Passes (inferred) | Notes |
|---|---|---|
| A. Embed two `f_crossover`-style splits | about 26 blur pix plus envelope stages | simplest; cost about 2x `f_crossover` or more |
| B. Share one blur ladder for both inputs | about half of A | needs the two images in one texture (side by side or packed RGBA pairs); packing is unresolved |
| C. Modulator bands at half resolution | envelope is smooth, so little is lost (inferred) | resampling: `f_crossover` G2 forbade it for the split, not for an envelope; Matt decides |

Decided after the first Max look and the cost bench; not before.

## Project Structure

```
tests/modules/vocoder/
  vocoder_experiment.py      # shared Phase 0 script: both forms, 3 bands, one image pair -> figures
  vocoder_mirror.py          # float32 mirror: split (via crossover mirror), envelope, gain, normalized, sum
  test_vocoder.py            # US1-US3 cases, identity case, flat and impulse carriers, no NaN
  bench_vocoder.py  bench_vocoder_module_cost.py
scratch/experiments/f_vocoder_two_crossover/   # gitignored scratch patch from two f_crossover instances
src/f_vocoder/
  definition.py  codebox_*.gen    # stages from ADR-1
package/patchers/f_vocoder.maxpat   docs/f-reference/f_vocoder.md   package/help/f_vocoder.maxhelp
src/f_modules/menu.py (entry)   README.md (Patches row; demo_vocoder stub)
```

## Phases

0. **Offline.** Gates, the shared NumPy experiment (Matt's go and image pair), mirror, tests.
1. **Max look, no module.** Scratch patch from two `f_crossover` instances plus a hand-written float32 envelope and gain pix. Matt looks. Then ADR-1.
2. **Build** the module by the chosen structure; bench; cost bench.
3. **Looks, docs, preflight.**

## Risks

| Risk | Handling |
|---|---|
| Cost over budget | ADR-1; target after first measurement |
| Experiment shows no visible structure transfer on Matt's material | stop at Phase 0; record; gate row stays Waiting or is parked with that tripwire |
| Gain form output is dim | G12 makeup gain decided from the experiment's figures |
| Normalized form amplifies noise | `eps`, `gain_max`, recorded tolerances |
