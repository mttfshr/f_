# Tasks: f_dynamics

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention for this list:** a gate ticked here was decided by Matt on the date shown (taken from the spec). An unticked `[GATE]` is open: it is Matt's decision, with Claude's proposal in the spec; nothing in this file decides it. **Bench and contract-bench runs need Matt's go, one named test, `-q`** (CLAUDE.md). The only runs allowed without asking are the mirror's own tests, `tests/run.sh -q tests/modules/dynamics`, and those only for the thing just changed.

## Worker brief (for an omp subagent: read this first, it overrides nothing in the spec)

**Scope: Phase 0 only.** Tasks T005 to T012 (reads) and T020 to T025 (mirror and tests). Stop at the Phase 0 checkpoint and report. Every other task is **MATT** (needs Max, a bench go, a live look or a decision) or **LEAD** (shared files) and is not yours. T013 to T019 are decided by the Decisions table below; do not wait on Matt for them.

**Owned paths (create and edit only these):** `tests/modules/dynamics/dynamics_mirror.py`, `tests/modules/dynamics/test_dynamics.py`. Everything else is read-only. **Never touch:** `src/f_modules/menu.py`, `README.md`, `docs/`, anything generated (`package/`), `.specify/gates.md`, `.specify/plan.md`, `spec.md`, `plan.md`, this file's checkboxes, any other module's folder, the installed Vsynth or Max packages. No `git add` or `git commit`.

**Only commands you may run:** reading (`rg`, `sed -n`, `ls`) and, from `/Users/matt/Github/f_`, `tests/run.sh -q tests/modules/dynamics/test_dynamics.py` (uv plus NumPy; the repo's only test runner). No bench, no `build/` scripts, no installs.

**Rules.** (1) The table below is binding for this run; for a question it does not cover, take the safest default, record it as `needs_decision` with the options, and continue. (2) Expected values come from the spec's closed forms or the formulas below, never from your own mirror; each test's docstring names its spec scenario (for example `US1-2`). (3) A disagreement between spec and a source file you read is a finding to report, not something to fix. (4) The precedent docs in T006 to T009 are claims to check against the files they cite. (5) Hard-wrap every file you write at 100 columns (omp truncates long lines).

**Done when:** `tests/run.sh -q tests/modules/dynamics/test_dynamics.py` passes; every mirror-checkable acceptance scenario of US1 to US6 has a test; tolerances are written in the test file header; your reply lists files written, the test result line, the T008 and T011 and T012 answers in two lines each, and every `needs_decision`.

**Run note (2026-11-25):** when this list is worked through the omp harness (`f_omp_runs/phase0-1`), the harness brief's paths and commands replace the owned paths and commands above (an author writes only into its own `work/` folder and runs only `check.py`); the Decisions table and the Formulas block stay binding. The omp wave covers T020 to T025 only; T005 to T012 (reads that feed later phases) are done directly by the lead.

## Decisions (Claude's recommendations, CONFIRMED by Matt 2026-11-25)

| Gate | Recommendation | Reverse it if |
|---|---|---|
| G3 | `dt` in ms reaches the pix as a Param set each draw from the patcher; clamp 250 ms; state follows the render size and re-seeds on resize | T008 shows `f_lfo` cannot do this |
| G4 encodings | out1 level: luma709 follower, unclamped float32 replicated to RGB, A = 1; out2 gate: 0 or 1 replicated to RGB, A = 1, and 0 in Slew and Peak hold | the mirror cannot make them well defined |
| G5 units, dials | `mode` Slew; `detector` linked; `threshold` 0.5 (0 to 1); `hysteresis` 0.1 (0 to 0.5); `ratio` 4 (1 to 100); `knee` 0.1 (0 to 0.5); `makeup` 1 (0 to 4); `floor` 0 (0 to 1); `attack` 10 ms (0 to 2000); `hold` 100 ms (0 to 2000); `release` 250 ms (0 to 5000). 0 ms means instant | a closed form below fails |
| G7 | use the `vs_inState` flag, accept about 180 ms lag, re-seed on connect and disconnect, document it | Matt prefers otherwise |
| G8 | no cost target before the first bench | never |
| G9 | menu category of the library's other temporal texture processors (`f_tf_smooth`); LEAD reads `src/f_modules/menu.py` at T033 | n/a |
| G10 | names `attack`, `hold`, `release` in ms, `threshold`, `hysteresis`, `floor`, `knee` linear 0 to 1, `ratio` and `makeup` plain numbers | n/a |

**State and mode layout (CONFIRMED by Matt 2026-11-25, clarified after the phase0-1 run).** Slew and Peak hold **always follow the image per channel** (state R, G, B = follower value, A = hold counter in ms; out0 is that follower; the sidechain, if connected, is the followed image); the `detector` menu does not change them. Gate / Expander and Compressor / Limiter use the **linked luma709 level** `L` of the detector texture and apply a scalar gain to the source (state R = smoothed gate openness or gain, G = gate flag, B = level, A = hold counter). **v1 ships the linked detector only; the per-channel entry of the `detector` menu is deferred** (this narrows spec G2, Matt's yes of 2026-11-25) and the doc says so.

**Formulas (textbook one-pole, gate with hysteresis and hold, soft-knee compressor; all linear units; the mirror must show them continuous and bounded).**

```
ka = 1 - exp(-dt/attack)  (attack 0 -> 1)      kr = 1 - exp(-dt/release)  (release 0 -> 1)
Slew      per channel c:  v_c += (x_c > v_c ? ka : kr) * (x_c - v_c)
Peak hold per channel c:  if x_c >= v_c: v_c += ka*(x_c - v_c); A = hold
                          elif A > 0: A -= dt            else: v_c += kr*(x_c - v_c)
Gate/Exp  open_thr = threshold + hysteresis/2;  close_thr = max(threshold - hysteresis/2, 0)  # hysteresis = band width
          if L >= open_thr: flag=1, A=hold
          elif flag and L >= close_thr: A=hold
          elif flag and A > 0: A -= dt           else: flag = 0
          g += ((flag>g) ? ka : kr) * (flag - g)
          closed_gain = (L <= 0) ? floor : max(floor, min(1, (L/max(threshold,1e-6))^(ratio-1)))
          out0 = src * mix(closed_gain, 1, g)         # ratio 100 behaves as a gate
Compressor  T=threshold, W=knee, R=ratio
          y(L) = L                                    if L <= T - W/2
               = L + (1/R - 1)*(L - T + W/2)^2/(2W)   if |L - T| < W/2  (W > 0)
               = T + (L - T)/R                        if L >= T + W/2
          Gt = (L > 1e-6) ? y(L)/L : 1
          G += ((Gt < G) ? ka : kr) * (Gt - G)        # attack while gain is falling
          out0 = clamp(src * G * makeup, 0, 1)
dt = min(dt_ms, 250);  non-finite x or state -> re-seed that texel from x;  first frame seeds from x
```

**Correction 2026-11-25 (from the phase0-1 run, Claude, to match the spec):** the gate band is centered on `threshold` with total width `hysteresis` (open at threshold + hysteresis/2, close below threshold - hysteresis/2). The first draft opened at `threshold`, which contradicted spec US2-1 (a 0.46 to 0.54 wobble at threshold 0.5 and hysteresis 0.1 must never open the gate); the run's author found this. `closed_gain` is exactly `floor` at `L <= 0`. CONFIRMED by Matt, 2026-11-25.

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
- [x] T008 (per the Phase 1 record, ADR 'Elapsed time': `f_lfo` is a CPU js module, so `timer` -> `dt_ms` instead; reconciled 2026-11-25, evidence not re-opened) Read `docs/f-reference/f_lfo.md` and its definition for how elapsed time (`dt`) reaches a pix and the 250 ms stall clamp; note whether the same mechanism applies (feeds G3).
- [ ] T009 Read `docs/f-reference/f_vf_stamp.md` (attack and release in frames; Rec.709, its G7) and `docs/f-reference/f_wave_field.md` (state texture size, resize behavior), for G3 and G10.
- [x] T010 (`tests/run.sh -q tests/modules/dynamics/test_dynamics.py` runs, 31/31, `tests/logs/20261125-103749-offline.log`; reconciled 2026-11-25) Confirm the NumPy runner for the mirror: `tests/run.sh -q tests/modules/dynamics` must import numpy; if it does not, record the runner that does (the f_engrave plan cites `uv run --no-project --with numpy`).
- [x] T011 (decided as ADR-5, Phase 1 record below; reconciled 2026-11-25) Read how an existing multi-outlet module is built (`src/f_vf_prism/definition.py`, 3 outlets) and decide whether the outlet stage is one codebox with three outputs or three stages; record in the plan ADR-5.
- [x] T012 (answered at T060: `render_dim` keeps the render size, Matt decided to accept; reconciled 2026-11-25) Read `docs/f-reference/f_util_profile.md` and `docs/f-reference/f_lfo.md` outlet sizes: does the builder's `render_dim` keep a 1x1 or 128x1 input at its own size? Needed for US5 (plan ADR-7).

Open gates, now decided: Matt confirmed Claude's recommendations in the "Decisions" table above on 2026-11-25. Each is ticked below with that date. Workers build on the table and do not reopen these:

- [x] T013 [GATE G3] State layout and elapsed time: `dt` as a patcher `Param` with a 250 ms clamp; state follows render size and re-seeds on resize. Record the T008 finding first. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T014 [GATE G4-encodings] Level outlet (unclamped float32, luma replicated, A = 1) and gate outlet (0 or 1, A = 1; 0 in Slew and Peak hold). CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T015 [GATE G5-formulas] Gate / expander law, compressor and knee law, `floor`, `ratio`, ranges and defaults. Settle from mirror numbers after T020 to T023, not before. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T016 [GATE G7] Sidechain connection flag: use `vs_inState`'s flag, accept its lag of about 180 ms, re-seed on connect and disconnect, document it. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T017 [GATE G8] (measured 2026-11-25, see T073: about 2 ms or less at 1080p; proposed target 5 ms, awaiting Matt) Cost target: none; set after the first bench (1080p and 512 squared). CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T018 [GATE G9] Menu category (`G-menu` stays open) and helpfile through the `f-helpfile` skill. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T019 [GATE G10] (recorded 2026-11-25 as the library reference in `docs/f-reference/f_dynamics.md` "Parameters"; G10 has no row in `.specify/gates.md`) Shared vocabulary: `attack`, `hold`, `release` names, units and ranges become the library reference (`vs_filter_temp` has one `attack`, `f_tf_smooth` has `release` only, `f_vf_stamp` frames, `f_lfo` Hz). Settle before other modules copy them. CONFIRMED (Matt, 2026-11-25), as the Decisions table.

Mirror:

- [x] T020 [US1] Write `tests/modules/dynamics/dynamics_mirror.py`: float32 per-pixel state, `k = 1 - exp(-dt / tau)` with `tau = 0` meaning `k = 1`, dt clamp 250 ms, Slew mode, detector (709 luma linked and per-channel), seed from the first frame. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate, reviewed and corrected by hand to the confirmed decisions; 31/31 pass via `tests/run.sh -q tests/modules/dynamics/test_dynamics.py`, log tests/logs/20261125-103749-offline.log).
- [x] T021 [US1] Write `tests/modules/dynamics/test_dynamics.py` Slew cases: step up and step down match `B + (A - B) * exp(-t / tau)`; attack 0 and release 0 give out0 = input; 30, 60 and 120 fps agree in time (spec US1 scenarios 1 to 3). Tolerance set at the first run and recorded. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate, reviewed and corrected by hand to the confirmed decisions; 31/31 pass via `tests/run.sh -q tests/modules/dynamics/test_dynamics.py`, log tests/logs/20261125-103749-offline.log).
- [x] T022 [US2] Add Gate / Expander to the mirror with the T015 proposal, and tests: band chatter gives no toggles; one-frame spike holds the gate for `hold`; floor 0 gives black with alpha 1. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate, reviewed and corrected by hand to the confirmed decisions; 31/31 pass via `tests/run.sh -q tests/modules/dynamics/test_dynamics.py`, log tests/logs/20261125-103749-offline.log).
- [x] T023 [US3] [US4] Add Compressor / Limiter (static curve, gain smoothing, sidechain detector) and Peak hold; tests: static gain at ratio 4, sidechain duck with attack and release, one-frame flash held then decays. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate, reviewed and corrected by hand to the confirmed decisions; 31/31 pass via `tests/run.sh -q tests/modules/dynamics/test_dynamics.py`, log tests/logs/20261125-103749-offline.log).
- [x] T024 [US5] [US6] Add 1x1 and 128x1 element independence, NaN or huge input containment, `reset`, and bypass re-seed to the mirror and tests. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate, reviewed and corrected by hand to the confirmed decisions; 31/31 pass via `tests/run.sh -q tests/modules/dynamics/test_dynamics.py`, log tests/logs/20261125-103749-offline.log).
- [x] T025 Record the closed-form tolerances and the formulas that came out of T022 and T023 in the spec's G5 line (Claude proposes, Matt decides at T015). LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate, reviewed and corrected by hand to the confirmed decisions; 31/31 pass via `tests/run.sh -q tests/modules/dynamics/test_dynamics.py`, log tests/logs/20261125-103749-offline.log).

**Checkpoint (Block 1)**: `tests/run.sh -q tests/modules/dynamics` passes on closed forms for all four modes; T013 to T016 and T019 have answers.
**Verify**: test: `tests/modules/dynamics/test_dynamics.py` (mirror only, no GPU).

## Phase 1: Slew module end to end (Block 2, MVP)

**Goal**: US1 on the GPU with elapsed-time behavior, three outlets, bypass, menu entry.
**Independent Test**: step input gives the closed-form exponential from attack and release.
**Verify**: test: `tests/modules/dynamics/test_dynamics.py`; bench: `tests/modules/dynamics/bench_dynamics.py` GPU against mirror.

- [x] T030 [US1] Write `src/f_dynamics/codebox_state.gen` with Slew only and the shared state layout; follow `skills/jit-gen-codebox/SKILL.md` (no `noise()`, float32, bypass gate Param). BUILT 2026-11-25 (Claude, offline): `src/f_dynamics/codebox_state.gen`, Slew only on the shared layout; one pix computes the state AND the outlets (ADR-5 below). Not compiled in Max until the T034 bench.
- [x] T031 [US1] Write `src/f_dynamics/codebox_out.gen`: out0 (Slew result), out1 (level), out2 (gate, 0 in Slew) with the T014 encodings. MERGED into T030 (Claude, offline, 2026-11-25): there is no `codebox_out.gen`; out0 / out1 (level) / out2 (gate) are `out1` to `out3` of `codebox_state.gen`, `out4` is the state for the loop. Encodings per T014.
- [x] T032 [US1] Write `src/f_dynamics/definition.py` (stages, `render_dim`, Params `mode`, `detector`, `attack`, `release`, `bypass_gate`, reset), then `build/py.sh build/build_patcher.py`, `tests/build/test_drift.py`, JSON validation (offline). BUILT 2026-11-25 (Claude, offline): `src/f_dynamics/definition.py` (params `attack`, `release`, `reset`, `bypass`; internals `dt_ms`, `reseed`, `bypass_gate`), `package/patchers/f_dynamics.maxpat` built, `build/drift.py -v f_dynamics` ok (1 of 1). Deviation: `mode` and `detector` are not declared yet (Slew is the only mode, and Slew ignores the detector in v1); they arrive with Phase 2 and Phase 3. The patcher is not opened in Max.
- [x] T033 [US1] Add the module to `src/f_modules/menu.py`, then `build/py.sh build/generate_menu.py` and `--check`; add the README Patches row (110 characters) and a `demo_dynamics` `unbuilt` stub row in `## Demos` in the same change; `build/py.sh build/generate_launch.py`. DONE 2026-11-25 (Claude, offline): menu entry `Dynamics` under Color / Tone (provisional, `G-menu`), `generate_menu.py` and `--check` ok, README Patches row (109 chars) and `demo_dynamics` unbuilt stub row, `generate_launch.py` run. `tests/build/test_launch.py` not run (needs Matt's go).
- [x] T034 [US1] Write `tests/modules/dynamics/bench_dynamics.py` (Slew steps through the real codebox against the mirror) offline; then ask Matt for a go to run it, `-q`. WRITTEN offline 2026-11-25 (Claude); RUN 2026-11-25 (Claude driving the live bench, Matt's go): 9/9 (`bench_dynamics.py`; `-q` printed only the summary, no per-check error margins, so the 2e-5 tolerance is not calibrated). Written: `tests/modules/dynamics/bench_dynamics.py` (9 tests: seed and outlet encodings, step up and down closed forms, attack/release direction, zero times, 30/60/120 fps, dt clamp, bypass, non-finite state), registered in `tests/lib/benchdeps.py`; measures the GPU codebox against the mirror and closed forms. The `timer` -> `dt_ms` path is not covered by it.
- [x] T035 [US6] Contract bench: bypass passes the source on out0, out1, out2; add a `BYPASS_EXPECT` row only if the generic check fails (read `tests/contracts/bench_modules.py` first). Run with Matt's go. PREPARED 2026-11-25 (Claude, offline): `BYPASS_EXPECT` row `{2: IN1, 3: IN1}` and an `INPUT_SIZE` entry (640) in `tests/contracts/bench_modules.py`; RUN 2026-11-25 (Claude driving the live bench, Matt's go; scoped to f_dynamics and f_modules): `bench_modules.py` 2/2 ok, generic bypass check and size check passed with the prepared rows. Not looked at in Max.

**Checkpoint (Block 2)**: Slew bench matches the mirror at 30, 60 and 120 fps; bypass is an exact passthrough on all three outlets; drift and menu checks pass.

## Phase 2: Gate and peak hold (Block 3)

**Goal**: US2 and US4 in the state codebox.
**Verify**: test: mirror closed forms for open, hold, release, band chatter, peak hold then fall; bench: GPU against mirror.

- [x] T040 [US2] Add the Gate / Expander branch to `src/f_dynamics/codebox_state.gen` per the T015 decision; Params `threshold`, `hysteresis`, `floor`, `ratio`, `hold`; rebuild and drift-check. BUILT 2026-11-25 (Claude, offline): `mode` menu (Slew, Gate, Peak hold), Params `hold`, `threshold`, `hysteresis`, `ratio`, `floor_gain` (not `floor`: a GenExpr operator); same formulas as the mirror; `f_dynamics.maxpat` rebuilt, panel 190 x 150, menu sizes regenerated (`--check` ok). Not run in Max; drift not run.
- [x] T041 [US4] Add the Peak hold branch (hold counter, then release decay); same files. BUILT 2026-11-25 (Claude, offline), same file; shared hold counter in state A. Not run in Max.
- [x] T042 [US2] [US4] Extend `bench_dynamics.py` with hysteresis chatter (no toggles over 1,000 frames), spike hold, and peak decay; ask Matt for a go. WRITTEN offline 2026-11-25 (Claude): `bench_dynamics.py` gate vs mirror on noise, band chatter (240 GPU draws; the 1,000-draw case is the mirror's), spike hold, floor 0, peak hold and peak noise. NOT RUN: waiting for Matt's go (`tests/bench.sh --changed -q`). RUN 2026-11-25 (Matt's go, Max live; Claude drove it): `bench_dynamics.py` 15/15 in `tests/logs/20261125-133615-bench.log`; ticked on Matt's word.
- [x] T043 Check the statement count of the state codebox against the budget (about 250 per function, 450 per program); if over, move formulas to `codebox_out.gen` (plan ADR-1). COUNTED 2026-11-25 (Claude, offline): 84 lines ending in `;` in `codebox_state.gen` (11 of them Params), far under about 250 / 450; no `codebox_out.gen` needed. Not a compile result: Max has not loaded it.

**Checkpoint (Block 3)**: gate and peak hold match the mirror on the GPU; zero toggles in the band; spike holds for `hold`.

## Phase 3: Compressor and sidechain (Block 4)

**Goal**: US3, with in1 as an optional detector.
**Verify**: test: mirror static curve and gain attack and release; bench: GPU against mirror; manual: duck a camera feed with a flashing shape and look (Matt, live).

- [x] T050 [US3] Add the Compressor / Limiter branch (static curve, `knee`, `makeup`, gain smoothing) per T015. BUILT 2026-11-25 (Claude, offline): mode 3 in `codebox_state.gen`, Params `knee`, `makeup` (`threshold`, `ratio` shared with Gate); formulas as the Decisions table and the mirror. Not run in Max.
- [x] T051 [US3] Add the in1 sidechain path behind `vs_inState` with the `src_sidechain` flag; re-seed on flag change (T016); follows in0 when nothing is on in1. BUILT 2026-11-25 (Claude, offline): `mod_inlets` entry with `vs_inState`, `src_sidechain` -> state pix (gen in4); the same flag -> route -> `change` -> the reset trigger, so connect and disconnect re-seed (T016). The detector for every mode is in4 when the flag is 1, else in0; Gate and Compressor scale in0. Not observed in Max (the ~180 ms flag lag is from the docs).
- [x] T052 [US3] Extend the bench: static gain at ratio 4, sidechain step reduces a constant in0 with the programmed attack and release, no texture on in1 follows own in0. WRITTEN offline 2026-11-25 (Claude): static gain at ratio 4, compressor vs mirror on noise, sidechain duck and recovery (closed forms), unconnected in4 ignored. RUN 2026-11-25 (Matt's go, Max live; Claude drove it): `bench_dynamics.py` 19/19, log 20261125-135631-bench.log.
- [x] T053 [US3] Matt, live: duck a camera feed with a flashing shape; record the date and what he saw (spec success criterion 3). LIVE 2026-11-25 (Matt): ducked a camera feed with a flashing shape on the sidechain (Compressor; settings suggested by Claude: threshold 0.3, ratio 8, knee 0.1, attack 10 ms, release 400 ms). The duck was visible and the recovery felt right; the re-seed on connect caused no visible jump. Not measured, and the panel look was not reported.

**Checkpoint (Block 4)**: static curve and sidechain match the mirror; Matt's look recorded.

## Phase 4: Lists, reset, safe state (Block 5)

**Goal**: US5 and US6.
**Verify**: test: mirror on 1x1 and 128x1; bench: contract bench with a small input; bypass exact on out0; manual: `f_lfo` into it and a `vs_vca`.

- [x] T060 [US5] Make the stage honor a 1x1 or 128x1 input size per the T012 finding; if `render_dim` forces the size, record the decision and the fix in the plan. FINDING 2026-11-25 (Claude, offline, from `build/spec.md`'s render_dim text and `build_render_dim`; not observed in Max): `render_dim` `size_stages` sets the state pix output to the render size (`@adapt 0`, `r dim`), so a 1x1 input comes out as the render size with the value in every texel, and a 128x1 input is stretched (bilinear, `sample` at `norm`) with independent state per OUTPUT pixel. That does not meet US5-2 (a 1x1 output). DECIDED (Matt, 2026-11-25): accept the render size; US5-2 and FR-012 in the spec reworded; plan ADR-7 updated. No code change.
- [x] T061 [US6] Add NaN or huge texel containment and `reset` to the codebox and Params; first frame and load seed from the input. The codebox part LANDED in Phase 1 (non-finite state texel re-seeds from the source, non-finite or >= 1e30 input reads as 0, `reset` holds `reseed` for three draws, load seeds after 200 ms); checked again 2026-11-25 (Claude, offline). Its bench cases are T062: non-finite input and state contained, reset ok, 23/23 on 2026-11-25 (`tests/logs/20261125-154028-bench.log`).
- [x] T062 [US5] [US6] Extend the bench with the mirror's element-independence and containment cases; ask Matt for a go. WRITTEN offline 2026-11-25 (Claude): 1x1 and 128x1 against the mirror in all four modes, no leak into neighbour columns, NaN and Inf in the source, reset. The bench sizes all inputs alike, so it shows the shader, not what render_dim does (T060). RUN 2026-11-25 (Matt's go; Claude drove it): 23/23, `tests/logs/20261125-154028-bench.log`.
- [x] T063 [US5] PASSED, observed live by Matt, 2026-11-25; no details reported (relayed by the parent session: "yes 63"). Matt, live: patch `f_lfo` into it and a `vs_vca` and look; record the date.

**Checkpoint (Block 5)**: each element of a 128x1 input follows its own step; a bad texel does not persist; reset re-seeds from the next frame.

## Phase 5: Docs and release readiness (Block 6)

- [x] T070 (written 2026-11-25, Claude offline; inventory rows added, INDEX unchanged as module docs are not listed there; not verified against Max) Write `docs/f-reference/f_dynamics.md` including the attack, hold, release vocabulary, units and ranges (G10, NF-004), the temporal-chain note, and the sidechain lag; add its row to `docs/f-reference/module-inventory.md` (I/O table too) and update `docs/INDEX.md` only if a reference doc was added.
- [x] T071 WRITTEN 2026-11-25 (Claude, offline, `f-helpfile` skill, in this session): `package/help/f_dynamics.maxhelp`, a processor helpfile with two `vs_sources_main` (source on inlet 0, a flashing-shape sidechain on inlet 1), the module bpatcher sized 191 x 162 (the shipped panel's presentation footprint, read from `package/patchers/f_dynamics.maxpat`: x -11 to 190.5, y 0 to 162; the 11 px left of 0 is the Mode label's overhang and is cropped by any bpatcher), preview beside it, a 'What it is for' block (duck, flicker, gate, peak trail; temporal module). JSON valid; NOT opened in Max, so cropping and text-fit are INFERRED. README Patches row reworded (104 chars; it said 'Slew only so far'), `generate_launch.py` run and `--check` ok, `tests/build/test_launch.py` 8/8 (`tests/logs/20261125-173125-offline.log`); the `demo_dynamics` unbuilt row already existed (README Demos). `docs/f-reference/f_dynamics.md` gained a `## References` section. docs/INDEX.md unchanged (module docs are not listed there). Matt looked at the helpfile live 2026-11-25: "looks good" (relayed by the parent session; preflight Part 2 helpfile look done; his look at the console and the rest of Part 2 not separately reported).
- [x] T072 DONE 2026-11-25 (Claude; `tests/build/test_gates.py` 5/5 with Matt's go, `tests/logs/20261125-184958-offline.log`; Part 1 offline as in the Phase 5 record; Part 2: Matt looked at the helpfile, "looks good"; reconciled: gates.md only `G-menu` names f_dynamics and stays open, plan.md item 9 and Owed agree with this file). Was: PART 1 run 2026-11-25 (Claude, offline; see the Phase 5 record below); `test_gates.py` and Part 2 (Matt's look) owed. Run the `module-preflight` skill; with Matt's go run `tests/run.sh -q tests/build/test_gates.py`; reconcile `.specify/gates.md`, `.specify/plan.md` and this file before closing (CLAUDE.md, Claims).
- [x] T073 RUN 2026-11-25 (Matt's go, he stepped away; Claude drove it; `tests/logs/20261125-173504-bench.log`, 1/1): the state codebox, ms per pass, chain 8. 512 x 512: Slew 2.06, Gate 1.91, Peak hold 2.02, Compressor 2.12 (all UPPER BOUNDS, bench floor; bypassed 2.0 to 2.7). 1080p: Slew 2.25, Gate 2.00, Compressor 2.10 (upper bounds), Peak hold 2.63 (the one resolved row, probably noise since the others are lower). So the pass is not resolved: it costs at most about 2 to 2.6 ms at 1080p in every mode, and the bypassed pass costs the same. The hold copy pix is not included. G8 target PROPOSED by Claude, not decided by Matt: at most 5 ms at 1080p (the figure Matt set for `f_vf_resonate`); measured under it. Confirm or change it. PREPARED 2026-11-25 (Claude, offline): `tests/modules/dynamics/bench_dynamics_cost.py` (record group, 2 sizes x 4 modes x active/bypassed = 16 `measure()` calls via `benchclient.measure`, registered in `tests/lib/benchdeps.py`; syntax-checked only, NOT run, so it may need a fix at its first run). Waits for Matt's go and his stepping away. Report cost at 1080p and 512 squared from the bench with the log path (spec success criterion 5); set the G8 target.

## Dependencies and execution order

Phase 0 blocks everything. Phase 1 blocks Phases 2 to 4. Phases 2 and 3 are independent of each other but edit the same codebox, so run one at a time. Phase 4 follows both. Phase 5 follows all.

**Parallel opportunities**: T005 to T012 are reads and can run together. T020 to T024 are one file pair; do in order. T030 and T031 are different files and can be written together.

## Implementation strategy

MVP first: Phase 0 then Phase 1, stop, and show Matt the Slew module before adding modes. Each later phase adds one branch of the state codebox with its own mirror cases, so the tree stays buildable at every checkpoint.

## Notes

- [P] was not used; the reads above are listed, not tagged.
- Stop at any checkpoint to validate; commit at each.
- Phase 2 and 3 task numbers will shift if gate decisions at T015 change the formula set.

## Phase 1 record (2026-11-25, Claude, offline)

- **ADR-5 decided (T011, from `f_vf_stamp` and `f_vf_ch`):** one pix, not two stages. `codebox_state.gen` computes the state and the three outlets, and a fourth codebox outlet (`out4`, the state) feeds an identity `hold` pix whose output returns to the state pix's cold inlet 3. `r draw` is the state pix's hot inlet 0, the source rides cold inlet 2 (as `f_vf_stamp`), so the state advances once per draw. Reason: a separate outlet stage would read the source and the state on cold inlets, and their arrival order was not checked in Max (inferred risk).
- **Elapsed time (T013 mechanism, T008 read):** `f_lfo` is a CPU `js` module (it measures the time itself), so it is not a precedent for a pix. The module uses `r draw` -> `t b b` -> `timer` -> `prepend param dt_ms`; the codebox clamps to 250 ms. This is not observed in Max: whether `timer` reads the draw interval and whether the Param lands before the render is for the bench and Matt's look.
- **Reset and seed:** `reseed` is held for three draw bangs after load (200 ms delay) and after the `reset` message or button (the `f_vf_ch` pattern). Bypass writes the state as the source, so the follower starts from the input when bypass ends. A non-finite state texel is re-seeded from the source (`abs(x) < 1e30` guard, as `f_vf_ch`), so part of T061 is already in; T061 stays open until its bench.
- **Not done:** re-seed on a render-size change (G3), `detector` and `mode` menus, the sidechain inlet, hold. Panel layout is the builder's grid plus the reset button; not looked at.



## Phase 2 record (2026-11-25, Claude, offline)

- Mode layout as the Decisions table: Gate state R = g, G = flag, B = L, A = hold; Slew / Peak state RGB = follower. A `mode` change does not re-seed, so the first draw after a change reads the other layout for one draw (inferred, not observed; the `reset` button clears it).
- Bypass writes the state as the source seeded for the current mode, so for Gate the post-bypass state is the gate seeded from the last bypassed frame, not the mirror's None state. Same outcome for Slew; for Gate and Peak a near-identical one-draw difference (inferred).
- Open: bench run (T042), `test_drift`, a look at the 190 x 150 panel (nothing here has been seen in Max).

## Phase 3 record (2026-11-25, Claude, offline)

- Panel is now 190 x 196 (10 dials, mode menu, Reset moved to a third row); sidechain inlet added as a second texture inlet. `test_drift.py` run after the build (see commit); nothing seen in Max.
- The `detector` menu stays deferred (v1 is the linked detector). Compressor state keeps G in R, L in B; G and A unused.
- A sidechain follows in every mode (Slew and Peak hold follow it per channel), not only in Gate and Compressor; the mirror already did this.
- Open: T052 bench run, T053 (Matt, live duck), the panel look.

## Phase 4 record (2026-11-25, Claude, offline)

- T060 decided by Matt (accept render size); T063 (live `f_lfo` look) is Matt's and no longer waits on anything.
- Huge finite values: the codebox zaps `abs(x) >= 1e30` to 0 while the mirror treats a finite 1e35 as a value (it only zeroes non-finite); the tests use NaN and Inf only, so the difference is untested.
- **Phase 4 bench run 2026-11-25 (Matt's go, Max live; Claude drove it): 20/23, `bench_dynamics.py`.** Failures: (1) `1x1 slew` GPU vs mirror 0.83 (worst of all outlets); (2) `test_elements_do_not_leak_into_neighbours` IndexError: the 1x128 readback came back 2-D (`jxf` follows the file's dimcount), a harness shape quirk now fixed in `gpu()` by reshaping; (3) `test_nonfinite_input_is_contained` mode 0 (Slew) had a non-finite output while modes 1 to 3 did not, cause unknown. The 1x1 failure may be the harness (the f_lfo module bench notes the capture skips a 1x1 matrix) but that is INFERRED; (3) is unexplained. Tests were reordered so the non-finite case runs before the small-size ones, and the non-finite test now prints the non-finite count per outlet. Not re-run. T062 stays unticked; T061 stays ticked on its code, with its bench evidence pending.
- **Phase 4 bench re-run 2026-11-25 (Matt's go; Claude drove it): 22/23, `tests/logs/20261125-145800-bench.log`.** 1x1 and 128x1 match the mirror in all four modes (worst 1.2e-7), no leak into neighbour columns, reset ok. The earlier 1x1 failure did not recur (inferred cause: stale state from the errored test before it). The remaining failure was real: the three outlets blended the source with `mix(effect, srcv, bypass_gate)`, which is `0 * NaN = NaN` for a bad source texel, in every mode (the harness stops a test at its first failed check, so only Slew showed). FIXED offline in `codebox_state.gen` (bypass now `switch`es); the patcher rebuilt, drift run. NOT re-run on the GPU; T062 and the non-finite evidence for T061 wait on that.
- **Phase 4 final bench 2026-11-25 (Matt's go; Claude drove it): 23/23, `tests/logs/20261125-154028-bench.log`.** The bypass `switch` fix (d579e0d) cleared the NaN case in all modes. T062 ticked; T061's bench evidence recorded. T063 (live f_lfo into it and a vs_vca) is Matt's; Phase 5 not started.

- **Panel role layout 2026-11-25 (Matt's go; Claude, offline):** widget roles applied (ideas/ui_design_concepts.md, 2026-11-22 rules). Row 1: Mode menu + dials Attack, Release, Threshold, Ratio; row 2: number boxes Hold, Hysteresis, Floor, Knee, Makeup; Reset below. Panel 190 x 172 (was 190 x 196); `f_addmod.js` size regenerated; drift 16/16. Roles are Claude's judgment, not Matt's marks. Not looked at in Max. Mode-dependent params (Hold, Hysteresis, Floor: Gate; Knee, Makeup: Compressor) are not covered by the rules; no answer proposed.

- **Panel tweaks 2026-11-25 (Matt: "yes all those"; Claude, offline, after his screenshot):** labels Threshold -> Thresh and Hysteresis -> Hyst (the first touched Release); Mode menu moved to the dial row (x 2, y 40, 40 wide, `overrides`) with its label centered over it; Reset button 28 -> 20 px, label centered over it; panel 190 x 162, `f_addmod.js` regenerated, drift 16/16. Not looked at in Max. INFERRED: a 40 px menu may clip "Compressor".

- **Panel look 2026-11-25 (Matt, live):** the 190 x 162 role-layout panel "looks better" after the tweaks. Compressor menu clipping not reported.

## Phase 5 record (2026-11-25, Claude, offline)

- **T071** helpfile written; see the T071 line. Not opened in Max.
- **T072 Part 1 (preflight, run by Claude offline):** drift `build/py.sh build/drift.py -v f_dynamics` ok (1 of 1); `generate_menu.py --check` up to date; `generate_launch.py --check` up to date; `tests/build/test_launch.py` 8/8 (`tests/logs/20261125-173125-offline.log`); README row 104 chars; bypass is a codebox `bypass_gate` (T035, contract bench 2/2); reference doc exists and matches shipped state (panel 190 x 162); helpfile exists, d-4 191 x 162 (footprint compared by hand, no script). Not run: `tests/build/test_gates.py` (waits for Matt's go), the full offline suite. Part 2 (open in Max, no console errors, digest/for-block read) is Matt's.
- **Reconciled:** T008, T010, T011, T012 ticked above on the evidence cited there. T005, T006, T007, T009 stay unticked: no record in this repo shows them read, and nothing here can show it. `.specify/gates.md`: only `G-menu` mentions `f_dynamics` (provisional Color / Tone placement; untouched). `.specify/plan.md` item 9 and Owed to Matt updated.
- **T063** (live `f_lfo` into it and a `vs_vca`): passed, observed live by Matt, 2026-11-25 (recorded after this note was written).
- **Cost run 2026-11-25:** T073 ticked, log `tests/logs/20261125-173504-bench.log`; no first-run fix was needed. `test_gates.py` not run (no go from Matt in this turn). T072 stays open for that.
- **T072 closed 2026-11-25:** `test_gates.py` 5/5 (`tests/logs/20261125-184958-offline.log`). Still open: the G8 target confirmation, T005/T006/T007/T009 reads (no evidence).
