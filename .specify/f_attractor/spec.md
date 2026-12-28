# Spec: f_attractor (three chaotic circuits you hear and see at once)

_Created: 2026-12-22 (Claude, on Matt's "Write the spec"). **Status: all questions answered by Matt (D1 to D7). Plan and tasks written the same day (Claude's, not reviewed). Nothing built or run in Max. Matt has judged an offline clip only.**_
_Idea note: `ideas/chaotic_circuits.md` (test and numbers). Relative: `ideas/strange_attractor_density.md`._

One of three simulated circuits (Chua, Duffing, Lorenz) runs at audio rate. Its voltages are the sound, and the same voltages draw a glowing figure. One dial
takes it from a steady tone, through a doubled one, to chaos, and you hear and see the change together.

## Seen so far (offline; `scratch/experiments/look/chaos_audio.mp4`, local, with sound)

- **Matt, 2026-12-22, asked whether to keep the sound, only the figure, or neither: "Keep both".**
- **Stable:** no restarts in 25 minutes of audio per circuit, with the dial and pitch jumping and sweeping.

| | Chua | Duffing | Lorenz |
|---|---|---|---|
| Dial: steady / doubled / chaotic | 30 / 19 / 43% | 30 / 16 / 50% | 30 / 19 / 48% |
| Worst note drift in chaos | 260 cents | none | 612 cents |
| Extra level on dial jumps (limit 3 dB) | 1.7 dB | **6.4 dB** | **9.1 dB** |
| Click on dial jumps (limit 1.5 times) | 1.00 | 1.04 | **2.10** |
| Jumps heard within 0.5 s (limit 95%) | **86%** | **81%** | **83%** |
| Highest pitch tested with false tones 50 dB down | 4 kHz | 4 kHz | 2 kHz |

- Bold is a missed limit. All three also have one pair of neighboring figures that are too alike, and Duffing's recovery after a fault peaked just over its limit (.72 against .70).
- **Each has its own character:** Chua goes from a ring to a two-lobed cloud and jumps most smoothly. Duffing holds its note even in chaos. Lorenz has the richest tone, the most wandering pitch and the familiar butterfly.
- **Chaos is a low, unsteady rumble, not noise,** most of all with Chua and Duffing.
- **A picture's push** adds something with Chua. With Duffing the result was mixed, and Lorenz was mostly just knocked over at the strength tried.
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
- **Given** any circuit with Chaos at 0, **then** a steady tone and a single closed loop.
- **Given** Chaos rises, **then** the loop folds in two as the tone doubles, then opens into a cloud as the sound breaks up.

### 2. Play it (P1)
**Verify**: test: `ideas/chaos_audio_spike.py` limits on sound recorded from Max (steady part within 50 cents, no clicks, no restarts); manual: Matt plays notes
- **Given** a new note, **then** the pitch follows at once and the figure keeps its shape.
- **Given** Chaos jumps on a beat, **then** the sound and figure change with no click, and the old figure fades as a warm ghost.
- **Given** any setting, **then** it never stops, sticks or gets suddenly loud.

### 3. Change circuit (P1)
**Verify**: test: every switch at every dial place, no click and at most 3 dB of extra level; manual: Matt switches while a note is held
- **Given** a held note, **when** the circuit changes, **then** the note and dial position stay, the sound crosses over without a click, and the figure melts from one shape to the other.

### 4. Push it with a picture (P2)
**Why**: in the test a picture changed the sound in ways a steady push did not.
**Verify**: test: a picture against a steady push of the same average size, sound difference larger; manual: Matt patches live video
- **Given** a picture on inlet 1 and Push above 0, **then** the brightness under the drawing point nudges the circuit.
- **Given** a hard push, **then** the level stays under the ceiling.
- **Accepted miss** (Matt, 2026-12-27): Duffing does not meet the test above at two of four dial places (`tasks.md` T012).

### 5. Use the figure (P2)
**Verify**: manual: Matt feeds outlet 0 to other modules
- **Given** outlet 0, **then** it is a soft, moving picture that works as a source, not an oscilloscope display.

## Requirements

- **FR-001** Inlet 0: control messages. Inlet 1: picture that pushes the circuit (optional).
- **FR-002** Outlets (D3): 0 the figure at the render size; 1 left audio; 2 right audio.
- **FR-003** The circuit runs at the audio rate in fixed small steps. Pitch sets the size of the step.
- **FR-004** A Circuit menu: Chua, Duffing, Lorenz. Chaos is one dial that runs from steady to chaotic on all three, each with its own layout, so that steady, doubled and chaotic each keep at least 10% of its travel, at any pitch.
- **FR-005** Loudness is evened over the dial by fixed gain, within 3 dB.
- **FR-006** Dial, pitch and circuit changes do not click and add at most 3 dB. **Duffing and Lorenz miss this now;** a fix is part of the D5 offline test.
- **FR-007** If the circuit runs away, it restarts by itself with a short fade. A ceiling on the output holds whatever happens inside. In the test a hard push reached 5 times full scale without one.
- **FR-008** The figure is density with a slow fade, drawn as a veil: light along lines from each sample to the one a third of a cycle earlier. New light is cool and old light is warm. No grid, beam or screen look.
- **FR-009** Controls (first proposal): Circuit, Pitch, Chaos, Bright (D5), Fade, Size, Push, Level. `note` (MIDI) and `hz` messages set the pitch.
- **FR-010** Level starts low. Bypass fades the sound out and gives a black picture. Two instances do not affect each other.
- **FR-011** The figure's fade is in seconds and its look does not change with the frame rate or the frame shape.
- **NF-001** The circuit takes little enough CPU to run several at once. At most 5% audio load a copy at 48 kHz (plan P-10); measured about .9% (Matt live, 2026-12-23).
- **NF-002** GPU cost of the figure at most 2 ms at 1080p (constitution, Constraint 7). **Not measured, and the main risk:** the veil spreads light along 800 lines a frame.

## Edge cases

- **Audio off:** nothing runs, since the circuit lives in the audio. The figure fades to black and the panel says audio is off.
- **Low notes:** at 40 Hz a frame holds less than one cycle, so the figure fills in over several frames.
- **Push by circuit:** its strength is set separately for each, so Lorenz is nudged and not knocked over.
- **Islands in chaos:** 2 to 7% of the dial snaps to other repeating patterns. Left in; it is part of the circuit.
- **The picture's push arrives late:** it is read back a frame or more behind. The test used the last finished frame.
- **Dropped frames:** samples missed by the drawing leave a gap in the figure, never in the sound.

## Out of scope for v1

More circuits, two circuits at once, chords, envelopes, effects, a separate slow control output, 3D rotation.

## Decided

Matt, 2026-12-22, on Claude's seven proposals. He changed D1 and D2; asked to agree or name changes, he named no others, so D3 to D7 are taken as agreed.

- **D1** The name is `f_attractor`, panel name Attractor ("Use f_attractor"; first proposed as `f_chua`, which named only one circuit).
- **D2** All three circuits ("I want all 3"), on a menu.
- **D3** Outlets: the figure, then left and right audio.
- **D4** The clip's cool-to-warm light, with a gray setting for coloring downstream.
- **D5** A Bright dial. Ways to do it are tested offline before the plan, with a clip to listen to.
- **D6** The picture push is in v1, off by default.
- **D7** It does not switch audio on by itself, the same as `f_orbit`.

Matt, 2026-12-23, on Claude's proposals: "Use your picks":

- **D5 settled:** Bright is a fold that adds overtones, none at 0 (`tasks.md` T004). It misses the 12 dB limit on some cases with Chua and Lorenz; accepted with the pick.

## Gates touched

- None reopened. The audio modules are still unheard in Max.
- The codebox-first rule: spreading light along lines is a many-to-one write, which its first exception covers (a mesh drawn into a node). The circuit itself is audio code, not a picture codebox. The plan checks both.

## Sources

- `ideas/chaotic_circuits.md`, `ideas/chaos_audio_spike.py`. Ours.
- Compositional application of a chaotic dynamical system for the synthesis of sounds (Costantino Rizzuti, DAFx25 paper 46), https://dafx25.dii.univpm.it/wp-content/uploads/2025/09/DAFx25_paper_46.pdf, read 2026-12-22 (subagent). License: CC BY 4.0. Took: formula, constants, idea (pitch by step size). **To be credited in the module's docs.**
- Duffing equation, https://en.wikipedia.org/wiki/Duffing_equation, and Lorenz system, https://en.wikipedia.org/wiki/Lorenz_system, read 2026-12-22 (subagent). License: CC BY-SA 4.0. Took: formula, constants.
- A bifurcational geometric approach to the problem of chaos transition in the classical Lorenz system (Valery A. Gaiko), https://arxiv.org/pdf/1307.8315, read 2026-12-22 (subagent). License, checked 2026-12-27 (the abstract page, read by a subagent): arXiv's non-exclusive distribution license 1.0, which lets arXiv distribute it and grants readers no reuse license; no Creative Commons. Took: idea (a steady loop at high settings), no text, code or figures, so nothing needs the license. The paper's own two accounts differ on what runs above R 313 (one loop or two); our tables rest on our own scan, not on either.
- Stepping method, filters, drawing by lines: from model memory, not checked.
- `jit.catch~` reference page, installed Max 9.2.2, read 2026-12-27. Took: mode 0 gives all samples since the last output, each once, one plane per channel; `downsample` averages groups; `bufsize` sets the sample buffer. The page does not say what is lost when a frame is late.
- Gen's `data` and `peek` reference pages, installed Max 9.2.2, read 2026-12-27. Took: `Data` is a local array of 64-bit floats with a length and a channel count; an index out of range reads zero; `peek` has an `interp` attribute (`linear` among others), not tried here. Our skill records that `peek` floors by default (confirmed 2026-08-05). The probe filled its table through `buffer~` and `Buffer`; filling a `Data` from outside has not been tried.
- Renaming a `gen~` `Buffer` by the message `<name> <buffer~ name>`, and `File.readstring` in `v8`: from model memory, not checked (`tasks.md` T014).
