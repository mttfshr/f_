# f_stylus

**Type:** Picture to sound (three outlets): one picture in
**Status:** Built 2026-12-27. Benches pass (`.specify/stable/f_stylus/tasks.md` T012, T015), the player's recording passes (T013), and
Matt's live look passed the same day (T016, T017). Panel name: Stylus.

_Written 2026-12-27 from `src/f_stylus/`, `package/javascript/f_stylus.js` and the test and bench runs._

## What it does

A circle is drawn through a moving picture, and the brightness along it is one cycle of a sound wave, repeated at the note you
choose. As the picture moves, the tone moves with it: what you see and what you hear have one cause. The left and right channels
read two circles a little apart.

A frozen picture holds its tone. A black, white or flat picture is silent. The module does not switch audio on; the panel says
"audio is off" until you do.

## Inlets

| Inlet | What |
|---|---|
| 0 | The picture (required), and control messages |

## Outlets

| Outlet | What |
|---|---|
| out0 | The picture with the two circles drawn on it: left bright, right dimmer |
| out1 | Left audio (signal) |
| out2 | Right audio (signal) |

Bypass passes the picture through and fades the sound to silence.

## Controls

| Control | Message | What it does |
|---|---|---|
| Pitch | `pitch 24-96`, `note 24-96`, `hz` | The note played. The dial shows it as a note name; `note 43` and `hz 98` are both G below the bass staff |
| Radius | `radius 0.02-0.5` | Size of the circle, as a share of the frame's height |
| X | `center_x 0-1` | Where the circle sits, left to right |
| Y | `center_y 0-1` | Where the circle sits, top to bottom |
| Width | `width 0-1` | How far the right channel's circle sits from the left's. 0 is mono |
| Glide ms | `glide 0-2000` | Time to slide to a new note |
| Level | `level 0-1` | Loudness |

Defaults: Pitch 43, Radius .2, X and Y .5, Width .5, Glide 0, Level .25.

The panel's display shows one cycle of the wave being played, left bright and right dim.

## How it works

One pass on the graphics card reads 1024 points round each circle into a strip two pixels high. The strip is read back, and a
script (`v8`) removes its average and makes ten versions of the cycle, each keeping half the harmonics of the one before. It
writes them into a `buffer~` slot that is not being heard. A `gen~` player reads the version that does not alias at the pitch,
with four-point interpolation, and fades from each wave to the next over about one frame.

Each copy of the module has its own `buffer~`, so two or more copies make a chord.

## Notes and limits

- **The sound is at least a frame behind the picture.**
- **One note at a time** in one copy. There are no envelopes and no MIDI input.
- **Loud, fine pictures alias.** Above half scale a soft ceiling bends the wave, and high notes then fold: -28 dB under the
  note, measured offline at 1318 Hz, Level 1, on a very fine picture. Accepted by Matt, 2026-12-27.
- **The picture is read as if it were the render size** (`dim` reads 1 inside a live `jit.gl.pix`, so the frame's size comes from
  Vsynth). A smaller picture still plays, read more coarsely.
- **Very fine pictures** sound bright and thin. There is no softening control.
- **Level does not even out the picture:** a picture that gains contrast gets louder.
- Cost at 1080p, upper bounds from the bench: the circle pass 0.29 ms, the drawing pass 0.77 ms. The script took .4 to .8 ms a
  frame in a probe (2026-12-23); the readback itself is not timed.
- Vsynth's `vector_tex2audio` also plays a picture along a path you give it. This module adds the fade between frames, the
  high-note limit, a small readback and the circle on screen.

## References

The wave tables, one per octave with the harmonics that would alias removed, are a standard method, written from memory and
compared afterward with:

- Redmon, "A wavetable oscillator", parts 1 and 2. https://www.earlevel.com/main/2012/05/04/a-wavetable-oscillator-part-1/

## Provenance

- **Used:** band-limited tables made by zeroing bins of a Fourier transform, four-point (Catmull-Rom) interpolation and a
  radix-2 FFT, all from model memory; the last two not checked against a source. Compared afterward, nothing taken: Redmon,
  EarLevel Engineering, https://www.earlevel.com/main/2012/05/04/a-wavetable-oscillator-part-1/ ,
  https://www.earlevel.com/main/2012/05/08/a-wavetable-oscillator-part-2/ and
  https://www.earlevel.com/main/2012/05/25/a-wavetable-oscillator-the-code/ (no license stated).
- **Compared only:** Vsynth `vector_tex2audio` (Kevin Kripper, CC BY-NC 4.0), read in the installed package; nothing taken.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the circle as a wave, the table lengths, the slots and fades, the ceiling, every constant, the script and the
  codeboxes.
- **How known:** recorded at the time (2026-12-22 to 27), in `.specify/stable/f_stylus/spec.md`.
