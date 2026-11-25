# Tasks: f_dynamics

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention for this list:** a gate ticked here was decided by Matt on the date shown (taken from the spec). An unticked `[GATE]` is open: it is Matt's decision, with Claude's proposal in the spec; nothing in this file decides it. **Bench and contract-bench runs need Matt's go, one named test, `-q`** (CLAUDE.md). The only runs allowed without asking are the mirror's own tests, `tests/run.sh -q tests/modules/dynamics`, and those only for the thing just changed.

## Expected source layout

```
src/f_dynamics/{definition.py, codebox_state.gen, codebox_out.gen}
tests/modules/dynamics/{dynamics_mirror.py, test_dynamics.py, bench_dynamics.py, bench_dynamics_module.py}
package/patchers/f_dynamics.maxpat    docs/f-reference/f_dynamics.md    package/help/f_dynamics.maxhelp
src/f_modules/menu.py (entry)    README.md (Patches row, demo_dynamics Demos stub row)
tests/contracts/bench_modules.py (BYPASS_EXPECT row if needed)
```

## Phase 0: decisions, reads, mirror (BLOCKING)

Gates already decided (from the spec):

- [x] T001 [GATE G1] DECIDED (Matt, 2026-11-24): the name is `f_dynamics`, no `f_vf_` prefix.
- [x] T002 [GATE G2] DECIDED (Matt, 2026-11-24): Rec.709 luma, linked across channels, with a per-channel follower menu option.
- [x] T003 [GATE G4-bypass] DECIDED (Matt, 2026-11-24): source on all three outlets; state ignored while bypassed; re-seed from the input when bypass ends.
- [x] T004 [GATE G5-units] DECIDED (Matt, 2026-11-24): linear 0-1 for threshold, hysteresis, floor, knee; ratio a plain number; makeup a multiplier; no dB in the shader. G6 closed (Claude, offline, 2026-11-24: `jit.fx.tp.filter` is a biquad and does not cover this module; see `docs/max-reference/jit_fx.md`).

Reads (each cites its source in the record line when done; per the CLAUDE.md reference table):

- [ ] T005 Read `skills/vsynth-bpatcher/SKILL.md`, `skills/jit-gen-codebox/SKILL.md` (limits, `@type float32`, outlet rules), and `skills/bench-test-authoring/SKILL.md`.
- [ ] T006 Read `docs/max-reference/temporal_synthesis_architecture.md` (feedback, copy-on-cycle, one frame of latency) and `docs/f-reference/library-characteristics.md` (temporal modules in a chain).
- [ ] T007 Read `docs/f-reference/f_tf_smooth.md` for the feedback stage, the re-seed on bypass end, and NaN persistence handling; note what to copy.
- [ ] T008 Read `docs/f-reference/f_lfo.md` and its definition for how elapsed time (`dt`) reaches a pix and the 250 ms stall clamp; note whether the same mechanism applies (feeds G3).
- [ ] T009 Read `docs/f-reference/f_vf_stamp.md` (attack and release in frames; Rec.709, its G7) and `docs/f-reference/f_wave_field.md` (state texture size, resize behavior), for G3 and G10.
- [ ] T010 Confirm the NumPy runner for the mirror: `tests/run.sh -q tests/modules/dynamics` must import numpy; if it does not, record the runner that does (the f_engrave plan cites `uv run --no-project --with numpy`).
- [ ] T011 Read how an existing multi-outlet module is built (`src/f_vf_prism/definition.py`, 3 outlets) and decide whether the outlet stage is one codebox with three outputs or three stages; record in the plan ADR-5.
- [ ] T012 Read `docs/f-reference/f_util_profile.md` and `docs/f-reference/f_lfo.md` outlet sizes: does the builder's `render_dim` keep a 1x1 or 128x1 input at its own size? Needed for US5 (plan ADR-7).

Open gates (Matt decides; proposals are in the spec):

- [ ] T013 [GATE G3] State layout and elapsed time: `dt` as a patcher `Param` with a 250 ms clamp; state follows render size and re-seeds on resize. Record the T008 finding first.
- [ ] T014 [GATE G4-encodings] Level outlet (unclamped float32, luma replicated, A = 1) and gate outlet (0 or 1, A = 1; 0 in Slew and Peak hold).
- [ ] T015 [GATE G5-formulas] Gate / expander law, compressor and knee law, `floor`, `ratio`, ranges and defaults. Settle from mirror numbers after T020 to T023, not before.
- [ ] T016 [GATE G7] Sidechain connection flag: use `vs_inState`'s flag, accept its lag of about 180 ms, re-seed on connect and disconnect, document it.
- [ ] T017 [GATE G8] Cost target: none; set after the first bench (1080p and 512 squared).
- [ ] T018 [GATE G9] Menu category (`G-menu` stays open) and helpfile through the `f-helpfile` skill.
- [ ] T019 [GATE G10] Shared vocabulary: `attack`, `hold`, `release` names, units and ranges become the library reference (`vs_filter_temp` has one `attack`, `f_tf_smooth` has `release` only, `f_vf_stamp` frames, `f_lfo` Hz). Settle before other modules copy them.

Mirror:

- [ ] T020 [US1] Write `tests/modules/dynamics/dynamics_mirror.py`: float32 per-pixel state, `k = 1 - exp(-dt / tau)` with `tau = 0` meaning `k = 1`, dt clamp 250 ms, Slew mode, detector (709 luma linked and per-channel), seed from the first frame.
- [ ] T021 [US1] Write `tests/modules/dynamics/test_dynamics.py` Slew cases: step up and step down match `B + (A - B) * exp(-t / tau)`; attack 0 and release 0 give out0 = input; 30, 60 and 120 fps agree in time (spec US1 scenarios 1 to 3). Tolerance set at the first run and recorded.
- [ ] T022 [US2] Add Gate / Expander to the mirror with the T015 proposal, and tests: band chatter gives no toggles; one-frame spike holds the gate for `hold`; floor 0 gives black with alpha 1.
- [ ] T023 [US3] [US4] Add Compressor / Limiter (static curve, gain smoothing, sidechain detector) and Peak hold; tests: static gain at ratio 4, sidechain duck with attack and release, one-frame flash held then decays.
- [ ] T024 [US5] [US6] Add 1x1 and 128x1 element independence, NaN or huge input containment, `reset`, and bypass re-seed to the mirror and tests.
- [ ] T025 Record the closed-form tolerances and the formulas that came out of T022 and T023 in the spec's G5 line (Claude proposes, Matt decides at T015).

**Checkpoint (Block 1)**: `tests/run.sh -q tests/modules/dynamics` passes on closed forms for all four modes; T013 to T016 and T019 have answers.
**Verify**: test: `tests/modules/dynamics/test_dynamics.py` (mirror only, no GPU).

## Phase 1: Slew module end to end (Block 2, MVP)

**Goal**: US1 on the GPU with elapsed-time behavior, three outlets, bypass, menu entry.
**Independent Test**: step input gives the closed-form exponential from attack and release.
**Verify**: test: `tests/modules/dynamics/test_dynamics.py`; bench: `tests/modules/dynamics/bench_dynamics.py` GPU against mirror.

- [ ] T030 [US1] Write `src/f_dynamics/codebox_state.gen` with Slew only and the shared state layout; follow `skills/jit-gen-codebox/SKILL.md` (no `noise()`, float32, bypass gate Param).
- [ ] T031 [US1] Write `src/f_dynamics/codebox_out.gen`: out0 (Slew result), out1 (level), out2 (gate, 0 in Slew) with the T014 encodings.
- [ ] T032 [US1] Write `src/f_dynamics/definition.py` (stages, `render_dim`, Params `mode`, `detector`, `attack`, `release`, `bypass_gate`, reset), then `build/py.sh build/build_patcher.py`, `tests/build/test_drift.py`, JSON validation (offline).
- [ ] T033 [US1] Add the module to `src/f_modules/menu.py`, then `build/py.sh build/generate_menu.py` and `--check`; add the README Patches row (110 characters) and a `demo_dynamics` `unbuilt` stub row in `## Demos` in the same change; `build/py.sh build/generate_launch.py`.
- [ ] T034 [US1] Write `tests/modules/dynamics/bench_dynamics.py` (Slew steps through the real codebox against the mirror) offline; then ask Matt for a go to run it, `-q`.
- [ ] T035 [US6] Contract bench: bypass passes the source on out0, out1, out2; add a `BYPASS_EXPECT` row only if the generic check fails (read `tests/contracts/bench_modules.py` first). Run with Matt's go.

**Checkpoint (Block 2)**: Slew bench matches the mirror at 30, 60 and 120 fps; bypass is an exact passthrough on all three outlets; drift and menu checks pass.

## Phase 2: Gate and peak hold (Block 3)

**Goal**: US2 and US4 in the state codebox.
**Verify**: test: mirror closed forms for open, hold, release, band chatter, peak hold then fall; bench: GPU against mirror.

- [ ] T040 [US2] Add the Gate / Expander branch to `src/f_dynamics/codebox_state.gen` per the T015 decision; Params `threshold`, `hysteresis`, `floor`, `ratio`, `hold`; rebuild and drift-check.
- [ ] T041 [US4] Add the Peak hold branch (hold counter, then release decay); same files.
- [ ] T042 [US2] [US4] Extend `bench_dynamics.py` with hysteresis chatter (no toggles over 1,000 frames), spike hold, and peak decay; ask Matt for a go.
- [ ] T043 Check the statement count of the state codebox against the budget (about 250 per function, 450 per program); if over, move formulas to `codebox_out.gen` (plan ADR-1).

**Checkpoint (Block 3)**: gate and peak hold match the mirror on the GPU; zero toggles in the band; spike holds for `hold`.

## Phase 3: Compressor and sidechain (Block 4)

**Goal**: US3, with in1 as an optional detector.
**Verify**: test: mirror static curve and gain attack and release; bench: GPU against mirror; manual: duck a camera feed with a flashing shape and look (Matt, live).

- [ ] T050 [US3] Add the Compressor / Limiter branch (static curve, `knee`, `makeup`, gain smoothing) per T015.
- [ ] T051 [US3] Add the in1 sidechain path behind `vs_inState` with the `src_sidechain` flag; re-seed on flag change (T016); follows in0 when nothing is on in1.
- [ ] T052 [US3] Extend the bench: static gain at ratio 4, sidechain step reduces a constant in0 with the programmed attack and release, no texture on in1 follows own in0.
- [ ] T053 [US3] Matt, live: duck a camera feed with a flashing shape; record the date and what he saw (spec success criterion 3).

**Checkpoint (Block 4)**: static curve and sidechain match the mirror; Matt's look recorded.

## Phase 4: Lists, reset, safe state (Block 5)

**Goal**: US5 and US6.
**Verify**: test: mirror on 1x1 and 128x1; bench: contract bench with a small input; bypass exact on out0; manual: `f_lfo` into it and a `vs_vca`.

- [ ] T060 [US5] Make the stage honor a 1x1 or 128x1 input size per the T012 finding; if `render_dim` forces the size, record the decision and the fix in the plan.
- [ ] T061 [US6] Add NaN or huge texel containment and `reset` to the codebox and Params; first frame and load seed from the input.
- [ ] T062 [US5] [US6] Extend the bench with the mirror's element-independence and containment cases; ask Matt for a go.
- [ ] T063 [US5] Matt, live: patch `f_lfo` into it and a `vs_vca` and look; record the date.

**Checkpoint (Block 5)**: each element of a 128x1 input follows its own step; a bad texel does not persist; reset re-seeds from the next frame.

## Phase 5: Docs and release readiness (Block 6)

- [ ] T070 Write `docs/f-reference/f_dynamics.md` including the attack, hold, release vocabulary, units and ranges (G10, NF-004), the temporal-chain note, and the sidechain lag; add its row to `docs/f-reference/module-inventory.md` (I/O table too) and update `docs/INDEX.md` only if a reference doc was added.
- [ ] T071 Write the helpfile `package/help/f_dynamics.maxhelp` through the `f-helpfile` skill, in a Claude session.
- [ ] T072 Run the `module-preflight` skill; with Matt's go run `tests/run.sh -q tests/build/test_gates.py`; reconcile `.specify/gates.md`, `.specify/plan.md` and this file before closing (CLAUDE.md, Claims).
- [ ] T073 Report cost at 1080p and 512 squared from the bench with the log path (spec success criterion 5); set the G8 target.

## Dependencies and execution order

Phase 0 blocks everything. Phase 1 blocks Phases 2 to 4. Phases 2 and 3 are independent of each other but edit the same codebox, so run one at a time. Phase 4 follows both. Phase 5 follows all.

**Parallel opportunities**: T005 to T012 are reads and can run together. T020 to T024 are one file pair; do in order. T030 and T031 are different files and can be written together.

## Implementation strategy

MVP first: Phase 0 then Phase 1, stop, and show Matt the Slew module before adding modes. Each later phase adds one branch of the state codebox with its own mirror cases, so the tree stays buildable at every checkpoint.

## Notes

- [P] was not used; the reads above are listed, not tagged.
- Stop at any checkpoint to validate; commit at each.
- Phase 2 and 3 task numbers will shift if gate decisions at T015 change the formula set.
