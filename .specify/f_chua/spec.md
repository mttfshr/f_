# Spec: f_chua (a chaotic circuit you hear and see at once; working name)

_Created: 2026-12-22 (Claude, on Matt's "Write the spec"). **Status: draft. Nothing built or run in Max. Matt has judged an offline clip only. D1 to D7 are Claude's proposals.**_
_Idea note: `ideas/chaotic_circuits.md` (test and numbers). Relative: `ideas/strange_attractor_density.md`._

A small simulated circuit runs at audio rate. Its voltages are the sound, and the same voltages draw a glowing figure. One dial
takes it from a steady tone, through a doubled one, to chaos, and you hear and see the change together.

## Seen so far (offline; `scratch/experiments/look/chaos_audio.mp4`, local, with sound)

- **Matt, 2026-12-22, asked whether to keep the sound, only the figure, or neither: "Keep both".**
- **Stable:** no restarts in 25 minutes of audio with the dial and pitch jumping and sweeping.
- **A wide dial:** 30% steady, 19% doubled, 43% chaotic, and the rest small islands of other repeating patterns.
- **In tune while steady.** In rough chaos the note drifts by up to 27 cents, and at the far end by up to 260, where hardly any of the sound is on the note.
- **No clicks** on dial jumps, and at most 1.7 dB of extra level.
- **Pitch range:** clean up to 4 kHz. At 8 kHz it is stable, but false tones appear.
- **Missed limits:** 14% of dial jumps took longer than half a second to hear clearly, mostly moves into the rough part, which sounds close to the doubled tone. The rough and noise-like figures are not different enough (.51 apart, .58 needed).
- **Chaos is a low, unsteady rumble, not noise.** At the far end about 40% of the power is under half the note, so small speakers will lose some of it (inferred).
- **Not tested:** Max, CPU cost, drawing the figure on the GPU, notes under 40 Hz.

## Overlap check

- Vsynth `vector_audio2tex` draws an audio pair as a line. The plain drawing is therefore already a recipe, with a `gen~` patched into it. New here: the circuit with its tuned dial, the soft figure with a fade, and one module that does both.
- `f_pendulum_lfo`: slow chaotic control, no sound. `f_pendulum_field`: chaos at every pixel.
- `f_orbit` (spec): a picture makes the sound. Here one circuit makes both.
- Nothing chaotic at audio rate was found in our module lists or `jit_fx.md` (keyword search).

## User stories

### 1. Hear and see one thing (P1)
**Why**: Matt kept both halves; the link between them is the module.
**Verify**: test: the figure is drawn from the very samples sent to the audio outlets; manual: Matt sweeps Chaos and watches
- **Given** Chaos at 0, **then** a steady tone and a single ring.
- **Given** Chaos rises, **then** the ring folds in two as the tone doubles, then opens into a two-lobed cloud as the sound breaks up.

### 2. Play it (P1)
**Verify**: test: `ideas/chaos_audio_spike.py` limits on sound recorded from Max (steady part within 50 cents, no clicks, no restarts); manual: Matt plays notes
- **Given** a new note, **then** the pitch follows at once and the figure keeps its shape.
- **Given** Chaos jumps on a beat, **then** the sound and figure change with no click, and the old figure fades as a warm ghost.
- **Given** any setting, **then** it never stops, sticks or gets suddenly loud.

### 3. Push it with a picture (P2)
**Why**: in the test a picture changed the sound in ways a steady push did not.
**Verify**: test: a picture against a steady push of the same average size, sound difference larger; manual: Matt patches live video
- **Given** a picture on inlet 1 and Push above 0, **then** the brightness under the drawing point nudges the circuit.
- **Given** a hard push, **then** the level stays under the ceiling.

### 4. Use the figure (P2)
**Verify**: manual: Matt feeds outlet 0 to other modules
- **Given** outlet 0, **then** it is a soft, moving picture that works as a source, not an oscilloscope display.

## Requirements

- **FR-001** Inlet 0: control messages. Inlet 1: picture that pushes the circuit (optional).
- **FR-002** Outlets (D3): 0 the figure at the render size; 1 left audio; 2 right audio.
- **FR-003** The circuit runs at the audio rate in fixed small steps. Pitch sets the size of the step.
- **FR-004** Chaos is one dial, laid out so that steady, doubled and chaotic each keep at least 10% of its travel, at any pitch.
- **FR-005** Loudness is evened over the dial by fixed gain, within 3 dB.
- **FR-006** Dial and pitch changes are smoothed enough not to click.
- **FR-007** If the circuit runs away, it restarts by itself with a short fade. A ceiling on the output holds whatever happens inside. In the test a hard push reached 5 times full scale without one.
- **FR-008** The figure is density with a slow fade, drawn as a veil: light along lines from each sample to the one a third of a cycle earlier. New light is cool and old light is warm. No grid, beam or screen look.
- **FR-009** Controls (first proposal): Pitch, Chaos, Bright (D5), Fade, Size, Push, Level. `note` (MIDI) and `hz` messages set the pitch.
- **FR-010** Level starts low. Bypass fades the sound out and gives a black picture. Two instances do not affect each other.
- **FR-011** The figure's fade is in seconds and its look does not change with the frame rate or the frame shape.
- **NF-001** The circuit takes little enough CPU to run several at once. Not measured; set the number in the plan.
- **NF-002** GPU cost of the figure at most 2 ms at 1080p (constitution, Constraint 7). **Not measured, and the main risk:** the veil spreads light along 800 lines a frame.

## Edge cases

- **Audio off:** nothing runs, since the circuit lives in the audio. The figure fades to black and the panel says audio is off.
- **Low notes:** at 40 Hz a frame holds less than one cycle, so the figure fills in over several frames.
- **Islands in chaos:** about 7% of the dial snaps to other repeating patterns. Left in; it is part of the circuit.
- **The picture's push arrives late:** it is read back a frame or more behind. The test used the last finished frame.
- **Dropped frames:** samples missed by the drawing leave a gap in the figure, never in the sound.

## Out of scope for v1

Duffing and Lorenz (D2), chords, envelopes, effects, a separate slow control output, 3D rotation.

## Questions for Matt

| | Question | Proposal |
|---|---|---|
| **D1** | Name | `f_chua`, panel name Chua, after the circuit |
| **D2** | Which circuit? | Chua alone. Duffing holds its note in chaos and Lorenz has the richest tone, so either could follow |
| **D3** | Outlets | The figure, then left and right audio |
| **D4** | Color | Keep the clip's cool-to-warm light, with a gray setting for coloring downstream |
| **D5** | Chaos sounds low and dull | Add a Bright dial. Test ways to do it offline before the plan, with a clip to listen to |
| **D6** | Picture push in v1? | Yes, off by default |
| **D7** | Should it switch audio on by itself? | No, the same as `f_orbit` |

## Gates touched

- None reopened. The audio modules are still unheard in Max.
- The codebox-first rule: spreading light along lines is a many-to-one write, which its first exception covers (a mesh drawn into a node). The circuit itself is audio code, not a picture codebox. The plan checks both.

## Sources

- `ideas/chaotic_circuits.md`, `ideas/chaos_audio_spike.py`. Ours.
- Compositional application of a chaotic dynamical system for the synthesis of sounds (Costantino Rizzuti, DAFx25 paper 46), https://dafx25.dii.univpm.it/wp-content/uploads/2025/09/DAFx25_paper_46.pdf, read 2026-12-22 (subagent). License: CC BY 4.0. Took: formula, constants, idea (pitch by step size). **To be credited in the module's docs.**
- The script's own source list has the pages for Duffing and Lorenz, not used here.
- Stepping method, filters, drawing by lines: from model memory, not checked.
