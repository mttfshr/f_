---
theme: audio
status: concept
checked: 2026-12-21
summary: Read a moving line of a running solver as an audio waveform, so f_ks, f_cgl or f_wave_field can be heard as well as seen. Concept.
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

## What already overlaps

- `vector_tex2audio` and Vsynth's "Vsynth to Audio" lesson already turn textures into audio. The new part is the choice of path, the crossfade and the solver.
- `f_wavetable` is the mirror case: a texture read as a wavetable to make a picture.
- `f_cgl.md` question 8 raises an audio tie-in through control signals, called entirely speculative there.

## Gates touched

None directly. `P-chladni-audio` covers the opposite direction. The existing audio modules are still unheard (`territory_map.md` question 12).

## Open questions

- Is it musical, or only noisy? A scratch patch would answer this.
- Does it belong in f_, or is it a recipe with `vector_tex2audio`?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `jit.peek~`, `jit.gl.asyncread`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
