# Implementation Plan: f_vf_resonate

**Date**: 2026-11-25
**Spec**: .specify/stable/f_vf_resonate/spec.md

Written offline by Claude from the spec only. **Since 2026-11-25 the open gates have recommendations in `tasks.md` ("Decisions"), CONFIRMED by Matt on 2026-11-25; where the wording below says "proposed" and that table differs, the table wins.** Originally: **open gates stay open**: G9 to G24 are proposed in the spec and not decided; this plan says "proposed" where it relies on one. `src/f_vf_glow/`, `src/f_vf_streak/` and their docs were **not opened for this plan**; the spec's offline reads of them are quoted, and Phase 0 re-reads what the build copies. Nothing was run in Max.

---

## Summary

A vecfield consumer that filters the source along the field direction with the weights of an audio filter: a resonant kernel (decaying cosine) or a comb (evenly spaced fading echoes), straight-line or streamline walk, both sides or one way, with a composite outlet and an isolated signed layer outlet. In a uniform field it is an exact 1D FIR, so the impulse and frequency responses are closed forms and the test plan is a mirror with analytic answers. The design choice that carries the safety story is the **envelope-sum normalization** (spec G10, G11): the denominator is always the sum of positive envelope weights, so the output cannot blow up however the cosine lobes cancel. There is no research spike; the work is the mirror, one tap-loop codebox cloned in structure from `f_vf_glow`, and the field-decoding and bypass conventions.

---

## Technical Context

- **Runtime**: Max 9, `jit.gl.pix` (GenExpr), `@type float32` on both outlets (G6, decided), `render_dim` following the render size (NF-004). Built from `src/f_vf_resonate/definition.py` by `build/build_patcher.py`.
- **Archetype**: processor and vecfield consumer: in0 source with control messages (the only trigger), in1 vecfield behind `vs_inState` (`src_vecfield`), in2 radius mod, in3 frequency mod, each optional one behind its own `vs_inState` (spec G21, proposed). Two outlets.
- **Structural reference**: `f_vf_glow` (48-tap loop with a per-pixel jitter hash, `direction` 0/1/2, `color_mix`, `gain`, `mix_pct`, `bypass_gate`) and `f_vf_streak` (8 unrolled streamline steps, weights divided unguarded). Both are read in Phase 0; the loop is duplicated on purpose (G2, decided).
- **Gen limits** (`jit-gen-codebox`, benches 2026-09-22 and 2026-10-06 as cited in the spec; not re-run): about 250 statements per function and 450 per program; a `Param`-bounded loop compiles and runs and its iterations are not charged to the budget; `boundmode="clamp"` works on both axes (`G-edge-wrap`, `tests/records/bench_boundmode_probes.py` B1); `sample()` interpolation weights are 8-bit (error about 1e-3 at general fractions, per `sampling.md` as cited).
- **Tooling**: NumPy mirror in `tests/modules/vf_resonate/`; `tests/run.sh -q tests/modules/vf_resonate`.

---

## Constitution Check

`.specify/constitution.md` was not re-read; the spec cites "Verification Tiers" (tiers 1 and 2) and "numbers before eyes".

✅ Mirror with independent closed forms before the codebox (mechanical: mirror test).
✅ Bounded by construction: denominator at least 1, `|h_i| <= e_i` (spec G10); `freq` clamped to the Nyquist limit, `taps` and `echoes` clamped to their loop bounds (FR-012) (mechanical: the boundedness sweep in the mirror and bench).
✅ Bypass via the codebox `bypass_gate` Param, source on both outlets, never native `@bypass` (G20); a `BYPASS_EXPECT` row in `tests/contracts/bench_modules.py` at build (mechanical: contract bench).
✅ No change to `f_vf_glow`, `f_vf_streak`, their docs, specs or baselines (FR-014, G2) (mechanical: `git diff --stat` shows no path under those).
⚠️ **Field decoding and the `vs_black` trap** (G16): `vs_black` decodes to a full (-1, -1) field; the value test drops a real full-strength (-1, -1) vector (known quirk, per the spec's `f_vf_prism.md` citation). Proposed, not decided.
⚠️ Float32 against `char` cost is unmeasured (G6, G18).

---

## Project Structure

```
src/f_vf_resonate/
  definition.py                 # stages, render_dim, Params, bypass_gate, 4 inlets, 2 outlets
  codebox_resonate.gen          # kernel menu, walk menu, tap loop, composite and layer
tests/modules/vf_resonate/
  vf_resonate_mirror.py         # float32 mirror: both kernels, both walks, direction, field decode
  test_vf_resonate.py           # impulse and frequency responses, boundedness, equivalences
  bench_vf_resonate.py          # codebox vs mirror on the GPU, written offline
  bench_vf_resonate_module.py   # contract: outlets, size, bypass
package/patchers/f_vf_resonate.maxpat     docs/f-reference/f_vf_resonate.md     package/help/f_vf_resonate.maxhelp
src/f_modules/menu.py            # entry (`∇ Effects`, proposed G23), generate_menu.py
README.md                        # Patches row (110 chars) and `demo_vf_resonate` Demos stub row
tests/contracts/bench_modules.py # BYPASS_EXPECT row (G20)
```

**Structure decision**: one codebox with `kernel` and `walk` as branches, since the tap loop is the same and only spacing and the weight function differ (G5). If the statement budget is exceeded (T031), the comb moves to its own stage.

---

## Architecture Decisions

### ADR-1: Tap loop and walks (spec G3 decided, G12 proposed)
`walk` menu: **Straight** (one field read per pixel, glow-style) and **Streamline** (the field re-read at each step, streak-style). The loop is `Param`-bounded (`taps` 4 to 64, default 32; `echoes` shares it): placeholders until the first bench (G12, G18). **Rationale**: the skill says loop iterations do not count against the statement budget.

### ADR-2: Resonant kernel (spec G9 proposed)
`e_i = exp(-decay * i / N)`, `h_i = e_i * cos(2*pi * freq * i / N + phase)`, `freq` in cycles per reach, `decay` in e-folds per reach; `Q = pi * freq / decay` (high-Q approximation, inferred); `freq` clamped to `taps / 2`. Dials `freq`, `decay`, `phase`; `Q` is stated in the doc, not a dial.

### ADR-3: Normalization (spec G10, G11 proposed; the central safety rule)
Resonant: `y = sum(h_i * s_i) / sum(e_i)`; bidirectional counts the center tap once, so the denominator is `1 + 2 * sum_{i>=1} e_i`. Comb: `y = sum(g^m * s_m) / sum(|g|^m)` with `g = echo_decay` in [-1, 1]. Both denominators are at least 1. Feedforward only; a feedback comb is out of scope.

### ADR-4: Comb kernel (spec G5 decided, G11 proposed)
Echo `m` at distance `m * spacing * radius_eff * |field|`, weight `g^m`; negative `g` alternates sign; spacing in units of `radius` steps. In a uniform field `H(theta) = (1 - (g * exp(-j*theta*S))^M) / (1 - g * exp(-j*theta*S))` (standard geometric series).

### ADR-5: Direction and edges (spec G14, G15 proposed)
`direction` 0 both sides, 1 forward (`+field`), 2 backward, same numbering as `f_vf_glow`; the sign convention (glow forward is `+field`, streak walks `-field`) is checked at build time in T015. Out-of-frame taps use `boundmode="clamp"` (verified on both axes), not `clamp()` on the coordinate (protects only two of four edges).

### ADR-6: Field decoding, fallback, `angle` (spec G4 decided, G16 proposed)
No usable field means a uniform direction from the `angle` dial (decided). A field pixel that decodes as `vs_black` takes the same fallback via the `vs_inState` flag plus the value test `step(0.02, raw_x + raw_y)` (proposed; lag about 180 ms at connect and disconnect). A genuine zero vector collapses the taps onto the pixel (`y = DC gain * source`); whether to zero the layer there is open.

### ADR-7: Jitter (spec G13 proposed)
A `jitter` dial (0 to 1) scales glow's up to plus or minus 0.05 step hash; 0 for every closed-form test, since jitter breaks the exact FIR.

### ADR-8: Outputs, mix, color (spec G6, G7 decided)
out0 composite clamped 0..1, out1 the unclamped signed layer, both float32. `driven = clamp(src + layer * gain)`, `comp = mix(src, driven, mix_pct / 100)`; `color_mix` blends layer color to Rec. 709 luma. `mix_pct` default proposed 100 so the module does something at load (open, G17). Chromatic detune (US6) is not v1.

### ADR-9: Modulation inlets (spec G8 decided, G21 proposed)
Radius mod additive and scaled by `radius` (as glow, clamped as glow's 0 to 0.3, to be confirmed); frequency mod `freq_eff = freq * (1 + mod)`, open whether multiplicative or additive. Unconnected mods read `vs_black` = 0 = no modulation.

### ADR-10: Bypass (spec G20)
Source on both outlets; the loop keeps running underneath (like glow) unless Matt unparks `P-bypass-guard`; the bypassed cost is recorded at the first bench.

---

## Verification Strategy

| Story | Verify (from spec) | Mechanism | Runs |
|-------|--------------------|-----------|------|
| US1 | test: impulse response `e_i*cos(...)/sum(e)` and frequency response vs the closed form; bench vs mirror | `tests/run.sh -q tests/modules/vf_resonate`; bench with Matt's go | each task / checkpoint |
| US2 | test: impulse and the comb frequency response; bench | same | checkpoint |
| US3 | test: uniform field equals `angle` fallback; Streamline equals Straight in a uniform field; boundedness on a vortex field; manual: feed `f_vf_vortex` | mirror, bench, Matt looks | checkpoint |
| US4 | test: `freq_eff` and `radius_eff` closed forms; bench with constant and ramp mods; manual | mirror, bench, Matt looks | checkpoint |
| US5 | test: contract bench (outlets, size, bypass both outlets); composite formula; float32 readback of negative layer | contract bench | checkpoint |
| US6 | none yet (P3, not in v1) | not tasked | n/a |

Tolerances start at 1e-5 for the mirror and about 1e-3 for the GPU (the spec's proposed starting point, inferred) and are calibrated and recorded at the first runs. Benches and contract runs need Matt's go, one named test, `-q`.

---

## Dependency Blocks

### Block 1: Reads, gates and mirror (offline)
**Dependencies**: none. **Builds**: the open gates answered, the mirror and tests for US1 to US5. **Verification checkpoint**: `tests/run.sh -q tests/modules/vf_resonate` passes both kernels' closed forms and the boundedness sweep.

### Block 2: Resonant, uniform direction, end to end (MVP)
**Dependencies**: Block 1. **Builds**: definition, codebox with Straight walk, Resonant kernel and the `angle` fallback, composite and layer, bypass, menu entry (US1, US5). **Verification checkpoint**: impulse bench; contract bench.

### Block 3: Comb
**Dependencies**: Block 2. **Builds**: US2. **Verification checkpoint**: echo bench.

### Block 4: Real field and Streamline
**Dependencies**: Block 2. **Builds**: in1 vecfield, `vs_inState` flag, `vs_black` handling, Streamline walk (US3). **Verification checkpoint**: equivalence benches; Matt's vortex look.

### Block 5: Modulation
**Dependencies**: Blocks 2 and 4. **Builds**: radius and frequency mod inlets (US4). **Verification checkpoint**: constant and ramp mods.

### Block 6: Docs and release readiness
**Dependencies**: Blocks 2 to 5. **Builds**: reference doc (with `Q` stated once, NF-005), helpfile, README rows, preflight, cost report (G18). **Verification checkpoint**: `module-preflight`.

---

## Implementation Phases

- **Phase 0 (Block 1)**: reads, gates, mirror.
- **Phase 1 (Block 2)**: US1 with US5's output formula and bypass, MVP.
- **Phase 2 (Block 3)**: US2.
- **Phase 3 (Block 4)**: US3.
- **Phase 4 (Block 5)**: US4.
- **Phase 5 (Block 6)**: polish.

Blocks 3 and 4 are independent after Block 2 and edit different branches of the same codebox; run one at a time.

---

## Complexity Notes

- The panel (spec G17) has about 17 dials, more than a 122 px glow panel holds; the primary and secondary split (`ideas/ui_design_concepts.md`) is a panel decision after the first look (`G-ui-density`), not a plan item.
- Loop cost, tap count defaults and the float32-versus-`char` cost are all unmeasured; no target is set before the first bench (G18).
- The spec accepts a small duplication of `f_vf_glow`'s loop (G2): the price of not touching shipped modules and their baselines.
