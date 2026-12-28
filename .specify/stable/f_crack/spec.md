# Spec: f_crack (a drying film that cracks and heals)

_Created: 2026-12-22 (Claude, on Matt's "write the spec, plan and tasks where those are missing"). **Status: all questions answered by Matt (D1 to D7). Plan and tasks written the same day (Claude's, not reviewed). Built as a module and benched in Max 2026-12-23 (`tasks.md`); Matt's look at the finished module is owed (T014, T015).**_
_Idea note: `ideas/cracks_craquelure.md` (tests and numbers, not all repeated here). Code: `.specify/cracks/spike/`. Line drawing: `ideas/beyond_pix.md`._

A thin film dries, shrinks and cracks. Cracks run, join and widen, and close again wherever the film is wetted. A picture can do
the wetting, so its light heals and its dark parts break.

## Seen so far

- **Matt, live in Max, 2026-12-22: "the looks pass -- it's really great".** This is the only one of the day's new ideas without a spec that has already run in Max.
- **Speed in his run** (read by Claude from the patch's log, ten 30 s averages): the film takes 0.2 to 1.0 ms a frame and the drawing script 0.4 to 2.8 ms, at about 60 fps throughout. One call took 22 ms, in the window that includes building the film.
- **He mostly used** larger plates and thinner cracks than the patch's defaults (Spacing 40, Width 0.3), with the picture healing and no wet band.
- **Offline:** dark areas crack 3.7 to 5.0 times as much as bright; about 95% of crack length is connected; crack directions do not follow the net underneath.
- **The picture can do the healing:** cracks close under a slow light and form again behind it. A still picture freezes the pattern.
- **Line limit reached** in two windows, at the strongest Shrink and Bond: past 4,000 pieces the rest went undrawn.
- **Not tested:** GPU cost, other frame shapes, live video, two copies in one patch, long runs in Max.

**Hits, offline 2026-12-22** (Claude; `.specify/cracks/spike/hit.js`; 12 hits a case; clip `scratch/experiments/look/crack_hit.mp4`, local). **Matt, 2026-12-23, on the clip: "Keep it as a dent".**

- **On a cracked film a hit shatters the spot and does not run.** It shows in under 0.2 s, but new cracks stop at the nearest old one: they reach twice the hit's radius in 2 of 12 (limit 10).
- **Close the film with `wet`, hit it half a second later, and it does run:** 10 of 12 reach twice the radius, in at least 3 directions in 12 of 12. This case was added after the first run. By 1 s other cracks are back and the effect is mostly lost.
- **Best way to hit:** a weakness that runs outward from the point in 0.25 s ("ring"). Pushing the surface outward ("dent") looks more like a star. Simply weakening a circle, the plan's first idea, is the weakest.
- **The dent by itself (numbers rerun 2026-12-23, Claude, offline).** The two lines above are the ring's. Half a second after `wet` the dent reaches twice the radius in 9 of 12 and 3 directions in 9 of 12, just under the limit of 10. One every half second stays within the limit (1.89, where the ring missed). It shows as fast, and also shatters the spot on a cracked film (2 of 12). A little more strength is the first thing to try in Phase 1 (inferred).
- **In the module's script (2026-12-23, Claude, offline)** the dent is 1.25 times as strong: 3 directions in 11 of 12, twice the radius in 7 of 12, 1.7 times normal with one every half second. At 1.5 times the star is no longer and the last figure passes 2 in one film of three.
- **`wet` works:** closed at once, back to 80% in 1.8 to 2.9 s.
- A ring every half second for 30 s stays bounded, with cracks at 2.15 times normal (limit 2, a near miss). Hits under a light do little.

## Overlap check

- `f_ca` has a river rule that makes branching networks on a grid; they do not widen, close or carry tension.
- `f_meander` and `f_branch` (planned): lines that grow. These break. Same drawing.
- `f_masonry`, and Voronoi-style cells: a fixed layout of joints, with no history.
- `P-foam`: foam is on hold; this went ahead instead (Matt, 2026-12-22).
- jit.fx and Vsynth, checked 2026-12-23 (Claude, a word search of `jit_fx.md`, `jit_fx_vs_ideas.md` and the Vsynth `module-inventory.md` for crack, craquelure, fracture, shatter and voronoi): no crack module. The nearest is jit.fx `ge.pattern`, whose Voronoi and Delaunay modes draw a fixed layout with no history.

## User stories

### 1. A film that keeps cracking and healing (P1)
**Why**: this is the look Matt passed.
**Verify**: test: the limits of the offline test on the module's own script (at least 70% of crack length connected, directions independent of the net; under a moving picture still changing after five minutes); manual: Matt loads it unconnected
- **Given** nothing patched, **then** cracks have formed within five seconds, then the film settles and holds until it is played (Hit, Wet, Restart, a control) or a picture is patched.
- **Given** a crack opens, **then** it widens as the plates beside it pull away.

### 2. Let a picture heal and break it (P1)
**Verify**: test: dark areas crack at least 3 times as much as bright; manual: Matt patches live video
- **Given** a picture on inlet 1 and Heal on, **then** cracks close where it is bright and form where it is dark.
- **Given** Steer on, **then** dark parts of the film are weaker, so cracks follow them.
- **Given** a still picture, **then** the pattern settles and holds.

### 3. Play it (P1)
**Verify**: test: each move seen within 0.5 s (10% different from an untouched twin) and 40% within 3 s, or reported as slow; manual: Matt rides Shrink and hits it
- **Given** Shrink rises, **then** more cracks open and the open ones widen.
- **Given** `hit x y`, **then** the film breaks around that point and cracks run out from it, best on a film just closed with `wet` ("Hits", above).
- **Given** `wet`, **then** the whole film closes and dries again from there.

### 4. Drive other modules (P2)
**Verify**: test: outlet 1 points away from open cracks and matches the film's own points; manual: Matt drives another module with it
- **Given** outlet 1 into a vecfield module, **then** the cracks tear, push or gather what that module works on.

## Requirements

- **FR-001** Inlet 0: control messages. Inlet 1: picture (optional), read as brightness.
- **FR-002** Outlets, at the render size: 0 the cracks, white over black with soft edges and varying width; 1 the pull as an f_vecfield (D8); 2 the flow along the cracks, an f_vecfield; 3 a flash where a crack has just opened.
- **FR-003** Sizes are shares of the frame height. A change of frame shape starts over; a change of render size does not.
- **FR-004** Controls (first proposal; ranges from the patch):

| Control | Range | Default | What it does |
|---|---|---|---|
| Shrink | 0 to 0.2 | 0.1 | How far the film pulls in as it dries |
| Bond | 0.01 to 0.2 | 0.1 | How firmly it holds to the surface: more gives more, smaller plates |
| Dry | 0 to 1 | 0.5 | How quickly wet film dries and pulls again |
| Run | 0.3 to 1 | 0.5 | How easily a crack goes on from its end: low runs far, 1 leaves scattered dashes |
| Spacing | 16 to 60 | 40 | Size of the film's grain. Changing it starts over |
| Width | 0.1 to 3 | 0.3 | Line width |
| Level | 0 to 1 | 0.5 | Brightness where the picture changes from breaking to healing |
| Gain | -4 to 4 | 1 | Strength of the field on outlet 1; below 0 it points toward the cracks |
| Reach | 2 to 60 | 20 | How far from a crack the flow and the flash are felt, in 720ths of the frame height |
| Fade | 0.05 to 5 s | 0.5 | How long the flash lasts |
| Heal, Steer | toggles | on, off | Story 2 |

- **FR-005** Messages: `hit x y`, `wet`, `restart`. Positions run 0 to 1.
- **FR-006** Drying and healing are timed in seconds, not frames. The patch counts frames.
- **FR-007** The number of line pieces is capped (D5). At the cap the thinnest cracks are left out first, and the panel says so.
- **FR-008** The picture is read back from the GPU, so the film answers a frame or more late.
- **FR-009** Bypass outputs black (0, 3) and the zero field (1, 2), and stops the film. Two instances do not affect each other.
- **NF-001** Film and drawing scripts together: at most 4 ms a frame at the defaults, in Max. Met in the scratch patch.
- **NF-002** GPU cost at most 5 ms at 1080p (constitution, Constraint 7, heavy). Not measured.
- **NF-003** The line drawing is shared with `f_meander` and `f_branch`, whichever is built first.

## Edge cases

- **Restart:** building the film can take a visible moment (22 ms once). It must not drop the sound or other modules' frames for longer.
- **A very bright picture:** heals everything, so the outlet goes black. A dark one cracks and then holds still. Level is the way out.
- **Bond and Shrink both at the top:** reaches the line cap.
- **Healed links** get a new random strength, so a crack does not always return to the same place.

## Out of scope for v1

Filled plates or one color per plate (`P-foam` waits on that), curling edges, shading, mineral dendrites, sound.

## Decided

Matt, 2026-12-22, on Claude's seven proposals: "Agree with all seven".

- **D1** The name is `f_crack`, panel name Crack.
- **D2** The picture heals it, on by default. The wet band was an extra that started at 0; **removed 2026-12-23 (Matt: "we don't need the band").**
- **D3** With nothing patched, two slow lights healed it, as in `f_meander` and `f_branch`. **Reversed 2026-12-23 (Matt, after seeing it: "Remove the lights"): it cracks once and holds.**
- **D8** What it is for (Matt, 2026-12-23, live): the look is "too -- plastic or something"; the point is not to look like cracks but to "drive other phenomena with these lines", so it needs a vecfield or tensor field output. Which one is open: see "Field output".
- **D4** The second outlet is wetness, so another module can tint the plates. **Replaced 2026-12-23 by the pull vecfield (D8).**
- **D5** Up to 6,000 line pieces if the drawing holds 60 fps; 4,000 if not.
- **D6** Defaults are the larger plates and thin lines Matt settled on (Spacing 40, Width 0.3).
- **D7** `hit x y` is in v1 if an offline test shows it plays well. Settled 2026-12-23 (Matt): it stays, as a dent: the surface is pushed outward from the point and springs back within 0.25 s.

## Field output (Matt, 2026-12-23: "Build it")

Measured 2026-12-23 (Claude, offline, settled films, 6 runs at 3 settings; not in Max):

- **Pull** (how far each point has moved), as an f_vecfield: beside a crack it points away from it at 89 to 94% of points; elsewhere it is 55 to 60% as strong. Median 6 px of 720 at the defaults, so it needs a gain. **Recommended first,** as outlet 1 in place of wetness.
- **Tension,** as a raw tensor: runs along the nearest crack at 65 to 73% of points (chance 50%). Fewer consumers. A field along the lines would be better built from the crack directions.
- A settled film does not move at all, so neither does its field.
- **As built (2026-12-23, Claude; checked in Max the same day, T024):** outlet 1 is the pull in shares of the frame, times 24, times Gain (-4 to 4, default 1), cut at full strength. Below 0 it points toward the cracks. It covers the whole frame and flips at each crack. A few cracks have shut again in the film itself, and there the field does not flip.
- The net leaves out triangles in its sparsest spots (up to about 40 in a frame at Spacing 20). The film is unchanged, since Matt passed its look; the field is carried across them.

## Flow and flash (Matt, 2026-12-23)

After the pull field: "let's call this good for now, but something feels missing". Of Claude's three guesses (it stops; nothing runs along the lines; the moment of breaking is lost) Matt answered "it's 2 and 3". Built the same day (Claude; checked in Max the same day, T029):

- **Outlet 2, flow:** an f_vecfield along the cracks, the way each one ran when it opened: out of what was cracked already, into new film; where two meet, into the older one. So it needs no arbitrary sign. Where two cracked links meet it runs through in 75 to 84% of places (3 films). It stays on in a settled film.
- **Outlet 3, flash:** white around a crack that has just opened, falling to 1/e in Fade seconds. Dark in a settled film.
- Both fade to nothing Reach away from the line. They come from the line mesh already drawn, so there is no third mesh.
- Gain sets both fields; below 0 the flow runs backward.
- The first guess (it stops) was not chosen: an unpatched film still settles and holds.

## Gates touched

- `P-pattern-gen` (Matt chose cracks, 2026-12-22). `P-foam` stays on hold.
- The codebox-first rule: a network kept as a list and drawn as a mesh is its fourth exception. The film itself is computed in the same script; the exception's wording covers that.

## Sources

- `ideas/cracks_craquelure.md` and its Sources; `.specify/cracks/spike/`. Ours.
- `.specify/stable/f_meander/spec.md`, `ideas/beyond_pix.md`, `.specify/constitution.md` (in part), read 2026-12-22. Took: form, drawing route, conventions.
- Breaking a net of springs, and building it from triangles: from model memory. Checked afterward against the next paper.
- Pattern formation and selection in quasi-static fracture (Kwan-tai Leung, Zoltan Neda; Phys. Rev. Lett. 85, 662, 2000), https://arxiv.org/abs/cond-mat/0006061, full text read 2026-12-23 by a subagent. License: arXiv non-exclusive, assumed. Took: nothing (read after the film was written). Same family as ours: blocks joined by springs on a surface that holds them, pulled tight, breaking past a limit. Differences: theirs slip on the surface where ours are held by springs; their limits are the same everywhere and fall over time where ours are random; their net is regular, and they say it limits the crack angles, ours was irregular already (idea note, 2026-12-21). Plate size there grows with film thickness times the ratio of the breaking limit to the slipping limit; a firmer hold giving smaller plates agrees with our Bond.
- Algorithms for generating planar networks simulating hierarchical patterns of cracks formed during film drying (Tarasevich, Eserkepov, Burmistrov; Phys. Rev. E 114, 014314, 2026), https://arxiv.org/abs/2603.24171, main text read 2026-12-23 by a subagent, appendix not. License: arXiv non-exclusive. Took: nothing. Three ways to draw such networks by geometry, with no forces; its introduction notes that spring nets take on the shape of their grid.
- Neither paper has healing, or a rule that weakens the link beside a break: Leung and Neda get that from the pull itself.
- "A link beside a break is weaker" (Run) is ours.
