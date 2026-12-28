# Plan: f_stylus

Spec: `spec.md` (D1 to D5, Matt 2026-12-22). Created 2026-12-22 (Claude, offline). The decisions below are Claude's and have not been reviewed. *Probe* marks what is inferred until run in Max.

## Summary

A codebox reads two circles from the picture into a strip two pixels high. The strip comes back to the CPU, a script turns it into two clean
waves, and `gen~` plays them at the note's pitch, fading from each wave to the next.

## Chain

```
per frame:  picture (inlet 0) -> ring (1024 x 2, float32) -> jit.gl.asyncread -> f_stylus.js
            f_stylus.js: remove average, limit harmonics, write the idle slot, say which slot and how long the fade is
            picture -> show (draws the circle) -> outlet 0; bypass passes the picture
per sample: gen~: phase from pitch; read old and new slot, left and right; crossfade; gain; soft ceiling -> outlets 1 and 2
```

## Decisions

**P-1. Built by a script.** The builder has texture modules and audio modules, and says outright that the two kinds of cable do not mix (`build/spec.md`, "Audio archetypes"). This module has both. A hand-written builder in the manner of `src/f_lfo/build_lfo_patcher.py` carries it, and the module goes on the drift list as out of scope, as `f_lfo` did. A new archetype is worth it only if a third such module appears; `f_orbit` and `f_attractor` are the first two. Agreed by Matt 2026-12-23 (T005). (2026-12-27: no drift entry was needed: `build/drift.py` checks a script that has `def build()` against its patcher directly.)

**P-2. Two circles, one read.** Row 0 is the left circle, row 1 the right. Luma only. The codebox uses the frame's aspect, so the circle is round, and holds the edge value outside (FR-003).

**P-3. Slots.** (2026-12-27: 16 slots; one is rewritten only two fades after it stopped being the newest.) The waves sit in a `buffer~` with several slots. The script writes a slot that is not being heard, then names it. `gen~` starts a new fade only when the last has finished. A slot is never written while it is read. *Probe:* writing a `buffer~` from a script while audio runs.

**P-4. Fade length** follows the measured gap between readbacks (FR-006), smoothed, between 8 and 100 ms. A late frame finds the fade finished and the last wave holding, so nothing stops or clicks.

**P-5. High notes.** Harmonics above the limit are cut in the script by a transform of 1024 points, twice per frame. Because a note can jump between frames, `gen~` picks among a few versions of each wave, each cut an octave lower, and never the one that would alias. That is about ten versions; the cost is measured in T004. (2026-12-27, offline: ten versions of 8192, 4096, 2048, 1024 and then 512 points; 2048 for all missed the aliasing limit on fine pictures. When a note jumps across versions the old one keeps its old pitch while it fades.)

**P-6. `gen~` reads between points.** `peek` rounds down to whole points (`gen-tilde-codebox` skill), so points are blended by hand: four of them (2026-12-27; two were not enough).

**P-7. Soft ceiling** on each channel after Level: straight up to half scale, then bending, never past 0.9.

**P-8. Audio off.** The panel reads the audio state and says so. The module never switches it on (D5).

**P-9. Readback mode.** Two PBOs mean the strip is about a frame late in the default mode (`docs/max-reference/jit_gl_asyncread_architecture.md`). Steadiness matters more than delay here, so default mode first.

## Constitution check

- Codebox-first: the picture parts are codeboxes. The waves are data, not drawing.
- Cost: two light passes; expected well under 2 ms (inferred). Script and audio cost against NF-001 (1 ms a frame).

## Files

```
src/f_stylus/build_stylus_patcher.py, codebox_{ring,show}.gen, codebox_play.gen (gen~)
package/javascript/f_stylus.js
tests/modules/stylus/: run_script.js, stylus_mirror.py, test_stylus.py, bench_stylus.py, bench_stylus_module.py
package/patchers/f_stylus.maxpat (built)   package/help/f_stylus.maxhelp   docs/f-reference/f_stylus.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Probes in Max | circle through Vsynth's own reader; uneven readback; slot writing | Matt listens once |
| 1 Offline core | script, player in Python, limits | tests pass |
| 2 Codeboxes | ring, show; `gen~` player | bench; a recording against the limits |
| 3 Module | patcher, panel | Matt plays it |
| 4 Close-out | docs, helpfile, menu, README | preflight report |

## Risks

- Uneven readback is the main one. If fades cannot hide it, the wave updates more slowly than the picture, which is a duller but safe version.
- Recording Max's audio for a test is new here. No audio module has been heard or recorded yet.
- The first sound out of a new patch can be loud: every probe starts at a low level.

## Sources

- `spec.md`; `ideas/solver_sound_spike.py` (in part); `docs/max-reference/jit_gl_asyncread_architecture.md` (in part); `build/spec.md`, "Audio archetypes"; the `gen-tilde-codebox` skill, read 2026-12-22. Took: method, limits, builder rules, `peek` behavior.
- Keeping octave-cut versions of a wave: from model memory, not checked.
