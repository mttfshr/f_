# Spec: f_soap (a draining soap film you can stir, tilt, blow on and pop)

_Created: 2026-12-23 (Claude, on Matt's "looks good to me -- write that spec plan and tasks", 2026-12-22). **Status: all questions answered by Matt (D1 to D6, 2026-12-23). Plan and tasks written (Claude's, not reviewed).** The four transforms are written and run in Max, with a cost test (Claude, 2026-12-23); the mirror, the script and the other six codeboxes are written and benched in Max (2026-12-24, `tasks.md` T010 to T015); the module is built and benched in Max (T016, T017); Matt's live looks passed 2026-12-25 (T018 to T020); docs, helpfile, menu and demo done the same day; waits for his go to move to stable (T026)._
_Idea note: `ideas/thin_film.md`. Script: `ideas/soap_film_spike.py`._

A film of soapy water stands in a frame. Thick parts sink, thin parts rise, and its color comes from how thick it is. It keeps
moving by itself, and it answers a stir, a tilt, a puff of air or a finger that pops a hole in it.

## Seen so far (offline; `scratch/experiments/look/soap_film.mp4`, local)

- **Matt, 2026-12-22, on this clip: "looks good to me".**
- **Numbers repeated by Claude, 2026-12-23, offline:** every limit in the script passes, and the numbers match the subagent's run.
- **It stays alive.** A minute after the last gesture it changes about 3 times as much over two seconds as the same film without weight. The existing chain has all but stopped by then.
- **Gestures show fast:** stirring, tilting, blowing and popping each change 10% of the picture within 0.2 s and 40% within 0.4 s (slowest gesture, worst of three seeds).
- **A picture can thin the film** where it is bright. It reads as contours; people are hard to recognize.
- **Bounded** for five minutes at 16 dial corners.
- **Weak by eye (a subagent's notes on its own stills):** tilt reads slowly; left alone it is busy, a little like a lava lamp; white light can look like a stock soap picture, and one yellow lamp looks least so.
- **Gaps closed 2026-12-23 (Claude, offline):** draining alone matches its law; 9:16 and square frames and 30 fps pass, after two fixes (`tasks.md` T003, T004). The clip was made before those fixes, which keep the hole's size and closing time.
- **Not tested:** Tilt or Weight moving all the time.

## Overlap check

- `f_vf_fluid` into `f_vf_advect` with a color map: the flow and the carrying. No weight, draining, new film or holes, and it nearly stops when left alone. This was the test's control.
- **Not tried:** feeding the carried thickness back into `f_vf_fluid`'s force inlet in Max. That might give weight; pop and draining would still be missing.
- `f_rt`: heavy fluid falls through light, once per drop or poured. Closest relative. It has no film that thins, no color from thickness, no holes, and its flow wraps at the edges.
- `f_vf_prism`: splits red, green and blue. No spectrum (`ideas/spectral_rainbow_colormap.md`).
- jit.fx: nothing covers thin film (`docs/max-reference/jit_fx_vs_ideas.md`, `phenomena_survey` row; not verified against Max).

## User stories

### 1. Alive with nothing patched (P1)
**Why**: a film that moves by itself is what the chain of existing modules cannot give.
**Verify**: test: limits L1 and L2 of the script on the module's own stages; manual: Matt loads it unconnected
- **Given** defaults and no input, **then** thick film sinks and thin film rises, and it is still moving after five minutes.
- **Given** Restart, **then** a fresh film, thin at the top and thick at the bottom.

### 2. Pop it (P1)
**Why**: the strongest gesture, and the one nothing else in the library has.
**Verify**: test: closes within 25% of Heal at 1, 3 and 8 s; manual: Matt pops it on a beat
- **Given** `pop x y`, **then** a black hole opens there in half a second, with a thick rim that drips.
- **Given** the time set by Heal, **then** it has closed, and the new thin film rises.
- **Given** a fifth pop while four holes are open, **then** the oldest hole is replaced.

### 3. Stir it, blow on it (P1)
**Verify**: test: limit L3; manual: Matt patches `f_vf_vortex` and `f_vf_lk` into the flow inlet
- **Given** a vecfield on inlet 1, **then** it pushes the film.
- **Given** `push x y dx dy`, **then** a soft round push at that spot, small enough to stir or wide enough to blow.

### 4. Tilt the frame (P1)
**Verify**: test: limit L3; manual: Matt turns Tilt by hand and with an LFO
- **Given** Tilt turns, **then** down changes direction, and film feeds in from the edges that now face up.

### 5. A picture warms the film (P2)
**Verify**: test: limit L7; manual: Matt patches live video
- **Given** a picture on inlet 2, **then** its bright parts thin the film, as strongly as Hold says.

### 6. Feed other modules (P2)
**Verify**: test: outlets against the mirror; manual: Matt feeds `f_vf_advect` and a color map of his own
- **Given** outlet 1, **then** it carries the thickness as gray. **Given** outlet 2, **then** it carries the flow as a vecfield.

## Requirements

- **FR-001** Inlets: 0 messages; 1 a vecfield that pushes the film (optional); 2 a picture that thins it (optional).
- **FR-002** Outlets at the render size: 0 the film in color; 1 thickness as gray; 2 the flow as a vecfield.
- **FR-003** Color is worked out from thickness by interference, not picked from a palette. Light: white, or one yellow lamp.
- **FR-004** Controls (first proposal): Light, Weight, Tilt, Drain, Feed, Heal, Hold, Push in (strength of inlet 1; message `force`), Flow out (strength of outlet 2; message `flow`), Restart.
- **FR-005** Messages: `pop x y`; `push x y dx dy` with `pushsize`; `restart`. Positions run 0 to 1 from the top left.
- **FR-006** The frame has walls. Nothing leaves one side and returns on the other.
- **FR-006a** A mask on inlet 3 walls the film in: white holds film, black is wall, and new film runs in from the shape's own edges. Nothing patched: the whole frame (Matt, 2026-12-24; built and benched the same day, T017b).
- **FR-007** Speeds are in seconds and do not change with the frame rate. A round hole is round at any frame shape.
- **FR-008** Hole edges and color bands are smooth at 1080p, with no visible grid.
- **FR-009** Bypass gives black, black and a neutral vecfield. Two instances do not affect each other.
- **NF-001** GPU cost at most 5 ms at 1080p (constitution, Constraint 7, heavy). **Holds on stand-ins: at most about 4.5 ms** (Claude, in Max, 2026-12-23, `tasks.md` T008). **The real codeboxes: about 4.8 ms** (Claude, in Max, 2026-12-24, inferred from 4.45 measured plus .3; T015); **after the cuts about 3.5, 4.1 in a square frame** (same day, T015a). **The built module, measured: 1.9 ms at 1080p, 2.8 at most (square, four holes)** (same day, T017). With the mask stage about .4 more (T017b).

## Edge cases

- **Very thin film** is nearly black, as in life. With Feed at 0 and Drain up, the film ends there. Accepted; Restart or Feed brings it back.
- **Very thick film** has bands too fine to show, so it goes pale. Feed never supplies more than a middling thickness.
- **A pop at the very edge:** half a hole. The wall does not close it early.
- **A bright, plain picture** thins everything alike. Hold sets how far that goes.
- **A steady push from inlet 1:** the walls and the film's drag keep it bounded.

## Out of scope for v1

Bubbles and curved films, several films meeting, reflections of a room, a chosen lamp color, listening to audio, sound.

## Decided

Matt, 2026-12-23, on Claude's proposals: "Agree with all six".

- **D1** The name is `f_soap`, panel name Soap.
- **D2** It opens in the one yellow lamp, black and amber. White is one menu step away.
- **D3** Outlet 1 is the thickness, outlet 2 the flow.
- **D4** Gestures are `pop` and `push` messages, plus a vecfield inlet for everything else. A small script keeps the four holes' clocks and sends numbers only; it draws nothing.
- **D5** Hold starts at 1.5, so a patched picture shows at once. It does nothing with no picture.
- **D6** It opens with the clip's settings. If it is too busy in Max, Weight comes down then.

## Gates touched

`P-pattern-gen` (Matt asked for this spec). `P-cost-over` only if NF-001 fails. D4's script sends numbers and makes no texture, so it does not settle `f_slip`'s question about a script-filled texture.

## Sources

- `ideas/thin_film.md`, `ideas/soap_film_spike.py`. Ours. The script's header lists the six papers and pages it used, each with its license and what was taken.
- `docs/f-reference/f_vf_fluid.md`, `f_rt.md`, `module-inventory.md` (search), `docs/max-reference/jit_fx_vs_ideas.md` (search), read 2026-12-23. Took: conventions, overlap, measured cost.
