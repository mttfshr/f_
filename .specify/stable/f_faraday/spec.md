# Spec: f_faraday (a shaken surface you play by pitch and loudness)

_Created: 2026-12-22 (Claude, on Matt's "write up the spec for all three"). **Status: closed 2026-12-24 on Matt's go. All questions answered by Matt (D1 to D5). Plan and tasks written the same day (Claude's, not reviewed). Built and benched in Max 2026-12-24; Matt, live, the same day: "looks pass -- defaults are good as is".**_
_Idea note: `ideas/faraday_waves.md` (test and numbers). Relative: `ideas/f_swift.md`._

Shake a liquid and standing waves appear: stripes, squares or hexagons. Here pitch sets how fine the pattern is and loudness
sets how strongly it stands. Below a threshold the surface is flat.

## Seen so far (offline; `scratch/experiments/look/faraday_played.mp4`, local)

- **Matt, 2026-12-22, on this clip and two others: "these are all outstanding".**
- **Fast enough to play:** a pattern appears in 0.2 s, a new pitch takes over in under 0.5 s and is fully formed within 1.4 s, and silence flattens it in 0.8 to 1.3 s.
- **Playable moves:** a minor third or an octave of pitch, loudness in any direction, both pattern dials. Not a quarter tone.
- **Pattern types take time:** at low pitch and moderate loudness, squares and hexagons agree on four starts at 20 s, not at 8 s. At high pitch they stay mixed. While notes move it is a disordered checkerboard.
- **Bounded** for five minutes at 32 dial corners.
- **A picture can set the loudness from place to place,** so waves stand only where it is bright. Looked at, not measured.
- **Not tested:** GPU cost, real audio, runs over five minutes.

## Overlap check

- `f_chladni`: a fixed figure chosen by note. It has no seams, history or growth. This settles, tears and reorganizes.
- `f_wave_field`: ripples that die away. This stands for as long as it is driven.
- `f_swift` (idea, not built): nearly the same equation. This spec would cover most of it (D2).
- `f_gs` with a picture on its map: also patterns placed by a picture. Not compared.
- jit.fx and Vsynth: nothing of this kind found, per the idea note's survey.

## User stories

### 1. Play it like an instrument (P1)
**Why**: pitch and loudness as the way in is what sets this apart.
**Verify**: test: `ideas/faraday_spike.py` limits (pattern within 1.5 s, new pitch within 2 s, flat within 2 s) on the module's own solver; manual: Matt plays notes into it
- **Given** silence, **when** a note begins, **then** a pattern stands within half a second.
- **Given** a higher note, **then** the pattern becomes finer, and the old size gives way to the new.
- **Given** the note stops, **then** the surface goes flat within two seconds.

### 2. Alive with nothing patched (P1)
**Verify**: manual: Matt loads it unconnected
- **Given** defaults and no input, **then** a pattern is standing within two seconds and sways gently.

### 3. Choose the pattern (P1)
**Verify**: test: at low pitch and moderate loudness, squares and hexagons on four starts at 20 s; manual: Matt turns both dials
- **Given** Square rises, **then** stripes turn into squares.
- **Given** Skew rises, **then** dots in a hexagonal layout take over.
- **Given** any pair of settings, **then** it stays bounded.

### 4. Place it with a picture (P2)
**Verify**: test: pattern strength inside bright areas against outside (limit set before the run); manual: Matt patches live video
- **Given** a picture on inlet 1, **then** waves stand where it is bright and the rest is calm.

### 5. Drive other modules (P2)
**Verify**: test: the vecfield matches the height's slope; manual: Matt feeds `f_caustic`
- **Given** outlet 1, **then** it carries the surface's slope, as `f_wave_field` does.

## Requirements

- **FR-001** Inlet 0: control messages. Inlet 1: picture that sets local loudness (optional).
- **FR-002** Outlets at the render size: 0 height as a gray picture; 1 slope as a vecfield.
- **FR-003** `note` (MIDI) and `amp` messages, the same as `f_chladni`, plus `hz`. A single pitch follower could later drive both modules.
- **FR-004** Waves across the frame grow with pitch by the test's rule (7 at 110 Hz). Waves are the same size across and down at any frame shape.
- **FR-005** A rise in loudness jolts the surface, so quick notes show.
- **FR-006** Controls (first proposal): Pitch, Loudness, Square, Skew, Sway (gentle to a full up-and-down flip), Speed, Restart.
- **FR-007** The flip rate is chosen, not the sound's true rate, which is far too fast to show.
- **FR-008** Growth is timed in seconds, not frames.
- **FR-009** Bypass outputs black and a neutral vecfield. Two instances do not affect each other.
- **NF-001** GPU cost at most 5 ms at 1080p (constitution, Constraint 7, heavy). **At most 3.8 ms, summed from single stages (Claude, in Max, 2026-12-24, T011);** the whole module adds 1.9 ms a frame, two copies 5.5 (Claude, in Max, 2026-12-24, T016). Written before that: two steps per frame, each with several transforms. `f_ks` takes 2.39 ms per frame (from the `f_swift` note).

## Edge cases

- **Highest pitches:** the grid is 256 across, so the finest waves have few points each. The top of Pitch is 880 Hz; above about 200 Hz patterns stand but mix types (tested and accepted 2026-12-23).
- **Fine detail in a picture:** waves cannot follow detail finer than themselves. At 110 Hz (7 waves) a picture with about 6 blobs across gave bright parts 3.6 times the dark, against a limit of 5; 4 blobs or fewer pass, or nearly (4.7), and higher notes follow finer detail (Claude, offline, 2026-12-24; the spike agrees).
- **Loudness right at the threshold:** the pattern grows slowly. Accepted; it is the nature of a threshold.
- **Fast notes:** no neat pattern, by design. The disordered state is part of the look.
- **Wrapping edges:** the surface wraps, so a pattern leaving one side returns on the other.

## Out of scope for v1

Listening to audio directly, the two-tone quasi-crystal (it needs tens of seconds and formed on 2 starts of 4), color, 3D
rendering, round or walled containers.

## Decided

Matt, 2026-12-22, on Claude's proposals for `f_orbit`, `f_faraday` and `f_slip`: "Agree with all".

- **D1** The name is `f_faraday`, panel name Faraday.
- **D2** Its own module. `f_swift` stays an idea, and only what this leaves out remains there.
- **D3** A gentle sway by default, with Sway reaching the full flip.
- **D4** v1 takes `note` and `amp` messages and does not listen to audio.
- **D5** Unpatched: a held low note, squares, gently swaying.

## Gates touched

`P-pattern-gen` (Matt asked for this spec). `P-chladni-audio` is related but not reopened (D4).

## Sources

- `ideas/faraday_waves.md`, `ideas/faraday_spike.py`, `ideas/f_swift.md`. Ours.
- `docs/f-reference/f_wave_field.md` and `f_chladni.md` (in part), read 2026-12-22. Took: conventions, overlap.
- Square Patterns and Quasi-patterns in Weakly Damped Faraday Waves (Wenbin Zhang, Jorge Viñals, Phys. Rev. E 53, 1996), https://arxiv.org/abs/patt-sol/9603005, read 2026-12-23 (subagent). License: arXiv's assumed license, no open one stated. Took: idea. Squares win for short waves on a thin liquid; its surface equation has a term shaped like our slope term. Its own model is different.
- Two-frequency forced Faraday waves (Mary Silber, Chad M. Topaz, Anne C. Skeldon, Physica D, 2000), https://arxiv.org/abs/nlin/0002041, read in part 2026-12-23 (subagent). License: as above. Took: nothing. With a single tone the terms like Skew's drop out.
- A Simple Model for Faraday Waves (John Bechhoefer, Brad Johnson, Am. J. Phys., 1996), https://arxiv.org/abs/patt-sol/9605002, read in part 2026-12-23 (subagent). License: as above. Took: formula (waves answer at half the drive's rate).
- Capillary wave, https://en.wikipedia.org/wiki/Capillary_wave, and Swift-Hohenberg equation, https://en.wikipedia.org/wiki/Swift%E2%80%93Hohenberg_equation, read 2026-12-23 (subagent). License: CC BY-SA 4.0. Took: formula. Rate squared goes with wave number cubed, so size follows pitch to the 2/3.
- Skew term giving hexagons: a search summary of Laurette Tuckerman's lecture notes, 2026-12-23; page not opened.
- Slope term giving squares above Square .75: worked out here (two crossed waves damp each other 2/3 as much as each damps itself, against 2 for the plain cubic), and seen in the mirror. No source found that says it.
