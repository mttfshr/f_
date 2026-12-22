# Feature Specification: f_splitscreen

**Created**: 2026-12-18
**Status**: Built. Requirements revised 2026-12-21 (Claude, offline) to match the shipped module: Ring,
Spiral, Stripes and the Split menu changed after the first draft (`tasks.md` T081 to T092, all Matt's calls).
The first draft is in git (`git show 35df73b1:.specify/f_splitscreen/spec.md`).

**Idea note: `ideas/f_splitscreen.md`** (captured 2026-11-27 from Matt's description, with his
decisions Q1 to Q4). The four open points below were answered by Matt 2026-12-18: Fit is Reveal-only
outside Rect (D1); D2 (one angle line in Ring) was superseded 2026-12-18 — Ring has NO angle line
(T082), and the multi-ring reworks moved it to 1..24 profile-driven rings (T081/T083/T084: absolute
profile-as-radius, nested clamp; no profile -> even rings, Matt 2026-12-19); unconnected inputs are black
(D3), feather defaults to about one pixel and gap to 0 (D4). Since then the profile became a polar map (T087),
and Spiral (T091) and Stripes (T092) were added.

Divide the frame into up to four regions and show a different texture in each. The split positions
are live params — draggable, LFO-able, animatable. One module covers a plain rect split, a rotated
cross, unequal wedges, concentric rings, turning spiral arms and scrolling stripes.

## What it is for

In a chain, this is the multi-source compositor: two to four pictures on one frame with a moving
boundary between them, without hand-building masks and crossfades. The mask outlet lets a downstream
module treat each region differently (recolor one wedge, blur the ring, grade one quadrant).

## User Stories

### User Story 1 - Rect split (Priority: P1)

A user can split the frame on X, on Y, or on both, with one texture per region, and move the split
positions live.

**Why this priority**: the plain rect split is the module's core use and the simplest thing it must
do; every other mode is a generalization of it.

**Independent Test**: with Split XY and two split positions set, four quadrants each show their own
input; moving `split_x` moves the vertical boundary.

**Verify**: test: a mirror case per rect configuration against a NumPy reference -> match to float tolerance

**Acceptance Scenarios**:
1. **Given** Split X and inputs A and B, **When** `split_x` moves from 0.2 to 0.8, **Then** the left
   region grows from 20% to 80% of the width and B fills the rest.
2. **Given** Split XY and four inputs, **When** both splits are at 0.5, **Then** each input fills its
   quadrant with no gap at the boundary.
3. **Given** Split Y with only input A connected, **When** the module runs, **Then** the top region
   shows A and the bottom region is black.

### User Story 2 - Angle mode: rotated cross and wedges (Priority: P1)

A user can replace the axis-aligned lines with two lines at arbitrary angles through the pivot,
getting a rotated cross (equal wedges) or four unequal wedges, and animate the angles.

**Why this priority**: the radial split is half of what makes this more than a wipe; it shares the
same line math as Rect.

**Independent Test**: turning both angles 45° from their defaults gives the XY region map rotated by
45° about the pivot.

**Verify**: test: mirror cases for equal wedges and a single moved angle -> match

**Acceptance Scenarios**:
1. **Given** Angle mode with `angle1` 0° and `angle2` 270° (the defaults) and the pivot at center, **When** the frame
   renders, **Then** the result equals Rect XY at center (the special case holds).
2. **Given** Angle mode with Split Y and `angle1` 30°, **When** the frame renders, **Then** regions A
   and B fill the frame, split along the 30° line. (Split X does the same with `angle2`.)
3. **Given** any Angle configuration, **When** angles are animated by an LFO on `angle1`, **Then**
   the wedges rotate about the pivot with no seam artifact.

### User Story 3 - Ring mode: rings about the pivot (Priority: P2)

A user can cut between the pictures with concentric rings: evenly spaced ones, or boundaries read from a
profile picture on inlet 4.

**Why this priority**: it extends the idea to a non-line boundary; a second look rather than the core use.

**Independent Test**: with no profile, `rings` 1 and `ring_r` 0.5 give a centered disc of A with B outside.

**Verify**: test: mirror cases for even rings and for striped profiles -> match except at stripe edges

**Acceptance Scenarios**:
1. **Given** no profile, **When** `rings` is N, **Then** N even rings fill `ring_r`, A at the center, cycling
   A, B, C, D outward, with one more region beyond.
2. **Given** a profile of vertical stripes, **When** the frame renders, **Then** the stripes appear as circles,
   one profile width per `ring_r`, repeating outward; diagonal stripes appear as spirals.
3. **Given** a profile, **When** it scrolls across, **Then** the rings move in or out; scrolling it down
   rotates the shape.
4. **Given** the pivot is moved or the frame is not square, **Then** the rings follow it and stay round.

### User Story 4 - Edges: feather and gap (Priority: P2)

A user can soften each boundary and draw a visible divider line, with feather defaulting to about
one pixel so angled cuts don't alias.

**Why this priority**: visible-edge quality decides whether the splits look clean in performance;
hard angled cuts alias.

**Independent Test**: at `feather` 0 a 45° line steps stairwise; at feather ≈1 px the same line is
smooth. At `gap` > 0 a divider of the given width and color appears on every boundary.

**Verify**: manual: live look in Max at 0 and max feather and gap

**Acceptance Scenarios**:
1. **Given** an angled boundary, **When** `feather` is 0, **Then** the cut is a hard stair-step
   (allowed, the user's choice).
2. **Given** the same boundary, **When** `feather` is set to about 1 px, **Then** the stair-step
   disappears into a smooth edge.
3. **Given** any mode, **When** `gap` is 0 (default), **Then** no divider is drawn.
4. **Given** any mode, **When** `gap` > 0, **Then** a divider in the gap color covers that many pixels
   (at 1080p) on each side of every active boundary, in every mode.

### User Story 5 - Region mask outlet (Priority: P2)

A user can take a packed region mask out of the module: R marks region A's area, G region B's, B
region C's and A (alpha) region D's.

**Why this priority**: the mask is what lets downstream modules treat regions differently — the
module's value in a chain beyond plain compositing — but the composite alone is already useful.

**Independent Test**: each mask channel is 1 exactly inside its region (after feather) and 0
outside, and the four channels sum to 1 everywhere.

**Verify**: test: mirror case at default settings -> channels sum to 1, each matches its region

**Acceptance Scenarios**:
1. **Given** a four-region configuration, **When** the mask outlet is read, **Then** each channel is
   1 inside its region and 0 outside.
2. **Given** any feather, **When** the four channels are summed, **Then** the result is 1 at every
   pixel (the partition is complete).
3. **Given** the mask feeds a downstream module's mod inlet, **When** regions are graded
   differently, **Then** the grading follows the split.

### User Story 6 - Bypass and unconnected inputs (Priority: P1)

A user can bypass the module to a clean pass-through of input A, and unconnected region inputs read
as black.

**Why this priority**: the library's bypass and missing-input conventions; without them the module
misbehaves in a chain.

**Independent Test**: bypass on with any configuration, the outlet is input A unchanged; a
configuration using only inputs A and B leaves C and D black where they would show.

**Verify**: test: bypass case in the mirror; contract bench bypass check

**Acceptance Scenarios**:
1. **Given** any configuration, **When** bypass is on, **Then** out0 is input A unchanged and the
   mask outlet is neutral (all regions of A: R = 1, G = B = A = 0).
2. **Given** inputs A and B only, in Rect or Angle with Split XY or in Ring's even rings, **When** the frame
   renders, **Then** regions C and D are black. (Spiral, Stripes and a profile use only the connected pictures.)
3. **Given** nothing connected, **When** the module runs, **Then** the output is black (no crash,
   no garbage).

### User Story 7 - Spiral mode (Priority: P2)

A user can wind the regions into arms that turn by themselves (T091).

**Independent Test**: with 2, 3 or 4 pictures connected, the circle closes with no seam.

**Verify**: test: mirror and bench `test_spiral`; manual: live look

**Acceptance Scenarios**:
1. **Given** `arms` N, **When** the frame renders, **Then** each arm carries every connected picture once;
   negative N winds the other way and 0 gives circles.
2. **Given** `speed` S, **Then** the pattern turns S times a second; 0 holds it still.

### User Story 8 - Stripes mode (Priority: P2)

A user can scroll parallel bands across the frame, or read the bands from the profile inlet (T092).

**Independent Test**: with no profile, `rings` N gives N bands per frame height at `angle1`.

**Verify**: test: mirror and bench `test_stripes`; manual: live look

**Acceptance Scenarios**:
1. **Given** no profile, **Then** bands at `angle1` cycle through the connected pictures and scroll at `speed`
   stripes a second.
2. **Given** a profile, **Then** its width runs across the stripes, one width per frame height, and its
   brightness picks the picture.

## Requirements

### Functional Requirements

- **FR-001**: The module MUST provide a mode menu (`split_mode`): Rect, Angle, Ring, Spiral, Stripes.
- **FR-002**: The module MUST provide one Split menu (`split_axes`) for Rect and Angle: X, Y, XY (one line or
  two). The other modes ignore it. (Replaces the separate Axes and Lines menus, T088.)
- **FR-003**: `split_x`, `split_y` MUST be live params in 0..1 and MUST act as the pivot in every mode. The
  panel offers them as a pad and two number boxes (T089).
- **FR-004**: In Angle mode, `angle1` and `angle2` MUST set the two line angles in degrees, screen
  aspect-corrected (a stated 45° looks like 45° on any frame shape). Split X uses `angle2`'s line alone,
  Split Y uses `angle1`'s line alone. The defaults (0, 270) MUST reproduce Rect XY.
- **FR-005**: In Ring mode with no profile, `rings` (1 to 24) even rings MUST fill `ring_r` (in frame heights,
  about the pivot), with one more region beyond. No angle line crosses the rings (T082).
- **FR-006**: In Rect and Angle, region index MUST be `side(line1) + 2*side(line2)`. A lone line is always
  line1, so it uses regions A and B.
- **FR-007**: Inputs MUST map A, B, C, D in reading order (top-left, top-right, bottom-left, bottom-right at
  Rect and Angle defaults), and in cycling order in Ring (outward), Spiral and Stripes. Spiral, Stripes and a
  profile cycle through 2 to 4 pictures, by the highest connected inlet; even rings always cycle through 4.
- **FR-008**: `feather` MUST smooth every active boundary: a smoothstep on the signed distance in Rect and
  Angle, 16 samples across the boundary in the other modes. Pixels at 1080p, scaled by render height; default 1.
- **FR-009**: `gap` MUST draw a divider over that many pixels (at 1080p) on each side of every active boundary
  when > 0, colored by `gap_r`, `gap_g`, `gap_b` (messages, no panel control); default 0 (no divider).
- **FR-010**: A `fit` menu MUST offer Reveal (default) and Fit; Fit MUST remap each input to fill its region in
  Rect mode and MUST do nothing in the other modes (D1).
- **FR-011**: An unconnected region input MUST read as black (D3).
- **FR-012**: Bypass MUST drive a `bypass_gate` codebox Param (the library convention), passing
  input A and neutralizing the mask outlet.
- **FR-013**: Outlet 1 MUST be the packed region mask: R = region A, G = B, B = C, A(alpha) = D;
  channels sum to 1 everywhere.
- **FR-014**: Outputs MUST follow the render size (`render_dim`); no Width / Height controls.
- **FR-015**: Inlet 4 MUST take an optional profile picture (R channel), its brightness picking the input:
  `floor(value * n)`, n the number of pictures. Ring reads it as a polar map (across = radius, down = angle,
  T087); Stripes reads it across and along the stripes. Other modes ignore it.
- **FR-016**: Spiral MUST wind the bands by `arms` (-8 to 8) and turn them at `speed` turns a second, with no
  seam at any arm count.
- **FR-017**: Stripes MUST draw bands at `angle1`, `rings` per frame height, scrolled at `speed` stripes a second.
- **FR-018**: The panel MUST show only the controls the current mode uses (T090).

### Non-Functional Requirements

- **NF-001**: Whole-chain cost at 1080p, default settings, at or under the typical-module 2 ms line
  (constitution Constraint 7). Measured 2026-12-19: Rect default 1.12 ms, Ring 1.30, worst case (feather, gap,
  Fit) 2.82 (`tests/logs/20261219-234048-bench.log`). Spiral and Stripes were not timed.
- **NF-002**: No image state: every control acts on the next frame. The only thing that accumulates is the clock
  that turns Spiral and scrolls Stripes.
- **NF-003**: Region and mask math MUST be per-pixel in one pix pass (no CPU readback, no geometry).

## Success Criteria

1. Matt's live look: the five modes read as clean splits with moving boundaries; the mask
   steers a downstream grade.
2. Mirror match to float tolerance on every mode at three render sizes, per the verification tiers.
3. Cost at or under 2 ms at 1080p, default settings, on the cost bench.
4. Preflight Part 1 with no RED.

## Edge Cases

- One line only (Split X or Y): only inputs A and B are used; C and D are never shown.
- `split_x`/`split_y` at 0 or 1: a region collapses to zero width; the partition stays complete
  (mask channels still sum to 1).
- Angles equal (`angle1` == `angle2`): the cross degenerates to one line; regions B and C
  are empty, A and D remain. Allowed, no guard.
- `feather` larger than a region: the smoothsteps overlap; the partition must still sum to 1
  (weights renormalized, not clamped).
- `ring_r` 0: clamped to a tiny radius, so the rings collapse; the four weights still sum to 1.
- Even rings with fewer than four pictures: the unconnected ones show as black rings.
- Non-square render size: angles are aspect-corrected on screen (Q3); the ring stays circular on
  screen (a stated radius is a screen-space radius).
- Fit outside Rect: the setting is inert and the menu is hidden (D1, T090).

## Sources

- Idea note: `ideas/f_splitscreen.md` (captured from Matt's description, decisions Q1 to Q4 his).
  The line-partition math (region = side of each line), the packed-mask convention and the
  Reveal/ Fit question are the note's own proposals, not taken from a source.
- `docs/f-reference/module-inventory.md` and `docs/max-reference/jit_fx.md` (the note's overlap
  check, offline reads; the `tr.*` transition claims in the note are inferred, not verified in Max).
- The region-index and mask conventions follow the library's own (`f_rivalry`'s dominance map,
  composite-plus-mask outlets; from this repo's docs, not an external source).
- Nothing else consulted; no technique taken from training beyond the note's own content.
- T085 (Ring as a lookup of a texture row along the radius): a common polar-ramp technique,
  recalled from training; no specific source consulted.
