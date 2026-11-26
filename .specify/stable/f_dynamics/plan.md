# Implementation Plan: f_dynamics

**Date**: 2026-11-25
**Spec**: .specify/stable/f_dynamics/spec.md

Written offline by Claude from the spec only. **Since 2026-11-25 the open gates have recommendations in `tasks.md` ("Decisions"), CONFIRMED by Matt on 2026-11-25; where the wording below says "proposed" and that table differs, the table wins.** Originally: **gates still open in the spec stay open here**: where this plan names a design it says "proposed" and cites the gate; nothing below decides G3, the outlet encodings of G4, the formulas of G5, G7, G8, G9 or G10. Precedent modules named here (`f_tf_smooth`, `f_lfo`, `f_vf_stamp`, `f_wave_field`) were **not opened for this plan**; their docs are read in Phase 0 (T006 to T009). Nothing was run in Max.

---

## Summary

A stateful processor: one per-pixel float32 state texture (value, gate, hold counter, spare) updated once per draw from the source (or sidechain) level, with attack, hold and release evaluated from elapsed time. A `mode` menu selects Slew, Gate / Expander, Compressor / Limiter or Peak hold inside one state stage; a second stage turns state plus source into the three outlets (processed, level, gate). The method is standard (a one-pole `k = 1 - exp(-dt / tau)` and textbook gate and compressor laws), so there is no research spike. The work is the NumPy mirror with closed forms, the elapsed-time plumbing, the feedback stage, and the contract with the library's temporal conventions.

---

## Technical Context

- **Runtime**: Max 9, `jit.gl.pix` (GenExpr, GPU), `@type float32` on the state and all outlets (FR-009, spec). Built from `src/f_dynamics/definition.py` by `build/build_patcher.py` (`vsynth-bpatcher` skill; read in T005).
- **Archetype**: processor, source on in0 with control messages, optional sidechain on in1 behind `vs_inState` (FR-001, G7). Three outlets (FR-008).
- **Time**: `dt` as a `Param` set from the patcher per draw with a 250 ms stall clamp (spec G3, proposed; `f_lfo` is the named precedent). Time values in milliseconds (decided).
- **Tooling**: NumPy mirror at `tests/modules/dynamics/`, run as `tests/run.sh -q tests/modules/dynamics`; numpy is not on the system `python3` (per `f_engrave/plan.md`, which cites HANDOFF.md): use the repo's runner and check T010.
- **Limits** (`jit-gen-codebox` skill, from the cited benches; not re-run): a statement budget of about 250 per function and 450 per program. This module has no loops, so the budget is the only limit that applies (inferred; the skill is read in T005).
- **Feedback and latency**: closing a feedback loop costs one frame by construction (`docs/max-reference/temporal_synthesis_architecture.md`, read in T006); the state read is last frame's, which the spec accepts for a follower. A forward chain adds none.

---

## Constitution Check

`.specify/constitution.md` was not re-read for this plan; the spec cites "Verification Tiers" (tiers 1 and 2) from it.

✅ Numbers before eyes: tier 1 mirror with closed forms precedes any codebox (mechanical: the mirror test).
✅ Codebox first, thin patcher: the state stage is one codebox; the outlet stage is a second (judged).
✅ Float32 state, clamp only at the output (FR-009) (mechanical: bench readback of an unclamped value).
✅ Bypass via the codebox `bypass_gate` Param, never native `@bypass` (`G-bypass-native`, cited in the f_engrave plan) (mechanical: contract bench `BYPASS_EXPECT` row).
⚠️ A temporal module changes a chain's time behavior (`library-characteristics.md`, per the spec's edge cases): the helpfile and doc must say so.
⚠️ The sidechain flag lags about 180 ms (G7); a real black sidechain is indistinguishable from `vs_black` by value, so there is no content gate (spec G7). Handled by re-seeding on connect and disconnect, still proposed.

---

## Project Structure

```
src/f_dynamics/
  definition.py                 # stages, render_dim, Params, bypass_gate, outlets (US1..US6)
  codebox_state.gen             # the mode menu: slew, gate/expander, compressor/limiter, peak hold
  codebox_out.gen               # out0 processed, out1 level, out2 gate (G4)
tests/modules/dynamics/
  dynamics_mirror.py            # float32 NumPy mirror, all four modes (tier 1)
  test_dynamics.py              # closed forms: steps, hysteresis, hold, static gain, 1x1 and 128x1
  bench_dynamics.py             # codebox bench against the mirror (tier 2), written offline
  bench_dynamics_module.py      # module contract bench (outlets, bypass, size)
package/patchers/f_dynamics.maxpat      # generated
docs/f-reference/f_dynamics.md
package/help/f_dynamics.maxhelp
src/f_modules/menu.py           # one entry, then build/py.sh build/generate_menu.py
README.md                       # Patches row (110 chars) and a `demo_dynamics` Demos stub row
tests/contracts/bench_modules.py   # BYPASS_EXPECT row if the module needs one
```

File names are proposed, taken from the spec's Verify lines where they exist (`test_dynamics.py`, `bench_dynamics.py`) and from the f_engrave plan's pattern otherwise. **Structure decision**: two codeboxes (state, then outlets) so the state stage writes one texture and the outlet stage reads state plus the source; a single multi-output stage is possible but how the builder handles it was not checked (T011).

---

## Architecture Decisions

### ADR-1: One state stage with a mode switch (spec FR-002, "full dynamics menu from the start")
**Decision**: `mode` is a Param branch in one codebox; the state layout is shared (value, gate, hold counter, spare). **Alternatives**: one codebox per mode (rejected by the decided single module; more patcher). **Consequence**: the statement budget is shared by four modes; check at T030 and move formulas to the outlet stage if needed.

### ADR-2: Elapsed-time coefficients (spec NF-001, G3 proposed)
**Decision (proposed)**: `k_a = 1 - exp(-dt / attack_ms)` and `k_r = 1 - exp(-dt / release_ms)`, computed in the shader from `dt` (ms) with `tau = 0` meaning `k = 1`; `dt` clamped to 250 ms. **Rationale**: matches the decided "milliseconds from elapsed time" and the standard one-pole. **Open**: how `dt` reaches the pix each draw (Param from the patcher's elapsed-time source, as `f_lfo`), decided at T008.

### ADR-3: Detector and sidechain (G2 decided, G7 proposed)
**Decision**: level is the Rec.709 luma of the detector texture, linked across channels (decided), with a menu option for per-channel followers. The detector is in1 when `src_sidechain` (the `vs_inState` flag) says it is connected, else in0. Re-seed state on flag change (proposed in G7).

### ADR-4: Modes (spec FR-004 to FR-007; formulas open at G5)
- **Slew**: `v += k * (level - v)` with `k` from attack when `level > v`, else release (the spec's closed form `B + (A - B) * exp(-t / tau)`).
- **Gate / Expander**: open above the open threshold, stay open above `threshold - hysteresis`, hold counter on the way down, then release; closed pixels go to `floor` (gate) or by `ratio` (expander). Exact laws and the range of `floor` and `ratio` are **open** (G5) and are set from mirror numbers at T012.
- **Compressor / Limiter**: static curve `out = level` below `threshold`, `threshold + (level - threshold) / ratio` above, with a `knee` and `makeup`; gain smoothed by attack and release. Linear units, no dB in the shader (decided). Exact knee law open (G5).
- **Peak hold**: `v = max(level, held)` with the hold counter, then exponential decay at the release.
**Rationale**: all four share the detector and the one-pole; only the target and the gain law differ.

### ADR-5: Outlets and encodings (G4: bypass decided, encodings proposed)
**Decision (proposed)**: out0 processed; out1 smoothed level, unclamped float32 (luma in RGB, A = 1); out2 gate, 0 or 1 in RGB with A = 1, and 0 in Slew and Peak hold. Bypass (decided): source on all three outlets, state ignored while bypassed, re-seed from the input when bypass ends (as `f_tf_smooth`, T007 reads how).

### ADR-6: Safety and reset (FR-010, FR-011)
**Decision**: non-finite input or state zeroes or re-seeds that pixel; `reset` (a message) re-seeds from the next frame; first frame and load seed from the input, not black. Render size change: re-seed (G3 proposed; the alternative is resampling, rejected as unneeded for a follower).

### ADR-7: 1x1 and 1xN textures (US5, FR-012)
**Decision**: nothing special in the shader: per-texel independent state means 1x1 and 128x1 work if the stage honors the input size. **Open**: whether `render_dim` forces the render size (which would break a 1x1 input); T014 checks the builder's size rule and the f_util_profile precedent before US5.
**Finding (2026-11-25, Claude, offline; not observed in Max):** `render_dim` `size_stages` forces the output to the render size, so a 1x1 input becomes a render-size texture of one value and a 128x1 input is stretched with independent state per output pixel; US5-2 (a 1x1 output) is not met. **Decided (Matt, 2026-11-25): accept the render size**; the spec's US5-2 and FR-012 were reworded to match.

---

## Verification Strategy

Every Verify line is the spec's. Files do not exist yet; their creation is the first task of each story.

| Story | Verify (from spec) | Mechanism | Runs |
|-------|--------------------|-----------|------|
| US1 | test: mirror step responses, both directions; bench GPU vs mirror | `tests/run.sh -q tests/modules/dynamics`; bench with Matt's go | each task / phase checkpoint |
| US2 | test: closed forms for open, hold, release, band chatter; bench | same | each task / checkpoint |
| US3 | test: static curve, attack and release of gain; bench; manual: duck a camera feed | same, then Matt looks | checkpoint |
| US4 | test: hold then exponential fall; bench | same | checkpoint |
| US5 | test: mirror on 1x1 and 128x1; contract bench with a small input; manual: `f_lfo` into it and a `vs_vca` | mirror, contract bench, Matt looks | checkpoint |
| US6 | test: NaN containment and reset; bench: bypass exact passthrough on out0 | mirror, contract bench | checkpoint |

Tolerances are set at the first mirror run and recorded (spec success criterion 1). Benches and the contract bench run only with Matt's go, `-q`, one named test (CLAUDE.md).

---

## Dependency Blocks

### Block 1: Decisions and mirror (offline)
**Dependencies**: none. **Builds**: the open gates answered, `dynamics_mirror.py`, `test_dynamics.py` for all four modes. **Why**: the formulas and encodings are open; the mirror fixes them with numbers before any codebox. **Verification checkpoint**: `tests/run.sh -q tests/modules/dynamics` passes on closed forms; gates G3, G5 (formulas), G4 (encodings) have recorded answers.

### Block 2: Slew module end to end (MVP)
**Dependencies**: Block 1. **Builds**: `definition.py`, state and outlet codeboxes with Slew only, generated patcher, bypass, menu entry. **Why**: Slew is the primitive; proves elapsed time, feedback, seeding and the three outlets. **Verification checkpoint**: Slew test passes, drift and contract checks pass offline, then bench (US1) with Matt's go.

### Block 3: Gate and peak hold
**Dependencies**: Block 2. **Builds**: US2 and US4 branches of the state codebox. **Verification checkpoint**: mirror and bench closed forms for hysteresis, hold, and peak decay.

### Block 4: Compressor and sidechain
**Dependencies**: Block 2. **Builds**: US3 gain law and the in1 detector path with its flag. **Verification checkpoint**: static curve and sidechain duck; then Matt's live duck on a camera feed.

### Block 5: Lists, reset, safe state
**Dependencies**: Blocks 2 to 4. **Builds**: US5 (1x1, 128x1) and US6 (NaN, reset). **Verification checkpoint**: element independence test; contract bench bypass row.

### Block 6: Docs and release readiness
**Dependencies**: Blocks 2 to 5. **Builds**: reference doc, helpfile, README rows, preflight, vocabulary record (G10, NF-004). **Verification checkpoint**: `module-preflight` skill passes; `tests/build/test_drift.py` and the launcher test pass.

---

## Implementation Phases

- **Phase 0 (Block 1)**: read the precedents, answer the open gates with Matt, write the mirror.
- **Phase 1 (Block 2)**: US1 Slew, end to end. **Checkpoint**: bench against mirror.
- **Phase 2 (Block 3)**: US2 and US4.
- **Phase 3 (Block 4)**: US3 and the sidechain.
- **Phase 4 (Block 5)**: US5 and US6.
- **Phase 5 (Block 6)**: polish and docs.

Blocks 3 and 4 are independent of each other once Block 2 is done; they touch the same state codebox, so they are not run in parallel.

---

## Complexity Notes

- One module holds four modes and three outlets, which is the decided scope; the statement budget (ADR-1) and the per-draw `dt` plumbing (ADR-2) are the two places to watch.
- The vocabulary (`attack`, `hold`, `release`, linear units) becomes the library reference (G10); recording it is a Phase 5 task, not an afterthought.
- Cost is unmeasured (G8); no target is set before the first bench.
