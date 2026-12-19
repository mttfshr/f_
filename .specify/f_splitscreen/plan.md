# Plan: f_splitscreen

Spec: `spec.md`. Evidence: `ideas/f_splitscreen.md` (Matt's description and Q1 to Q4, plus D1 to
D4, 2026-11-27 / 2026-12-18). Created 2026-12-18 (Claude, offline). Pattern: stateless
one-pass compositors — `f_blend` (`src/f_blend/`) for the panel, bypass and inlet shape;
`f_rivalry`'s `view` stage (`src/f_rivalry/codebox_view.gen`) for the composite-plus-mask
outlet convention. No spike is needed: the math is elementary per-pixel arithmetic with a
closed-form check at moderate cost, so the mirror is the first evidence.

## Approach

1. **Mirror** (`tests/modules/splitscreen/splitscreen_mirror.py`, `test_splitscreen.py`,
   float32): the region partition in screen-space aspect-corrected coordinates.
   - Signed distance to a line through the pivot at screen angle `a`: `sd = (p - pivot)
     rotated by -a`, take `.y`. Aspect correction: scale x by the render aspect before the
     rotation, unscale after (so 45° reads as 45° on screen and the ring stays circular).
   - `region = side(line1) + 2*side(line2)` in every mode; in Ring mode line2 is the ring
     boundary (`|p - pivot| - ring_r`).
   - Region weights: hard side at `feather` 0; otherwise a smoothstep pair per boundary with
     the overlap renormalized so the four weights sum to 1 (spec edge case).
   - `fit` in Rect mode: remap each input's UV into its region rectangle (one division and
     offset per axis; Reveal is the identity).
   - `gap`: divider where any boundary's `|sd| < gap/2` (or, in Ring, the radius distance),
     drawn in `gap_color` over the composite.
   - Tests: the acceptance scenarios (Rect special cases, 45° rotation equivalence, Angle
     equals Rect at 0/90, ring disc/ring, mask sum to 1, feather overlap, Fit UV mapping,
     bypass, unconnected black, degenerate angles/radii, non-square aspect).
2. **Codebox** (`src/f_splitscreen/codebox_split.gen`): one pix, 4 texture inputs (A to D)
   plus the connected flags — the f_ `src_a`-style convention; Params for every control;
   outputs `vec(o, mask)` where mask = (wA, wB, wC, wD). The bench wires 4 texture
   inputs (corrected 2026-12-18 after re-reading: `benchclient.py` `inputs[:4]`, `bench.js`
   `MAX_INPUTS = 4`, `bench.maxpat` slots carry 4 corded inlets; an earlier "3 inputs"
   claim was stale, pre-dating the 2026-11-04 raise), so all four inputs are reachable on
   the codebox bench. What a bench job cannot reproduce is the real patcher's `src_*`
   connected-flag wiring: unwired inlets hold no state there, so FR-011's black fallback
   has its flags driven as explicit Params in the bench job, or is asserted by the module
   contract bench — decided at bench time.
3. **Module** from `definition.py`: 4 texture inlets, outlet 0 composite, outlet 1 packed
   mask; panel by the `vsynth-bpatcher` rules — Mode, Axes and Fit menus, `gap_color` as a
   color control, `split_x`/`split_y` (the main control) as dials with glyphs, angles and
   ring_r as numboxes; the menu family is Blend, beside `f_blend` (build-time check
   against the territory map's families).
4. **Bench** (Matt's go, Max foreground): compile, GPU against the mirror over modes and
   render sizes, bypass, cost. Then close-out: reference doc, helpfile, README and demo
   rows, credits, preflight, Matt's live look.

## Reading-order mapping (fills the spec's open point)

Region A is the first region clockwise from `angle1` on screen (in Rect's default this is
top-left), B the second, C and D the third and fourth (the second-line / ring sides).
Concretely in Rect at defaults: A = left/top of each line, i.e. A top-left, B top-right,
C bottom-left, D bottom-right; in Angle the same side rule applied to the two lines; in
Ring the inner-disc A/B split by the line and the outer-ring C/D likewise.

## Risks

- **4-input codebox vs the bench's 3-input limit**: mitigated as above (contract bench
  covers C and D); if the contract bench also cannot drive four textures, the C/D paths get
  a one-off bench job with two spigoted inputs (fallback, decided at bench time).
- **Angle aspect correction at extreme aspect ratios**: the rotation happens in
  aspect-scaled space; at 21:9 the correction is large but exact — no risk beyond the tests.
- **Feather in screen pixels vs UV**: `feather` is a screen-space width (about one pixel
  default); the smoothstep distance is computed in screen units, so it is render-size
  independent as the spec requires (FR-008). Verify the 1 px default at 1080p in the live look.
- **Cost**: a single stateless pass with 4 texture reads; expected well under 1 ms
  (inferred, the bench settles it).

## Sources

- Same list as the spec's `## Sources`; nothing new consulted for this plan.
