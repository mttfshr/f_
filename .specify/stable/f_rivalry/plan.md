# Plan: f_rivalry

_Created 2026-12-17 (Claude, offline). Spec: `spec.md` (D1 to D3). Built through Phase 4 (see `tasks.md`); text review and whole-chain cost open._

## Summary

A generator with memory, two texture inlets and two outlets. A pix loop holds a small state grid and a
last stage draws it at the render size. Model: `f_ca` (clock, hash, reset count, ping-pong state, draw
stage resized to the output). The update is continuous instead of a rule table.

## Stages

```
hold -> seed -> step0 -> step1 -> step2 -> step3 -> hold (feedback)   step3 + picA + picB -> view (out0 picture, out1 dominance)
seed out1 (tag) -> htag -> seed in3 (htag is a pass stage, 0-based outlets)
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

The reset count is not in this texture (all four channels are used). The seed stage (its own codebox, `codebox_seed.gen`; the bench carries at most 4 inputs) has a second output, a tag
texture at the grid size holding the last reset count applied plus 2, fed back through its own hold and read
at in3; the seed stage reseeds when it is behind the count. The clock is the patcher's: it sends `n_steps`,
`tick_base` and each stage its `stage_k` (T003).

## Update (Q4, from model memory; the mirror decides before anything is written in Max)

Per point, per step, with drive `I` = input luma times a gain (Q8), `N` = neighbor mean of the same
population, `f` a sigmoid:

```
dA = (-A + f( I_A - rivalry*B - adapt*hA + coupling*(N_A - A) + balance + noise )) * rate_step
dhA = (-hA + A) * rate_step / tau_h        (and B likewise)
```

`tau_h` is 20 times slower than activity. Constants were chosen in the mirror (tasks T002) by the three
behaviors in story 2, not copied from a source: step 0.1, sigmoid slope 8 at 0.5, input drive
`1 + 0.25 * (luma - 1)` (a full linear luma stopped all alternation at 0.7 against 1.0, so Q8's linear
scaling carries a sensitivity of 0.25). Dial scales: rivalry x 6, adapt x 2, coupling x 0.9, noise x 1
plus a floor of 0.02, balance x 0.1.

## Controls

| Control | Range | Default | Note |
|---|---|---|---|
| `rivalry` | 0-1 | 0.33 | inhibition; the regime dial |
| `adapt` | 0-1 | 0.5 | tiring strength |
| `coupling` | 0-1 | 0.33 | neighbor spread |
| `noise` | 0-1 | 0.2, floor 0.02 under it | |
| `rate` | 0-60 | 60 | steps per second, 0 holds |
| `balance` | -1 to 1 | 0 | bias to A or B |
| `soft` | 0-1 | 0.3 | patch edge softness (Q3) |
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
