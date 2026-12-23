# Spec: f_epaper (a picture on a display that only redraws what changed; working name)

_Created: 2026-12-22 (Claude, on Matt's "write the spec for all three"). **Status: draft, with a plan and tasks written the same day (`plan.md`, `tasks.md`). Nothing built or run in Max; Matt has not judged the look. D1 to D5 are Claude's proposals.**_
_Idea note: `ideas/e_paper.md`. Offline tests: `ideas/picture_materials_spike.py`, `ideas/picture_materials_followup.py`._

Pigment stays where it was last pushed. A few times a second the module looks for places that changed and pushes the pigment there
for a short time. If the push is too short the pigment stops partway, so every move leaves rings and every scene leaves a ghost,
until something passes over it or the whole panel is refreshed.

## Seen so far (Claude, offline NumPy, 320 x 180, one made-up clip)

- **Not a filter:** simple filters explain 49% (limit 80%).
- **Not a chain we have:** the closest rival, a threshold followed by separate attack and release as in `f_dynamics`, explains at most 49% at its best settings. Holding frames at five a second explains 30%.
- **The ghost is unfinished driving.** Two seconds after a cut to black, the contrast left is about 0.30 to 0.33 at Drive 1 to 3, 0.26 at 5, 0.09 at 8 and none at 12 (no grain, pushes timed in seconds; corrected 2026-12-22, `spike/time_and_noise.py`; the first figures had grain on).
- **A full refresh removes all of it.**
- **Grain is optional.** Without it the rivals above do no better (49% again), and it looks cleaner: thin rings and flat gray discs. Busy pictures still come out speckled (Claude, from stills).
- **Cheap:** one step per frame. The panel reads no neighbors; the picture is read as a 3 x 3 mean.
- **Video noise erases ghosts** if read raw: noise of 0.06 per texel takes the ghost from 0.26 to 0.06 in 10 s. The 3 x 3 mean stops that and thickens the rings (`plan.md` P-8).

## Overlap check

- `f_dynamics`: a pixel always moves toward its target. Here it stops when its push runs out, wherever it is.
- `f_halftone`, `f_stipple`: two tones, but no memory.
- jit.fx: nothing with timed, partial updates (`ideas/gap_area_module_ideas.md`).

## User stories

### 1. Scenes leave ghosts (P1)
**Why**: this is the effect.
**Verify**: test: mirror, contrast left after a cut at each Drive setting; manual: Matt, with a live picture
- **Given** a short Drive and a cut, **then** the old scene stays as gray until something changes over it.
- **Given** a long Drive, **then** the same cut leaves almost nothing.
- **Given** a still picture, **then** nothing moves once the pushes run out.

### 2. Refresh it (P1)
**Verify**: test: contrast left after a refresh onto black is 0; manual: Matt judges the flash
- **Given** `refresh`, **then** the panel clears every ghost and shows the current picture.
- **Given** Auto Refresh at N updates, **then** it does so every N updates; at 0, never.

### 3. It does something with nothing patched (P1)
**Verify**: manual: Matt loads it unconnected
- **Given** no input, **then** the default picture (D3) leaves rings on the panel.

### 4. Play it (P2)
**Verify**: test: both ends of every control, output within 0 to 1; manual: Matt plays it
- **Given** Rate changes, **then** updates come more or less often and the rings sit closer or further apart.
- **Given** Sensitivity is low, **then** slow changes are ignored and parts of the picture go stale.

## Requirements

- **FR-001** Inlet 0: control messages. Inlet 1: picture (optional), read as brightness.
- **FR-002** Outlet 0: the panel, gray, at the render size.
- **FR-003** Each texel keeps four values in float32: pigment level, target, pushes left, and the brightness it last answered.
- **FR-004** At each update, a texel whose brightness moved by more than a small amount since it last answered (a higher Sensitivity makes that amount smaller), and which is not being pushed, takes a new target (light or dark by Threshold) and a fresh set of pushes.
- **FR-005** Each push moves the pigment toward its target, slowest near the ends, and stops at 0 and 1. With no pushes left it does not move at all.
- **FR-006** Updates are timed in seconds, not frames, so the look does not change with frame rate.
- **FR-007** Controls (first proposal): Drive (pushes per update, the main dial), Rate (updates per second), Threshold, Sensitivity, Grain (uneven pigment, default 0), Auto Refresh, Refresh.
- **FR-008** Bypass passes the picture through; the panel keeps its state.
- **NF-001** At most 2 ms at 1080p (constitution, Constraint 7, typical). Not measured.

## Success criteria

1. Mirror reproduces the ghost-against-Drive figures above at the shipped constants.
2. Codebox bench matches the mirror from the same start.
3. Matt watches it with a real clip and does not call it a retro filter.

## Edge cases

- Changes faster than Rate are missed between updates: wanted.
- A slow fade never crosses Sensitivity in one update, but it does in total, since each texel remembers the brightness it last answered.
- Video noise near Threshold could make texels flip at random. Sensitivity should stop it; not tested with real video.
- A change of render size starts from a refresh.

## Out of scope for v1

Color pigment, gray targets (v1 aims only for light or dark), real waveform tables, temperature.

## Proposed, for Matt

- **D1** Name: `f_epaper`, panel name E-Paper. Or `f_pigment`, which promises less imitation of a device.
- **D2** Grain off by default. Matt avoids stock retro looks, and the ghosts are the point.
- **D3** With nothing patched, use two orbiting lights with sharper edges and a faster lap than `f_meander`'s; its own leave only about 3% of the panel gray.
- **D4** Refresh goes straight to the picture. A black and white flash first, as real panels do, could be a switch later.
- **D5** Threshold only, no dithering inside. A picture can be dithered before it arrives.

## Gates touched

None. It needs a menu family (Matt's); Color / Tone is proposed.

## Sources

- Idea note: `ideas/e_paper.md`, with its Sources list. Took: mechanism, measurements.
- Web search, 2026-12-22, result summaries only, no document opened: electrophoretic displays, partial updates and ghosting, among them https://patents.google.com/patent/US11557260 and https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/9483981. License: patents, not checked. Took: idea (partial updates drive only changed pixels, short drives leave ghosts, a full refresh clears them). No waveform, table or constant was taken. These patents cover driving real displays; whether any claim could reach a picture effect was not checked.
- The push curve and all constants: ours, set by eye in the offline test.
