# Spec: f_stylus (a circle through a moving picture, played as sound)

_Created: 2026-12-22 (Claude, on Matt's "write up the spec for all three"). **Status: all questions answered by Matt (D1 to D5). Plan and tasks written the same day (Claude's, not reviewed). Nothing built or run in Max; Matt has judged an offline clip only.**_
_Idea note: `ideas/solver_sound.md` (test and numbers)._

**The name is `f_stylus`, panel name Stylus** (Matt, 2026-12-27). "Orbit" will not ship. Until that day the module was `f_orbit`; dated records and the probe files in `.specify/max_probes/` keep the old name.

A circle is drawn through a picture. The brightness along it is one cycle of a sound wave, repeated at the pitch you choose. As
the picture moves, the tone moves with it, so what you see and what you hear have one cause.

## Seen so far (offline; `scratch/experiments/look/solver_sound.mp4`, local)

- **Matt, 2026-12-22, on this clip and two others: "these are all outstanding".**
- **A clear note, not noise:** at least 98% of the power is on the note's harmonics for `f_ks`, `f_cgl`, `f_wave_field` and `f_wc`.
- **It keeps changing:** the tone shifts measurably from one second to the next on all four.
- **Crossfading is essential.** Each frame's loop fades into the next; hard switching raises the buzz around the harmonics by 22 to 36 dB.
- **Buzz at 60 Hz:** 49 to 68 dB under the note for three modules, 38 for `f_wave_field` (limit 40).
- **`f_ks` and `f_wave_field` sound close by measure; `f_wc` is very bright and thin,** with its loudness swinging.
- **Not tested:** Max's real readback rate and delay, CPU cost, ordinary video, any circle size or place by numbers.

## Overlap check

- **Vsynth `vector_tex2audio` already does the basic version** (patcher read offline, 2026-12-22; not run). It takes a two-channel X/Y signal and reads the picture's brightness wherever that points, so a sine and cosine pair at the note's pitch should trace a circle (inferred). What it lacks: the crossfade between frames, the high-note limit, more than 8 bits, the circle on screen, and a small readback (it reads the whole frame). By the test, no crossfade means 22 to 36 dB more buzz around the harmonics.
- **So the first step is a scratch patch** with `cycle~` pairs into `vector_tex2audio`: it shows whether the idea sounds good live, and how much the crossfade is worth, before anything is built.
- `f_wavetable`: the reverse, a texture read as a wavetable to make a picture.
- `f_a_ripple`, `f_a_purr`: sound with no picture. `f_chladni`: sound into picture.

## User stories

### 1. Hear the picture (P1)
**Why**: this is the effect.
**Verify**: test: the script's limits (90% of power on the harmonics, 60 Hz buzz 40 dB down) on sound recorded from Max; manual: Matt listens with `f_ks` and `f_cgl`
- **Given** a moving picture and a held note, **then** the pitch is steady and the tone follows the picture.
- **Given** the picture freezes, **then** the tone holds, with no buzz or click.
- **Given** a black, white or flat picture, **then** there is silence.

### 2. Play it (P1)
**Verify**: test: no sample step at a note change larger than the wave's own; manual: Matt plays notes and moves the circle
- **Given** a new note, **then** the pitch changes at once and the tone carries on.
- **Given** the circle grows, shrinks or moves, **then** the tone changes smoothly, with no zipper noise.

### 3. See what is being played (P2)
**Why**: the clip made sense because the circle was drawn on the picture.
**Verify**: manual: Matt moves the circle while watching
- **Given** the picture outlet, **then** it shows the picture with the circle on it.
- **Given** the panel, **then** it shows the current wave.

## Requirements

- **FR-001** Inlet 0: picture and control messages.
- **FR-002** Outlets (D3): 0 the picture with the circle drawn; 1 left audio; 2 right audio.
- **FR-003** The circle is round on screen at any frame shape; its size is a share of the frame height. Off the edge, the picture's edge value is held.
- **FR-004** The right channel reads a slightly shifted circle, set by Width. At 0 both channels are the same.
- **FR-005** Only the circle is read back from the GPU, not the frame.
- **FR-006** Each loop has its average removed, is cut off below the limit where high notes would alias, and crossfades to the next. The fade lasts as long as the gap between readbacks, whatever that is.
- **FR-007** Level is fixed gain with a soft ceiling, so a sudden bright picture cannot be painfully loud. It does not even out the picture's own swings. Above half scale the ceiling bends and notes alias (-28 dB measured offline at gain 1); accepted by Matt, 2026-12-27.
- **FR-008** Controls (first proposal): Pitch, Radius, Center X, Center Y, Width, Glide, Level. `note` (MIDI) and `hz` messages set the pitch.
- **FR-009** Level starts low. Bypass fades to silence and passes the picture through.
- **FR-010** Two instances in one patch do not affect each other.
- **NF-001** Reading back and playing add no more than 1 ms per frame on the CPU. Script part measured .4 to .8 ms on average (Matt live, 2026-12-23); the readback itself is not timed separately.
- **NF-002** The sound is at least a frame behind the picture. The doc says so.

## Edge cases

- **Uneven or dropped frames:** the crossfade must wait on the last loop, not stop or click. This is the main risk; probe it in Max first.
- **Very fine pictures** (`f_wc`, noise): bright, thin tone. A softening control is left out until Matt hears it live.
- **Pictures that wrap** (`f_ks`): no seam, because the circle closes on itself.
- **Audio off:** the module is silent and the picture still passes.

## Out of scope for v1

Other paths (lines, spirals, drawn by hand), chords and polyphony, envelopes, MIDI, effects, audio into pictures.

## Decided

Matt, 2026-12-22, on Claude's proposals for `f_orbit`, `f_faraday` and `f_slip`: "Agree with all".

- **D1** The name is `f_orbit`, panel name Orbit. _Superseded 2026-12-27 (Matt): the name is `f_stylus`, panel name Stylus._
- **D2** It works on any picture; tuned on `f_ks` and `f_cgl`.
- **D3** Outlets: the picture with the circle, then left and right audio.
- **D4** One note at a time. For a chord, use several copies.
- **D5** It does not switch audio on by itself. The panel says when audio is off.

## Gates touched

`P-chladni-audio` covers the other direction and is not reopened. The audio modules are still unheard in Max.

## Sources

- `ideas/solver_sound.md` and `ideas/solver_sound_spike.py`. Ours.
- `docs/f-reference/module-inventory.md`, `docs/vsynth-reference/module-inventory.md` (search), `.specify/constitution.md` (search), read 2026-12-22. Took: conventions, overlap.
- Vsynth `vector_tex2audio.maxpat` (Kevin Kripper), installed package, read 2026-12-22. License: CC BY-NC 4.0, per `docs/f-reference/f_lfo.md`. Took: nothing; compared only.
- A wavetable oscillator, parts 1 and 2 and the code page (Nigel Redmon, EarLevel Engineering), https://www.earlevel.com/main/2012/05/04/a-wavetable-oscillator-part-1/ , https://www.earlevel.com/main/2012/05/08/a-wavetable-oscillator-part-2/ , https://www.earlevel.com/main/2012/05/25/a-wavetable-oscillator-the-code/ , read 2026-12-27 (by a subagent, as a summary). License: none stated on those pages. Took: nothing. Compared afterwards: one band-limited table an octave, made by zeroing bins of an FFT, is the method our probe already used from memory. Ours differs: table length follows the harmonics kept, four-point reading, crossfades.
- Four-point (Catmull-Rom) reading, radix-2 FFT: from model memory, not checked.
