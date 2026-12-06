# Plan: f_singularities_count

_Draft 2026-11-29 (Claude offline). Decisions D1 to D9 are in `spec.md` and are Matt's until ticked in `tasks.md`._

## Architecture (proposed, before any code)

Archetype: processor (meaningless without a field), temporal (one feedback loop), 1x1 float32 outlets.

```
field -> detect -> sum stage 1 -> ... -> sum stage m (1x1 count) -> counter -> out0 (count / full_scale)
                                                                        |-> ping-pong state: previous count
                                                                        |-> out1 up, out2 down, out3 rate
```

- **detect** is `src/f_singularities/codebox_detect.gen` (the same loop, one texel per core, R = plus, G = minus). Reuse by copying into `src/f_singularities_count/` (a module owns its codeboxes) with a mirror test that pins it equal to `f_singularities`' detector, or find out whether the builder can point at another module's file (not checked). Output here is the total (plus + minus) as one float.
- **sum stages** (D3): each stage a `jit.gl.pix` at `ceil(w/k)` by `ceil(h/k)` texels, summing a k by k block with out-of-range reads as 0. Stage sizes come from `width` and `height` Params (the `f_singularities` lesson). k = 8 gives 4 stages at 1080p (1080x1920 to 135x240 to 17x30 to 3x4 to 1x1), 64 nearest reads per texel, all explicit texel centers (`nearest()`, normalized; `sample()` does not interpolate here).
- **counter** (1x1): reads the total, computes `up`, `down` against the previous count (feedback), updates `rate` with a one-pole of `abs(delta)`, writes four outputs. State: previous count and rate, two floats in one 1x1 RGBA float32 (R = count, G = rate), the `f_wave_field` packing pattern.
- `dt` for the smoothing: the patcher feeds elapsed time per draw as a Param (the `f_lfo` approach, clamped to 250 ms).

## Verification tiers (T001 records the choice)

1. NumPy mirror in `tests/modules/singularities/` (float32, stage for stage): the summing reduction against the plain sum on odd sizes; the detector against `tests/modules/singularities/singularities_mirror.py`; the counter against a closed form. Mutation-check once (a stage that averages, an off-by-one block edge).
2. `tests/modules/singularities/bench_singularities_count.py` from `tests/templates/bench_module_template.py`: GPU against the mirror at the sizes in SC-001; bypass; cost. Pin every Param in every job. A first-input of the render size (`dim` reads input 1's size). Needs Matt's go, Max foreground, announce first.
3. Matt's live look and the helpfile.

## Risks

- **Stage sizes at a changing render size.** The stages are `jit.gl.pix` with `@dim` set from messages; a resize reallocates. Test with a size change in the bench or note it as a Matt live check.
- **Reduction is new to this library.** No precedent for a per-frame GPU 1x1 reduction in `f_`; the closest is `f_util_profile` (readback, not a sum).
- **Precision.** Sums of 0 and 1 are exact; the divide by `full_scale` is one float32 rounding; pulses compare counts before scaling, so equality is exact.
- **One-frame lag** on the pulses (D7).
- **Cost** may sit under the bench floor; an upper bound is the likely statement unless the amplified method is used (`bench-test-authoring` rule 9).

## Files

`src/f_singularities_count/{definition.py, codebox_detect.gen, codebox_sum.gen, codebox_count.gen}`, `package/patchers/f_singularities_count.maxpat`, `package/help/f_singularities_count.maxhelp`, `docs/f-reference/f_singularities_count.md`, `tests/modules/singularities/`. Registration (menu, README Patches and Demos stub, `BYPASS_EXPECT`, `benchdeps`, inventory) at Phase 3.
