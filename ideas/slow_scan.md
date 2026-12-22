---
theme: utilities
status: concept
checked: 2026-12-21
summary: A picture read out as an audio signal, run through a gen~ resonator or filter, and written back, so each pixel depends on the ones before it. Concept.
axes: derived, signal-filter, field
---

# Slow scan

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

A pix computes every pixel separately, so it can't use its neighbor's new result. Audio does this all the time. Read the picture line by line as a signal, process it, and write it back: edges ring, smear and feed back along the scan, and the picture arrives slowly.

## How it might work (inferred)

- `jit.peek~` reads matrix cells at signal positions and `jit.poke~` writes them (refpages); `gen~` sits between.
- **Speed limit (arithmetic):** at 48 kHz one channel covers 800 pixels per frame at 60 fps. A 160 x 120 picture takes 0.4 s. Several channels in parallel would help.
- `jit.scanslide` does a one-pole along rows or columns on a matrix with no DSP, and is the cheap first look.

## What already overlaps

- `f_vf_resonate` already gives decaying ripples along a direction, as weights over a fixed set of samples. It has no true feedback along the line and no slow arrival.
- `f_dynamics` is audio-style, but over time at each pixel.
- `vector_tex2audio` does the reading half.
- jit.fx: `slide` and `wake` work over time, not along a line.

## Gates touched

None directly. It needs DSP on, unlike the control modules (`dspless_control_modules.md`).

## Open questions

- Is the slow arrival a look, or a defect?
- Does it beat `f_vf_resonate` enough to matter?
- Which path along the picture: rows, a spiral, or one set by a texture?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `jit.peek~`, `jit.poke~`, `jit.scanslide`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
