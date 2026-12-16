# f_pendulum_lfo

**Type:** Control source (CPU `js` engine; no texture inlet; two 1x1 texture outlets and a list outlet). **Temporal: has memory** (the pendulum's state).
**Status:** Engine check passes (`tests/modules/f_pendulum_lfo/test_pendulum_lfo_engine.py`, `tests/logs/20261215-225130-offline.log`); module bench 5/5 (`tests/logs/20261215-225843-bench.log`, Claude via Max with Matt's go). Looked at live by Matt on 2026-12-15, first look: "it's amazing so far"; the colors and the restart were great, the arms were cut off at 110 x 118 (fixed the same day, offline; the arm size accepted by Matt). Not yet reported by Matt: the float's rate, the texture planes on a modulation inlet, the energy and theta echoes, preset recall, two copies diverging (`tasks.md` T026, T034). The helpfile has not been opened in Max.

_Written 2026-12-15 (Claude, offline) from `package/javascript/f_pendulum_lfo.js`, `package/javascript/f_pendulum_lfo_display.js`, `src/f_pendulum_lfo/build_pendulum_lfo_patcher.py`, `.specify/stable/f_pendulum_lfo/` and `tests/modules/f_pendulum_lfo/`. Inlets and outlets count from 0._

---

## What it does

A **control source whose value comes from a double pendulum**. Each draw tick the engine steps a double pendulum (equal masses and lengths, g = l = m = 1, so time is in units of √(l/g)) and sends four numbers derived from its state: angle 1, angle 2, speed 1 and speed 2, each scaled to 0 to 1. All four leave the list outlet together and the texture outlet in R, G, B and A. The motion is deterministic: the same start angles and the same number of steps give the same values. It is not periodic once the start has enough energy to flip an arm (measured, below), so as a modulation source it never repeats, but it can be reproduced with `restart`.

Compared with `f_lfo`'s Wobble and Drunk, which are random and seeded from the clock, this one is reproducible and gives four correlated sources instead of one (all four on outlet 1 as a list). Compared with `f_pendulum_field`, it is one pendulum, not a lattice, and it is a scalar source (a 1x1 texture and a float), where the field's state outlet is a frame-sized texture.

## Inlets and outlets

- **Inlet 0**: control messages (below). A `tick` message steps the engine; the patcher sends one on every `r draw`.
- **Outlet 0**: texture, 1x1 float32. R = angle 1, G = angle 2, B = speed 1, A = speed 2, after the window. **Alpha carries data**, so a consumer that treats alpha as opacity will read speed 2 as opacity (inferred risk, not tried in Max). The matrix cell is written alpha first (`setcell 0 0 val <speed 2> <angle 1> <angle 2> <speed 1>`, because Jitter matrices are ARGB; the `f_lfo` finding, `f_lfo.md`).
- **Outlet 1**: the gray texture, 1x1 float32, R = G = B = the value the `Source` menu chose (angle 1, angle 2, speed 1 or speed 2, after the window), alpha 1; the form of `f_lfo`'s texture outlet, safe for a consumer that reads alpha as opacity (Matt, 2026-12-15).
- **Outlet 2**: a list of the four values, `angle1 angle2 speed1 speed2`, after the window (Matt, 2026-12-15: all four as one message; use `unpack` to reach each). It was outlet 1 for a few hours before the gray texture was added in front of it.

The engine sends the list for the matrix, then the gray value (js outlet 4), then the outlet-0 list; each `t` bangs its matrix after the data, so the textures are the same tick's value.

## Controls

| Control | Range / default | Effect |
|---|---|---|
| `Speed` (dial) | 0 to 200 steps per second, default 100 | rate: one step is `DT` = 0.02 time units. 100 steps/s is two time units per second |
| `Energy` (dial) | 0 to 1, default 0.8 | the start: both arms at `acos(1 - 2 energy)`, speeds 0; restarts. 0 is hanging at rest, 1 balanced straight up. It is the share of the pendulum's potential-energy range, `(3 - 2 cos θ1 - cos θ2) / 6` |
| `Source` (menu, title bar) | Angle 1 (default), Angle 2, Speed 1, Speed 2 | which window value the gray texture on outlet 1 carries (it does not change outlet 0 or the list) |
| `Depth` (dial), `Offset` (dial) | 0 to 1, defaults 1 and 0.5 | the `f_lfo` window on all four sources: `offset + depth * (v - 0.5)`, clamped to 0 to 1 |
| `Theta 1`, `Theta 2` (number boxes) | -180 to 180 degrees, default 126.87 each | the start angles, measured from hanging straight down; set separately, and restart. Setting one changes the shown `Energy` |
| `Angle map` (menu) | Sin (default), Wrapped | the angle sources: `0.5 + 0.5 sin(θ)`, or the wrapped angle `θ / 2π` mod 1 (jumps at the boundary by design) |
| `Output` (Uni / Bi) | Uni | `2v - 1` on all four sources after the window; the trace's range follows |
| `restart` (button) | | back to the start angles, speeds 0, step count 0 |
| bypass pill | | 1 holds the module: no output, the last value stays; resuming has no jump |

**Messages** (inlet 0): `tick`, `enable 0|1`, `bypass 0|1`, `speed`, `energy`, `theta1`, `theta2` (degrees), `restart`, `source 0..3`, `map 0|1`, `depth`, `offset`, `bipolar 0|1`, `refresh`, `dump` (a test hook). A message with a missing or non-numeric argument is ignored with a console line.

**The speed sources** are `0.5 + 0.5 tanh(ω / 4)`, the same encoding as `f_pendulum_field`'s outlet 1, so the two modules agree on what a speed of 0.5, 0.75 and so on means.

## Behavior notes

- **Frame-rate independent, with limits.** Each tick measures the elapsed time (clamped to 250 ms, so a stall does not jump), adds `dt * speed` to an accumulator and runs the whole steps, at most 64 per tick (never reached at the speed maximum: 250 ms at 200 steps/s is 50). The fraction carries over. The trajectory depends on the step count, not the frame rate; a stall beyond 250 ms loses time and changes the count.
- **A repeated value is ignored.** `energy`, `theta1` and `theta2` do nothing when the value equals the current one (energy within 1e-6): the engine echoes the matching values back to the panel's controls (`energy` after a theta change, both thetas after an energy change), and the controls send them back, so ignoring a repeat ends the loop. A recalled preset therefore cannot overwrite the angles with a stale energy. A message that changes the value restarts and clears the display's trace.
- **Both arms zero at rest stays at rest.** `energy` 0 (or both thetas 0, speeds 0) is the stable equilibrium: the value is constant 0.5 on the angles, correct physics, not healed.
- **A start near the top is slow to leave.** Near 180 degrees both arms is the unstable equilibrium; a long wait, then a tumble.
- **Display.** The jsui (right 110 x 118 of the panel) draws the pendulum on top (the upper bob teal, the lower orange, a fading path behind the lower bob, the pivot at the center so a tumbling pendulum is not cut off) and the four sources below it over the last 6.4 s (128 samples, one every 50 ms): angles solid, speeds thin and dimmer. It forgets its history on any restart and dims when the module is held. The display holds no physics; the engine sends the state.
- **Two instances are a twin pair.** Two modules with `theta1` set 1e-6 degrees apart stay together for a while and then diverge (measured below). Instances that tick in the same draw stay step-locked; one loaded later starts later, which `restart` on both repairs. A built-in twin is Phase 5 of `tasks.md`, not built.
- **Not built:** a twin inside the module, a texture inlet for modulating the controls, a settable start speed, a trigger outlet.

## Signal flow

```
tick (r draw, gated by enable) -> dt (clamped 250 ms) -> acc += dt * speed -> n = floor(acc), at most 64 RK4 steps of DT = 0.02
  -> four sources (map: sin or wrapped angle; tanh speeds) -> window (offset + depth * (v - 0.5), clamped) -> bipolar
  js outlet 1: list (speed 2, angle 1, angle 2, speed 1) -> `prepend setcell 0 0 val` -> jit.matrix 4 float32 1 1
  js outlet 0: list of four -> `t b l`: list -> module outlet 2; bang -> the matrix -> jit.gl.texture -> module outlet 0
  js outlet 4: float (the `source` value) -> `t b f` -> `setcell 0 0 val 1. $1 $1 $1` -> jit.matrix -> jit.gl.texture -> module outlet 1 (gray)
  js outlet 2: state, range, active, clear -> the display jsui;   js outlet 3: theta1, theta2, energy -> `route` -> the controls
```

The equations are `f_pendulum_field`'s, without coupling: with δ = θ1 - θ2, `det = 2 - cos²δ`, `a1 = (r1 - cosδ r2) / det`, `a2 = (2 r2 - cosδ r1) / det`, `r1 = -ω2² sinδ - 2 sin θ1`, `r2 = ω1² sinδ - sin θ2`, integrated by classical RK4 at `DT` 0.02. Speeds are clamped at ±60 (never reached from a start at rest: the largest |ω| in the scan below was 4.9). Angles are kept unwrapped; a shared multiple of 2π is removed from both when either exceeds 1000 radians (it changes no sine, cosine or difference).

## Measured, and inferred

**Measured offline (Claude, float64 NumPy and Node; Matt's go for the scan; `tasks.md` T004, T006, T012, T017):**

- **Where flipping starts.** Starts at rest with both arms at `acos(1 - 2e)`, 4096 energies, 12,000 steps. The lower arm flips (|θ2| > π) within 60 s at 50 steps/s from energy 0.419, and within 60 s at 200 steps/s from 0.406; nothing below about 0.4 flipped. At 50 steps/s the median first flip is 10.3 s above energy 0.9 and 41 s at 0.4 to 0.5. The upper arm flips in 26% of all starts (lowest 0.674). (`tests/logs/20261215-tumble_scan.log`, `tests/modules/f_pendulum_lfo/tumble_scan.py`.) The 0.7 to 0.8 energy bin showed no flips by 15 s while its neighbors did; not investigated.
- **Energy drift** (`|E(t) - E(0)| / 6`): median 1.1e-6, p99 2.4e-5, max 6.8e-5 after 3,000 steps; median 7.0e-6, p99 8.4e-5, max 1.4e-4 after 12,000.
- **Against the oracle.** The engine's trace matches `pf_mirror.py`'s float64 RK4 at 1, 10, 500 and 5,000 steps for six starts (22 checkpoints compared; two past their chaos horizon skipped; a start with an initial speed not reachable by message). The tolerance is 100 times the divergence from a 1e-15 start change, floor 1e-9.
- **Chaos horizon.** At the default energy a start change of 1e-15 grows to 3e-14 by 500 steps and to order 1 before 5,000 steps (5 s and under 50 s at 100 steps/s). So a trace is reproducible to rounding for a bounded number of steps on a different math library, not forever.
- **Twin pair** (Node, two engines, energy 0.8, `theta1` 1e-6 degrees apart, 50 steps/s): the angles differ by more than 1e-3 at step 1316 to 1317 and by more than 0.1 at step 1565 to 1566 (13 s and 16 s at the default 100 steps/s).
- **Tests:** engine check 22 golden checkpoints, 8 deliberate engine bugs caught (`tasks.md` T018).

**Measured on the module (Claude, Max bench, Matt's go, `tests/logs/20261215-225843-bench.log`):** 5/5. Static start gives the expected planes (the first run, before the Source menu was retired, also checked the float for each source; the bench now compares the list outlet with the texture, not yet run); the wrapped map, the window and bipolar (negatives survive float32) read as expected; the angle moves between snapshots; bypass holds and resumes; `restart` returns to the start (0.9, 0.9, 0.5, 0.5); and after `theta1 90` the second arm stays at its start (the echo loop ends in Max).

**Observed live (Matt, 2026-12-15):** "it's amazing so far"; the colors and the restart (the trace clears) are great; the arms were cut off in the first version (the pivot sat near the top; fixed). Per-item looks are not itemized.

**Inferred, not verified:** below energy about 0.4 the motion is regular (quasi-periodic): the scan counted flips, not Lyapunov growth; the first flip at the default settings in about 6 s (halved from the 50 steps/s figure); that Max's `js` numbers are doubles; the alpha-as-opacity risk above; the cost (below).

## Cost

Not measured. A `js` engine of a few hundred floating-point operations per tick and a 1x1 matrix and texture; the jsui redraws on every tick (a trail of 80 segments and four traces of up to 128 points). Expected well under the 2 ms typical-module target (Constraint 7, inferred from `f_lfo`, not measured); the display's redraw cost is the part to look at.

## Verification

- `tests/modules/f_pendulum_lfo/test_pendulum_lfo_engine.py` (runs `pendulum_lfo_check.js` under Node with a Max-js shim and a fake clock, against `golden.json` from `gen_golden.py`, whose oracle is `tests/modules/pendulum_field/pf_mirror.py`).
- `tests/modules/f_pendulum_lfo/tumble_scan.py`: the flip-onset and energy-drift scan.
- `tests/modules/f_pendulum_lfo/bench_pendulum_lfo_module.py`: the real patcher in Max.
- No contract-bench rows: the pix-based harness does not apply (`NOT_APPLICABLE` in `tests/contracts/test_module_contracts.py`); `test_drift.py` carries it as `out_of_scope`.

## Source files

`package/javascript/f_pendulum_lfo.js`, `package/javascript/f_pendulum_lfo_display.js`, `src/f_pendulum_lfo/build_pendulum_lfo_patcher.py` (the source of `package/patchers/f_pendulum_lfo.maxpat`; a hand edit in Max is written back there), `.specify/stable/f_pendulum_lfo/{spec,plan,tasks}.md`.

## References

The module is original work on textbook mechanics; the equations are `f_pendulum_field`'s, which were derived by hand and checked (`docs/f-reference/f_pendulum_field.md`). The message set, window, `dt` clamp, ARGB cell and pattr convention follow `f_lfo` (this repository).

## Provenance

- **Used:** `f_pendulum_field`'s equations and integrator (this repository); `f_lfo`'s engine, display and builder pattern (this repository, structure only; `f_lfo` itself reproduces `vs_lfo`'s interface, credited in `f_lfo.md`, but this module's own message names beyond the shared window, `enable` and `bypass` are its own).
- **License and notices:** none needed. No hash, no outside code or constants.
- **Ours:** the engine, the accumulator, the four-source encoding, the `energy` mapping, the echo loop guard, the display.
- **Origin:** Matt, chat 2026-12-15, after a video on double-pendulum chaos (`ideas/pendulum_lfo.md`).
- **Model memory, not checked:** that a double pendulum is chaotic at high energy and regular at low; that its unstable equilibrium is both arms straight up.
- **No outside source was consulted** for the equations, constants or code, at all.
- **How known:** recorded at the time (`.specify/stable/f_pendulum_lfo/plan.md`, Sources).

## Open items

- Matt's remaining live looks: the float's rate, R versus B on a modulation inlet, the energy and theta echoes, preset recall, two copies diverging (`tasks.md` T026, T034); the helpfile look (T045).
- The cost of the display's redraw, if it shows.
- Phase 5: a twin inside the module (outlets undecided).
- Whether alpha carrying speed 2 gets in the way of a consumer in practice.

## Sources

- `ideas/pendulum_lfo.md` and Matt, chat 2026-12-15: the idea.
- `docs/f-reference/f_pendulum_field.md`, `tests/modules/pendulum_field/pf_mirror.py`: the equations, the speed encoding, the oracle.
- `docs/f-reference/f_lfo.md`, `package/javascript/f_lfo.js`: the message set, window, `dt` clamp, ARGB cell, pattr convention.
- Model memory, not checked: the double pendulum's qualitative behavior.
