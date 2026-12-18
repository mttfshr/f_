# Plan: f_rivalry

_Created 2026-12-17 (Claude, offline). Spec: `spec.md` (D1 to D3). Nothing built._

## Summary

A generator with memory, two texture inlets and two outlets. A pix loop holds a small state grid and a
last stage draws it at the render size. Model: `f_ca` (clock, hash, reset count, ping-pong state, draw
stage resized to the output). The update is continuous instead of a rule table.

## Stages

```
hold -> step -> hold (feedback)        step + picA + picB -> view (out0 picture, out1 dominance)
```

`hold` and `step` are float32, `cells` across (default 256, at most the render width). `picA` and `picB`
are the inlets, or the built-in gratings made in `view` and `step` from the same formula when unpatched.
Up to 4 steps per frame (Q7) means up to 4 passes of `step` in a row; whether that is a loop of
stages or a loop inside one codebox is a T003 decision (cost bench settles it).

## State (Q1)

| Channel | Holds |
|---|---|
| R | dominance A, 0..1 |
| G | dominance B, 0..1 |
| B | adaptation A |
| A | adaptation B |

The clock count and the last reset count live in the same place `f_ca` keeps them (a second small
texture or the codebox's own history); to be fixed in T003 by what `f_ca` does, since packing them into
A here would cost the adaptation channel.

## Update (Q4, from model memory; the mirror decides before anything is written in Max)

Per point, per step, with drive `I` = input luma times a gain (Q8), `N` = neighbor mean of the same
population, `f` a sigmoid:

```
dA = (-A + f( I_A - rivalry*B - adapt*hA + coupling*(N_A - A) + balance + noise )) * rate_step
dhA = (-hA + A) * rate_step / tau_h        (and B likewise)
```

`tau_h` is several times slower than activity. Constants are chosen in the mirror by the three
behaviors in story 2, not copied from a source.

## Controls

| Control | Range | Default | Note |
|---|---|---|---|
| `rivalry` | 0-1 | middle (set at the mirror) | inhibition; the regime dial |
| `adapt` | 0-1 | | tiring strength |
| `coupling` | 0-1 | | neighbor spread |
| `noise` | 0-1 | small, never 0 | |
| `rate` | 0-60 | | steps per second, 0 holds |
| `balance` | -1 to 1 | 0 | bias to A or B |
| `soft` | 0-1 | | patch edge softness (Q3) |
| `cells` | 16-512 | 256 | change restarts |
| `reset` | button, message | | |

## Built-in pictures (Q2)

Two orthogonal gratings, different colors, slow drift; colors, spatial frequency and drift speed fixed
at the bench, not here. A patched inlet replaces its own picture only.

## Phases

0. Mirror and codeboxes. 1. Module, single steps, nothing patched. 2. Two inlets and brightness as
strength. 3. Dominance outlet. 4. Reference doc, helpfile, contract bench. Phase checkpoints are in
`tasks.md`.

## Risks

- Waves versus speckle at the default Coupling and Rate (mirror first).
- Cost at 4 steps per frame (bench; inferred under 2 ms, not measured).
- Packing the clock and reset counters without losing a state channel (T003).
