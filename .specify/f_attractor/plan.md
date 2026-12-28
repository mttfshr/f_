# Plan: f_attractor

Spec: `spec.md` (D1 to D7, Matt 2026-12-22). Created 2026-12-22 (Claude, offline). The decisions below are Claude's and have not been reviewed. *Probe* marks what is inferred until run in Max.
**D5 asks for the Bright test before the plan.** Matt asked for the plan first, so the test is Phase 0 and the parts it can change are marked *after Phase 0*.

## Summary

One `gen~` runs whichever circuit is chosen and gives left and right audio. The same samples are drawn as lines of light into a
picture that fades. Nothing else feeds the figure, so what is seen is what is heard.

## Chain

```
per sample: gen~: pitch and dial -> tables -> smooth -> 4 small steps of the circuit -> average -> 8 Hz filter -> gain -> Bright
            -> restart if it runs away -> Level, ceiling -> outlets 1 and 2
per frame:  the same two signals -> jit.catch~ -> f_attractor.js: a line from each sample to the one a third of a cycle earlier
            -> jit.gl.mesh (additive) -> jit.gl.node (float32) -> new light
            new light + last frame -> fade (feedback) -> look (cool to warm, or gray) -> outlet 0; bypass black
picture (inlet 1) -> vs_inState -> pic (128 x 72) -> jit.gl.asyncread -> script -> buffer~ -> gen~ reads it at the pen, every sample (Push)
```

**Changed by the offline tests (2026-12-27, Claude; `tasks.md` T010 to T012):** pitch is smoothed with the dial; the limiter comes before the Bright fold; the figure takes the pair before Level; a restart uses the stored settled state. The order above is the older one. P-9's push is now read every sample (Matt, 2026-12-27).

## Decisions

**P-1. Built by a script.** The builder has texture modules and audio modules, and says outright that the two kinds of cable do not mix (`build/spec.md`, "Audio archetypes"). This module has both. A hand-written builder in the manner of `src/f_lfo/build_lfo_patcher.py` carries it, and the module goes on the drift list as out of scope, as `f_lfo` did. A new archetype is worth it only if a third such module appears; `f_orbit` and `f_attractor` are the first two. Agreed by Matt 2026-12-23 (T006).

**P-2. One `gen~`, three circuits.** All three share the four-step method, so one codebox with a branch per circuit runs only the chosen one. On a switch, the output fades out over 5 ms, the new circuit starts from a settled state stored in a table over the dial, and it fades in over 10 ms (T003, 2026-12-23; the fixed start point missed). A true crossover would run two at once; tried only if the dip is audible.

**P-3. Tables.** The dial's three tables per circuit (its number, its rate, its gain) are fixed numbers from the offline run, held in `Data` and written once at load. `peek` rounds down, so entries are blended by hand. Smoothing comes after the lookup, as the mirror found necessary.

**P-4. Level jumps** (*after Phase 0*). Duffing adds up to 6.4 dB and Lorenz 9.1 dB on some moves, against a limit of 3. First try: a short dip in gain while the dial moves fast. Second: a fast limiter on the output only. Both pass (T002, 2026-12-23); proposal: the limiter, 2 ms look-ahead, ceiling 1.15 times the settled peak from a table.

**P-5. Bright** (*after Phase 0*). Candidates: a one-pole low-pass, a tilt, and a blend between the circuit's voltages. The one that keeps the figure honest wins: the figure is drawn before Bright only if the difference would show, and story 1 then needs rewording. Tested 2026-12-23 (T001): a filter has little to work on; a fold is the added candidate. **Decided 2026-12-23: the fold** (T004), `bright("fold")` in `ideas/chaos_audio_gaps.py`. Bright 0 is close to the plain sound. The figure is drawn after it, as in the clip, so story 1 stands.

**P-6. The figure.** `jit.catch~` hands over every sample since the last frame. The script picks about 800 evenly spaced ones and writes 800 lines with a faint additive color. *Probe:* cost, and additive drawing into a float32 capture. If too dear: fewer lines, each brighter; then half the size, blended up. **Settled 2026-12-23 (T008):** 1,600 lines cost .5 ms of script. The mesh needs `@smooth_shading 1`; the light must be scaled by the fade or it burns to white.

**P-7. Length and light.** A long line would add more light than a short one, since it covers more pixels. Each line's brightness is divided by its length, as in the mirror. A frame with fewer samples adds less in total, so the fade works in seconds (FR-011).

**P-8. Runaway.** If a voltage is not finite or passes 8 times its normal reach, the circuit restarts and fades in over 10 ms. The ceiling is after everything.

**P-9. Push** reads the small picture at the pen's place **every sample** (Matt, 2026-12-27: "Read every sample"; first: once a frame, which missed story 4). The script holds the picture in a `buffer~` and renews it once a frame; `gen~` reads it. Its strength is a table by circuit. *Probe:* the cost of writing the buffer each frame.

**P-10. Cost of the sound (NF-001).** The proposed number is at most 5% of one core per copy at 48 kHz. Measured 2026-12-23 (Matt live, 48 kHz): about .9% audio load a circuit, so it holds.

## Constitution check

- Codebox-first: the lines are a many-to-one write, the first exception (a mesh into a node). Fade and color are codeboxes. The circuit is audio code.
- Cost, Constraint 7: 2 ms is the target and P-6 the risk.

## Files

```
src/f_attractor/build_attractor_patcher.py, tables.py, codebox_circuit.gen (gen~), codebox_{pic,fade,hold,look}.gen
package/javascript/f_attractor.js, f_attractor_tables.json (written by tables.py)
tests/modules/attractor/: attractor_mirror.py, test_attractor.py, bench_attractor.py, bench_attractor_module.py
package/patchers/f_attractor.maxpat (built)   package/help/f_attractor.maxhelp   docs/f-reference/f_attractor.md
```

## Blocks

| Block | Builds | Checkpoint |
|---|---|---|
| 0 Offline sound tests | Bright, level jumps, switching | Matt listens to one clip |
| 1 Probe in Max | one circuit in `gen~`, the figure's cost | Matt runs one patch |
| 2 Offline core | tables, mirror, limits | tests pass |
| 3 Code | circuit, figure, colors | recording against the limits; bench |
| 4 Module | patcher, panel | Matt plays it |
| 5 Close-out | docs, credit, helpfile, menu, README | preflight report |

## Risks

- Chaos magnifies tiny differences, so Max and the mirror will part within a fraction of a second. Tests compare pitch, kind, level and figure, never samples.
- Three circuits need three sets of tuning. If one cannot meet the limits, Matt decides whether it stays.
- `jit.catch~` may drop samples under load. The gap shows in the figure only.

## Sources

- `spec.md` and its Sources (the Rizzuti paper is to be credited); `ideas/chaos_audio_spike.py` (header); `build/spec.md`, "Audio archetypes"; the `gen-tilde-codebox` skill, read 2026-12-22. Took: method, limits, builder rules.
- `docs/vsynth-reference/vocabulary.md` (search): Vsynth's `vs_audio2video` and `vs_wfg_av` already go from `jit.catch~` to a texture. `src/f_caustic/scatter_scene.py` (search): additive points into a node. Took: precedent only.
