# Tasks: f_talbot

Spec: `spec.md`. Plan: `plan.md`. Created 2026-12-20 (Claude, offline). Commit at each checkpoint. Bench runs need Matt's go and Max open in front with `tests/bench/bench.maxpat`; announce, no `--changed`, batch (one after the codebox, one after the module). Tests run with `tests/run.sh -q`; no re-runs after doc-only edits. Each record line says who observed what: offline by Claude, or live by Matt, with the date.

## Expected source layout

```
src/f_talbot/definition.py, codebox_talbot.gen
tests/modules/talbot/talbot_mirror.py, test_talbot.py, bench_talbot.py   (bench registered in tests/lib/benchdeps.py)
package/patchers/f_talbot.maxpat (built)   package/help/f_talbot.maxhelp
docs/f-reference/f_talbot.md   (+ rows in docs/f-reference/module-inventory.md)
```

## Phase 0: mirror and conventions (blocking; offline, no Max)

**Verify**: test: `tests/run.sh -q tests/modules/talbot/test_talbot.py` -> all pass

- [x] T001 [US1] `tests/modules/talbot/talbot_mirror.py`: float64 reference, `field(x, z, grating, duty, soften, orders)` returning `u` and `du/dx` by the symmetric sum (`c_0 + 2 sum c_n T_n cos(2 pi n x) exp(-2 pi i n^2 z)`), with the three coefficient sets of spec FR-004; check it against the plain two-sided sum.
      _Claude, offline, 2026-12-20: `tests/modules/talbot/talbot_mirror.py` (float64 `field_ref`, the plain two-sided sum, an independent code path; float32 symmetric `core_f32`). The symmetric float32 sum matches the plain float64 sum to 7.0e-5 (u, and du/dx relative; worst case hard Slit, 60 orders, three gratings, z 0, 0.137, 0.5). The coefficients equal the aperture's own Fourier series, taken by DFT of the sampled aperture, to 3.4e-7 (Slit and Phase step, duty 0.25 and 0.5, orders 0 to 12); Cosine exact. Tests in `test_talbot.py`, 16/16 (`tests/logs/20261220-163042-offline.log`)._
- [x] T002 Fix the conventions the plan leaves to the mirror (plan D-4) and record each with a number here and in `plan.md`: phase origin (a slit centered on the frame's middle column); Image view coordinates (Cycles along the normal, Angle about the frame center, aspect); Gain's two roles; Phase hue and Amplitude encodings; the flow form `(j, |u|^2) / (|u|^2 + |j| + e)` with `e`, and Image's `tanh` scale; default dial values (spec Q4 and Q5).
      _Claude, offline, 2026-12-20, recorded in the mirror's docstring: phase origin = slit centered on the frame's middle column; Carpet x = cycles (nx - 0.5), z = fract(center + clock + (ny - 0.5) span), rows run down; Image x = cycles ((nx - 0.5) W cos a + (ny - 0.5) H sin a) / W; Gain scales brightness and the vector; Intensity gray = clamp(I gain), Amplitude gray = clamp(|u| gain), Phase hue = HSV(fract(arg u / 2 pi), 1, clamp(I gain)); outlet 2 = clamp(I gain); flow Carpet (j A, I) / (I + |j A| + 1e-3) with A = (W / cycles) / (H / span), Image tanh(j / 2) along the normal, encoded v gain 0.5 + 0.5. **J0 = 2** from the distribution of |j| (Image, center 0.137, 8 cycles, 20 degrees: median 0.89, 95th percentile 2.08, max 2.63; Carpet: median 0.45, p95 1.65, max 2.79), so tanh(j / 2) uses most of the range; Carpet |v| at most 0.9993. Defaults as spec Q4: Slit, duty 0.5, Soften 20, Orders 64, Cycles 8, Carpet, Center 0.5, Span 1, Gain 1, Intensity._
- [x] T003 [US1] Float32 stage-decomposed mirror (`render_f32`): `z = fract(z)`, per-term wrapped phase, the Orders cap function (spec FR-007), Carpet and Image coordinates. Measure the float32 error against float64 at Orders 16, 64 and 128 and `z` of 0.3, 3.3, 200.3; decide the Orders range ceiling or a split of `z` (plan D-3). Reproduce the offline check's 3.1e-5 at 64 orders.
      _Claude, offline, 2026-12-20: float32 brightness error against float64, Soften 20: at most 2.5e-5 for Orders 16, 64, 128 and z 0.3, 1.3, 2.9 (the 64-order figure matches the idea note's check, 3.1e-5); hard edges (Soften 0), 128 orders: 1.0e-3. **Decision: the Orders ceiling stays 128 and z is not split** (n^2 z reaching 16384 costs nothing visible at Soften 20). **Finding, corrects the spec and plan:** the `fract` reductions of z and x are near-neutral, because the per-term `fract(n^2 z)` and `fract(n x)` already carry the accuracy and the rest is the float32 rounding of the coordinate itself: at z 200.3 the error is 5.7e-4 with the z reduction and 1.4e-3 without (2.4x); at x +/- 2000, 8.9e-4 with and 1.3e-3 without. Neither can be caught as a mutation in the module's range. What keeps z small is the patcher wrapping Center and the clock into [0, 1) (z under about 3.5). Spec FR-005 reworded the same day; the idea note's line "use fract(zeta)" stands as belt and braces. The earlier scratch check's 3.1e-5 at z 200.3 had reduced the value in float64 before converting._
- [x] T004 [P] [US2] `tests/modules/talbot/test_talbot.py`: self-image (`z` 1 equals `z` 0), half shift (`z` 1/2 equals the shifted `z` 0), Image sweep loops (frame at `Center` 1 equals frame at 0), Carpet top, middle and bottom rows (spec story 1), Cycles tile whole across the width.
      _Claude, offline, 2026-12-20: self-image z 1 = z 0 to 1.2e-12 and half shift to 6.4e-13 (Slit 0.5 and 0.25, Phase step 0.4, Cosine; float64, 200 orders); Image sweep: Center 1 and 1.25 give the frames of 0 and 0.25 exactly (0.0), half shift to 7.2e-7; Carpet 256 x 256, Span 1: cap 11, top, middle (shifted half a period) and bottom rows differ from the grating by a mean 2.9e-2 (the top row is z about 0.002, not 0, and with 11 orders the sharpness limit is the cap), the picture repeats every W / Cycles = 32 px exactly (0.0)._
- [x] T005 [P] [US3] Same file: slit mean brightness equals the open fraction; hard Slit peak 1.187 +/- 0.01 whatever Orders; Soften above 0 peak at most 1.001; Phase step uniform apart from edge samples; Cosine ignores Duty and Soften.
      _Claude, offline, 2026-12-20: mean brightness at z 0.137 within 1.0e-4 of the open fraction (1000 orders, a 0.25 and 0.5); hard Slit peak at z 0 is 1.187 within 5.7e-3 at 8 orders and 1.0e-5 at 128 (more orders do not lower it); Soften 10, 20, 40 at 128 orders peak at most 1.001; Phase step uniform to 1.7e-5 away from the edges (Soften 10, 128 orders) and its structure over z 0.1 to 0.9 has a standard deviation above 0.5; Cosine unchanged by Duty and Soften; Duty 0 and 1 clamp to 0.05 and 0.95._
- [x] T006 [P] [US4] Same file: the Orders cap (`min` of the three terms, never below 1; at 1080 rows and Span 1 about 23; at Span 0.05 about 104); capped sum within 1e-2 of a high-order sum after area filtering at Span 0.05.
      _Claude, offline, 2026-12-20: cap = 23 (1080p, 16 cycles, Span 1), 103 (4 cycles, Span 0.05, Orders 128), 60 (16 cycles, Span 0.05), 12 (Orders 12), 1 (period under 2 px), 64 (Image, no vertical term); the cap_no_span mutation changes 23 to 60. Capped sum (192 x 108, 4 cycles, Span 0.05, cap 24) against a 128-order sum at 4x resolution, 4 x 4 box-averaged: mean abs difference 5.2e-3 (spec success criterion 3's 1e-2 holds as a mean; the largest single-pixel difference is 0.037, a fringe pixel)._
- [x] T007 [P] [US5] [US6] Same file: Look encodings (Intensity, Phase hue, Amplitude); flux continuity on a fine grid (`dI/dz + dj/dx` residual under 1e-2 of the derivative scale, 8 orders); the flow is finite everywhere, `|v| <= 1` before Gain, no NaN at zero brightness; neutral vector where brightness is 0; outlet 2 is intensity whatever the Look.
      _Claude, offline, 2026-12-20: Intensity, Amplitude and Phase hue encodings exact against their definitions (0.0), hue 0, 1/3, 2/3 are red, green, blue; outlet 2 equal across the three looks; flux continuity residual 1.2e-4 of the derivative scale (8 orders, fine grid), the mirror's j agrees with the plain float64 j to 1.1e-6; flow finite with B 0.5 and A 1 in five settings (both views, three gratings, hard edges at 128 orders), largest |v| 0.9993, neutral (|v| under 1e-2) in the dark region at z 0; mutations no_double, no_taper_cosine and cap_no_span are caught; bypass outputs defined. Findings in the first runs (three tolerances set from the observed numbers, one test bug in the Cosine Fourier check, and the near-neutral reductions above) are in this file's T001 to T003 records._
**Checkpoint**: mirror and tests pass (16/16, `tests/logs/20261220-163042-offline.log`); conventions recorded. Commit.

## Phase 1: codebox on the GPU (blocking)

**Verify**: test: `tests/modules/talbot/bench_talbot.py` (Max, Matt's go) -> compiles, matches the mirror, cost stated

- [ ] T008 (reading done 2026-12-20; the compile test is T011's) Read `bench-test-authoring` and `jit-gen-codebox` (SKILL.md, `references/numerics-and-limits.md`, `patterns.md`). A scratch codebox with a loop bounded by a computed variable (plan D-1): does it compile and run? If not, the cap becomes a Param. Needs Matt's go to bench; fold into T011's session, not a run of its own.
- [x] T009 [US1] `src/f_talbot/codebox_talbot.gen`: the complete stateless pass (three gratings, Carpet and Image, three looks, flow, the cap, `bypass_gate`, `center_clk`), against the mirror's float32 stages. Compile hazards per the skill (no unary minus before a product, no variables named `e`, `phi`, `pi` or `cell`, accumulators declared before the loop). Not compiled until T011.
      _Claude, offline, 2026-12-20: written, **not compiled** (the codebox has not met Max). About 70 statements, one loop `for (i = 1; i <= nuse; ...)` whose bound is a computed variable (the cap), one small function (`hue_ch`), three outlets, `bypass_gate`, `center_clk`, `src_mode` declared and unread. Names checked against the skill's hazard list (no `e`, `phi`, `cell`, `active`, no operator or pix-attribute names as Params: `look_mode`, `view_mode`, `center_z`, `z_span`; no unary minus before a product; no inlet or outlet tokens in comments). **A literal NumPy port of the codebox's own formulation** (flags, `mix`, `fract`, the loop; scratchpad, not kept) agrees with the mirror on all 13 bench cases: look and brightness exactly (0.0), flow within 2.7e-7. That checks the transcription and the algebra, not GPU semantics (`switch`-free, comparisons as 0 / 1 flags, `tanh`, `atan2` with the 1e-7 bias, the computed loop bound, `+=` in the loop are all unverified until T011). The mirror's hue now carries the same `atan2` bias._
- [x] T010 `tests/modules/talbot/bench_talbot.py` and its registration in `tests/lib/benchdeps.py`: parity with the mirror over every dial and both views at two render sizes (640 x 360 and a non-square one), the three outlets, `bypass_gate`, and `measure` at 1080p with default settings.
      _Claude, offline, 2026-12-20: `bench_talbot.py` written (ORDER 68) and registered in `tests/lib/benchdeps.py` (`test_benchdeps.py` 23/23, `tests/logs/20261220-163604-offline.log`); **not run**. 13 parity cases against the mirror (both views, three gratings, three looks, hard edges at 128 orders, zoom on 1/6, small and non-integer Orders and Cycles, the clock phase), the Orders bound test (Orders 64 equals Orders 8 when the cap is 8; Cosine uses one order), Cosine ignoring Duty and Soften, bypass, Gain 0, Center wrap and clock addition, half-length shift and tiling on the GPU, the first input never read, and cost at 1080p in four rows (the defaults are checked against 2 ms; the zoomed carpet at cap 103, Image at cap 128 and the Phase hue look are noted). Tolerances were set before any run (look 5e-4, hard edges 3e-3, flow mean 2e-3 and max 5e-2, Phase hue mean 5e-4) and are to be calibrated by the first run. **Deviation from the task text:** parity runs at one render size, 256 x 144 (16:9, non-square), not two; the module contract bench (T014) covers the module's own 640 render. The bench is the only file that has never met Max._
- [ ] T011 Run the codebox bench (Matt's go, Max foreground, announced). Record: compile result, parity (max error per outlet), cost with upper bounds against Constraint 7 (2 ms). If the capture limit overflows, split look and flow (plan Risks) and re-bench. If over cost, log in `P-cost-over` and reconsider default Orders or Soften.
**Checkpoint**: codebox bench passes, cost stated. Commit.

## Phase 2: module

**Verify**: test: patcher builds and reproduces; `tests/contracts/bench_modules.py` -> f_talbot 2/2 (Matt's go)

- [ ] T012 [US7] `src/f_talbot/definition.py`: archetype `dual`, `render_dim` width and height, `center_rate` clock accumulator (`center_clk`, no pix cord, as `f_quasi`'s zoom clock), three outlets (look; vecfield; scalar), `bypass_gate` (outlet 0 black, outlet 1 neutral, outlet 2 black). Panel by the `vsynth-bpatcher` rules: menus Grating, View, Look; dials Duty, Soften, Center, Span, Angle, Gain, `center_rate`; number boxes Cycles, Orders and the read-only cap display. Controls that do nothing in the current mode say so (spec FR-009).
- [ ] T013 Build `package/patchers/f_talbot.maxpat` with `build/build_patcher.py`; drift reproduces; offline contract test passes (`tests/run.sh -q`, the contract file for new modules).
- [ ] T014 Run the module contract bench (Matt's go, announced). Record 2/2 and the cost at the module level.
**Checkpoint**: module builds, contracts pass. Commit.

## Phase 3: Matt's looks (live; Matt only)

**Verify**: manual: Matt looks per story below

- [ ] T015 [US1] [US2] [US3] [US5] Load it bare (carpet shows, not black); Image view and the Center sweep loops; the three gratings; the three looks; the Soften default reads clean.
- [ ] T016 [US4] [US6] Zoom on 1/4 and 1/6 with a small Span without aliasing (the cap holds); the flow outlet patched into `f_caustic` or `f_vf_warp`; the panel's cap display agrees with the picture.
- [ ] T017 Any change Matt asks for after the looks goes in as numbered sub-tasks here (T015a, T016a), as `f_fn`'s did, each with the date and his words.
**Checkpoint**: looks recorded.

## Phase 4: close-out

**Verify**: command: `build/py.sh build/preflight.py f_talbot` -> counts of ok, RED, exempt, owed

- [ ] T018 Reference doc `docs/f-reference/f_talbot.md` (what it draws, controls, outlets, the cap, the float32 rule, comparison with `propagate.md` and `f_quasi`, provenance) and two rows in `docs/f-reference/module-inventory.md`. Add the doc's line to `docs/INDEX.md`.
- [ ] T019 Helpfile `package/help/f_talbot.maxhelp` (read the `f-helpfile` skill first; the helpfile is written in a session, never by a script); panel visuals explain controls (glyphs under dials).
- [ ] T020 README Patches row (110 characters at most, then `build/py.sh build/generate_launch.py`), the `demo_talbot` stub row in the Demos table, `package/credits.md`, `docs/provenance.md` levels row if one is kept for new modules.
- [ ] T021 Menu entry under Patterns beside `f_quasi` in `src/f_modules/menu.py`; run `build/py.sh build/generate_menu.py`; run `build/py.sh build/generate_refpages.py`; `tests/run.sh -q` on the launch, refpage and menu tests.
- [ ] T022 Preflight (`module-preflight` skill): cite the `build/py.sh build/preflight.py f_talbot` counts and the `owed` lines; module contract bench result from T014.
- [ ] T023 Reconcile `.specify/gates.md` (`P-pattern-gen` row, `P-cost-over` if over), `.specify/plan.md` Active item 3, and this file; `tests/run.sh -q tests/build/test_gates.py` with Matt's go. Promote to `.specify/stable/f_talbot/` on Matt's go.
**Checkpoint**: preflight clean or its owed lines named; Matt's go to promote.

## Dependencies and parallel work

- Phase 0 blocks everything. T001 to T003 in order (T002 fixes what T003 and T009 use); T004 to T007 are parallel after T003 (one file, so sequential edits, not simultaneous writers).
- T009 needs T002 and T003; T010 needs T009; T011 needs both and Matt's go.
- Phase 2 needs Phase 1's bench result. Phase 4's doc tasks (T018, T019) can start after T015 and T016.
- Paused modules in `.specify/paused/` are not used as examples or blockers.

## Notes

- Total 23 tasks, five phases. The MVP is Phase 0 to Phase 2 with a Carpet of a Slit and the intensity outlet; the rest of the spec's stories are in the same codebox by plan decision (one bench, not several), so they land together at T009.
- Follow-ups kept out: square lattice (separable, two sums), non-paraxial form, a source check of the Talbot facts (spec Q7).
