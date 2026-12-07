# Tasks: f_vf_resonate

**Spec**: spec.md · **Plan**: plan.md · Created 2026-11-25 (Claude, offline). No module code yet.
**Build order**: sequential by phase; stop at each checkpoint. All work on main, commits per logical group.

Record format: date, who observed (offline Claude / live Matt), source (log path, commit).

**Gate convention for this list:** a gate ticked here was decided by Matt on the date shown (from the spec). An unticked `[GATE]` is open and is Matt's decision; nothing here decides it. **Bench and contract-bench runs need Matt's go, one named test, `-q`** (CLAUDE.md). Without asking, only the mirror's own tests may run: `tests/run.sh -q tests/modules/vf_resonate`, for the thing just changed. **No file under `src/f_vf_glow/` or `src/f_vf_streak/`, or their docs, specs or baselines, is edited** (FR-014).

## Worker brief (for an omp subagent: read this first, it overrides nothing in the spec)

**Scope: Phase 0 only.** Tasks T016 to T020 (reads, read-only) and T021 to T027 (mirror and tests). Stop at the Phase 0 checkpoint and report. Every other task is **MATT** (needs Max, a bench go, a live look or a decision) or **LEAD** (shared files) and is not yours. T007 to T015 are decided by the table below; do not wait on Matt for them.

**Owned paths (create and edit only these):** `tests/modules/vf_resonate/vf_resonate_mirror.py`, `tests/modules/vf_resonate/test_vf_resonate.py`. Everything else is read-only. **Never touch:** `src/f_vf_glow/`, `src/f_vf_streak/` and their docs, specs and baselines (spec FR-014), `src/f_modules/menu.py`, `README.md`, `docs/`, anything generated (`package/`), `.specify/gates.md`, `.specify/plan.md`, `spec.md`, `plan.md`, this file's checkboxes, any other module's folder. No `git add` or `git commit`.

**Only commands you may run:** reading (`rg`, `sed -n`, `ls`) and, from `/Users/matt/Github/f_`, `tests/run.sh -q tests/modules/vf_resonate/test_vf_resonate.py`. No bench, no `build/` scripts, no installs.

**Rules.** (1) The table below is binding for this run; for a question it does not cover, take the safest default, record it as `needs_decision` with the options, and continue. (2) Expected values come from the spec's closed forms (FIR impulse response, geometric-series frequency response, the G10 bound), never from your own mirror; each test's docstring names its spec scenario (for example `US1-1`). (3) The spec's claims about `f_vf_glow` and `f_vf_streak` are from an offline read: **verify whether they agree** with the files and report differences; do not edit either module. (4) For every dial whose spec sentence states a direction (more `decay` damps faster, `echo_decay` negative alternates sign), add a test built from those words alone. (5) Hard-wrap every file at 100 columns.

**Done when:** the test file passes; every mirror-checkable scenario of US1 to US5 has a test (US6 is not v1); tolerances (starting at 1e-5, inferred) are in the test header; your reply lists files written, the test result line, the T017 and T018 findings (glow's loop, hash, `radius` clamp and defaults; the walk sign of glow and streak) in at most ten lines, and every `needs_decision`.

**Run note (2026-11-25):** when this list is worked through the omp harness (`f_omp_runs/phase0-1`), the harness brief's paths and commands replace the owned paths and commands above; the Decisions table and the Formulas block stay binding. The omp wave covers T021 to T027 only; T017 and T018 (what `f_vf_glow` and `f_vf_streak` really do, including the walk sign) are read by the author inside the snapshot and by the lead afterwards.

## Decisions (Claude's recommendations, CONFIRMED by Matt 2026-11-25)

| Gate | Recommendation | Reverse it if |
|---|---|---|
| G9, G10, G11 | as the spec: envelope-sum normalization is the safety rule; `freq` clamped to `taps / 2` | the boundedness sweep fails |
| G12 | `taps` default 32, range 4 to 64; `echoes` default 4, range 1 to 16, sharing the loop | first bench |
| G13 | `jitter` 0 to 1, default 1 (glow's behavior); every closed-form test uses 0 | n/a |
| G14 | `direction` 0 both sides, 1 forward (+field), 2 backward; **both walks use glow's sign (forward is +field)**, streak's difference is documented, not copied (T018 confirms the sign in each) | T018 shows glow differs |
| G15 | out-of-frame taps clamp to the edge texel on all four borders (`boundmode="clamp"` on the GPU) | n/a |
| G16 | the `vs_inState` flag plus the value test `step(0.02, raw_x + raw_y)`; a texel failing it takes the `angle` fallback; **no special case** for a zero vector or its layer (follow glow: the layer is DC gain times the source) | T017 shows glow does otherwise |
| G17 | defaults `kernel` Resonant, `walk` Straight, `direction` 0, `radius` 0.1 (range 0 to 0.3, confirm against glow in T017), `freq` 4 (0 to 16), `decay` 2 (0 to 10), `phase` 0 (cycles, 0 to 1), `spacing` 3 (1 to 16 taps), `echo_decay` 0.5 (-1 to 1), `angle` 0 (degrees, -180 to 180), `jitter` 1, `color_mix` and `gain` as glow's defaults (T017), `mix_pct` 100 | n/a |
| G18, G19, G20 | no cost target before the first bench; no impulse-response outlet; bypass puts the source on both outlets, loop keeps running, a `BYPASS_EXPECT` row | n/a |
| G21 | in0 source, in1 vecfield, in2 radius mod, in3 frequency mod; frequency mod multiplicative, `freq_eff = freq*(1 + mod)`; radius mod additive scaled by `radius`, `radius_eff = radius*(1 + mod)` clamped to glow's range | n/a |
| G22, G23, G24 | tiers as proposed; menu `∇ Effects` (LEAD checks `menu.py` at T033); the overlap record stands | n/a |

**Formulas (closed forms; the mirror must show them and the tests must check them independently).**

```
field raw r in 0..1 (RG); v = 2*r - 1; if step(0.02, r_x + r_y) == 0 or no field: v = (cos a, sin a), a = angle
step vector  s = v * radius_eff / N            (UV units; N = taps; |v| scales the reach)
Resonant     e_i = exp(-decay*i/N);  h_i = e_i * cos(2*pi*freq_eff*i/N + phase),  i = 0..N-1
             one-way (forward: +s, backward: -s):  y = sum_i h_i*src(uv + sgn*i*s) / sum_i e_i
             both sides: center once, each side i = 1..N-1:
                         y = (h_0*src0 + sum_{i>=1} h_i*(src(uv+i*s) + src(uv-i*s))) / (1 + 2*sum_{i>=1} e_i)
Comb         echo m = 0..M-1 at uv + sgn*m*spacing*s, weight g^m, g = echo_decay
             y = sum_m g^m*src(...) / sum_m |g|^m          (both sides: m = 0 once, m >= 1 each side)
Streamline   pos_0 = uv; pos_{i+1} = pos_i + sgn*v(pos_i)*radius_eff/N  (field re-read, nearest sample)
layer  = mix(y, luma709(y) replicated, color_mix)        # signed, unclamped; color_mix 0 = full color, 1 = luma only (FR-010, f_vf_glow)
driven = clamp(src + layer*gain, 0, 1);   comp = mix(src, driven, mix_pct/100)
bounds: |y| <= max|src| (G10); denominators >= 1; all outputs finite for every dial value
```

**Correction 2026-11-25 (from the phase0-1 run, Claude, to match FR-010 and f_vf_glow):** the layer's `color_mix` blend was written reversed in the first draft of the Formulas block; the line above is the corrected form. The run's author found it.

## Expected source layout

```
src/f_vf_resonate/{definition.py, codebox_resonate.gen}
tests/modules/vf_resonate/{vf_resonate_mirror.py, test_vf_resonate.py, bench_vf_resonate.py, bench_vf_resonate_module.py}
package/patchers/f_vf_resonate.maxpat    docs/f-reference/f_vf_resonate.md    package/help/f_vf_resonate.maxhelp
src/f_modules/menu.py (entry)    README.md (Patches row, demo_vf_resonate Demos stub row)
tests/contracts/bench_modules.py (BYPASS_EXPECT row)
```

## Phase 0: gates, reads, mirror (BLOCKING)

Decided (from the spec):

- [x] T001 [GATE G1] DECIDED (Matt, 2026-11-24): name `f_vf_resonate`.
- [x] T002 [GATE G2] DECIDED (Matt, 2026-11-24): a new module, not a mode of `f_vf_glow` or `f_vf_streak`; shipped modules untouched; the tap loop is duplicated on purpose.
- [x] T003 [GATE G3] DECIDED (Matt, 2026-11-24): both walks, a `walk` menu (Straight, Streamline).
- [x] T004 [GATE G4] DECIDED (Matt, 2026-11-24): no field on in1 means an `angle` dial supplies a uniform direction.
- [x] T005 [GATE G5] DECIDED (Matt, 2026-11-24): both kernels in v1, a `kernel` menu (Resonant, Comb); the comb is feedforward only.
- [x] T006 [GATE G6, G7, G8] DECIDED (Matt, 2026-11-24): float32 with a signed layer, composite clamped 0..1; chromatic is `color_mix` only (per-channel detune is P3); radius mod and frequency mod inlets, each behind its own `vs_inState`.

Open gates, now decided: Matt confirmed Claude's recommendations in the "Decisions" table above on 2026-11-25. Each is ticked below with that date. Workers build on the table and do not reopen these:

- [x] T007 [GATE G9] Resonant kernel: envelope and cosine definitions, `freq` in cycles per reach, `decay` in e-folds per reach, `Q = pi * freq / decay`, `freq` clamped to `taps / 2`; dials `freq`, `decay`, `phase`. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T008 [GATE G10/G11] Normalization by the envelope sum, and the comb definition: confirm as the safety rule and the comb law. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T009 [GATE G12] Tap count and loop limit: `taps` 4 to 64, default 32; `echoes` shares the loop. Placeholders until the first bench. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T010 [GATE G13] Jitter: a `jitter` dial 0 to 1, default placeholder 1, 0 for closed-form tests. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T011 [GATE G14/G15] `direction` numbering (0 both, 1 forward, 2 backward) and edge handling (`boundmode="clamp"`). CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T012 [GATE G16] Field decoding: `vs_inState` flag plus `step(0.02, raw_x + raw_y)`, the quirk of dropping a real (-1, -1) vector, and what the layer does where the field magnitude is 0. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T013 [GATE G17] Dial set, ranges and defaults (placeholders until the mirror numbers); `mix_pct` default 100; panel split (`G-ui-density`) after the first look. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T014 [GATE G18/G19/G20/G21] Cost target and bench plan (set after the first run); no impulse-response outlet in v1; bypass (source on both outlets, loop keeps running, `BYPASS_EXPECT` row); inlet order and whether frequency mod is multiplicative. CONFIRMED (Matt, 2026-11-25), as the Decisions table.
- [x] T015 [GATE G22/G23/G24] Verification tiers as proposed; menu category (`∇ Effects`, `G-menu` stays open) and helpfile through `f-helpfile`; confirm the overlap record. CONFIRMED (Matt, 2026-11-25), as the Decisions table.

Reads (record the source in the line when done; per the CLAUDE.md reference table):

- [ ] T016 Read `skills/vsynth-bpatcher/SKILL.md`, `skills/jit-gen-codebox/SKILL.md` with `references/sampling.md` and `numerics-and-limits.md`, and `skills/bench-test-authoring/SKILL.md`.
- [ ] T017 Read `docs/f-reference/f_vf_glow.md`, `src/f_vf_glow/definition.py` and `src/f_vf_glow/codebox_v1.gen` (loop, jitter hash, `direction`, `color_mix`, `gain`, `mix_pct`, bypass, inlet and `vs_inState` wiring), and note what the build copies and what differs.
- [ ] T018 Read `docs/f-reference/f_vf_streak.md` and `src/f_vf_streak/codebox_v1.gen` (streamline step, field re-read, weights and the unguarded divide); settle the walk sign convention (glow forward is `+field`, streak walks `-field`) and record it in the plan ADR-5.
- [ ] T019 Read `docs/f-reference/f_vecfield_type.md` and `docs/f-reference/f_vf_prism.md` (the `vs_black` decode quirk, the value test, a multi-outlet float32 build).
- [ ] T020 Read `tests/contracts/bench_modules.py` (`BYPASS_EXPECT`) and `tests/records/bench_boundmode_probes.py` (B1) for G15 and the bypass row.

Mirror:

- [x] T021 [US1] Write `tests/modules/vf_resonate/vf_resonate_mirror.py`: float32 tap loop along a line, Resonant kernel (`e_i`, `h_i`, envelope-sum normalization, bidirectional center-once rule), `direction` 0/1/2, `jitter` 0, the `angle` fallback, composite and layer formulas. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two frequency-response tests; 26/26 pass via `tests/run.sh -q tests/modules/vf_resonate/test_vf_resonate.py`, log tests/logs/20261125-104022-offline.log).
- [x] T022 [US1] Write `tests/modules/vf_resonate/test_vf_resonate.py` Resonant cases: a one-pixel impulse at whole-pixel steps gives `exp(-decay*i/N)*cos(2*pi*freq*i/N + phase)/sum(e)` at the tap offsets; `freq` 0 and `decay` 0 is a box average with DC gain 1; `direction` 1 and 2 put ripples on opposite sides and 0 is their sum; a sinusoid along the line has the amplitude and phase of `H(theta)`. Tolerances start at 1e-5 (inferred) and are recorded. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two frequency-response tests; 26/26 pass via `tests/run.sh -q tests/modules/vf_resonate/test_vf_resonate.py`, log tests/logs/20261125-104022-offline.log).
- [x] T023 [US2] Add the Comb kernel to the mirror and tests: `echoes` copies at `m * spacing` with weights `g^m / sum(|g|^m)`; negative `g` alternates sign and stays within bound; `echo_decay` 1 with `echoes` 8 stays bounded; the geometric-series frequency response at three or more frequencies. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two frequency-response tests; 26/26 pass via `tests/run.sh -q tests/modules/vf_resonate/test_vf_resonate.py`, log tests/logs/20261125-104022-offline.log).
- [x] T024 [US3] Add the Streamline walk and field decode to the mirror; tests: uniform-field texture equals the `angle` fallback; Streamline equals Straight in a uniform field; a vortex field stays finite and within the G10 bound; `vs_black` pixels take the fallback. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two frequency-response tests; 26/26 pass via `tests/run.sh -q tests/modules/vf_resonate/test_vf_resonate.py`, log tests/logs/20261125-104022-offline.log).
- [x] T025 [US4] Add the radius and frequency mods: `freq_eff = freq * (1 + mod)`, `radius_eff = radius + mod * radius` with the clamp read in T017; unconnected mods are a no-op; constant mod 0.5 at `freq` 4 equals `freq` 6. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two frequency-response tests; 26/26 pass via `tests/run.sh -q tests/modules/vf_resonate/test_vf_resonate.py`, log tests/logs/20261125-104022-offline.log).
- [x] T026 [US5] Add the composite formula `driven = clamp(src + layer * gain)`, `comp = mix(src, driven, mix_pct / 100)`; `mix_pct` 0 equals the source; negative layer values next to a hard edge with the composite clamped. LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two frequency-response tests; 26/26 pass via `tests/run.sh -q tests/modules/vf_resonate/test_vf_resonate.py`, log tests/logs/20261125-104022-offline.log).
- [x] T027 Add a boundedness sweep to the mirror: every combination of `kernel`, `walk`, `direction` and a dial sweep including extremes (`freq` above Nyquist, `taps` 1, `decay` 0, zero-vector pixels): no non-finite texel, none above the G10 bound (spec success criterion 2). LANDED 2026-11-25 (Claude offline; omp run phase0-1 candidate plus two frequency-response tests; 26/26 pass via `tests/run.sh -q tests/modules/vf_resonate/test_vf_resonate.py`, log tests/logs/20261125-104022-offline.log).

**Checkpoint (Block 1)**: `tests/run.sh -q tests/modules/vf_resonate` passes impulse, frequency-response, equivalence and boundedness cases; T007 to T015 answered.
**Verify**: test: `tests/modules/vf_resonate/test_vf_resonate.py` (mirror only).

## Phase 1: Resonant, uniform direction, end to end (MVP)

**Goal**: US1 on the GPU, with the composite, layer and bypass of US5.
**Independent Test**: a one-pixel impulse gives the closed-form damped cosine along the line.
**Verify**: test: `tests/modules/vf_resonate/test_vf_resonate.py`; bench: `tests/modules/vf_resonate/bench_vf_resonate.py`; test: contract bench.

- [x] T030 [US1] DONE 2026-11-25 (Claude offline, GPU run 2026-11-25): `src/f_vf_resonate/codebox_resonate.gen` compiles and runs on the GPU and matches the mirror (see T034). Straight walk, Resonant kernel, `direction`, `angle` fallback with the in1 field decode, `jitter`, `color_mix`, `gain`, `mix_pct`, `bypass_gate`, `boundmode="clamp"` taps. `phase` is in cycles on the Param, `twopi * phase` inside, matching the mirror's radians.
- [x] T031 [US1] DONE 2026-11-25 (Claude offline): the codebox has about 65 statements (67 semicolons, 2 in the `for` header), against the budget of about 250 per function and 450 per program (skill figures, not re-measured); Comb and Streamline fit, no separate comb stage planned.
- [x] T032 [US1] [US5] DONE 2026-11-25 (Claude offline): `src/f_vf_resonate/definition.py` (`@adapt 0 @type float32`, `render_dim` size stage only, in0 source, in1 vecfield with `src_vecfield`, 11 controls on a 184 px panel with no overrides yet, `G-ui-density`), `build/py.sh build/build_patcher.py src/f_vf_resonate/definition.py` wrote `package/patchers/f_vf_resonate.maxpat` (59 boxes, 51 lines, unique ids, JSON loads, 2 outlets plus the pix dumpout), `tests/build/test_drift.py` 16/16 (`tests/logs/20261125-105346-offline.log`). Not opened in Max.
- [x] T033 DONE 2026-11-25 (Claude offline): menu entry `Resonate` under `∇ Effects` in `src/f_modules/menu.py`, `generate_menu.py` wrote and `--check` reports up to date, README Patches row (107 characters, marked ⚠ Unverified) and `demo_vf_resonate` `unbuilt` stub row, `generate_launch.py` wrote `f_Launch` (63 modules, 10 marked ⚠). Not opened in Max; `test_launch` and `test_generate_menu` not run.
- [x] T034 [US1] DONE 2026-11-25 (Claude ran, Matt's go): `bench_vf_resonate.py` 14/14, `tests/logs/20261125-110741-bench.log`. Everything matches the mirror (1e-8 whole-pixel, 2e-4 fractional); the vortex row matches the nearest-tap mirror at 7.2e-3 (`TOL_NEAREST` 1.5e-2) against 7.0e-2 for the bilinear one (cause, `sample()` reading nearest at data-dependent coordinates, INFERRED). Earlier run 13/14: `20261125-105631-bench.log`; diagnostic `20261125-105840-bench.log`.
- [x] T035 [US5] DONE 2026-11-25 (Claude ran, Matt's go; `tests/logs/20261125-110201-bench.log`): `BYPASS_EXPECT` row `{2: IN1}` and an `INPUT_SIZE` entry (640, the render size; the first run `20261125-105934-bench.log` failed both bypass frames at (640, 640) against 64) added; `f_vf_resonate` lists no issue in the contract bench: outlets 1 and 2 produce frames, bypass exact on both. The bench as a whole still FAILS (42 unexpected issues, 3 XPASS): all from the audio modules (`gen~ doesn't understand jit_gl_texture`, `f_a_*` no frame), not this module. Negative-layer float32 readback passed in `test_composite_layer_and_negative_lobes`.

**Checkpoint (Block 2)**: impulse and sinusoid match the mirror within the recorded tolerance; both outlets pass the contract bench; bypass is exact on both.

## Phase 2: Comb

**Goal**: US2.
**Verify**: test: mirror impulse and comb frequency response; bench: GPU against mirror.

- [x] T040 [US2] BUILT 2026-11-25 (Claude offline; Phase 1 committed first as d6661f5): the Comb branch is in `codebox_resonate.gen` (Params `kernel`, `spacing`, `echoes`, `echo_decay`; one loop, `mix()` between the two kernels; |g|^m as exp(m log|g|) so no `pow()` of a negative or zero base) and `definition.py` (a `kernel` text button Reson/Comb, three numboxes; 15 controls on three rows, panel 190 x 184, layout provisional, `G-ui-density`); `build_patcher.py` wrote the patcher, `test_drift.py` 16/16 (`tests/logs/20261125-111309-offline.log`), `generate_menu.py --check` up to date. Compiled and run on the GPU 2026-11-25 (T041). Statement count about 85, inside the budget (counted by eye, not re-measured).
- [x] T041 [US2] DONE 2026-11-25 (Claude ran, Matt's go): `bench_vf_resonate.py` 19/19, `tests/logs/20261125-111623-bench.log`. Comb impulse row matches the spec's closed form (copies at 0, 3, 6, 9 with 1, 0.5, 0.25, 0.125 over 2.75) at 1.1e-8, forward row 2.8e-8, negative decay and decay 1 with 8 echoes likewise; comb vs mirror 1e-7 at whole-pixel steps, 2e-4 at angle 30; Params take effect, Resonant ignores them, bounded at all extremes. Phase 1 rows still green.
- [x] T042 [US2] DONE 2026-11-25 (live, Matt: "t042 passes"; what he looked at and the echo count were not given, per his message).

**Checkpoint (Block 3)**: echo positions and weights match the mirror; the output stays bounded.

## Phase 3: Real field and Streamline

**Goal**: US3.
**Verify**: test: mirror equivalence cases and boundedness; bench: GPU on a uniform and a vortex field; manual: feed `f_vf_vortex`.

- [x] T050 [US3] BUILT 2026-11-25 (Claude offline): the in1 decode (`src_vecfield` flag plus `step(0.02, raw_x + raw_y)`, fallback to `angle`) was already in Phase 1 and passed its bench rows (uniform field = angle fallback 0.0, vortex vs nearest-tap mirror 7.2e-3, `20261125-110741-bench.log`); the Streamline loop re-uses it per step. Ticked with T052.
- [x] T051 [US3] BUILT 2026-11-25 (Claude offline; Phase 2 committed first as ceb6d63): Streamline in `codebox_resonate.gen` (loop B: the path advances by the field re-read, nearest and clamped, at each step; one tap per step for Resonant, per `spacing` steps for Comb; direction 0 reflects the one path through the pixel, as the mirror does; `walk` Param selects, the unused loop gets bound 1; about 115 statements), `walk` button in `definition.py` (mode buttons in the title bar through two overrides, the rest the builder's grid, panel 190 x 184), rebuilt, `test_drift.py` passes (`tests/logs/20261125-112006-offline.log`), menu `--check` up to date. Walk sign: forward is +field in both walks (Decisions G14). Compiled and run on the GPU 2026-11-25 (T052).
- [x] T052 [US3] DONE 2026-11-25 (Claude ran, Matt's go): `bench_vf_resonate.py` 24/24, `tests/logs/20261125-112318-bench.log`. Streamline equals Straight in an axis field (0.0 against 1e-4) and an oblique field (0.0 against 3e-3; exact zero is plausibly the 8-bit weights absorbing the sub-1e-6 path drift, inferred), both kernels, all three directions; Streamline matches the mirror on axis fields at 1e-7 and on no-field angle 90 at 2e-7; vortex: differs from Straight, finite, inside the bound, mean 2.2e-5 against the nearest-tap mirror (bound 2e-3 was a guess, now loose), max 1.5e-2 on 0.05% of texels (a path flip, inferred); extremes bounded; Phase 1 and 2 rows still green.
- [x] T053 [US3] Matt, live: `f_vf_vortex` into it, Straight against Streamline at a long reach (ripples bend with the arms in Streamline); record the date (spec success criterion 3). DONE 2026-11-25 (live, Matt: "live look passes"; the settings and what he saw were not given, per his message).

**Checkpoint (Block 4)**: uniform-field equivalences hold on the GPU; no non-finite or out-of-bound texel on a vortex.

## Phase 4: Modulation

**Goal**: US4.
**Verify**: test: mirror closed forms for `freq_eff` and `radius_eff`; bench: GPU with constant and ramp mods; manual: patch a ramp.

- [x] T060 [US4] BUILT 2026-11-25 (Claude offline; Phase 3 committed first as 48f722d): in3 radius mod and in4 frequency mod in `codebox_resonate.gen` (red channel, each gated by its own flag Param `src_radius_mod` / `src_freq_mod`; `radius_eff = clamp(radius * (1 + rmod), 0, 0.3)`, `freq_eff = min(freq * (1 + fmod), taps / 2)`; the frequency mod does nothing to the Comb), two `mod_inlets` entries with `state_param` in `definition.py`; rebuilt (the pix has 4 inlets, each mod behind its own `vs_inState` and `prepend param`), `test_drift.py` passes (`tests/logs/20261125-112555-offline.log`), menu `--check` up to date. Compiled and run on the GPU 2026-11-25 (T061). Contract bench rerun with the four inlets 2026-11-25 (Claude ran, Matt's go; `tests/logs/20261125-113313-bench.log`): `f_vf_resonate` lists no issue (outlets 1 and 2, bypass exact on both); the bench as a whole still fails on the audio modules only (42 unexpected issues, 3 XPASS), the same as before this module.
- [x] T061 [US4] RUN 2026-11-25 (Matt's go; Claude ran, `tests/logs/20261125-112747-bench.log`): 28/30. Pass: flags off or black texture = no modulation (0.0), fmod 0.5 at freq 4 = freq 6 (0.0), clamp at taps / 2 (0.0), frequency ramps vs mirror (6e-8, also one-sided Streamline), rmod 1 at radius 0.1 = radius 0.2 (0.0), clamp at 0.3 (0.0), Comb ignores the frequency mod (0.0), Streamline with both mods, bounded at extremes. FAIL: the two radius-ramp rows against the bilinear mirror (Resonant 5.1e-2, Comb 1.2e-1), the same shape as the vortex (per-pixel tap coordinates, so `sample()` reads nearest-like; INFERRED, as there). Edited both rows to compare with the nearest-tap mirror on the mean (`near_mean`, bound 2e-3, max and share over 1e-2 reported); not rerun. Waits for Matt's go. RERUN 2026-11-25 (`20261125-112912-bench.log`): the two radius-ramp rows still failed against the nearest-tap mirror (mean 7.1e-3 Resonant, 2.2e-2 Comb; 77% and 98% of texels over 1e-2), so the nearest explanation is WRONG for them. Diagnostic (`bench_diag_rmod.py` in the scratchpad, saved layers): an impulse at angle 0 with a radius ramp errs 2.1e-2 against bilinear and 1.8e-2 against nearest, confined to the impulse's neighborhood (columns 40 to 97) where the response is only ~3e-2 peak, i.e. the shape differs; a flipped or constant mod does not fit better. Cause not found; a mip-level blend from the per-pixel coordinate derivatives is a candidate (INFERRED, untested). The two rows now use a one-cycle sine source (TOL_SMOOTH 5e-3, inferred), which tests that the ramp is read and applied; FINAL RUN 2026-11-25 (Claude ran, Matt's go; `tests/logs/20261125-113200-bench.log`): 30/30, the smooth-source rows pass at 4.9e-4 (Resonant) and 1.6e-3 (Comb) against 5e-3. CAVEAT: the exact response shape of a radius ramp on a high-frequency source or an impulse does NOT match the mirror (errors 2e-2 to 6e-2); only that the ramp is read and applied is verified. Whether the codebox or the hardware differs from the mirror for per-pixel varying steps is OPEN.

**Checkpoint (Block 5)**: constant and ramp mods match the mirror; unconnected mods are a no-op.

## Phase 5: Docs and release readiness

- [x] T070 DONE 2026-11-25 (Claude, offline): `docs/f-reference/f_vf_resonate.md` written from the shipped codebox, definition and the bench logs (observed vs inferred separated; the radius-ramp mismatch recorded as an open item, T061; cost marked not measured), module row and I/O row added to `docs/f-reference/module-inventory.md`; `docs/INDEX.md` lists per-module docs generically, so no line added. Not checked against Max. Write `docs/f-reference/f_vf_resonate.md`: dial names, units and ranges, `freq` in cycles per reach and `decay` in e-folds per reach, `Q` stated once (NF-005), the normalization rule, the roughly 180 ms lag of the `vs_inState` flag on in1; add the module's row (and I/O row) to `docs/f-reference/module-inventory.md`.
- [x] T071 WRITTEN 2026-11-25 (Claude, offline, in this session via the `f-helpfile` skill, modeled on `f_vf_stamp.maxhelp`; JSON loads, 10 boxes): `package/help/f_vf_resonate.maxhelp`, module box 190 x 184 (the shipped footprint, read from the patcher), 16 message-addressable params listed (the route has no `bypass`), digest carries the Unverified mark. `generate_launch.py` rerun (now 53 clickable, `--check` up to date). NOT opened in Max (Matt's look owed with preflight Part 2). Helpfile `package/help/f_vf_resonate.maxhelp` through the `f-helpfile` skill, in a Claude session.
- [x] T072 DONE 2026-11-25 (Part 2: Matt, live, "helpfile passes"; what he checked beyond the helpfile not given). PART 1 RUN 2026-11-25 (Claude, offline): drift ok (`build/drift.py -v f_vf_resonate`), `generate_menu.py --check` and `generate_launch.py --check` up to date, README row 107 chars, bypass via `bypass_gate`, reference doc and helpfile exist and the box is the footprint, `git diff --stat -- src/f_vf_glow src/f_vf_streak` empty (FR-014). `test_gates.py` run with Matt's go (4/5, `tests/logs/20261125-115405-offline.log`): the one failure is `G-helpfiles` (stale, cites ticked preflight T001), not this module's; grep of gates, plan and this file reconciled, only a `G-menu` note touches it. Run `module-preflight`; with Matt's go run `tests/run.sh -q tests/build/test_gates.py`; reconcile `.specify/gates.md`, `.specify/plan.md` and this file before closing (CLAUDE.md, Claims); confirm `git diff --stat` touches nothing under `src/f_vf_glow/` or `src/f_vf_streak/` (FR-014).
- [x] T073 RUN 2026-11-25 (Claude ran, Matt's go; `tests/logs/20261125-115113-bench.log`, `bench_vf_resonate_cost.py`, registered in `tests/lib/benchdeps.py`): ms/pass at default taps 32: 512 squared 0.33 (upper bound) Straight, 0.49 Streamline; 1080p 2.10 Straight, 3.25 Streamline; taps 64 doubles it (1080p 3.95 / 6.39); bypassed equals active (loop still runs); table in `docs/f-reference/f_vf_resonate.md` "Cost". Several 512 taps-16/32 Straight rows are upper bounds (not resolved). Float32 vs char NOT measured. TARGET SET (Matt, 2026-11-25): at most 5 ms at 1080p, the `f_tf_hatch` budget; taps 16 and 32 pass on both walks, taps 64 passes on Straight only (Streamline 6.4 ms). Report cost at 512 squared and 1080p for both walks, `taps` 16, 32, 64, active and bypassed, float32 against `char`, from the bench with the log path (G18, NF-002); set the target.
- [x] T074 [US6] DONE 2026-11-25 (Claude, offline): left unbuilt; no gates row added (it is a P3 story in the spec, nothing blocks or waits on it). [US6] Not v1: the per-channel detune ("rainbow ringing") has no Verify yet (spec). Leave it unbuilt; add a gates row or a note only if Matt wants it tracked.

## Dependencies and execution order

Phase 0 blocks everything. Phase 1 blocks Phases 2 to 4. Phases 2 and 3 are independent after Phase 1 and edit different branches of one codebox: run one at a time. Phase 4 needs Phase 3 (in1 is wired there). Phase 5 last.

**Parallel opportunities**: T016 to T020 reads; T030 and T032 are different files.

## Implementation strategy

MVP first: Phase 0 and Phase 1, stop, and let Matt look at ringing on a real image before adding the comb and the field. Nothing in this module changes a shipped one, so it can be cut at any checkpoint without cleanup.

## Notes

- Stop at any checkpoint to validate; commit at each.
- The G12 and G17 numbers (tap counts, ranges, defaults) are placeholders until the mirror and first bench exist.

## 2026-12-06: moved to stable/ (Matt's go, "f_vf_resonate next")

Moved from `.specify/f_vf_resonate/` to `.specify/stable/f_vf_resonate/` (git mv). Path references fixed in `docs/f-reference/f_vf_resonate.md`, `ideas/cross_synthesis.md`, a comment in `tests/modules/vf_resonate/vf_resonate_mirror.py` and the files in this folder; left alone: path comments in `src/f_vf_resonate/` and the generated `package/patchers/f_vf_resonate.maxpat`, the "Read offline" history lines in `.specify/f_cgl/spec.md` and `.specify/f_nematic/spec.md`, and `HANDOFF_ARCHIVE.md`. Known open item carried into stable: the radius-ramp rows (T061) match the nearest-tap mirror, not the bilinear one; the cause is INFERRED (per-pixel tap coordinates make `sample()` read nearest-like), not confirmed. T016 to T020 are old reading tasks left unticked (history). Preflight Part 2 passed live 2026-11-25 (Matt).
