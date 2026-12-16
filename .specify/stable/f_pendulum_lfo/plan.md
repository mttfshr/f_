# Implementation Plan: f_pendulum_lfo

_Date: 2026-12-15. Spec: `.specify/stable/f_pendulum_lfo/spec.md` (D1 to D5 by Matt; open questions taken as defaults). Idea note: `ideas/pendulum_lfo.md`._
_Written offline by Claude. Nothing here was run in Max or Node. Items marked (inferred) are worked out from reading._

## Summary

A CPU engine (a Max `js` object) plus a thin hand-built patcher, the `f_lfo` architecture (its ADR-1 to ADR-3 and ADR-5, `.specify/stable/f_lfo/plan.md`). No pix codebox: there is no picture to process, so there is no tier-2 GPU bench for math. The shape of the work is `f_lfo`'s, with the pendulum's state and integrator in place of its waveforms.

```
tick (r draw, gated by enable) -> dt (clamped 250 ms) -> acc += dt * speed
  -> n = floor(acc), at most 64: n RK4 steps of DT = 0.02 on (th1, th2, w1, w2)
  -> sources: A = f(th1), B = f(th2)   f = 0.5 + 0.5 sin(th) or (th / 2 pi mod 1)   (`map`)
              C = 0.5 + 0.5 tanh(w1 / 4), D = same for w2
  -> window (offset + depth * (v - 0.5), clamped) -> bipolar (2v - 1)
  -> outlet 0 (js): list of the four values (angle 1, angle 2, speed 1, speed 2) -> module outlet 2; outlet 4 (js): float of `source` -> gray texture -> module outlet 1;  outlet 1 (js): list a r g b for the matrix;  outlet 2: display
patcher: `t b l f`: float -> outlet 1 (data);  list -> setcell 0 0 val <A> <R> <G> <B> -> jit.matrix 4 float32 1 1
         -> jit.gl.texture vsynth @type float32 @filter nearest -> outlet 0 (texture)
```

Outlets of the module (Matt, 2026-12-15): 0 color texture (the four values in RGBA), 1 gray texture (the `source` menu's value, as `f_lfo`'s texture), 2 a list of the four values. The js object has five outlets (added 2026-12-15, T015): 0 the list, 4 the `source` float, 1 list `src3 src0 src1 src2` for the matrix, 2 display, 3 panel echoes (`theta1`, `theta2`, `energy`; ADR-6).

## Technical context

- **Files (proposed):**
  - `package/javascript/f_pendulum_lfo.js`: the engine.
  - `package/javascript/f_pendulum_lfo_display.js`: the jsui.
  - `src/f_pendulum_lfo/build_pendulum_lfo_patcher.py`: the hand-built patcher, as `f_lfo`'s builder; it writes `package/patchers/f_pendulum_lfo.maxpat`.
  - `tests/modules/f_pendulum_lfo/{pendulum_lfo_check.js, test_pendulum_lfo_engine.py, gen_golden.py, golden.json, bench_pendulum_lfo_module.py}`.
- **Units:** g = l = m = 1; angles in radians inside, degrees in the controls. Same as the field's mirror (`tests/modules/pendulum_field/pf_mirror.py`), so one trace can be checked against the other.
- **Precision:** Max `js` numbers are doubles (inferred from the JavaScript language, not checked in Max), so there is no float32 rounding to chase; the field's float32 / float64 divergence (T008) does not apply. `sin`, `cos` and `tanh` come from the platform's math library in Max and in Node; they may differ in the last bit, so trace comparisons use a tolerance over a bounded step count.
- **Control-signal conventions** (`signal-model.md`): the value is sent twice, texture outlet first, float second; the engine is message-rate `js` driven by `r draw`, no DSP; `@type float32`.

## Constitution check

Per the pattern of `f_lfo`'s plan (not re-read in full): `definition.py` is the source of truth for built modules, and `f_lfo` took the builder fallback (hand-built, a `tests/build/drift_baseline.json` entry, approved by Matt for `f_lfo`, 2026-11-23). **This module needs the same route and therefore the same kind of entry; Matt's approval for `f_lfo` named that fallback only, so it is asked again (A1 below).** Cost target (Constraint 7): a typical module at or under 2 ms; the engine is a few hundred flops per tick (inferred), the cost is not expected to matter and is not measured until Matt asks. Bypass: `f_lfo`'s `enable` / `bypass` pair, not a pix `bypass_gate` (there is no pix).

## Architecture decisions

### ADR-1: reuse the field's equations and integrator, port to JS

The accelerations are the mass-matrix form in `f_pendulum_field`'s plan ("Equations of motion"): with delta = th1 - th2, `det = 2 - cos^2 delta`, `a1 = (r1 - cos(delta) r2) / det`, `a2 = (2 r2 - cos(delta) r1) / det`, with r1 = -w2^2 sin(delta) - 2 sin th1, r2 = w1^2 sin(delta) - sin th2 (no coupling forces). RK4 at `DT` = 0.02, the value the field's T007 picked. **Rationale:** the equations were already checked there (textbook closed form, finite difference, normal modes, RK4 order). The port is checked against golden values from `pf_mirror.py` in float64, so the equations are not re-derived or re-argued here. **Consequence:** `pf_mirror.py` is read as the oracle and must be read before the golden script is written (T003).

### ADR-2: fixed step with an accumulator; time measured

As `f_lfo`'s ADR-3 and the field's D3: `dt` from the clock, clamped to 250 ms; `acc += dt * speed`; `n = floor(acc)` integer steps, at most 64, remainder kept. The trajectory is a function of the step count, not the frame rate. A stall beyond 250 ms loses time and changes the count; stated in the spec (NF-002). `speed` changes keep the remainder.

### ADR-3: unwrapped angles inside, wrapped for output

The state keeps the continuous angle (it can exceed 2 pi after tumbles; the equations only use sin and cos). Output is computed from the unwrapped angle: `sin` needs no wrapping; the wrapped map takes `th / 2 pi` minus its floor. The wrapped map jumps at the boundary by design (spec D2). To keep long runs in range, the state is reduced by a multiple of 2 pi for both angles together when either exceeds 1000 rad (a shared shift changes no sin or cos, inferred; the golden test includes a run across the reduction). Speeds are clamped to +-60, as the field's mirror does.

### ADR-4: the texture's four channels

RGBA = (angle 1, angle 2, speed 1, speed 2) after the window, as the spec says. Because a Jitter matrix is ARGB (the `f_lfo` finding, `f_lfo.md`), the cell is written with plane 0 (alpha) = source 3 (speed 2), plane 1 (red) = source 0, plane 2 (green) = source 1, plane 3 (blue) = source 2, i.e. `setcell 0 0 val <src3> <src0> <src1> <src2>`. The checked-in `f_lfo` wrote `1. v v v` for RGB equal and alpha 1; **alpha here carries data**, as the field's `encs` outlet does (speeds in B A). A consumer that treats alpha as opacity will be wrong; stated in the helpfile (inferred risk, not tried).

### ADR-5: the display holds no math

The engine sends `state <th1> <th2> <A> <B> <C> <D>` each tick (post-window values for the trace; raw angles for the arms) and `active 0|1`, `range lo hi` (0 1 or -1 1), `refresh`. The jsui keeps a short history ring of the four values from those messages (a buffer of what it was sent, not math) and draws: P1 the four lines over the last N seconds with a marker, P2 the pendulum (two arms from the origin, the lower bob trailing a short path). The arm drawing needs `sin` and `cos` of the angles; that is drawing geometry, not the engine's math, and is stated here so it is not read as a violation of "holds no math". History length is the display's own (seconds at the tick rate; the span is set when it is looked at).

### ADR-6: the `energy` control

`energy` (0 to 1) sets both start angles to `acos(1 - 2 energy)` and restarts; `theta1` or `theta2` set the angles directly and restart. The engine tracks which was set last only to report the others: after a `theta` message it recomputes `energy = (3 - 2 cos th1 - cos th2) / 6` and sends it back to the panel (so a dial that was dragged does not disagree with the angles). **Revised 2026-12-15 (T020):** the first version avoided a loop by echoing through a silent `set`, but then the controls' pattrs kept stale values, so a recalled preset could overwrite the angles with an old energy. Now the echoes go into the controls non-silently, and the engine ignores a `theta1`, `theta2` or `energy` message that repeats the current value (energy within 1e-6), which ends the loop. The mapping is derived from V = -2 cos th1 - cos th2 and checked in Phase 0 (T004).

### ADR-7: build route and bench

Hand-built patcher through a builder script, `f_lfo`'s fallback (ADR-7 of its plan), because `build_patcher.py`'s archetypes all keep a pix and a texture inlet. `tests/build/drift_baseline.json` gets an entry (A1). `f_pendulum_lfo` goes into `NOT_APPLICABLE` in `tests/contracts/test_module_contracts.py` as `f_lfo` is (the pix-based contract harness cannot drive it); the module bench is the live check.

## Verification strategy

| Story | Verify | Mechanism | Runs |
|---|---|---|---|
| 1 float, 3 restart, 4 window | spec Verify lines | Node check with a Max-js shim and a fake clock (the `f_lfo` pattern: `pendulum_lfo_check.js`) | offline, free |
| Equations, integrator | agree with `pf_mirror.py` | `golden.json` from `gen_golden.py` (float64 `pf_mirror` rk4, several starts, 1, 10, 500, 5000 steps); the Node check compares within a tolerance set from a float64 run | offline, free; the golden script needs numpy (`uv run --no-project --with numpy python3`), the Node check does not |
| Energy mapping, tumble threshold, drift | spec Success Criteria | a one-shot script over 4096 starts, float64 (reuses the field's energy functions); numbers recorded in `tasks.md` | offline, Matt's go (slow run) |
| 2 texture | float = chosen channel, negative in bipolar | `bench_pendulum_lfo_module.py`, as `bench_lfo_module.py` | needs Max foreground, Matt's go, once per major step |
| 5 display | the messages' content | Node check (engine side); pixels are Matt's look | offline, then live |
| 6 twin by instances | divergence times | Node check with two engines | offline, free |

Contract bench: not applicable (ADR-7). Cost: not measured (spec NF-001, inferred).

## Phases

- **Phase 0, verification (blocking):** read the oracle, write the golden script and the Node check's shell, measure the energy mapping and tumble threshold, fix the defaults for `theta1`, `theta2` and `energy`.
- **Phase 1, engine** (stories 1, 3, 4, 6): the JS engine against the Node check.
- **Phase 2, patcher shell** (stories 1, 2): builder script, matrix to texture, controls, pattr, drift entry, module bench.
- **Phase 3, display** (story 5): jsui, trace then arms.
- **Phase 4, registration and docs:** menu (Routing / Mod), README row and launcher, demo stub row, reference doc, helpfile (twin recipe), preflight, reconcile.
- **Phase 5, twin** (story 7, deferred): after Matt looks at v1.

## Asks

- **A1** The drift-baseline entry for a hand-built module (ADR-7), as Matt approved for `f_lfo` in advance. Not assumed to extend.
- **A2** The menu entry sits under Routing / Mod (D4); `G-menu` gets a note when it is added.

## Sources

- `.specify/stable/f_pendulum_field/plan.md` and `tests/modules/pendulum_field/pf_mirror.py`: the equations, RK4, `DT` 0.02, the speed encoding, the speed clamp. Our own, 2026-12-15.
- `.specify/stable/f_lfo/plan.md` (ADR-1, 2, 3, 5, 7), `docs/f-reference/f_lfo.md`, `src/f_lfo/build_lfo_patcher.py`, `tests/modules/f_lfo/`: the engine / display / builder / Node-check pattern.
- `~/.claude/skills/vsynth-bpatcher/references/signal-model.md`: control signals as textures, message-rate `js`, no DSP.
- Model memory, not checked: that Max's `js` numbers are IEEE doubles; that a shared 2 pi multiple shift of both angles leaves the dynamics unchanged (true of the equations, which use only sin and cos and the difference th1 - th2; the Node check includes the case).
