# Tasks: f_stipple tensor inlet

_2026-12-24, Claude. Spec: `spec_tensor.md`. The module's own tasks: `tasks.md`._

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
  tone. Aniso. 0.5 is grain with a lean, 1 is close to an engraving. Soft background gradients count as a direction and get lines.
- [ ] T004 **STOP: Matt looks at the stills and says build or not** (spec, success criterion 1).

## Found on the way
- **Following needs its own line spacing.** At the default Freq. and Coarse. the line hash runs faster than the pixel grid can show at 640 (6.8 radians a pixel;
  the limit is 3.1), so the lines seen are not the lines asked for: followed that way they were 23 to 66 degrees off. The prototype caps it at 0.8 radians a pixel.
  Below the cap, Freq. and Coarse. set the spacing. At the defaults they sit on the cap, so turning them does nothing until the lines get wider than that.
- **Today's Angle has the same trouble.** At Aniso. 1 and the defaults, Angle 15 or 75 shows lines about 65 degrees away from the angle asked for; 0, 45 and 90 are
  right (offline NumPy, 640 x 640, by the biased gradient method; not looked at in Max). Not fixed: it would change existing patches.

## Phase 1: build (only after T004)
- [ ] T005 Plan: how an empty inlet is told apart, the spacing cap, non-square frames, the Follow number box.
- [ ] T006 Codebox, mirror and tests; story 2 (nothing changes for existing patches) first.
- [ ] T007 Bench: against the mirror, and cost at 1080p (NF-001, 2 ms).
- [ ] T008 Module, panel, contract bench.
- [ ] T009 Matt's look: a face, live video, Angle with a tensor connected.
- [ ] T010 Reference doc, helpfile, README row and generated pages; preflight; close.
