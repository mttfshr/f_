# f_engrave Phase 0 spike report (T015, T016)

Offline NumPy, Claude, 2026-12-07. Nothing here has run on a GPU or in Max. No thresholds are chosen; that is T030.

Setup: 512 px, pitch 0.03 frame heights (about 15 px; the 0.012 default is about 6 px here), flat tone 0.5, fields
from `fields.py` (coherence 1, so they are also the angle-map case). Full tables: `out/*.txt`. Pictures: `out/*.png`;
`out/compare.png` shows all candidates side by side (rows: 45 degrees, rings, bend, rays, saddle).

## Result in brief

- **E (aligned kernels)** and **D (global solve)** follow every field. A, B and C each fail on a basic requirement.
- **D** is the cleanest where it works, but the exact solve is not shader work, and its GPU-style relaxation is
  ragged.
- **E with phase alignment** is near D on rings and bend by eye, has more line ends, and fits a shader (inferred).

## Numbers

Spacing CV (spread of line spacing; lower is more even), angle error in degrees, and `gap95` (longest break along a
walk, 95th percentile, in pitches; 0 = unbroken, about 5 = line ends or forks are common). Ranges are over the group.

| Candidate | F1 straight: CV / angle / gap95 | F2, F3 rings and bend | F4, F5 rays and singular | Verdict from the pictures |
|---|---|---|---|---|
| A, LIC over stripes | .04-1.0 / 0-90 / 0-1.5 | .05-.36 / 10-38 / 5 | .30-.53 / 40-44 / 3-4 | keeps the seed's direction, not the field's |
| A, LIC over noise | .13-.17 / 3-4 / 5-6 | .19-.21 / 4 / 5 | .19-.31 / 3 / 5 | follows the field; broken, woolly strokes |
| B, tone iso-lines (raw) | .20-.27 / 0-1 / 0 | .23-.35 / 1 / 0 | saddle .32 / 1 / 0 | unbroken; spacing follows the picture's contrast |
| B, normalized | .78-.96 / 0-2 / 0-.4 | .31-.94 / 1-16 / 0-6 | saddle .77 / 38 / 1.5 | worse |
| C, distance from one line | .02-.04 / 0-1 / 0-.5 | .03-.08 / 1-3 / 0-5 | .05-.52 / 11-47 / 3-5 | perfect near the seed, then ignores the field |
| D, exact solve, 65 grid | .02-.05 / 0-1 / 0 | .03 / 1 / 0 | .10-.35 / 5-6 / 5 | best; rays break into a square at the center |
| D, relaxation, 2000 sweeps | .03-.05 / 1-2 / .5-5 | .06-.08 / 2 / 5 | .09-.15 / 2 / 5 | line ends scattered even on straight fields |
| E, anchored (stateless) | .03-.04 / 0-1 / 0 | .16-.19 / 5-6 / 5 | .18-.22 / 4-5 / 5 | perfect when straight, ragged when curved |
| E, aligned, 100 sweeps | .03-.05 / 1-2 / 2-5 | .06-.09 / 1-6 / 3-6 | .08-.13 / 2-3 / 5 | smooth, a few forks and line ends |

B was not run on F4 or the wedge: no smooth picture has those level lines. C's second seed point and E's 10-sweep
variant are in the tables.

## Stability under a small shift

`stab` is 0 for no change and about 1 for lines that jump to a new position. On F1 a shift leaves the orientation
unchanged, so the zeros there say nothing.

| Candidate | Curved and singular fields |
|---|---|
| A (noise) | .01-.03 |
| B (raw) | .05-.26 (all fields; the picture itself moves) |
| C | .03-.73 |
| D, exact, solved fresh | .16-1.8 (often a full jump) |
| D, exact, started from the previous solution | .04-.22 |
| E, anchored | .18-.35 |
| E, aligned, solved fresh | .07-.53 (100 sweeps) |
| E, aligned, 3 sweeps from the previous phases | .04-.41 (rings worst) |

## Shader feasibility (inferred from the algorithm; no shader written, statements not counted)

Limits: about 250 statements per function, 450 per program, about 16 reads per stage. `f_tf_hatch` costs 5 to 12 ms.

| Candidate | Reads per stage | State | Note |
|---|---|---|---|
| A | about 49 taps; needs 3 or more passes | none | `f_tf_hatch` territory |
| B | about 5 | none | trivial |
| C | 9 per jump-flood pass, about 9 passes, plus a seed line traced on the CPU | none | |
| D exact | not a shader: sparse eigen-solve (about 0.03 s at a 65 grid in scipy) | previous solution | CPU path in Max untested |
| D relaxation | 5 per sweep, hundreds of sweeps | solution texture | quality not good enough as tested |
| E aligned | draw: 9 kernels plus own tensor, about 10; align: 8 neighbors per sweep | one small phase texture (34 x 34 here) | one sweep per frame would settle over about 100 frames |

9 kernel taps give the same figures as 25 (`out/e_followups.txt`).

State conflicts with the preliminary gate T005 (prefer stateless): D and aligned E both need it. The reason is
measured: without alignment E is ragged on curves, and a fresh D solve jumps.

## T016: the geometric caveat

Confirmed. Rays cannot be both radial and evenly spaced without lines splitting. Every method that does follow F4
has CV .12 or more there, against .09 or less for D exact and aligned E on rings and bend. Recommendation (Matt
decides at T030): apply SC-002 (even spacing) to F1 to F3 only, and judge F4 and F5 by eye.

## Not measured

- Tone other than flat 0.5 (ramp, 0 and 1). D and E produce a phase, so width-by-tone applies as in T006; A and C
  draw thresholds the same way but this was not run.
- Finer pitch. At 0.012, E's phase grid is about 85 x 85 and may need more than 100 sweeps; D needs a finer grid.
- A coherence below 1, noisy or real-image tensors, and continuous motion over many frames.
- D's special interpolation at forks (paper sec. 4.3); a coarse-to-fine solver for D; the cause of the F4 square.

## Recommendation

Take **aligned E** forward, if state is acceptable. The next step would be a longer NumPy run of E on moving and
real-image fields at the 0.012 pitch, before any shader. If the ragged forks are not acceptable in the pictures,
the remaining option is D with a CPU solve, which is a different kind of module. Otherwise park.
