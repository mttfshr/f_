# Spec: f_pendulum_lfo (a control source from a double pendulum)

_Created: 2026-12-15 (Claude, offline). **Status: draft, D1 to D5 decided by Matt 2026-12-15; outlet 1 changed to a list of all four values 2026-12-15 (Matt), and the Source menu removed with it; nothing built, run or seen in Max. Every choice below is Claude's proposal unless it says Matt decided it.** Open questions 1 to 3 taken as defaults 2026-12-15 (Matt: "take the defaults"); Phase 2 outlets are open._
_Idea note: `ideas/pendulum_lfo.md`. Sibling: `f_pendulum_field` (stable, `.specify/stable/f_pendulum_field/`), whose equations, integrator and mirror this module reuses._

A CPU control source in the shape of `f_lfo`: a `js` engine that steps a double pendulum each draw
tick and sends its state as a list of four values and as a 1x1 float32 texture. The value is deterministic (the
same start angles and the same step count give the same trace) but never settles into a cycle once
the pendulum is energetic enough to flip. Four correlated sources (two angles, two speeds) leave
together in the texture's four channels.

## Gate

None blocks it. `G-menu` applies (a family is needed; provisional pick: Routing / Mod, beside
`f_lfo` which Matt placed under Patterns, so the pick is open). `P-pattern-gen`'s tripwire is not
the one that fires here (this is a control source, not a generator); no row is edited by this draft.
Paused modules are not used as examples (`CLAUDE.md`).

## Overlap check

Read per the docs, not re-read in full: `docs/f-reference/f_lfo.md`, `docs/f-reference/module-inventory.md` ("Control signals" rows), the vsynth-bpatcher `signal-model.md`, `ideas/pendulum_lfo.md`.

- **`f_lfo`** has Wobble and Drunk, random shapes seeded from the clock: they never repeat and cannot be reproduced. It outputs one value on three equal channels. A pendulum is reproducible from its start angles and gives four different sources.
- **`f_pendulum_field`** has a state outlet (outlet 1, angles in R G, speeds in B A) that Matt has fed into a modulation inlet (T073, `f_lens`). That is a per-pixel source on a frame-sized texture, with no float outlet and no scalar. It does not replace a 1x1 control source: a scalar from it needs a readback (`jit.gl.asyncread` into `jit.3m`, one frame late, `signal-model.md` "Readback").
- **Two instances plus a difference** (the Twin run idea, `ideas/twin_run.md`): two copies of this module started a hair apart are already a twin pair, because the engine is deterministic in step count. So the twin is a recipe, not a feature (see "Twin" below).
- Chain test, from the note: **new (inferred)**. The adjustment here: the list outlet and the reproducible 1x1 source are new; the per-pixel idea is the field's.

## Decided

- **D1 (Matt, 2026-12-15)** Ship four channels first; the twin is Phase 2 (a built feature, not only a recipe; see story 7).
- **D2 (Matt, 2026-12-15)** Angle sources are `0.5 + 0.5 sin(theta)` by default (theta from hanging straight down, so 0 maps to 0.5); `map 1` selects the wrapped angle `theta / 2 pi mod 1`.
- **D3 (Matt, 2026-12-15)** An `energy` dial, beside `theta1` and `theta2` (story 3).
- **D4 (Matt, 2026-12-15)** Name `f_pendulum_lfo`, placed under Routing / Mod (provisional against the menu redesign, `G-menu`).
- **D5 (Matt, 2026-12-15)** A jsui display with a live pendulum drawing (Matt: "would be nice"). Claude's reading, to confirm: the trace of the four sources comes with it, as `f_lfo`'s display shows its curve; the drawing is the part that can slip to a later task if the jsui costs more than expected.

## User stories

### 1. Drive parameters with values that do not repeat (P1)

The player drops the module in, connects outlet 2 (a list of four values) to an `unpack` and a parameter, or a message box, and the
value moves in a smooth, irregular way. With a small start angle it swings almost regularly; with a
large one it tumbles. Outlet 2 carries all four values, `angle1 angle2 speed1 speed2`, so one `unpack` reaches each (Matt, 2026-12-15); outlet 1 is a gray texture of the value `source` picks (the menu is back for it).

**Verify:** at theta1 = 170 degrees the values are not periodic over a minute; at 10 degrees they are nearly so; outlet 2 sends four numbers each tick.

### 2. Four sources as one texture (P1)

Outlet 0 is a 1x1 float32 texture with the four sources in R, G, B, A (angle 1, angle 2, speed 1,
speed 2). A texture modulation inlet on any module reads it as `f_lfo`'s does. The speeds are
compressed to 0 to 1 by `0.5 + 0.5 tanh(omega / 4)`, the same as the field's outlet 1, so the
two modules agree.

**Verify:** the four numbers on outlet 2 equal the texture's R, G, B and A, and outlet 1's gray texture equals the one `source` picks (as the `f_lfo` bench asserts for its two outlets); a texture inlet fed R and then B follows different values.

### 3. Reproduce and restart; set the start by energy (P1)

`restart` returns the pendulum to its start angles and zeroes the step count. Two runs from the
same start with the same number of steps give the same values. Changing `theta1`, `theta2` or
`energy` to a different value restarts (a message that repeats the current value is ignored, so the panel's echoes can come back without a loop; plan ADR-6). Both speeds start at 0.

`energy` is 0 to 1: the share of the pendulum's potential-energy range (from hanging at rest, 0, to
balanced straight up, 1). Setting it puts both arms at the same angle, `theta = acos(1 - 2 energy)`
(derived from V = -2 cos theta1 - cos theta2, whose range is 6, the field's units; to be checked in
the mirror). `theta1` and `theta2` still set the angles separately; whichever was set last wins, and
the other controls then show the matching values (energy is read back as `(3 - 2 cos theta1 - cos theta2) / 6`, which is the same formula at rest). What `energy` value is the start of
chaotic tumbling is measured (Success criteria), not assumed.

**Verify:** restart then 500 ticks of fixed `dt` in the engine test gives the same trace twice; a run restarted mid-way matches the first run's start.

### 4. Set the rate and the window (P1)

`speed` is in steps per second (the field's D3 convention). `depth`, `offset` and `bipolar` are
`f_lfo`'s window, applied to all four channels: `offset + depth * (v - 0.5)`, clamped to 0 to 1;
`bipolar` gives `2v - 1` on both outlets.

**Verify:** speed doubles the rate of the same trace; depth 0 gives a constant at `offset`; bipolar spans -1 to 1.

### 5. See what it is doing (P1 for the trace, P2 for the drawing, D5)

A jsui shows the last N seconds of the four sources as lines (P1 part), with the current position
marked, and (P2 part) the two arms drawn as a small pendulum.

**Verify:** the trace matches the float; the drawing's angles match the state (an engine test of the message contents, not pixels).

### 6. Twin pair by two instances (recipe, works in v1)

Two modules with `theta1` differing by about 1e-6 and a common `restart` track each other, then
diverge. A `vs_op2` difference or two modulation inlets show it. This works with the v1 engine and
goes in the helpfile; Phase 2 (story 7) builds the same thing into one module.

**Verify:** engine test: two engines with start angles 1e-6 apart stay within 1e-3 for a first stretch and exceed 0.1 later (the times are measured, not asserted here).

### 7. Twin inside the module (P3, Phase 2, Matt's D1)

A `twin` message (a start offset in degrees, 0 is off) runs a second pendulum beside the first,
started that far apart and stepped in the same ticks, so the pair is locked by construction (no
load-order or restart caveat). Proposed outputs, not decided: a second 1x1 texture (the twin's four
sources) and a list for the difference of the four values, so the divergence is one control
value. Open for Phase 2: whether the outlets are added or a mode swaps the texture, and what the
display shows (both arms drawn, the second in a second color). Not built or specified further until v1 is looked at.

**Verify (to be written with Phase 2):** twin 0 leaves the v1 outputs bit-identical; the twin's trace equals a separate instance started at the offset.

## Requirements

### Functional Requirements

- **FR-001** Inlet 0 takes control messages and `tick` (sent on every `r draw` by the patcher, as `f_lfo`).
- **FR-002** Outlet 0: texture, 1x1 float32, RGBA = (source 0 to 3), written alpha first because Jitter matrices are ARGB (the `f_lfo` finding, `f_lfo.md`). Outlet 1: a gray 1x1 float32 texture (R = G = B = the `source` value, alpha 1; Matt, 2026-12-15, so alpha-as-opacity consumers have a safe texture). Outlet 2: a list `angle1 angle2 speed1 speed2`, the same four values (Matt, 2026-12-15; it was a float of a chosen source, then briefly outlet 1). Same order as `vs_lfo` and `f_lfo`: texture, then data. The list is sent first and the texture made from it, so the texture is at most one frame behind.
- **FR-003** State is four numbers (theta1, theta2, omega1, omega2) in double precision. The motion is the field's: g = l = m = 1, RK4 of the derived equations (`.specify/stable/f_pendulum_field/plan.md` "Equations of motion"), with no coupling.
- **FR-004** Fixed step `DT` = 0.02 (the field's T007 result), advanced by an accumulator: each tick adds `dt * speed` steps, runs the integer part, keeps the fraction. `dt` is measured from the clock and clamped to 250 ms, so a stall does not jump (the `f_lfo` rule, ADR-3). At most 64 steps per tick.
- **FR-005** The angles are unwrapped internally and wrapped only for output, so the value does not jump at an angle boundary. Speeds are clamped to a finite bound (the field clamps at 60, not mirrored there; the same bound is used here and stated).
- **FR-006** Messages: `tick`, `restart`, `enable`, `bypass`, `theta1`, `theta2`, `energy`, `speed`, `source` (0 to 3), `map` (0 sin, 1 wrapped), `depth`, `offset`, `bipolar`, `refresh`. Names follow `f_lfo` where the meaning is the same.
- **FR-007** `enable 0` (and `bypass 1`) hold the state and the last output; resuming has no jump (the first tick after enabling has `dt` 0).
- **FR-008** Every setting has a `pattr f_pendulum_lfo_<name>` so a preset recall works (the `f_lfo` convention).
- **FR-009** Ports counted from 0 in all docs and wiring (`CLAUDE.md`).

### Non-Functional Requirements

- **NF-001** Cost: the `js` engine and the 1x1 texture are well under 1 ms per frame (inferred from `f_lfo`, not measured; the Constraint 7 target is 2 ms for a typical module).
- **NF-002** Determinism: the trace depends only on the start angles, `speed` history and the step count, not on the frame rate (a frame hiccup past the 250 ms clamp does change the step count; stated, not hidden). In Max, `sin` and `cos` come from the platform math library; a Node mirror agrees to the last bit only if that library agrees, so the comparison is a tolerance over a bounded number of steps (chaos grows differences by the Lyapunov factor: float32 against float64 gave about 5e-4 after 400 steps in the field's T008; doubles on both sides should do far better, inferred, to be measured).
- **NF-003** Energy: with `DT` 0.02 and RK4 the relative energy drift over one minute at the top speed is whatever the field's T007 measured; this module reuses that number and re-checks it in float64 with a Node or NumPy run.

## Success Criteria

- The engine's trace matches the field's mirror (`tests/modules/pendulum_field/pf_mirror.py`, `rk4`, `accel`, `energy`) for 1 start, within a tolerance set from a float64 run.
- Three starts are checked for "tumbles or not": the fraction of 4096 start angles that flip within a minute is measured in the mirror and recorded; the note's claim "never repeats" is stated only for the starts that flip (inferred until measured).
- `f_lfo`'s two-outlet agreement test, ported: float equals the texture's chosen channel, including a negative value in bipolar mode.
- Contract bench 2/2 (bypass) and a module bench that reads the texture and float after 100 ticks.
- Live looks (Matt's): the trace and float feel useful on a real parameter; the four channels differ on a texture inlet.

## Edge Cases

- `speed` 0: the state holds; the output holds.
- Start angles both 0 (hanging straight down, at rest): the pendulum stays there forever; the value is a constant 0.5 on the angles. This is correct physics, stated in the helpfile; no healing (the field heals an all-zero seed, which is a different case).
- Start angles near 180 degrees both: an unstable equilibrium, a long wait then a tumble; a legitimate "slow start" setting.
- Very high `speed`: capped at 64 steps per tick; the trace slows relative to wall time rather than blowing up.
- A message with a non-number, or `source` out of range: ignored with a console line, as `f_lfo` does for unknown messages.
- Two instances loaded together tick in the same draw, so they stay step-locked (the twin recipe depends on it); one loaded later starts later (its step count differs), which `restart` on both repairs.
- Speeds large and negative or positive: the tanh mapping saturates at 0 and 1, so the texture's B and A flatten; the float source for a speed is the same mapping.

## Open questions

Taken as Claude's defaults on Matt's "take the defaults" (2026-12-15); change freely.

1. **Speed unit: steps per second** (the field's D3), default 50, range 0 to 200 (so the 64-steps-per-tick cap never binds before the 250 ms clamp does). Not a real-time scale.
2. **D5 reading:** the trace comes with the drawing; the drawing may slip to a later task if the jsui costs more than expected.
3. **`energy` mapping:** both arms at one angle, `acos(1 - 2 energy)`; the upper arm is not favored.
4. **Phase 2 twin outlets:** undecided; decided with Matt after v1 is looked at (`tasks.md` Phase 5).

## Sources

- `ideas/pendulum_lfo.md` and Matt, chat 2026-12-15: the idea, after a video on double-pendulum chaos.
- `.specify/stable/f_pendulum_field/plan.md` (equations, RK4, `DT`, the tanh speed encoding), `tests/modules/pendulum_field/pf_mirror.py` (the mirror this reuses): our own, 2026-12-15.
- `docs/f-reference/f_lfo.md`, `package/javascript/f_lfo.js` header: the message set, window, `dt` clamp, ARGB matrix order, pattr convention.
- `~/.claude/skills/vsynth-bpatcher/references/signal-model.md`: a control signal is a texture, float and texture outlets, CPU `js` driven by `r draw`.
- Model memory, not checked: the double pendulum's chaotic behavior and the unstable equilibrium at 180 degrees; the statement that a small start angle swings almost regularly. Both are to be measured in the mirror.
