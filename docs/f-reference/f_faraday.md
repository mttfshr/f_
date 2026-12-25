# f_faraday

**Type:** Generator (optional picture inlet; height and a slope vecfield out). **Temporal: has memory.**
**Status:** Built and benched; looked at live and the defaults kept (Matt, 2026-12-24; `.specify/stable/f_faraday/tasks.md`, T014, T015).

_Written 2026-12-24 (Claude) from `src/f_faraday/`, `.specify/stable/f_faraday/` and `tests/modules/faraday/`. Inlets and outlets
count from 0._

---

## What it does

Shake a liquid and standing waves appear on it: stripes, squares, or dots in a hexagonal layout (Faraday waves). Here you play
the shaking. **Pitch** sets how fine the waves are, **Loudness** how strongly they stand; below a loudness of 0.2 the surface is
flat. Change the pitch and the old pattern tears and gives way to the new one.

It takes notes and levels as messages. It does not listen to audio.

Use it as a picture that follows a melody, as a surface for `f_caustic` or `f_vf_warp` (outlet 1), or as waves that stand only
where a picture is bright (inlet 1).

Overlap: `f_chladni` also takes a note, but shows a fixed figure with no history. `f_wave_field` has ripples that die away; these
stand for as long as they are driven.

## Inlets and outlets

| Port | What it is |
|---|---|
| inlet 0 | control messages |
| inlet 1 | picture (optional): brightness .3 to .7 becomes 0 to the full Loudness at that spot. Darker parts are damped hard and stay calm |
| outlet 0 | height, gray: .5 is flat, `.5 + .4 height`, clipped to 0 to 1 |
| outlet 1 | the slope as an `f_vecfield`, uphill. `tanh` on its length; its strength does not depend on pitch; x is a fraction of the frame width |

Both outlets are the render size.

## Parameters

| Name | Type | Range | Default | Description |
|---|---|---|---|---|
| `pitch` (message `hz`) | float | 82–880 | 165 | Pitch in Hz. Waves across the long side: 7 at 110 Hz, growing as pitch to the 2/3 (about 9 at 165, 28 at 880) |
| `loud` (message `amp`) | float | 0–1 | 0.6 | How hard the sheet is shaken. A rise jolts it, so quick notes show |
| `square` | float | 0–1 | 1 | 0 gives stripes, 1 squares |
| `skew` | float | 0–1 | 0 | Favors peaks over hollows, which gives dots in a hexagonal layout (turn Square down) |
| `sway` | float | 0–1 | 0.1 | How far the waves rise and fall in place. 1 turns the surface over. It scales the outlets only |
| `speed` | float | 0–4 | 0.5 | Sways per second |
| `note` | message | 0–127 | — | MIDI note: moves the Pitch dial. 0 is silence until a new pitch arrives |
| `reset` | button / message | — | — | Restart: clears the sheet and jolts it from flat. Also fires on load |
| `bypass` | toggle | 0/1 | 0 | Outlet 0 black, outlet 1 neutral. The solver keeps running underneath |

Set by the module, never by hand: `reset_gate`, `rise`, `salt`, `dt`, `turn`, `src_pic`, `width`, `height`, `bypass_gate`.

## Signal flow

```
hold -> pass -> spec -> iy -> ix -> real -> fx -> fy -> hold      (the last cord is the feedback)
                              ix -> enc (render size) -> outlets
```

The solver is a periodic 256 × 256 float32 grid, one step per rendered frame. The state is kept as a spectrum, so a step needs one
inverse and one forward transform.

| Stage | Job |
|---|---|
| `hold`, `pass` | One frame of delay; clears the state on Restart and drops bad values |
| `spec` | The exact linear step for each wave number, the jolt, and the slopes |
| `iy` `ix`, `fx` `fy` | Inverse and forward transforms, one axis each |
| `real` | The nonlinear terms, the picture's local loudness, a faint noise floor |
| `enc` | Enlarges with a periodic cubic, applies Sway, writes both outlets |

## Algorithm

A Swift-Hohenberg-type equation, with wave numbers `K` measured against the pitch's own:

- **Linear:** growth `R (level − 4 (K² − 1)²)`, with `R` = 12 per second and `level = (loud − .2) / .8`. Only waves near the
  pitch's own size grow.
- **Nonlinear:** `1.2 skew u² − (1 − g) u³` plus the divergence of `g |slope|² slope`, with `g = .95 square`. The slope term makes
  crossed waves tolerate each other, which gives squares. `u²` and the squared slope are capped (4 and 3) to stay bounded.
- **Time** is measured in seconds, a frame counting as at most 1/30 s. At under 30 frames a second it runs slow.

## Notes

- **How fast it plays** (offline, 30 and 60 fps agree): a pattern shows in .25 s, a new pitch takes at most 1.5 s, silence goes flat
  in at most 1.2 s.
- **Neat patterns take time and low notes.** Squares and hexagons were clean on four starts of four after 20 s at a low pitch. Above
  about 200 Hz the pattern stands but mixes types. While notes move it is a disordered checkerboard.
- **Repeating a note** jolts the surface only if the loudness rises, or a `note 0` came between.
- **Fine detail in a picture** is lost: waves cannot follow anything smaller than themselves.
- **The surface wraps:** what leaves one side returns on the other.
- **Cost at 1080p** (Claude, in Max, 2026-12-24, `tests/logs/20261224-160646-bench.log`): one copy adds 1.9 ms a frame and two add
  5.5; two copies hold 60 frames a second. The stages timed one by one sum to at most 3.8 ms
  (`tests/logs/20261224-153925-bench.log`).

## Verification

- `tests/modules/faraday/test_faraday.py`: NumPy mirror, 12 tests (the five-minute one needs `BENCH_SLOW=1`).
- `tests/modules/faraday/bench_faraday.py`: each stage and one whole step on the GPU against the mirror, 600 frames, cost.
- `tests/modules/faraday/bench_faraday_module.py`: the built patcher: load, Restart, messages, Sway, picture, two copies, cost.
- `tests/contracts/bench_modules.py`: outlets and bypass.

## Source files

`src/f_faraday/definition.py`, `src/f_faraday/codebox_*.gen` (the transforms from `gen_dft.py`), `package/patchers/f_faraday.maxpat`,
`.specify/stable/f_faraday/{spec,plan,tasks}.md`, `ideas/faraday_waves.md`.

## Provenance

- **Used:**
  - Swift-Hohenberg equation, https://en.wikipedia.org/wiki/Swift%E2%80%93Hohenberg_equation, and Capillary wave,
    https://en.wikipedia.org/wiki/Capillary_wave (CC BY-SA 4.0): the formulas; pattern size follows pitch to the 2/3.
  - John Bechhoefer and Brad Johnson, "A Simple Model for Faraday Waves" (Am. J. Phys., 1996), https://arxiv.org/abs/patt-sol/9605002, read in part: waves answer at half the
    drive's rate.
  - Wenbin Zhang and Jorge Viñals, "Square Patterns and Quasi-patterns in Weakly Damped Faraday Waves" (Phys. Rev. E 53, 1996), https://arxiv.org/abs/patt-sol/9603005: the
    idea that squares win for short waves on a thin liquid. Their model is different.
  - A squared term giving hexagons (Skew): a search summary of Laurette Tuckerman's lecture notes; the page was not opened.
  - David Hoskins, "Hash without Sine" (MIT): code, for the noise.
- **License and notices:** `package/licenses/hash-without-sine-MIT.txt`. Nothing else needs one.
- **Ours:** the codeboxes, the constants, the slope term's reading as squares, the picture as local loudness, the jolt, Sway.
- **How known:** recorded at the time (`.specify/stable/f_faraday/spec.md`, Sources). The papers and pages were read by a subagent.

## Sources

- As listed under Provenance.
