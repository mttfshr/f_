---
theme: simulation
status: built
checked: 2026-12-22
summary: Standing-wave patterns (squares, hexagons, quasi-crystals) from a surface driven at audio rate; a bridge between f_chladni and the audio side. One of Matt's three first picks in the survey. Offline 2026-12-22: pitch and loudness can play stripes, squares and hexagons quickly; close to f_swift. Matt: outstanding. Built as f_faraday, looks pass (Matt, 2026-12-24).
axes: emergent, matter, field
needs: P-pattern-gen
---

# Faraday waves

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Waves and interference) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: A vibrating surface forms squares, hexagons and sometimes quasi-crystalline standing patterns, driven at audio rate. Ties `f_chladni` to the audio side. (Overlap: `f_chladni` is a fixed modal figure; `f_wave_field` is linear and force-driven.)

Fit with the GPU-pix chain was not assessed in the survey.

## Offline test (2026-12-22)

_Sonnet subagent, offline Python, 2026-12-22; all but the five-minute bounds test rerun by Claude with the same results. `ideas/faraday_spike.py`; clip with a driving tone `scratch/experiments/look/faraday_played.mp4` (88 s, labeled, local). **Matt, 2026-12-22, on this clip and the two others sent with it: "these are all outstanding".** Limits written before the first run. Nothing in Max._

Shaking at audio rate is too fast for 60 frames a second, so the model follows only the slow growth of the standing wave. Pitch sets the wavelength, loudness how far above the threshold it is. The equation is close to Swift-Hohenberg (`f_swift.md`), from model memory, not checked.

| | Limit | Result |
|---|---|---|
| A pattern appears from flat | 1.5 s | 0.2 s |
| A new pitch takes over | 2 s | 0.07 to 0.48 s; fully formed within 1.4 s |
| Silence flattens it | 2 s | 0.8 to 1.3 s |
| Same pattern type from 4 starts, at both 8 and 20 s | all | **miss** |
| Bounded for 5 minutes at 32 dial corners | yes | yes (subagent's run) |

- **Playable** by the frost limits: a minor third or an octave of pitch, loudness in any direction, and the Square and Skew dials both ways. Not a quarter tone, and not the second tone.
- **Pattern types take time:** at 165 Hz and loudness .35, squares (Square 1) and hexagons (Skew .5) agree on all four starts at 20 s, but not at 8 s. At 330 Hz they stay mixed. While notes move, it is a disordered checkerboard.
- **Quasi-crystal:** 2 starts of 4, needs loudness near .22 and tens of seconds. Not for playing.
- A picture can set the loudness from place to place, so waves stand only where it is bright.
- Changed after the first run, limits untouched: faster growth, a small jolt on each attack, a slower decay, a cap on the hexagon term.
- **Open:** its own module, or `f_swift` played by pitch and loudness? The subagent and Claude leaned to the second; Matt decided on its own module, `f_faraday` (2026-12-22, D2).
- Not tested: real audio or pitch tracking, GPU cost, any number for the picture input.

## Offline test: one step, frame shapes, picture (2026-12-23)

_Claude, `ideas/faraday_spike.py` (`table spec5 moves inscope shapes picture`, with FA_SUB=1); limits written first; numbers in `.specify/stable/f_faraday/tasks.md`. Nothing in Max._

- **One step a frame is enough,** at 60 and 30 fps, which halves the expected cost. It needed a cap on the slope term.
- **Frame shapes:** waves are the same size across and down at 16:9 and 9:16.
- **Neat types only at low pitch:** up to about 200 Hz. Higher notes stand but mix types.
- **A picture places the waves,** 7 times stronger in bright parts than dark, once dark parts were damped harder.
- **Sources read:** see `spec.md`. The hexagon dial is a choice, not physics, for a single tone.

## What already overlaps

The survey's jit.fx check (2026-11-27, offline) found nothing in jit.fx for this kind of phenomenon. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `f_wave_field.md`, `f_cymascope.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism. Checked in part 2026-12-23; the papers are listed in `.specify/stable/f_faraday/spec.md`.
