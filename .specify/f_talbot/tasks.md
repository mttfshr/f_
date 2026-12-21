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

- [ ] T001 [US1] `tests/modules/talbot/talbot_mirror.py`: float64 reference, `field(x, z, grating, duty, soften, orders)` returning `u` and `du/dx` by the symmetric sum (`c_0 + 2 sum c_n T_n cos(2 pi n x) exp(-2 pi i n^2 z)`), with the three coefficient sets of spec FR-004; check it against the plain two-sided sum.
- [ ] T002 Fix the conventions the plan leaves to the mirror (plan D-4) and record each with a number here and in `plan.md`: phase origin (a slit centered on the frame's middle column); Image view coordinates (Cycles along the normal, Angle about the frame center, aspect); Gain's two roles; Phase hue and Amplitude encodings; the flow form `(j, |u|^2) / (|u|^2 + |j| + e)` with `e`, and Image's `tanh` scale; default dial values (spec Q4 and Q5).
- [ ] T003 [US1] Float32 stage-decomposed mirror (`render_f32`): `z = fract(z)`, per-term wrapped phase, the Orders cap function (spec FR-007), Carpet and Image coordinates. Measure the float32 error against float64 at Orders 16, 64 and 128 and `z` of 0.3, 3.3, 200.3; decide the Orders range ceiling or a split of `z` (plan D-3). Reproduce the offline check's 3.1e-5 at 64 orders.
- [ ] T004 [P] [US2] `tests/modules/talbot/test_talbot.py`: self-image (`z` 1 equals `z` 0), half shift (`z` 1/2 equals the shifted `z` 0), Image sweep loops (frame at `Center` 1 equals frame at 0), Carpet top, middle and bottom rows (spec story 1), Cycles tile whole across the width.
- [ ] T005 [P] [US3] Same file: slit mean brightness equals the open fraction; hard Slit peak 1.187 +/- 0.01 whatever Orders; Soften above 0 peak at most 1.001; Phase step uniform apart from edge samples; Cosine ignores Duty and Soften.
- [ ] T006 [P] [US4] Same file: the Orders cap (`min` of the three terms, never below 1; at 1080 rows and Span 1 about 23; at Span 0.05 about 104); capped sum within 1e-2 of a high-order sum after area filtering at Span 0.05.
- [ ] T007 [P] [US5] [US6] Same file: Look encodings (Intensity, Phase hue, Amplitude); flux continuity on a fine grid (`dI/dz + dj/dx` residual under 1e-2 of the derivative scale, 8 orders); the flow is finite everywhere, `|v| <= 1` before Gain, no NaN at zero brightness; neutral vector where brightness is 0; outlet 2 is intensity whatever the Look.
      _Record at each task: the numbers, `tests/logs/` path, who ran it._
**Checkpoint**: mirror and tests pass; conventions recorded. Commit.

## Phase 1: codebox on the GPU (blocking)

**Verify**: test: `tests/modules/talbot/bench_talbot.py` (Max, Matt's go) -> compiles, matches the mirror, cost stated

- [ ] T008 Read `bench-test-authoring` and `jit-gen-codebox` (SKILL.md, `references/numerics-and-limits.md`, `patterns.md`). A scratch codebox with a loop bounded by a computed variable (plan D-1): does it compile and run? If not, the cap becomes a Param. Needs Matt's go to bench; fold into T011's session, not a run of its own.
- [ ] T009 [US1] `src/f_talbot/codebox_talbot.gen`: the complete stateless pass (three gratings, Carpet and Image, three looks, flow, the cap, `bypass_gate`, `center_clk`), against the mirror's float32 stages. Compile hazards per the skill (no unary minus before a product, no variables named `e`, `phi`, `pi` or `cell`, accumulators declared before the loop). Not compiled until T011.
- [ ] T010 `tests/modules/talbot/bench_talbot.py` and its registration in `tests/lib/benchdeps.py`: parity with the mirror over every dial and both views at two render sizes (640 x 360 and a non-square one), the three outlets, `bypass_gate`, and `measure` at 1080p with default settings.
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
