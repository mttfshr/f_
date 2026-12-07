# Implementation Plan: f_wavetable

**Date**: 2026-11-25
**Spec**: .specify/stable/f_wavetable/spec.md (folder renamed from `f_wavetable_wfg` on 2026-11-25, G1)

Written offline by Claude from the spec only. **Since 2026-11-25 the open gates have recommendations in `tasks.md` ("Decisions"), CONFIRMED by Matt on 2026-11-25; where the wording below says "proposed" and that table differs, the table wins (notably ADR-3: dedicated inlets are chosen, the tagged-texture alternative is dropped for v1).** Originally: **open gates stay open**: G9 to G13, G15 to G21 are for Matt (G14 is closed in the spec). Where this plan names a design it says "proposed" and cites the gate. The Vsynth facts (`vs_wfg_3`, `vs_wfg3.genjit`, `vs_inState`, `vs_newTime`, `vs_sync`) are the spec's offline reads of installed JSON, with the wiring of `vs_newTime` and `vs_sync` only partly traced; Phase 0 finishes that trace. Nothing was run in Max.

---

## Summary

A dual-mode waveform generator whose waveform is a texture: x is one cycle of the wave, y is a stack of frames, `position` scans the frames, an optional second table is crossfaded in (`blend`), and an `Additive` mode reads the same row as harmonic amplitudes. FM, PM and PWM inlets, time and sync, and the normal and inverted outlets follow `vs_wfg_3`. With nothing patched it draws stripes from a built-in procedural table. The math is closed form (wrapped linear interpolation, frame interpolation, a harmonic sum), so there is no research spike; the work is the NumPy mirror, one dense codebox, and getting the Vsynth time, sync and inlet conventions right.

---

## Technical Context

- **Runtime**: Max 9, `jit.gl.pix` (GenExpr), `@type float32`, built from `src/f_wavetable/definition.py` by `build/build_patcher.py`; dual-mode generator archetype (`vsynth-bpatcher` skill, read in T005), `r draw` drives the render (FR-005).
- **Reference implementation**: `vs_wfg_3` (`~/Documents/Max 9/Packages/Vsynth/patchers/vs_wfg_3.maxpat`, `code/vs_wfg3.genjit`): phase `fract(x * freq * (1 + fm * in2) + pm * in3 - phase + time)`, `gen @file vs_fixAspect`, rotation through `cartopol`/`poltocar`, `out 2 = 1 - out 1` (per the spec's read).
- **Gen limits** (`jit-gen-codebox`, benches 2026-09-22 and 2026-10-06 as cited in the spec; not re-run): about 250 statements per function and 450 per program; a `Param`-bounded loop compiles and its iterations are not charged to the budget; `sample()` reads nearest at jumpy coordinates, so interpolation is done by hand from two `nearest()` taps at normalized texel centers (spec G10, rule 9 of the skill).
- **Time**: frame-counted, `vs_newTime` plus `vs_sync` controls (`sync_lock`, `sync_invert`, `trig_res`), decided (G7); the motion therefore varies with render rate, as every Vsynth WFG (spec edge cases).
- **Tooling**: NumPy mirror in `tests/modules/wavetable/`; `tests/run.sh -q tests/modules/wavetable`.

---

## Constitution Check

`.specify/constitution.md` was not re-read; the spec cites "Verification Tiers" (tiers 1 and 2).

✅ Numbers before eyes: mirror closed forms precede the codebox (mechanical: mirror test).
✅ Bypass via the codebox `bypass_gate` Param, never native `@bypass`; the generator bypass result is fixed in T015 because a generator has no source (spec US8) (mechanical: contract bench).
✅ Float32 outlets clamped to 0..1 (G6) (mechanical: bench readback).
⚠️ **Six pix inlets plus enable** is more than any WFG has (spec G13): the plan keeps dedicated inlets as the default design and flags the tagged-texture alternative for Matt (ADR-3).
⚠️ **`vs_inState` flag lag of about 180 ms** at connect and disconnect (G15): a brief wrong table; documented, not fixed.
⚠️ Additive mode cost grows with `harmonics`; the maximum and default are placeholders until the bench (G9, G19).

---

## Project Structure

```
src/f_wavetable/
  definition.py                 # pix inlets, vs_inState wiring, vs_newTime/vs_sync, Params, outlets
  codebox_wavetable.gen         # table read, frame scan, blend, additive, FM/PM/PWM, built-in table, outputs
tests/modules/wavetable/
  wavetable_mirror.py           # float32 NumPy mirror (tier 1): read, scan, blend, additive, modulation
  test_wavetable.py             # closed forms per user story
  bench_wavetable.py            # codebox vs mirror on the GPU (tier 2), written offline
  bench_wavetable_module.py     # module contract bench: both outlets, unconnected, bypass
package/patchers/f_wavetable.maxpat      # generated
docs/f-reference/f_wavetable.md
package/help/f_wavetable.maxhelp
src/f_modules/menu.py            # entry (Patterns, proposed G20), then generate_menu.py
README.md                        # Patches row (110 chars) and `demo_wavetable` Demos stub row (FR-012)
```

**Structure decision (proposed)**: one codebox, since all six pix inlets feed one read, one outlet stage is the `1 - out0` of the same value (as `vs_wfg3.genjit`). If the statement budget is exceeded at T031, the additive branch moves to a second stage.

---

## Architecture Decisions

### ADR-1: Table read, wrap and interpolation (spec G10, FR-001)
Phase `p = fract(...)` per `vs_wfg_3`; the read is linear interpolation of two `nearest()` taps at normalized texel centers with the second index taken modulo the width (periodic wave). Frame position along y is clamped, with fractional position interpolating adjacent rows. A `position wrap` option and a seam crossfade for non-periodic tables are open (G10). **Rationale**: `sample()` is unreliable at data-dependent coordinates (skill rule 9, per the spec).

### ADR-2: Mode menu, Additive loop (spec G2 decided; G9 open)
`mode` selects Wavetable or Additive in one codebox. Additive: harmonic `k` from texel `k - 1` of the selected row, sine phases only, summed in a `Param`-bounded loop (`harmonics`, default 16, maximum 64: placeholders, G9). Normalization of the sum, signed amplitudes and the behavior of `harmonics` above the table width are open and settled from the mirror at T014.

### ADR-3: Inlets and modulation polarity (spec G13 open; G4, G5, G8 decided)
**Proposed**: table A (with control messages), table B (blend), position mod, FM, PM, PWM, each optional one behind its own `vs_inState` with the black fallback (modulation 0, unipolar like `vs_wfg_3`); no bipolar variant in v1. **Alternative left to Matt**: tag position mod and blend as named mod textures (`P-mod-textures`, `mod_inlets` `tag`; neither read for this plan) to cut the inlet count. FM scales frequency by `1 + fm * input`, PM adds `pm * input` to the phase, PWM is a phase warp (G5 decided; its exact curve is a T013 question).

### ADR-4: Built-in procedural table (spec G4 decided; G12 open)
With nothing patched, a few closed-form frames computed in the shader (proposed: sine, triangle, saw, pulse as four frames scanned by `position`). The spec notes this overlaps `vs_wfg_3`'s `morph`; the default is a starting timbre, not a feature. Detecting "unconnected" uses the `vs_inState` flag (G15), accepting the lag; whether a pix can read the table's dimensions to detect 1x1 is unverified and not relied on.

### ADR-5: Time, sync and outputs (spec G7 decided, FR-009)
`vs_newTime` and `vs_sync` wiring copied from `vs_wfg_3`; outlet 0 the clamped waveform, outlet 1 `1 - out0`, both float32. Names follow `vs_wfg_3` where the meaning is the same (NF-004).

### ADR-6: Levels, table polarity, safety (G6 decided, FR-008, FR-010)
Table values as given, output clamped 0..1; a `table` menu (unipolar or bipolar) maps -1..1 to 0..1 before the clamp. Non-finite table values never reach the output. `position` outside 0..1 clamps.

### ADR-7: Orientation and radial (spec G11 open)
v1: stripes with `rotation` and aspect-correct UV as `vs_wfg_3` (`vs_fixAspect`). A radial phase source (`coord` menu) is a P3 story left to Matt; not planned in tasks unless G11 pulls it in.

### ADR-8: Table type, size, anti-aliasing (spec G16, G17 open)
`float32` tables recommended (a `char` table steps at 256 levels). x is always the wave axis; a column profile is rotated upstream (or a `table axis` menu, open). Additive anti-aliasing (fade harmonics past a local-frequency cutoff) is none in v1 unless Matt asks, with the limitation documented.

---

## Verification Strategy

| Story | Verify (from spec) | Mechanism | Runs |
|-------|--------------------|-----------|------|
| US1 | test: interpolated read and wrap match the closed form; bench vs mirror | `tests/run.sh -q tests/modules/wavetable`; bench with Matt's go | each task / checkpoint |
| US2 | test: frame interpolation and clamped ends; bench with a ramp on position; manual: scan a table | mirror, bench, Matt looks | checkpoint |
| US3 | test: sum of sines and normalization; bench at max harmonics; manual: `f_util_profile` of a striped image | mirror, bench, Matt looks | checkpoint |
| US4 | test: FM, PM, phase warp closed forms; bench with constant and ramp mods; manual: `vs_wfg_3` into FM | mirror, bench, Matt looks | checkpoint |
| US5 | test: the mix; bench; manual: blend two profiles | mirror, bench, Matt looks | checkpoint |
| US6 | test: contract bench unconnected; manual: empty patch, scan `position` | contract bench, Matt looks | checkpoint |
| US7 | test: outlet 1 = 1 - outlet 0, time wrap; bench: both outlets float32; manual: lock to a `vs_wfg_3` | mirror, contract bench, Matt looks | checkpoint |
| US8 | test: containment; bench: contract bypass row | mirror, contract bench | checkpoint |

Tolerances are set at the first mirror run and recorded. Benches and contract runs need Matt's go, one named test, `-q`.

---

## Dependency Blocks

### Block 1: Decisions, trace and mirror (offline)
**Dependencies**: none. **Builds**: open gates answered, `vs_newTime`/`vs_sync` fully traced, mirror and tests for US1 to US5 and US7 to US8. **Verification checkpoint**: `tests/run.sh -q tests/modules/wavetable` passes closed forms.

### Block 2: Core read, built-in table, outlets (MVP)
**Dependencies**: Block 1. **Builds**: definition, codebox with the table read, built-in table, `position`, outputs and bypass; menu entry. **Why**: US1 and US6 make a module that draws something and is a valid WFG. **Verification checkpoint**: bench for the read; contract bench unconnected.

### Block 3: Scan and modulation
**Dependencies**: Block 2. **Builds**: position mod, FM, PM, PWM (US2, US4). **Verification checkpoint**: bench with ramps.

### Block 4: Time and sync
**Dependencies**: Block 2. **Builds**: `vs_newTime`, `vs_sync` controls (US7). **Verification checkpoint**: outlet identity, time wrap; Matt's lock to a `vs_wfg_3`.

### Block 5: Blend and Additive
**Dependencies**: Blocks 2 and 3. **Builds**: second table, `blend`, Additive loop (US5, US3). **Verification checkpoint**: bench at max harmonics with cost reported.

### Block 6: Safety and docs
**Dependencies**: Blocks 2 to 5. **Builds**: US8, reference doc, helpfile, README rows, preflight. **Verification checkpoint**: `module-preflight`.

---

## Implementation Phases

- **Phase 0 (Block 1)**: reads, trace, gates, mirror.
- **Phase 1 (Block 2)**: US1 and US6, MVP.
- **Phase 2 (Block 3)**: US2 and US4.
- **Phase 3 (Block 4)**: US7.
- **Phase 4 (Block 5)**: US5 and US3.
- **Phase 5 (Block 6)**: US8 and polish.

Blocks 3 and 4 are independent after Block 2; they touch different parts (codebox versus patcher wiring) but both change `definition.py`, so run one at a time.

---

## Complexity Notes

- Dual-mode generator plus six inlets, two tables and two modes is the largest panel and inlet surface in the generator family (spec G13); the plan keeps dedicated inlets as the default and surfaces the tagged-texture alternative rather than deciding it.
- One codebox must hold a table read, frame interpolation, a blend, a loop and a built-in table: watch the statement budget (T031).
- Cost is unmeasured (G19); no target before the first bench.

---

## Accumulate: stages and inlets (T082, 2026-11-26, Claude offline, PROPOSED)

Design only: the builder, `f_vf_erode` and `f_vf_lbm` were read; nothing was built or run. Items marked inferred are worked out from reading, not observed. Spec: User Story 9; tasks: Phase 6.

**Facts that decide it**

- The codebox bench feeds at most four inputs (`benchclient._prepare`, `bench.js` MAX_INPUTS = 4). The "at most four inlets per stage" in `f_vf_erode` is a bench convention, not a Max limit: this codebox already has six and runs live (looks passed, Matt 2026-11-25), benched through `variant()` aliasing in `bench_wavetable.py`.
- `run_temporal` feeds a stage's output back only into inlet 2 or 3 (`feedback = (from_out, to_in)`), with the initial state in `inputs[to_in - 1]`.
- The builder already has `dual` with `pix_chain`, `draw_triggers` and a mod inlet `fanout`. `fanout` REPLACES the default feed, so the primary must be listed in it. `size_stages` gives a stage `dim W H` from `r dim` (`@adapt 0`); `atlas_stages` (W x 2H) is not needed for one plane. No existing `dual` module uses a `pix_chain` (grep of `src/*/definition.py`): the first combination, inferred to work from `build_patcher.py` lines near 2140 and 2257.

**Stages** (one pass per `r draw`, after `f_vf_erode`'s hold idiom)

| Stage | Inlets | Job |
|---|---|---|
| `hold` | in1 draw bang and `dim` (hot); in2 the state from `step` (cold) | identity, `out1 = nearest(in2, norm)`: the loop break |
| `step` | in1 the held state (hot); in2 the FM texture (cold, the rate input) | the mirror's `accumulate_step`; Params `rate`, `rate_gain`, `leak`, `phase` (the seed), `reset_gate`, `phase_mode`, `width`, `height` |
| `primary` | in1 to in6 unchanged (table A, table B, position, FM, PM, PWM); NEW in7 = the state (cold) | today's codebox; with Accumulate, `p = fract(state.R + pm * in_pm)` replaces the phase field |

Wires: `hold` 0 to `step` 0; `step` 0 to `hold` 1 (the feedback, cold); `step` 0 to `primary` 6. The FM texture fans out to `primary` inlet 3 and `step` inlet 1 (list both). `draw_triggers: ["hold"]` plus the existing raw `r draw` to the primary. `render_dim`: `param_stages` primary and step; `size_stages` primary, hold and step.

**State:** one float32 texture at the render size, W x H (`@adapt 0 @dim W H @type float32`): R the phase, A the load flag (2 x loaded + the reset gate as last seen), G and B unused. No atlas.

**Why the state takes a seventh pix inlet and not the FM slot.** In Accumulate the FM texture is consumed by `step`, so the primary's FM slot is free; sharing it would need a router in the patch between two textures, for one saved inlet. The state is appended LAST so in1 to in6 and the existing bench's `variant()` mapping stay valid. The MODULE's outer inlets stay six (the state is wired inside the bpatcher), so the G13 concern (more inlets than any WFG) does not grow.

**Proposed, for Matt (D7, D8 in `tasks.md`)**

- D7: in Stateless the `step` reseeds every frame (the state sits on the seed), so switching to Accumulate always starts from the flat seed. The alternative is to let it integrate underneath, so a switch arrives developed.
- D8: bypass keeps the state running underneath, as in `f_vf_erode`; reset still works under bypass.

**Risks and unknowns (inferred, not checked)**

1. A seventh pix inlet has not been tried in Max (six has).
2. `dual` plus `pix_chain` is a first; the build may need a builder fix.
3. `r draw` fan-out order decides whether the primary reads this frame's state or the previous one (a frame of lag); the mirror does not model it (T085, live look).
4. Benching `step` with `run_temporal` needs the state on in2: the bench text swaps in1 and in2 of the codebox, as `variant()` already does for other slots.
5. Cost: two extra W x H float32 passes run all the time, Stateless included. Measure at T085.
6. `phase` and `phase_mode` must target both `step` and `primary` (`pix_target` lists); `freq`, `rotation`, `fm`, `time_clk` stay primary only.
7. The patcher regenerates: `test_drift` and the Stateless bench (10/10) are the regression gate.
