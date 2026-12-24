---
theme: simulation
status: built
checked: 2026-12-22
summary: Snowflakes, diffusion-limited aggregation, viscous fingering, lightning. Offline 2026-12-22: branches that grow toward light follow moving pictures and respond fast if unlit tips pull back; without that they fill the frame; Matt likes how they play (clips). Built 2026-12-23 as f_branch. Frost has its own note.
axes: emergent, matter, field
needs: P-pattern-gen
---

# Dendrites and fractal growth

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Growth and aggregation) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: Snowflakes (the Reiter model is a cellular automaton), diffusion-limited aggregation, viscous fingering, dielectric breakdown (lightning), frost.

The survey's practical filter calls this kind awkward for the GPU-pix chain (scatter or agents).

## A route: branches seeking light (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

Scatter target points where a picture is bright. Each frame the nearest branch tips take a step toward their targets, and a target is removed once reached. The result is a branching network that fills the bright areas and avoids the dark. It avoids the scatter problem this note names, because the branches are a list in `v8` and not a crowd of particles.

Drawing uses the shared renderer described in `beyond_pix.md`. Leaf veins, listed in `morphogenesis_growth.md`, come from the same method.

**First question:** what happens when the picture moves: do old branches die back?

## Offline test: branches seeking light (2026-12-22)

_Claude, offline NumPy: `ideas/light_branches_spike.py`; limits written before the first run. Growth method from model memory, not checked; the pulling back is ours. Nothing in Max. **Matt, 2026-12-22, on the offline clips: "Feels expressive"** (asked about the reaching and pulling back in `branches_light.mp4`; whether it is worth using on video is not answered). Clips in `scratch/experiments/look/` (local): `branches_light.mp4`, `branches_source.mp4`, `branches_handheld.mp4`._

**Answer to the first question: old branches must be made to die back.** A tip that holds no lit point and is pulled by none is removed after 0.15 s, then the segment behind it, and so on.

| | Lit points reached (limit 70%) | Tips in the dark (15%) | Segments, most in each half (8,000; no growth) | Changed per frame (5%) |
|---|---|---|---|---|
| Swept light, 2 min, pulls back | 89% | 7% | 1,131 / 1,131 | **5.2%** |
| Camera clips, pulls back | 100% | 1% | 4,016 / 3,732 | 0.4% |
| Handheld, pulls back | 100% | 0% | 6,577 / 6,151 | 1.2% |
| Swept light, never pulls back | 100% | **89%** | 5,589 / 5,615, frame full | 0% |

- Bold misses its limit. "Tips in the dark" uses the smoothed picture that drives them. Against the picture on screen (added after the first run), tips on dark / by chance: light 11 / 90%, birds 3 / 35%, flower 5 / 21%, dust 0 / 42%, handheld 5 / 13%.
- **Response:** a new light shows in 0.07 s. A light 0.9 of the frame height away is half filled in 2.9, 1.5 or 0.8 s at 1, 2 or 4 steps a frame. When it goes, 90% has pulled back in 1.2 s. The 40% playable limit passes easily (over 200%), but on a mostly black picture that figure is generous.
- **Look (Claude, stills):** best with a few bright shapes on dark, where it reads as a plant reaching. A mostly bright picture fills the frame with even twigs and is hard to recognize. One root makes a fan, five make a row of plants.
- **Speed (Claude, Node 24, offline, not Max; `ideas/light_branches_speed.js`): passes.** Limits written first: median 4 ms, 99th percentile 8 ms per frame, growth plus line list, at 4 steps a frame. The segment count equals the NumPy mirror's on every frame of all four clips.

| Clip | Most segments | Median | 99th percentile | Worst frame |
|---|---|---|---|---|
| Swept light | 1,018 | 0.3 ms | 0.5 ms | 1.3 ms |
| Camera clips | 3,945 | 0.4 ms | 0.5 ms | 3.8 ms |
| Handheld | 6,560 | 0.6 ms | 1.4 ms | 10 ms |
| Whole frame flashing (worst case) | 8,716 | 0.5 ms | 4.8 ms | 15 ms |

  - Worst frames are sudden jumps to a bright picture, when many points wait at once. A cap on new points per frame would spread that out (not tried).
  - **Keep the whole script inside one function.** Run with its names as globals in a sandboxed context, which imitates Max, the first version took 2.8 to 4.4 ms (median), with a worst frame of 209 ms. Wrapped, that cost is gone. Same trap as in `growing_line.md`.
  - **Drawing is likely the larger cost.** The Max line patch took 2.8 ms of script at 3,000 segments (`beyond_pix.md`), so about 6 ms at 6,500 (inferred). Merging straight runs into longer segments would cut it (not tried).
  - Not tested: Max itself, getting the 160 x 90 picture into the script, GPU cost.

## Playing the branches (2026-12-22)

Spec: `.specify/stable/f_branch/spec.md` (draft, 2026-12-22).

_Claude, offline NumPy: `ideas/light_branches_play.py`; limits written before the first run. Clip: `scratch/experiments/look/branches_played.mp4` (66 s, labeled, local). **Matt, 2026-12-22, on the clip: "all these effects are great"** (dragging, swinging, cuts with falling pieces, lights trading places with and without Linger, bursts, replanting). Whether a coiled trunk should straighten by itself was asked and not answered separately._ Each move against a twin left alone, with frost's limits (seen within 0.5 s, 40% different within 3 s).

| Move | Calm lights | Swept light |
|---|---|---|
| Drag the root (the tree follows like a rope) | 0.03 s, 208% | 0.07 s, 143% |
| Cut near the root (the piece drops and fades, the stump regrows) | 0.03 s, 180% | 0.03 s, 151% |
| Plant a root and uproot the old one | 0.03 s, 175% | 0.03 s, 155% |
| Speed 2 to 0 | 0.03 s, 55% | 0.03 s, 99% |
| Speed 2 to 6 | **0.03 s, 25%** | 0.03 s, 110% |
| Linger (wait before pulling back) 0.15 to 2 s | **0.87 s, 41%** | 0.03 s, 117% |
| Cut a twig | **0.03 s, 24%** | 0.03 s, 126% |
| Plant a second root, keep the first | **never, 5%** | **1.17 s, 14%** |

- Bold misses. Speed and Linger only show while the light is moving; a second root does nothing alone, because the grown tree is nearer to the light. The picture is mostly black, so the percentages run high.
- Dragging keeps every segment at its set length. Reach falls to 56% at worst during a drag and is back to 100% a second after it stops. After a cut near the root, 70% is back in 1.9, 0.9 and 0.6 s at Speed 2, 4 and 6.
- **Look (Claude, stills):** dragging smooths the twigs into long combed curves, and swinging the root coils the trunk. The coil stays until the light moves or a cut clears it; nothing straightens a slack trunk.
- Dragging and cutting are not in `light_branches_speed.js`, so their cost is untested.

## What already overlaps

Not checked individually against jit.fx; the survey's jit.fx check found no pattern-forming solver there. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `frost.md`, `f_ca.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
- Space colonization growth as used in `light_branches_spike.py`: written from model memory. Checked 2026-12-23 against Runions, Lane and Prusinkiewicz 2007 (https://algorithmicbotany.org/papers/colonization.egwnp2007.pdf); the core rules match. License and details: `.specify/stable/f_branch/spec.md`, Sources.
