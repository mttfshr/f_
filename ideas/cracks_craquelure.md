---
theme: simulation
status: research
checked: 2026-12-22
summary: Crack networks, craquelure and mineral dendrites: network shapes that f_ca's river rule only partly covers. Offline 2026-12-22: a shrinking film bonded to a surface reads as dried mud at 3,000 points, with one invented rule. A scratch patch in Max holds 60 fps and Matt likes it (live). Spec, plan and tasks written (f_crack).
axes: emergent, matter, field
needs: P-pattern-gen
---

# Cracks and craquelure, mineral dendrites

_History: 2026-12-15, Claude with Matt in chat. Split out of `phenomena_survey.md` (family: Growth and aggregation) so it shows on the idea map; the survey keeps the framing and the comparison. Written offline. Nothing was looked up, built, run or seen in Max: the text below is the survey's own entry, from memory._

## Gist

From the survey: Network shapes that `f_ca`'s river rule only partly covers.

Fit with the GPU-pix chain was not assessed in the survey.

## A route: a sheet of breakable links (added 2026-12-21)

_Claude with Matt in chat, offline; nothing run in Max. Inferred unless marked. Idea list: `beyond_pix.md`._

A net of points joined by springs, held in `v8`. Shrink the net or pull its edges, and any link stretched past its limit snaps for good. The load moves to its neighbors, so cracks run and branch without being drawn. A picture could set each link's strength, so cracks follow its dark areas.

Drawing uses the shared renderer described in `beyond_pix.md`. The broken links are the crack lines.

**First question:** whether a net small enough for `v8` still looks like cracks and not like a grid breaking. An irregular net would help.

## Offline test (2026-12-22)

_Sonnet subagent, offline NumPy; stills and report read by Claude, one main case rerun with the same numbers. Nothing run in Max; Matt has not judged the look._

**A shrinking film bonded to a fixed surface works; a free net does not** (a few long zigzag tears). Limits were set before the first run.

| Limit | Bonded film, about 3,000 points |
|---|---|
| Crack directions do not follow the net | pass; a regular net fails the same check |
| Dark areas crack at least 3 times as much as bright | pass, 3.7 to 5.0 |
| At least 70% of crack length connected | pass, about 95% |
| Keeps going | pass with a moving wet band |

- **Invented rule:** a link beside one broken link is half as strong. Without it the cracks are scattered dashes (42% connected).
- **Keeping it alive:** a wet band sweeps down, heals what it covers, and cracks re-form behind it, as vertical cracks with rungs. Healing by age decays to dashes, or passes but mostly keeps the old network.
- Drawing smoothed lines through the gaps reads as cracks; drawing the surviving links does not.
- 10 passes over 8,828 links per frame. Speed in `v8` not measured.
- **Not tested:** Max, 16:9, video, a picture together with the wet band.
- **Next idea (Claude's):** let the picture be the wet band, so bright areas heal and dark areas dry and crack. Tried below.

Numbers, constants and rerun commands: `scratch/cracks/RESULT.md` (local, gitignored).

## Max patch (2026-12-22)

_Matt, chat: go ahead with cracks. Written and simulated by Claude in Node, then run by Matt in Max: **"the looks pass -- it's really great"** (Matt, live). `scratch/cracks_max/cracks.maxpat` (local, gitignored), made by `build_cracks.py`; code saved in `.specify/cracks/spike/`._

- **Speed in his run** (read by Claude from the patch's log, `cracks_result_1.txt`, ten 30 s averages): net 0.2 to 1.0 ms, drawing script 0.4 to 2.8 ms, frames 16.7 to 17.4 ms, so about 60 fps throughout. Slowest single script call 22 ms, in the first window, which includes building the net. GPU cost not measured.
- **Line cap reached:** two windows, both at Shrink 0.2 and Bond 0.2, hit the 4,000-line limit, where the rest is left undrawn.
- He mostly used larger cells and thinner lines than the defaults (Spacing 40, Width 0.3), with the picture healing and no band for the last seven windows.

- The whole model is a `v8` script at 1280 x 720: 2,637 points, 7,731 links, a net built in the script with a new seed at each restart. The net runs past the frame, which removes the debris at the edges.
- Simulated for 1,860 frames per case: 8 to 13% cracked and 91 to 96% connected with the band. Net and drawing scripts together take 1.2 ms per frame in Node, 2.5 ms at 4,753 points. Max may be slower, as it was for the growing line.
- **The picture can do the healing.** With two slow lights and no band, cracks close under the light and re-form behind it, with no ladder look. A still picture freezes the pattern.
- Crack width varies along the line: the radius is packed into the same four color channels as the endpoints, up to 31 px. Looks right in Max (Matt, live).
- Drawn with the growing line's tents and cones, so this is a second user of that renderer.

## What already overlaps

Not checked individually against jit.fx; the survey's jit.fx check found no pattern-forming solver there. The survey's Vsynth check (2026-11-27) found no Vsynth module that is a PDE solver or a field-dynamics generator. Not checked individually against `docs/f-reference/module-inventory.md` beyond what the survey did. Related notes: `f_ca.md`, `dendrites_fractal_growth.md`.

## Gates touched

`P-pattern-gen` (reopens when Matt wants another generator).

## Open questions

- Look up the equations or phenomenon before specifying anything (everything here is from memory).
- Keep as its own idea, merge into a sibling, or drop? (Matt keeps everything for now.)

## Sources

- `phenomena_survey.md` (2026-11-27, Claude offline, from memory), and the chat of 2026-12-15 that asked for per-idea notes.
- Model memory, not checked: the phenomenon and its mechanism.
- Addition of 2026-12-21: Matt and Claude, chat (`beyond_pix.md`); object names from the installed Max 9.2.0 refpages, digests only. License: not checked. Took: idea.
- spring-network fracture: from model memory, not checked.
- Crack networks in film drying, https://arxiv.org/pdf/2603.24171, search summary 2026-12-22, main text read 2026-12-23 (subagent). License: arXiv non-exclusive. Took: idea (patterns depend on the net's geometry).
- Leung and Néda (2000), quasi-static fracture, https://arxiv.org/abs/cond-mat/0006061, search summary 2026-12-22, full text read 2026-12-23 (subagent; comparison in `.specify/f_crack/spec.md`, Sources). License: arXiv non-exclusive, assumed. Took: nothing.
