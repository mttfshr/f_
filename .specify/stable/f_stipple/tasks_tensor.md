# Tasks: f_stipple tensor inlet

_2026-12-24, Claude. Spec: `spec_tensor.md`. The module's own tasks: `tasks.md`. **Closed 2026-12-24 (T011).**_

## Phase 0: is it its own look (offline, no change to the module)
- [x] T001 Prototype, `spike/follow.py`. Stipple mixes a directionless hash with a line hash. Only the line hash is swapped, point by point: for lines in
  one of the two nearest of 16 fixed directions, or, where the tensor has no clear direction, for a second directionless hash. The mix by Aniso. stays.
- [x] T002 Numbers, `spike/follow_numbers.py` and `spike/follow_check.py`. Offline 2026-12-24 (Claude), 640 x 640:
  - **Direction (FR-003):** at most 5.0 degrees off, 2.8 on average, straight fields 0 to 175 degrees, 16 directions. 8 directions reach 10.0, 24 reach 2.7.
    Read from the strongest frequency. The gradient method in `follow_numbers.py` is biased: up to 9.5 degrees off on lines whose angle is exact. On
    rings and a turning field it reads 5.6 and 6.3, bias included.
  - **Density (FR-005):** whole-frame white moves 0.2 points at most, at Aniso. 0.5, 1 and 2. Small areas are less even: at Aniso. 1 a 16 px tile can be
    17 points off the mean.
  - **Seam:** none; 0 and 180 degrees give the same pattern. **Follow 0** matches the module's mirror to 8 bits.
- [x] T003 Stills, `spike/follow_stills.py`, output `scratch/experiments/stipple_follow/` (gitignored). Portrait, gravel, rings, beside today's Stipple, Hatch,
  and Hatch cut by the picture's tone. Seen by Claude, not yet by Matt: its own look. Tone survives and the grain wraps the form; both Hatch versions lose the
  tone. Aniso. 0.5 is grain with a lean, 1 is close to an engraving. (First written here: soft background
  gradients get lines. Wrong: those lines were a fault of the prototype's directionless hash, fixed in T006.)
- [x] T004 Matt, 2026-12-24, from the stills: "Build it", with 16 directions and the wider line spacing.

## Found on the way
- **Following needs its own line spacing.** At the default Freq. and Coarse. the line hash runs faster than the pixel grid can show at 640 (6.8 radians a pixel;
  the limit is 3.1), so the lines seen are not the lines asked for: followed that way they were 23 to 66 degrees off. The prototype caps it at 0.8 radians a pixel.
  Below the cap, Freq. and Coarse. set the spacing. At the defaults they sit on the cap, so turning them does nothing until the lines get wider than that.
- **Today's Angle has the same trouble.** At Aniso. 1 and the defaults, Angle 15 or 75 shows lines about 65 degrees away from the angle asked for; 0, 45 and 90 are
  right (offline NumPy, 640 x 640, by the biased gradient method; not looked at in Max). Not fixed: it would change existing patches.

## Phase 1: build
- [x] T005 Plan: `plan_tensor.md`.
- [x] T006 Codebox `src/f_stipple/codebox_stipple.gen`, mirror and tests. Offline 2026-12-24 (Claude): 8/8, `tests/logs/20261224-195356-offline.log`, on a 640 x 360 frame:
  - Story 2: with no tensor, or Follow at 0, all three outlets are exactly the shipped shader's (`tests/modules/stipple/codebox_before_follow.gen`), five
    settings, picture and source mode.
  - Direction: 5.6 degrees off at worst, 2.8 on average. Overall density within 2 points. 0 and 180 degrees alike; strength makes no difference.
  - **Found by the tests:** the prototype's second directionless hash drew moire lines of its own, stronger than the real ones. Now one random phase per
    pixel. Flat areas of the portrait are plain grain (`scratch/experiments/stipple_follow/portrait_shader.png`: before, after, after at Aniso. 0.5).
- [x] T007 Shader bench, `tests/modules/stipple/bench_stipple.py`, in Max 9.2.2, 2026-12-24 (Claude): 6/6, `tests/logs/20261224-195903-bench.log`.
  - No tensor, or Follow at 0: every outlet identical to the shipped shader's on the GPU, five settings, picture and source mode.
  - Following: at most 0.15% of pixels differ from the mirror; 5.6 degrees off at worst, 2.8 on average; density within 0.26 points.
  - Cost at 1080p: at most 0.83 ms following, 0.81 for the shipped shader (both upper bounds; the limit is 2).
  - Colorize and outlet 2 are right, in the shipped shader too. Reading parts of a stored vector works here, whatever the jit-gen-codebox skill says.
- [x] T008 Module built 2026-12-24 (Claude, offline; Matt: "Build the module first", the bench waits). Inlet 1 with its own vs_inState; Follow is a number box
  in the open slot of the bottom row (a depth, so a number box: spec D5); `width` and `height` from `render_dim`. Panel size unchanged. Wiring test 6/6
  (`tests/logs/20261224-195613-offline.log`); preflight 10 ok, 1 RED, 2 owed. Compared with the old
  patcher box by box: only these, and layout shifts from the new column. The render trigger is as it was.
- [x] T008b Module bench in Max, 2026-12-24 (Claude): 2/2, `tests/logs/20261224-195932-bench.log`. It loads the shipped patcher and tests bypass; it does not
  patch a tensor into inlet 1, so that cord in the real module is first tried in T009.
- [x] T009 Matt, live, 2026-12-24: "it works great -- follow is good". Follow stays at 1 by default. He did not list what he tried.
- [x] T010 Helpfile (opens with a Tensor Map on inlet 1; Follow, the outlets, the doc link), Provenance section, credit and level row for Hoskins' hash (Stipple goes
  from Green to Yellow). Reference doc, inventory, tensor doc, README row and generated pages were done with T008. Preflight 2026-12-24: 11 ok, 0 RED, 2 owed.
- [x] T011 Helpfile looks fine (Matt, live, 2026-12-24). Closed on his go the same day ("Close and push").
