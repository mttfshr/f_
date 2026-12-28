---
theme: audio
status: research
checked: 2026-12-22
summary: Read a moving line of a running solver as an audio waveform, so f_ks, f_cgl or f_wave_field can be heard as well as seen. Concept. Offline 2026-12-22: a circle through f_ks or f_cgl gives a clear, shifting pitched tone, not noise. Matt: outstanding. Spec drafted: .specify/stable/f_stylus/.
axes: derived, signal-generate, field
---

# Solver as sound

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

A row or a circle of a solver's field is already a wave. Loop it at audio rate and the pattern becomes a timbre: a calm field sounds steady, and turbulence roughens it. Picture and sound share one cause, so neither follows the other.

## How it might work (inferred)

- Read back a small strip of the field, not the frame, and loop it with `jit.peek~` or a buffer.
- A circular path closes on itself, so it loops without a click. A row does not, except on a field that wraps.
- The strip changes only once per video frame, so successive strips need a crossfade to avoid a 60 Hz buzz.

## Offline test (2026-12-22)

_Sonnet subagent, offline Python, 2026-12-22; main numbers rerun by Claude with the same results. `ideas/solver_sound_spike.py`; clip with sound `scratch/experiments/look/solver_sound.mp4` (92 s, labeled, local). **Matt, 2026-12-22, on this clip and the two others sent with it: "these are all outstanding".** Limits written before the first run. Nothing in Max._

A circle through the field, read once per frame, is looped at a chosen pitch and crossfaded to the next frame's loop. Held note 98 Hz.

| | `f_ks` | `f_cgl` | `f_wave_field` (struck) | `f_wc` |
|---|---|---|---|---|
| Power on the note's harmonics (limit 90%) | 100% | 100% | 98% | 99.9% |
| 60 Hz buzz under the note, crossfaded (limit 40 dB) | 54 dB | 68 dB | **38 dB** | 49 dB |
| Tone change over 1 s (limit .05) | .18 | .20 | .22 | .16 |
| Center of the tone, in harmonics | 5 | 9 | 4 | 35 |
| A solver dial against the tone's own wandering (limit 2 times) | **0.7** | **0.8** | not comparable | **1.9** |

- Bold misses. `f_ks` also comes out too close to `f_wave_field` (.059) and just too close to `f_cgl` (.099); limit .10.
- **Crossfading is needed:** hard switching raises the buzz around the harmonics by 22 to 36 dB.
- **Best on numbers:** `f_ks` and `f_cgl`, steady in level with a moving tone. `f_wc` is so fine that it is likely to buzz (inferred), and its loudness swings with its pulse.
- **Playing controls that need no solver change:** pitch, and the circle's size and place.
- Not tested: Max's real readback, CPU cost, `f_wc` at full size.

## What already overlaps

- `vector_tex2audio` and Vsynth's "Vsynth to Audio" lesson already turn textures into audio. The new part is the choice of path, the crossfade and the solver.
- `f_wavetable` is the mirror case: a texture read as a wavetable to make a picture.
- `f_cgl.md` question 8 raises an audio tie-in through control signals, called entirely speculative there.

## Gates touched

None directly. `P-chladni-audio` covers the opposite direction. The existing audio modules are still unheard (`territory_map.md` question 12).

## Open questions

- Is it musical, or only noisy? A scratch patch would answer this.
- Does it belong in f_, or is it a recipe with `vector_tex2audio`? (It takes an X/Y signal, so the basic version should be a recipe; see the spec.)

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `jit.peek~`, `jit.gl.asyncread`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
