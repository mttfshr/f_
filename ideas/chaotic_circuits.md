---
theme: simulation
status: concept
checked: 2026-12-15
summary: Chua's double scroll, Lorenz and Duffing as modulation sources, a bridge between analog video synthesis and dynamical systems. Not a field; the ceyron notes called Lorenz a stretch. Sibling of the pendulum LFO. Offline 2026-12-22: stable at audio rate with a wide dial from tone to chaos; the figure and the sound both stay (Matt). Spec drafted: .specify/stable/f_attractor/.
axes: emergent, signal-control
---

# Chaotic circuits as modulation sources

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Nearer the analog end) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: Chua's double scroll, Lorenz, Duffing. Analog circuits that are chaotic: a bridge between the two ends. The ceyron notes called Lorenz a stretch because it is not a field.

Fit with the GPU-pix chain was not assessed in the survey.

## A route: audio rate (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

Run the circuit in `gen~`. One signal then serves twice: slowed down, it is a modulation source; at full speed, collected with `jit.catch~`, it draws the attractor as a dense figure (`strange_attractor_density.md`). It can also be heard.

`f_pendulum_lfo` covers the slow case without DSP, so the reason to build this is the drawn or audible version.

**First question:** does it stay stable across the dial range? These systems can blow up when stepped too coarsely.

## Offline test: heard and seen at audio rate (2026-12-22)

_Claude (a subagent; `numbers` rerun and matched, six stills looked at): `ideas/chaos_audio_spike.py`; clip with sound `scratch/experiments/look/chaos_audio.mp4` (81 s, local). Limits written before the first run. Nothing in Max. **Matt, 2026-12-22, asked whether to keep the sound, only the figure, or neither: "Keep both".** He wants all three circuits. Spec: `.specify/stable/f_attractor/spec.md`. Claude cannot hear it._

- **First question answered: stable.** No restarts in 25 minutes of audio per circuit (Chua, Duffing, Lorenz) under dial and pitch jumps and sweeps. Four small steps per sample.
- **Wide dial, once reshaped:** 30% steady, 16 to 19% doubled, 43 to 50% chaotic. The steady note is in tune.
- **The sound is the weak half.** Chaos comes out as a low, unsteady rumble, not noise; with Chua nearly all the power stays under about 1.5 times the note (from a deleted script, not rerun).
- **Missed limits, all three circuits:** dial moves heard within 0.5 s, 81 to 86% of the time (limit 95%); some neighboring figures not different enough. Duffing and Lorenz also jump in level on dial jumps; Duffing narrowly missed its recovery peak.
- **The figure is the strong half.** Drawn as a veil (light along lines from each sample to the one 0.3 of a cycle earlier) it stops looking like an oscilloscope. Lorenz still makes its familiar butterfly.
- **A picture under the drawing point** changes Chua's sound in ways a steady push does not. A hard push needs an output clamp (peaks 5 times full scale).
- **Claude's pick, if it goes on: Chua.** The plain line drawing is already a recipe: `gen~` into Vsynth's `vector_audio2tex`.
- **Not tested:** `gen~`, CPU cost, drawing the veil on the GPU, a brighter output.

## What already overlaps

Not checked individually against jit.fx; the survey's jit.fx check found no pattern-forming solver there. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `pendulum_lfo.md`, `f_lfo.md`, `ceyron_simulation_scripts_notes.md`.

## Offline test: Bright, level jumps, switching (2026-12-23)

_Claude, `ideas/chaos_audio_gaps.py`; clip `scratch/experiments/look/attractor_gaps.mp4` (local; Matt has not judged it). Limits written first; numbers in `.specify/stable/f_attractor/tasks.md`._

- **The circuits are dark:** almost no power above 2 kHz, so a filter mostly changes what nobody hears. Folding the signal adds overtones and folds the figure too.
- **Level jumps:** a limiter or a short dip both fix them.
- **Switching circuits** is clean if the new one starts from a stored settled state.

## Gates touched

None directly. `G-menu` applies to any built module (it needs a family).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
- Chua, Lorenz and Duffing systems: from model memory, not checked.
- Compositional application of a chaotic dynamical system for the synthesis of sounds (Costantino Rizzuti, DAFx25 paper 46), https://dafx25.dii.univpm.it/wp-content/uploads/2025/09/DAFx25_paper_46.pdf, read 2026-12-22 (subagent). License: CC BY 4.0. Took: formula, constants, idea.
- Duffing equation, https://en.wikipedia.org/wiki/Duffing_equation, and Lorenz system, https://en.wikipedia.org/wiki/Lorenz_system, read 2026-12-22 (subagent). License: CC BY-SA 4.0. Took: formula, constants. The rest are listed at the end of `chaos_audio_spike.py`.
