# f_attractor

**Type:** Generator, with audio: one texture outlet, two audio outlets, one optional picture inlet
**Status:** Built 2026-12-27. Offline tests and a recording in Max pass, with one accepted miss (`.specify/stable/f_attractor/tasks.md`);
Matt's playing and panel passes (T019, T020) passed 2026-12-28, and the module was closed that day. Its GPU cost and two copies with audio on are not yet measured. Panel name: Attractor.

_Written 2026-12-27 from `src/f_attractor/`, `package/javascript/f_attractor.js` and the spec._

## What it does

One of three simulated chaotic circuits, Chua, Duffing or Lorenz, runs at the audio rate. Its voltages are the sound, and the same
voltages draw a glowing figure. One dial takes it from a steady tone, through a doubled one, to chaos, and you hear and see the
change together. A steady tone is one closed loop; as the tone doubles the loop folds in two, then opens into a cloud.

Audio must be on: the circuit lives in the audio, so with audio off the figure fades to black and the panel says so.

## Inlets

| Inlet | What |
|---|---|
| 0 | Control messages |
| 1 | A picture that pushes the circuit (optional): its brightness under the drawing point nudges it, as far as Push asks |

## Outlets

| Outlet | What |
|---|---|
| out0 | The figure, soft light that fades, at the render size |
| out1 | Left audio |
| out2 | Right audio |

Bypass fades the sound out and gives a black picture.

## Controls

| Control | Message | What it does |
|---|---|---|
| Circuit | `circuit 0-2` | 0 Chua, 1 Duffing, 2 Lorenz; a held note carries over without a click |
| Color | `gray 0-1` | 0 cool light that turns warm as it fades; 1 gray, for coloring downstream |
| Pitch | `hz 40-1000`, `note <MIDI>` | The note |
| Chaos | `chaos 0-1` | Steady tone, doubled, chaos |
| Bright | `bright 0-1` | Folds the wave, which adds overtones; 0 is close to the plain circuit |
| Fade | `fade 0.25-4` | How long old light stays |
| Size | `size 0.2-2` | Size of the figure |
| Push | `push 0-1` | How hard the picture at inlet 1 pushes |
| Level | `level 0-1` | Loudness of out1 and out2; starts at 0.25 |

## How it works

In `gen~`, four small steps of the chosen circuit are taken for every audio sample and averaged. Pitch sets the size of the step,
so the note follows at once and the shape of the figure stays. The dial looks up the circuit's own number, its speed and its
loudness in tables measured beforehand, which keeps the pitch steady and the level even. A limiter that does nothing until needed
holds back the sudden jumps Duffing and Lorenz make, and a runaway circuit restarts by itself.

Each frame, a script takes all the samples that arrived since the last one and draws 800 short lines of light, each from a sample
to the one a third of a cycle earlier. The lines go into a picture that fades, in seconds, so the look does not depend on the
frame rate.

## Notes and limits

- **Chaos is a low, unsteady rumble, not noise,** most of all with Chua and Duffing. In chaos the pitch wanders: hundreds of cents
  on Chua and Lorenz, hardly at all on Duffing.
- **Each circuit has its own character.** Chua goes from a ring to a two-lobed cloud and jumps most smoothly. Duffing holds its
  note even in chaos. Lorenz has the richest tone and the familiar butterfly.
- **The push is weak on Duffing** at some dial settings: there a picture changes the sound no more than a steady push would.
- The picture that pushes is read back from the GPU, so it arrives a frame or more late.
- Audio load was 1.6 to 3 percent in Max at 48 kHz. The GPU cost of the lines has not been measured.
- Size and the figure's proportions follow the render size.

## References

- Rizzuti, C. (2025). "Compositional application of a chaotic dynamical system for the synthesis of sounds." DAFx25, paper 46.
  https://dafx25.dii.univpm.it/wp-content/uploads/2025/09/DAFx25_paper_46.pdf
- Duffing equation. https://en.wikipedia.org/wiki/Duffing_equation
- Lorenz system. https://en.wikipedia.org/wiki/Lorenz_system

## Provenance

- **Used:**
  - Rizzuti (2025), https://dafx25.dii.univpm.it/wp-content/uploads/2025/09/DAFx25_paper_46.pdf: Chua's circuit, its formula and constants, and setting the pitch by the size of the step.
  - Duffing equation, https://en.wikipedia.org/wiki/Duffing_equation, and Lorenz system, https://en.wikipedia.org/wiki/Lorenz_system:
    formulas and constants.
  - Gaiko, V. A., "A bifurcational geometric approach to the problem of chaos transition in the classical Lorenz system",
    https://arxiv.org/pdf/1307.8315: the idea that Lorenz has a steady loop at high settings. No text, code or figures.
  - The four-step stepping method, the filters and drawing by lines: from model memory, not checked.
- **License and notices:** the Rizzuti paper is CC BY 4.0, credited here and in `package/credits.md`; the Wikipedia articles are
  CC BY-SA 4.0 and only textbook formulas and constants came from them; the Gaiko paper has arXiv's distribution license only, and
  only an idea came from it.
- **Ours:** the codeboxes, the script, the dial tables, the figure.
- **How known:** recorded at the time (2026-12-22 and 2026-12-27).
