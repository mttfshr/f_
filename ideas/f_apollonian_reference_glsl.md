---
theme: geometry
status: research
checked: 2026-12-13
summary: Own-words notes on the Shadertoy references behind f_apollonian; the third-party source was removed.
axes: n/a
---

# Apollonian reference shaders: notes (third-party source removed 2026-12-11)

_Trimmed 2026-12-11 at Matt's call (packaging T012a): this file used to hold two third-party Shadertoy shaders in full. They carried no license in the files, and Shadertoy's default for an unlicensed shader is CC BY-NC-SA 3.0 (Claude's memory, not checked), which cannot be relicensed MIT. The source is not preserved here: fetch it from the links below if it is needed. The old text is in git history before this commit. The notes that follow are this project's own analysis of what the shaders showed._

## Shader 1: direct-inversion Apollonian gasket (ebanflo, changed substantially by a later author)

Source: https://www.shadertoy.com/view/4dsBDn (ebanflo, the original). The version this project actually read and translated from was a substantially changed derivative at https://www.shadertoy.com/view/MlVfzy (per `.specify/paused/f_apollonian/plan.md`; its author is not recorded). Shadertoy license: not stated in what was read.

What it does, in prose: it iterates inversion of a pixel's position in a fixed set of mutually tangent circles (N = 3 gives four mutually tangent circles: a central circle plus a ring of N), up to a maximum iteration count. A pixel is inverted in the central circle if it is inside it, else in the first ring circle that contains it, and the loop stops the moment no circle contains it. The returned value is the settled position plus the iteration count. The ring rotates with time, and mouse and key controls drag the central circle, invert in the unit disk, map to a half plane, or apply a Joukowsky transform. Circles are stored as center plus squared radius.

**Key facts this exposed** (see `plan.md` ADR-7 for the full diagnosis):

- Circles stored as `vec3(x, y, r2)` — `r2` is the squared radius already,
  matching this project's `ringR2`/`c.z` convention (no change needed there)
- **Ring circles**: centered at distance `r = 1/cos(theta)` from origin,
  radius `s = tan(theta)`, `theta = pi/N`
- **Central circle**: centered at the ORIGIN, radius `r - s` (NOT the ring
  radius, NOT a giant bounding circle) — squared radius `(r-s)^2`
- **No enclosing/outer circle exists anywhere in this algorithm.** Each
  iteration checks the central circle first, then each ring circle in
  order; the moment a point isn't inside ANY of them, the loop `break`s
  immediately — a genuine per-pixel variable-length escape-time test,
  not a fixed fold
- This project's ring+central-circle construction (T111–T119) had
  invented a large "enclosing" circle that inverts everything outside it
  back inward, every iteration, indefinitely — this circle and this
  behavior do not exist anywhere in the actual reference


## Complex Möbius-matrix Kleinian-group variant — reviewed, not the translation target

A second, more general shader (Möbius transformations represented as
2x2 complex matrices, arbitrary N generating circles via
`getInversionCircle(i)`/`getLimitCircle(i)`, supports mouse-driven
extra inversion and continuous rotation). More mathematically general
than the direct-inversion approach above (models the full Kleinian
group action via matrix composition rather than directly tracking a
transformed point), but not adopted as the translation target here —
the direct-inversion approach above is simpler and sufficient for this
project's scope (equal-radius ring + central circle only, per Matt's
explicit "count only" scope decision, `spec.md` User Story 2.5).
Retained here for future reference if the project ever needs true
per-mouse/live-rotation Möbius composition (e.g. if `f_poincare` work
picks this up later).

## Per-circle texture sampling references (2026-07-08, for production item #3 — not yet implemented)

Two more references Matt supplied, specifically relevant to
`spec.md`'s production item #3 (per-region texture sampling) — the
next build item after ring-count generalization (item #1, this
session) and the live max-iteration param (item #2), per the build
order in spec.md's "What 'production' means" section.

- **`https://www.shadertoy.com/view/dtGGRz`** — Matt: "does 'exactly'
  what we want in that each circle has a texture (a movie in this
  case) playing in it." This is the concrete target behavior for item
  #3 — full source not yet pulled into this doc, fetch and diff when
  item #3 is actually picked up.
- **`https://www.shadertoy.com/view/Xclfzj`** — shows the UV
  calculation for the limit circles specifically. The `Apollonian
  Britney` shader, summarized below (view/dtGGRz's likely sibling/precursor,
  `mla` 2023, modification of `fizzer`'s `WtdSDf`) already contains a
  worked example of this: `cMobiusOnCircle(mi, C)` maps a limit circle
  `C` through the accumulated inverse transformation `mi` to get its
  position/radius `D` in the ORIGINAL (unfolded) coordinate frame, then
  `uv = 0.5 * (p.xy - D.xy) / D.z` gives a local, scale-normalized UV
  inside that specific circle — exactly the "per-circle local-frame"
  mechanism `ideas/f_apollonian.md` already identified as the missing
  piece for per-region texture sampling, now with a concrete worked
  formula rather than just the concept. Key structural difference from
  this project's current per-pixel-forward-fold approach: this
  reference tracks the ACCUMULATED TRANSFORMATION MATRIX `mi` (Möbius
  composition) throughout the loop, not just the final folded point —
  it needs the full transform (or its inverse) to map a fixed limit
  circle definition back into per-pixel local UV space. This project's
  GenExpr codebox doesn't have a matrix type; achieving the same effect
  will need either (a) tracking the same information via composed
  scalar inversions (extending the `s`-scale-accumulator pattern already
  used for line-drawing, generalized to also track enough info to
  invert the accumulated transform), or (b) a different formulation
  entirely. Not designed yet — worth a dedicated ADR when item #3 starts.

### Shader 2: "Apollonian Britney" (mla, 2023, a modification of fizzer's `WtdSDf`): summary only

Sources: https://www.shadertoy.com/view/dtGGRz (the one Matt pointed to) and its parent https://www.shadertoy.com/view/WtdSDf (fizzer). Shadertoy license: not stated in what was read.

What it does, in prose (this project's description, not the code): a Mobius-matrix formulation. Each inversion is written as a 2x2 complex matrix, and the loop composes those matrices as a pixel settles. When the loop ends it inverts the accumulated transform once and applies it to each of the N fixed limit circles, which gives where each limit circle lands in the original frame for this pixel's settle path. A pixel inside a mapped limit circle takes a local, scale-normalized UV from its offset to that circle's center divided by its radius, and samples a texture there. The helper that maps a circle through a Mobius transform, the inversion-circle and limit-circle generators, and a small matrix concat and inverse make up the rest. The tangent-circle radii come from the same theta = pi/(numCircles - 1) construction as shader 1.

Note this shader accumulates the composed transformation matrix `mi`
throughout the settle loop, then inverts it ONCE at the end and applies
it to each of the N fixed "limit circles" (the base circles' images) to
find where they actually ended up in screen space for THIS pixel's
settle path — the reverse of this project's current approach (which
folds the pixel's position forward through the circles, never tracking
the accumulated transform itself). Bridging this to GenExpr (no matrix
type, no `break`) is the real design problem for item #3, not yet solved.

## History: former INDEX.md entry

Moved here 2026-12-13, as written; the header at the top is current.

🔵 — Notes on the two Shadertoy reference shaders (ebanflo-derived, mla) backing the analysis above. The third-party GLSL was removed 2026-12-11 (license not stated); URLs and this project's own summary remain.
