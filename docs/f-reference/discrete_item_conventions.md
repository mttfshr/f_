# Discrete-item module conventions

Design conventions shared across f_grain, f_masonry, f_weave, and f_vf_seeds.
See `ideas/discrete_item_family.md` for the full architectural framework.

---

_Checked 2026-12-24 (Claude, offline) against the four definitions: the `f_weave` and `f_masonry` entries were corrected, and the old note saying the `f_weave` entries could not be trusted is resolved. Not looked at in Max._

---

## OPEN: `density` and `size` mean different things per module

**Flagged 2026-06-29; compared in the code 2026-12-24.** `density` and `size`
mean different things across the modules:

- f_vf_seeds `density`: log-mapped seed grid spacing.
- f_weave `density`: log-mapped line spacing and mark frequency. Close to
  seeds' in kind, but not in scale: weave reaches 64 cells at 1.0, and seeds'
  grid scale is `2^(density * 9 - 1)`.
- f_grain `density`: the share of cells that show a grain (a hash gate), not a
  spacing. A different quantity from the other two.
- f_grain `size`: zooms into a fixed grid of cells, `2^(size * 12)`. f_vf_seeds
  `size` scales the mark on an unchanged grid.

Whether any of these should be renamed or matched is still open. Sometimes the shared name is intentional (same
concept, different mechanism) and sometimes it's accidental drift that should
be reconciled. Not blocking current work.

---

## `regularity` — shared name, distinct semantics

f_masonry has a `regularity` param, and f_weave had one until 2026-11-01 (now `offset`, inverted). The name was intentionally
shared (both modules concern themselves with ordered vs. disordered arrangements),
but the semantics differ:

**f_weave `offset` (0–1; this was `regularity`, inverted, 2026-11-01):**
Controls per-line phase randomness along the mark axis.
- `offset = 0.0` — all lines in phase: marks align across lines, grid-like.
- `offset = 1.0` — each line's marks are independently offset by a random hash,
  fully staggered. Painterly, woven texture.

Implementation: `line_hash = fract(sin(line_idx * 127.1) * 43758.5453) * offset`
The hash is stable per line index, so the stagger pattern is consistent across frames.

**f_masonry `regularity` (0–1):**
Controls which brick wins contested ground along a course. Each pixel compares
three candidate bricks; a per-brick random priority biases the comparison by
`(1 - regularity) * 0.6`.
- `regularity = 1.0` — the nearest brick always wins: an even grid.
- `regularity = 0.0` — a high-priority brick takes ground from its neighbors:
  uneven spacing and visibly wider bricks. Density is not preserved, by design.

Both controls sit on the same axis (order ↔ disorder in the arrangement), but
they act on different quantities: mark phase offset in weave, brick width in
masonry. Leaving out whole courses is masonry's `skip`.

---

## `phase` — standard animation entry point

`phase` is the standard param name for the primary animation axis in stateless
discrete-item generators. Convention:

- Range: typically -1 to 1 or 0 to 1 depending on the module.
- Meaning: scrolls or advances the item arrangement along its natural animation
  direction without changing the underlying topology.
- Intended use: connect an LFO or signal to `phase` for continuous motion.

**f_weave `phase`:** Scrolls marks along the line direction (`along` axis).
Range -1–1. At phase=0, marks are stationary. Increasing phase scrolls all marks
in the positive along direction.

**f_masonry `phase`:** Per-course phase offset controlling brick position along
the course direction. Range 0–1. Interacts with `speed_var` for per-course
rate variation.

**f_grain:** Uses `era_clock` instead of `phase` — grain's temporal model is
fundamentally different (discrete generation with era-based hash, not smooth scroll).
`era_clock` is driven from `r draw` and advances an integer era index per-cell.
This is a named exception to the `phase` convention; the different name signals
the different temporal character.

**f_vf_seeds `phase`:** Scrolls marks along the field direction (`along` axis),
analogous to f_weave. Range -1–1.

---

## `size` + `stretch` — preferred over independent axis params

**Finding (f_vf_seeds, 2026-06-29):** Independent `weight`/`marklen`-style params
(separate along-axis and across-axis scale controls) are fussy in practice —
dialing one in throws off the other, since both axes interact in how the mark
reads. A single `size` (overall scale) + `stretch` (aspect ratio) pair is more
expressive and less frustrating to use:

```
stretch_factor = 1.0 + stretch;
marklen_eff = size_eff * stretch_factor;   // along axis
weight_eff  = size_eff / stretch_factor;   // across axis
```

`stretch = 0` gives a circular/square mark; increasing stretch elongates along
the field direction while narrowing across, with shape staying roughly
constant in area (squeeze, not independent scale).

This collapses what was previously two item-character params into one
size param plus one shape-character param, and — combined with bipolar
modulation depths (see below) — produces much richer per-seed variation
with fewer, more legible dials.

**Recommendation:** prefer `size` + `stretch` over independent per-axis scale
params in future discrete-item modules and when revisiting f_grain/f_masonry.
The reciprocal relationship (not independent additive) is what keeps the
mark from collapsing to a sliver or ballooning unboundedly as stretch increases.

---

## Bipolar modulation depths

**Finding (f_vf_seeds, 2026-06-29):** Modulation depth params (mod tex →
parameter) read as more expressive when bipolar (-1 to 1) rather than
unipolar (0 to 1), even when the base param they modulate is unipolar.
A bipolar depth lets the mod tex both grow and shrink the base value
around its set point, rather than only adding. Observed directly with
`size_mod` and `stretch_mod` in f_vf_seeds — the bipolar range made the
mod tex's contribution feel much more alive than the unipolar version had.

**Recommendation:** default new modulation-depth params to range -1 to 1
unless there's a specific reason the modulation should only push one direction.

---

## Shape-tex-inlet architecture (external mark footprint)

**Finding (f_vf_seeds, 2026-06-29):** Rather than computing mark geometry
internally (smoothstep edges, profile blends, taper math), a discrete-item
module can accept an external texture as the mark's visual footprint and
sample it in seed-local UV space. This was the core architectural shift in
f_vf_seeds and is a candidate pattern for other discrete-item modules.

**Mechanics:**
1. Project the pixel into the seed-local `(along, across)` frame, as usual.
2. Normalize `along`/`across` into a local UV using the item's size params:
   `local_u = along / marklen_eff * 0.5 + 0.5`, similarly for `local_v`.
3. Gate on UV bounds — pixels outside `[0,1]` in either axis contribute zero.
4. Sample the shape tex at `(local_u, local_v)`; use its color and/or luma
   directly as the mark value (no internal profile/edge logic).

**Canonical shape tex convention:** square domain, mark centered, oriented
rightward (matching the module's default/no-vecfield orientation), any
color. Any upstream texture works as a mark footprint — WFG output, a
camera frame, a gradient, a dedicated jit.gl.pix shape generator — there is
no dedicated "shape generator" module family; the inlet is a generic
texture inlet and existing Vsynth tooling fills it.

**Passthrough convention:** when nothing is connected to the shape inlet,
`src_shape` (the `vs_inState` flag) is 0 and the module outputs black —
consistent with the standard generator bypass convention, not a fallback
internal shape. The module has no opinion about mark appearance without
an external shape tex; it is purely a placement/orientation engine.

**Consequences for other params:**
- `taper`, `shape` (profile blend) params become unnecessary — that
  character moves upstream into whatever generates the shape tex.
- `softness` narrows to a footprint-boundary feather only (see below);
  f_vf_seeds dropped it because the narrow effect didn't justify a dial,
  but the option remains available if a future module wants it.
- Color is preserved through to a dedicated color outlet (mark color);
  a separate luma-only outlet (mark mask) is kept for downstream
  compositing/gating use, per the standard outlet spec.

**When this applies:** modules whose primary creative content is "what does
one item look like" rather than "where are items and how are they arranged"
are good candidates — the shape-tex-inlet pattern cleanly separates those
two concerns.


---

## `softness` — edge feather independent of size

`softness` controls the width of the smooth falloff at item edges, independently
of the item's size param (`weight`, `width`, etc.).

- `softness = 0` — hard edge (limited only by analytical AA where implemented).
- `softness > 0` — symmetric feather zone around the edge; mark appears to glow
  or bleed into surrounding space.

**f_weave:** `softness` (0–2) feathers both the across-line edge and the
along-line mark end, in proportion to the mark's own size. At 0 the edge is
crisp, with an antialiasing floor; at 1 the feather starts at the line's center
and ends at twice `weight`; above 1 it keeps widening:
`inner = weight * max(1 - softness, 0)`, `outer = weight * (1 + softness)`.

**f_grain:** `softness` feathers the Voronoi/circle shape blend coordinate.
Unified control for both shape transition and edge falloff.

**f_vf_seeds — exception:** has no `softness` param. The mark footprint gate
is a hard clip; any edge character (soft or hard) comes from the external
shape tex via the shape-tex-inlet architecture (see above). This was a
deliberate removal, not an oversight — softness only makes sense as a
footprint-boundary feather once shape geometry moves upstream, and that
narrow effect wasn't judged worth a dedicated dial.

**f_masonry:** `softness` adds to an analytical AA floor derived from pixel
frequency — `soft_final = max(softness, aa_width)`. This means softness=0 is
not truly hard; the floor prevents aliasing at high brick counts.

---

## `shape` — grain only

`f_grain` is the only module of the four with a `shape` param. It blends a
grain's outline from its Voronoi cell to a circle. `f_weave` had a `shape` that
blended the brightness profile across a line; it was removed 2026-11-01, when
`softness` was reworked.

If a new module needs a brightness-profile control, give it another name.
