# Plan: f_firefly

Spec: `spec.md` (D1 to D6, Matt 2026-12-22). Created 2026-12-22 (Claude, offline). The decisions below are Claude's and have not been reviewed. *Probe* marks what is inferred until run in Max.

## Summary

A control module built the way `f_lfo` and `f_pendulum_lfo` are: a script engine, a small display script and a patcher written by
a builder script. No picture is processed, so there is no codebox and no GPU bench of its own math.

## Chain, per frame

```
r draw -> gate (closed by bypass) -> tick -> f_firefly.js (js)
  advance eight clocks -> firings, same-frame pulls, pushes within the guard's budget
  -> count (outlet 9) -> bangs (outlets 1 to 8) -> matrix 8 x 1 float32 -> jit.gl.texture vsynth -> outlet 0
  -> f_firefly_display.js (jsui): the ring of eight dots
```

## Decisions

**P-1. Same engine shape as `f_lfo`.** One `js` file, measured time with a stall counted as at most 250 ms. `js` and not `v8`: eight clocks are very little work, and the two sister modules use it.

**P-2. The rule is `rung()`** from `.specify/stable/f_firefly/spike/nudge_guard.py`, with its near pull, far push, guard budget of 2 periods and nudge. The Python stays as the reference; the script must give the same firings from the same start (success criterion 1). Added 2026-12-23: `rungdt()` in the same file has split steps and the unlock rule (T003), but not the nudge; the port needs both.

**P-3. Long frames are split.** The mirror ran at 60 ticks a second. A longer frame is cut into steps of at most 1/60 s, so a 30 fps patch keeps the same rhythm. A clock still sends at most one bang per frame (FR-005); a second firing in the same frame is counted once.

**P-4. Order.** The script sends count, bangs from outlet 1 to 8, then the texture, each from its own script outlet, so FR-003 does not depend on where boxes sit in the patcher.

**P-5. The texture.** `setcell` writes into an 8 x 1 matrix. A Jitter matrix is alpha first, which caught `f_lfo` out; the bench checks the channels.

**P-6. Speeds are fixed by clock** (FR-009): the mirror's spread, from a table and not a random call.

**P-7. Display.** Eight dots in a ring, each filling and flashing. It redraws at most once per frame, and only when something changed.

## Constitution check

- Codebox-first: does not apply; there is no picture. Same standing as `f_lfo`.
- `definition.py` as source: the builder script is the source, and the module goes on the drift list as out of scope, as `f_lfo` did. Agreed by Matt 2026-12-23 (T006).
- Cost: no GPU work beyond one 8 x 1 texture.

## Files

```
src/f_firefly/build_firefly_patcher.py
package/javascript/f_firefly.js, f_firefly_display.js
tests/modules/f_firefly/: firefly_check.js, firefly_mirror.py, test_firefly_engine.py, bench_firefly_module.py
package/patchers/f_firefly.maxpat (built)   package/help/f_firefly.maxhelp   docs/f-reference/f_firefly.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Offline gaps | source read, three untested cases | numbers recorded |
| 1 Engine | the script and its tests | same firings as the mirror |
| 2 Module | patcher, display, panel | contract bench; Matt plays it |
| 3 Close-out | docs, helpfile, menu, README | preflight report |

## Risks

- Rate 4 leaves 15 frames per cycle, and groups may blur into locking. Phase 0 checked it: Rate 4 passes (T002).
- Ten outlets on a small panel: the names must be readable in the patcher's hints.
- A trigger is as late as the frame. If Matt finds that loose for drums, an audio-rate version is a different module.

## Sources

- `spec.md`; `.specify/stable/f_firefly/spike/nudge_guard.py`; `src/f_lfo/build_lfo_patcher.py`, `package/javascript/f_lfo.js`, `.specify/stable/f_pendulum_lfo/plan.md` (each in part), read 2026-12-22. Took: rule, numbers, module shape.
