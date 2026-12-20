# Feature Specification: f_splitscreen

**Created**: 2026-12-18
**Status**: Draft

**Idea note: `ideas/f_splitscreen.md`** (captured 2026-11-27 from Matt's description, with his
decisions Q1 to Q4). The four open points below were answered by Matt 2026-12-18: Fit is Reveal-only
outside Rect (D1); D2 (one angle line in Ring) was superseded 2026-12-18 — Ring has NO angle line
(T082), and the multi-ring reworks moved it to 1..24 profile-driven rings (T081/T083/T084: absolute
profile-as-radius, nested clamp; no profile -> even rings, Matt 2026-12-19); unconnected inputs are black
(D3), feather defaults to about one pixel and gap to 0 (D4).

Divide the frame into up to four regions and show a different texture in each. The split positions
are live params — draggable, LFO-able, animatable. One module covers a plain rect split, a rotated
cross, unequal wedges, and an inner disc against an outer ring.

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

**Independent Test**: with axes XY and two split positions set, four quadrants each show their own
input; moving `split_x` moves the vertical boundary.

**Verify**: test: a mirror case per rect configuration against a NumPy reference -> match to float tolerance

**Acceptance Scenarios**:
1. **Given** axes X and inputs A and B, **When** `split_x` moves from 0.2 to 0.8, **Then** the left
   region grows from 20% to 80% of the width and B fills the rest.
2. **Given** axes XY and four inputs, **When** both splits are at 0.5, **Then** each input fills its
   quadrant with no gap at the boundary.
3. **Given** axes Y with only input A connected, **When** the module runs, **Then** the top region
   shows A and the bottom region is black.

### User Story 2 - Angle mode: rotated cross and wedges (Priority: P1)

A user can replace the axis-aligned lines with two lines at arbitrary angles through the pivot,
getting a rotated cross (equal wedges) or four unequal wedges, and animate the angles.

**Why this priority**: the radial split is half of what makes this more than a wipe; it shares the
same line math as Rect.

**Independent Test**: with both angles at 45° and 135°, the result equals the XY case rotated by
45° about the pivot.

**Verify**: test: mirror cases for equal wedges and a single moved angle -> match

**Acceptance Scenarios**:
1. **Given** Angle mode with `angle1` 0° and `angle2` 90° and the pivot at center, **When** the frame
   renders, **Then** the result equals Rect XY at center (the special case holds).
2. **Given** Angle mode with `angle1` 30° and `angle2` 210° (one line, both sides), **When** the
   frame renders, **Then** two regions fill the frame split along the 30° line.
3. **Given** any Angle configuration, **When** angles are animated by an LFO on `angle1`, **Then**
   the wedges rotate about the pivot with no seam artifact.

### User Story 3 - Ring mode: inner disc against outer ring (Priority: P2)

A user can split the frame into an inner disc and an outer ring around the pivot, and — for four
regions — combine the ring boundary with one angle line so the disc and the ring are each split in
two.

**Why this priority**: the ring split extends the idea to a non-line boundary; it is a second look
rather than the core use.

**Independent Test**: with the angle line off, `ring_r` 0.5 and pivot at center give a centered disc
of A inside a ring of B.

**Verify**: test: mirror cases for disc/ring alone and disc/ring crossed with the angle line -> match

**Acceptance Scenarios**:
1. **Given** Ring mode with the line off, **When** `ring_r` is 0.5 and the pivot centered, **Then**
   a centered disc of input A (inside) and B (outside), boundary soft per `feather`.
2. **Given** Ring mode with the line on at angle `a1`, **When** the frame renders, **Then** the disc
   is split by the line into two inputs and the ring likewise, four regions in reading order.
3. **Given** Ring mode, **When** the pivot is moved off-center, **Then** the disc follows it.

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
4. **Given** any mode, **When** `gap` > 0, **Then** a divider of that width in `gap_color` appears
   along every active boundary (line boundaries in Rect/ Angle, ring boundary in Ring).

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
2. **Given** inputs A and B only in a four-region mode, **When** the frame renders, **Then** regions
   C and D are black.
3. **Given** nothing connected, **When** the module runs, **Then** the output is black (no crash,
   no garbage).

## Requirements

### Functional Requirements

- **FR-001**: The module MUST provide a `mode` menu: Rect, Angle, Ring.
- **FR-002**: The module MUST provide an `axes` menu in Rect mode: X, Y, XY (one line or two).
- **FR-003**: Split positions `split_x`, `split_y` MUST be live params in 0..1 and MUST act as the
  pivot in every mode.
- **FR-004**: In Angle mode, `angle1` and `angle2` MUST set the two line angles in degrees, screen
  aspect-corrected (a stated 45° looks like 45° on any frame shape); `angle2` MUST be disableable
  (one line, two regions).
- **FR-005**: In Ring mode, `ring_r` MUST set the disc radius in 0..1 about the pivot, and the angle
  line (`angle1`) MUST be optional the same way (two or four regions).
- **FR-006**: Region index MUST follow the same line/side math in every mode
  (`region = side(line1) + 2*side(line2)`), with the ring boundary as the line in Ring mode.
- **FR-007**: Inputs MUST map A, B, C, D to regions in reading order (top-left, top-right,
  bottom-left, bottom-right at default Rect; the analogous reading order in Angle and Ring).
- **FR-008**: `feather` MUST smooth every active boundary (a smoothstep on the signed distance);
  default about one pixel at render size.
- **FR-009**: `gap` MUST draw a divider along every active boundary when > 0, in `gap_color`;
  default 0 (no divider).
- **FR-010**: A `fit` menu MUST offer Reveal (default) and Fit; Fit MUST remap each input to fill
  its region in Rect mode and MUST NOT be offered a wedge/ring meaning in Angle and Ring modes
  (those always Reveal; D1).
- **FR-011**: An unconnected region input MUST read as black (D3).
- **FR-012**: Bypass MUST drive a `bypass_gate` codebox Param (the library convention), passing
  input A and neutralizing the mask outlet.
- **FR-013**: Outlet 1 MUST be the packed region mask: R = region A, G = B, B = C, A(alpha) = D;
  channels sum to 1 everywhere.
- **FR-014**: Outputs MUST follow the render size (`render_dim`); no Width / Height controls.

### Non-Functional Requirements

- **NF-001**: Whole-chain cost at 1080p, default settings, at or under the typical-module 2 ms line
  (constitution Constraint 7); a stateless one-pass compositing stage is expected to be far under.
- **NF-002**: No state: every control acts on the next frame with no history, so the module is
  frame-order independent and livelock-free.
- **NF-003**: Region and mask math MUST be per-pixel in one pix pass (no CPU readback, no geometry).

## Success Criteria

1. Matt's live look: the four configurations read as clean splits with moving boundaries; the mask
   steers a downstream grade.
2. Mirror match to float tolerance on every mode at three render sizes, per the verification tiers.
3. Cost at or under 2 ms at 1080p on the cost bench.
4. Preflight Part 1 with no RED.

## Edge Cases

- One line only (axes X or Y, or `angle2` off): only inputs A and B are used; C and D are never shown.
- All four inputs on one line: B, C and D never show; the module is an expensive passthrough —
  allowed, not special-cased.
- `split_x`/`split_y` at 0 or 1: a region collapses to zero width; the partition stays complete
  (mask channels still sum to 1).
- Angles equal (`angle1` == `angle2`): the cross degenerates to one line; regions 2 and 4
  (the second-line sides) are empty; B and D never show. Allowed, no guard.
- `feather` larger than a region: the smoothsteps overlap; the partition must still sum to 1
  (weights renormalized, not clamped).
- Ring `ring_r` 0 or 1: the disc or the ring collapses; same completeness rule.
- Non-square render size: angles are aspect-corrected on screen (Q3); the ring stays circular on
  screen (a stated radius is a screen-space radius).
- Fit in Angle/Ring: not offered (D1); the `fit` menu's Fit option applies to Rect only, and in
  Angle/Ring the control is inert (documented in the helpfile).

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
