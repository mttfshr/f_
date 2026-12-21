# Plan: f_talbot

Spec: `spec.md` (recommendations Q1 to Q8 accepted by Matt 2026-12-20, D4). Idea note and the offline check: `ideas/moire_gratings.md`, thread 2. Created 2026-12-20 (Claude, offline). Pattern: `f_quasi` (`docs/f-reference/f_quasi.md`, `src/f_quasi/`, `tests/modules/quasi/`): a stateless generator, one pix, three outlets (look, bounded vecfield, scalar), a patcher-side clock, `render_dim` for the aspect.

## Approach

1. **Mirror first** (`tests/modules/talbot/talbot_mirror.py`), from the offline check: the closed-form order sum in double precision, then a float32 stage-decomposed version that is the one the codebox must match. Fixes the open conventions (below) before any GenExpr is written. Tests are the check's findings turned into assertions (self-image, half shift, energy, Gibbs peak, taper, phase grating, flux continuity, float32 error, the Orders cap).
2. **One codebox** (`src/f_talbot/codebox_talbot.gen`): the whole module in one stateless pass, written complete (all three gratings, both views, all looks, the flow) so the bench runs once, not per feature. The sum is a loop over `n = 1 .. ncap` using the symmetry of a centered aperture (`u = c_0 + 2 sum c_n T_n cos(2 pi n x) exp(-2 pi i n^2 z)`), so half the terms of the plain sum; `du/dx` is the same loop with `sin`.
3. **Module** from `src/f_talbot/definition.py` via `build/build_patcher.py`: archetype `dual` as `f_quasi` (the first inlet only drives the render), `render_dim` for width and height, one clock accumulator (Center), bypass by `bypass_gate`. Panel by the `vsynth-bpatcher` rules (menus, dials, number boxes).
4. **Bench** (Matt's go, Max foreground, announced, no `--changed`): one codebox bench after step 2 (parity with the mirror, two render sizes, cost at 1080p with upper bounds), one module contract bench after step 3. Then Matt's looks, then close-out (reference doc, helpfile, README and demo rows, launcher, ref pages, menu under Patterns, credits, preflight).

## Project structure

```
src/f_talbot/
  definition.py            archetype dual, three outlets, clock, panel
  codebox_talbot.gen       the one stateless pass
tests/modules/talbot/
  talbot_mirror.py         float64 reference + float32 stage-decomposed mirror
  test_talbot.py           tier 1 (the offline check as tests)
  bench_talbot.py          tier 2 codebox bench, registered in tests/lib/benchdeps.py
package/patchers/f_talbot.maxpat      (built, not edited by hand)
package/help/f_talbot.maxhelp
docs/f-reference/f_talbot.md          plus two rows in module-inventory.md
```

## Constitution check

- Constraint 1 (Vsynth signal flow), 3 (one concern): one generator, outlets as `f_quasi`. judged
- Constraint 2 (codebox before patcher): the codebox is benched before the patcher is built (Phase 1 before Phase 2). mechanical: task order
- Constraint 4 (spec first): `spec.md`, accepted. mechanical: file
- Constraint 5 (tasks.md anchor): `tasks.md` is the record. judged
- Constraint 6 (numbers before eyes): Phase 0 and Phase 1 are numbers; Matt's looks come last. judged
- Constraint 7 (cost): 2 ms typical, whole chain, 1080p, default settings. Not measured; the sum is bounded by the Orders cap. ⚠ If the bench measures over, the module goes into `P-cost-over` and the default Orders or Soften is reconsidered.

## Decisions

### D-1. The Orders cap lives in the codebox
**Context**: the cap `N = floor(min(Orders, d_px / 2, sqrt(H / (2 Span))))` (spec FR-007) depends on the render size, which the codebox already knows (`width`, `height`).
**Decision**: the codebox computes it and loops to it; the mirror has the same function. The panel's cap display is a small control-rate `expr` copy that cannot change the picture.
**Alternatives**: the patcher computes it and sends `ncap` as a Param (one source for the display too, but the patcher needs the render size and the formula duplicated in a patch, untestable offline). Rejected for the second reason.
**Consequence**: the display can drift from the picture without anyone noticing; Matt's look checks that they agree (T016). A Param-bounded loop compiles and runs (`jit-gen-codebox`, numerics: "a Param-bounded loop compiles and runs"); a bound that is a computed variable is not recorded as tested, so T008 tests it first and falls back to a Param if it fails.

### D-2. No `break`
Early exit is unverified in this GenExpr path (`ideas/f_apollonian.md`); the loop bound is the cap, so none is needed.

### D-3. Float32 phase, one rule
`z = fract(z)` before use (spec FR-005) and each term's phase `t = n x - n^2 z` wrapped with `fract` before the `2 pi` multiply, as in the offline check. The check was at 64 orders; at 128, `n^2 z` reaches 16384 where float32 steps are 2e-3 turns. T003 measured it (2026-12-20): 128 stays, no split; the `fract` reductions are near-neutral and the patcher wrapping Center and the clock into [0, 1) is what keeps `z` small (`tasks.md` T003).

### D-4. Settled in the mirror, not here
Conventions the spec leaves open and Phase 0 fixes (each recorded in tasks.md with a number):
- the phase origin (a slit centered on the frame's middle column);
- Gain's two roles (brightness scale, vector scale) and how Look encodes against it;
- Phase hue and Amplitude encodings;
- the flow's exact form and constants (Q2: bounded; `e` about 1e-3);
- Image view coordinates (Cycles along the normal, Angle about the frame center, aspect).

### D-5. Clock
One accumulator for Center as `f_quasi`'s zoom clock: `center_rate` (distance per frame, wrapped to [0, 1)) adds to the Center dial in the codebox (`center_clk`). Rate 0 freezes exactly.

## Verification strategy

| Story | Verify (spec) | Mechanism | Runs |
|---|---|---|---|
| 1 Carpet | mirror + Matt looks | `test_talbot.py` (rows at 0, 1/2, 1; tiling); Matt | Phase 0; T015 |
| 2 Image, loop | mirror (z=1 equals z=0; z=1/2 shifted) | `test_talbot.py`; bench parity | Phase 0, Phase 1 |
| 3 Gratings | mirror (peaks 1.187 and 1.001; mean = open fraction) | `test_talbot.py` | Phase 0 |
| 4 Zoom, cap | manual zoom on 1/4 and 1/6; mirror cap | `test_talbot.py`; Matt | Phase 0; T016 |
| 5 Looks | mirror encodings; Matt looks | `test_talbot.py`; Matt | Phase 0; T015 |
| 6 Flow | mirror (continuity); Matt patches into `f_caustic` / `f_vf_warp` | `test_talbot.py`; Matt | Phase 0; T016 |
| 7 Bypass | module contract bench | `tests/contracts/bench_modules.py` | Phase 2 |
| NF-001 cost | bench `measure` at 1080p | `bench_talbot.py` | Phase 1, Phase 2 |

Bench runs need Matt's go with Max open and in front (`tests/bench/bench.maxpat`); they steal focus, so they are announced and batched: one after the codebox, one after the module.

## Dependency blocks

1. **Mirror and conventions** (Phase 0). Needs nothing. Builds the reference. Checkpoint: `tests/run.sh -q tests/modules/talbot/test_talbot.py`.
2. **Codebox on the GPU** (Phase 1). Needs block 1. Checkpoint: codebox bench passes, cost stated.
3. **Module** (Phase 2). Needs block 2. Checkpoint: patcher builds and reproduces, offline contract test, contract bench 2/2.
4. **Looks** (Phase 3, Matt). Needs block 3. Checkpoint: Matt's looks per story.
5. **Close-out** (Phase 4). Needs block 4.

## Risks

- **Cost**: the loop length is the cap (up to 64 to 128). Unmeasured; the codebox bench decides. Fallback: lower the default Orders, or the flow as a separate cheaper path.
- **Computed loop bound** may not compile (D-1); fallback in D-1.
- **Float32 at high orders** (D-3).
- **Capture limit**: three looks, two views, three gratings and the flow in one codebox may reach the transformer's "too many captures" ceiling (`docs/f-reference/f_halftone.md` Notes). Mitigation: branch-free shared setup, the loop does the arithmetic; if it overflows, split the look and the flow into two codeboxes fed by the same mirror constants (Phase 1 outcome, not a rewrite of the spec).
- **Aliasing as an effect**: below the cap the carpet is clean; the cap's formulas are derived, not run in Max (inferred). Matt's zoom look (T016) is the test.
