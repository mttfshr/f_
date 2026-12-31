# f_vf_seeds — Bpatcher Spec

_Last updated: 2026-12-25 (field priority rescaled)_
_Status: Working_

## Concept

Placement and orientation engine for discrete marks. Stable seed points
distributed across the frame (jittered grid, hash-stable), each rendered
by sampling an external shape texture in seed-local UV space, oriented by
a vecfield sampled at that seed's position. No internal mark geometry —
shape character comes from the shape tex inlet, with an optional
color driving texture (Evolution 3, sampled once per seed and
blended in via `color_mode`) able to replace its color.

Two evolutions beyond the original single-owner-per-pixel design, both
2026-07-04/05:

- **Priority-generalized selection** — seed selection blends pure
  nearest-distance (Voronoi) with vecfield magnitude, so field convergence
  can influence which seed wins a pixel, not just geometric proximity.
- **Multi-owner overlap (texture bombing)** — the real payoff. Retaining
  and compositing the top-2 candidates by priority, plus a second
  jittered sample per cell, so marks can genuinely overlap where the
  field indicates convergence — not just warp cell boundaries.

Traces to GPU Gems Ch. 20 ("Texture Bombing") throughout — see References.

## Parameters

| Name | Type | Range | Description |
|------|------|-------|--------------|
| `density` | float | 0–1 | Seed spacing — log-mapped, higher = more seeds |
| `jitter` | float | 0–1 | Seed position randomness (0=regular grid, 1=fully stochastic) |
| `size` | float | 0–0.5 | Mark size — overall scale |
| `stretch` | float | 0–1 | 0=circular/square, increasing elongates along field direction |
| `strength` | float | 0–1 | Vecfield influence on orientation (0=rightward, 1=full field) |
| `mag_weight` | float | 0–1 | Field magnitude → mark size modulation — the actual mechanism that grows marks into each other's territory (selection alone never produces overlap) |
| `field_priority` | float | 0–1 | 0=nearest seed (Voronoi), 1=strong-field seeds take the most ground from their neighbors. Subtle on a smooth field, clearer at low density and on rough fields |
| `field_gain` | float | -1.5–1.5 | How much the field's strength counts in Field Pri; below 0 the weak-field seeds take the ground |
| `bomb` | float | 0–1 | Second-sample-per-cell toggle. **Behaves as on/off, not a graded fader** — see Key Findings |
| `phase` | float | -1–1 | Scroll marks along field direction (connect LFO for motion) |
| `size_mod` | float | -1–1 | Mod tex → size modulation depth (bipolar) |
| `stretch_mod` | float | -1–1 | Mod tex → stretch modulation depth (bipolar) |
| `color_mode` | float | 0–1 | Blend between the shape tex's own color (0) and the color driving texture sampled at each seed's position (1) |
| `bypass` | toggle | — | Passes the shape texture (inlet 0) through on outlet 0; the mask and seed-coord outlets go black. With no shape texture connected, outlet 0 is transparent `(0,0,0,0)`. |

## Inlets

| Inlet | Type | Description |
|---|---|---|
| 0 | texture (required, driving) | Shape tex — mark footprint, oriented rightward, centered, any color. Combined with all control messages on this same physical inlet per Vsynth convention. |
| 1 | texture (required) | Vecfield — float32 RG, drives mark orientation and (via `mag_weight`/priority) mark growth and selection |
| 2 | texture (optional) | Mod tex — sampled at seed UV, per-seed weight/marklen modulation |
| 3 | texture (optional) | Color driving texture — sampled once per seed at its position, blended against the shape tex's color via `color_mode` (Evolution 3) |
| 4 | texture (optional) | Center map, float32: R, G = the center of the item each pixel belongs to, B = its radius in frame heights (`f_jam` outlet 1, `f_tf_tracer` outlet 2). Replaces the module's own seeds; see "Center map" |

## Outlets

| Outlet | Description |
|---|---|
| 0 | Mark color — composited rank-1-over-rank-2, gated by mark footprint |
| 1 | Mark mask — luma of composited mark, grayscale |
| 2 | Seed coord — **rank 1's UV position only.** Rank 2 isn't exposed here; this preserves the pre-Evolution-2 contract exactly (there was only ever one rank before) |

## Center map (inlet 4, 2026-12-21)

With a center map connected, the marks sit on the map's items instead of the module's own seeds, and move with them.

Two modules make one: `f_jam` outlet 1 (its discs) and `f_tf_tracer` outlet 2 (a square per moving dot, while its Mark is over 0). The tracer marks empty space with a center far off the frame and a next to zero radius, so nothing is drawn there.

- **Size is relative to the item:** 0.2, the default, makes a mark exactly as wide as its item, so large items get large
  marks. 0.4 is twice that. The Size and Stretch modulation work on top as before.
- The vecfield, mod and color inlets are read at the item's center, as they are at a seed.
- **Density, Jitter, Field Pri, Field Gain and Bomb do nothing** where the map has an item: they belong to the search.
- **Marks do not overlap.** The map names one item per pixel, so a mark larger than its item is cut where the next item's
  area begins.
- Outlet 2 gives the item's center. A pixel whose radius is 0 in the map falls back to the module's own seeds.

It is done in the merge stage (1c) only; with nothing connected the output is bit-identical to the version before it.

## Architecture

Six-stage `jit.gl.pix` chain — not one codebox, and not four. A
single-codebox implementation of the render/composite logic hit a hard
platform ceiling (Max's GL2→GL3 shader transformer's Lua `DSL.Parser`
capture-group limit, confirmed via console error). Splitting render into
its own stages resolved that; extending the search to 18 candidates for
bombing hit the **same** ceiling again, at Stage 1 alone with zero render
logic involved — resolved by splitting Stage 1 itself into two halves
plus a small merge stage.

```
Stage 1a — 9-candidate search + top-2 select, original hash salts
Stage 1b — same codebox as 1a (salt-parameterized reuse, not a
           duplicate file), bombing hash salts, active_blend fades
           its candidates in/out via the outer `bomb` param
Stage 1c — merge: small top-2 insertion across the two halves' already-
           reduced results (4 candidates in, not 9 or 18). Also outputs
           a properly zero-padded seed-coord (gx,gy,0,1) wired directly
           to the module's outlet 2, bypassing Stage 4 entirely
Stage 2/3 — render: full per-candidate downstream (orientation
            projection, mod-tex sample, gate, shape sample, luma alpha),
            one shared codebox instanced once per rank
Stage 4   — composite: rank-1-over-rank-2 alpha composite using rank 1's
            own luma-keyed alpha as the blend factor. bypass_gate lives here
            (and independently on Stage 1c, for the seed-coord outlet);
            Stage 4 also takes the shape texture on its third inlet
            for the bypass passthrough
```

**Luma-keyed alpha (prerequisite for correct compositing):** mark color's
alpha is `mark_luma` (shape luma × gate), not a hardcoded `1.0`. Without
this, overlapping marks read as hard black rectangles instead of
respecting the shape tex's own masked silhouette — the rectangular gate
has no relationship to the shape texture's actual content. Same
luma-gating idiom `f_grain` already uses, applied here to the alpha
channel specifically. Under bypass outlet 0 passes the shape texture through (Matt,
2026-11-06; it was native `@bypass`, which sent the rank 1 render
downstream); unconnected, it reads transparent `(0,0,0,0)`.

**Selection reduction — insertion into (best, second), not just a single
winner:** each new candidate is compared to current best; whichever loses
that comparison (new candidate or demoted old best) then competes
against current second. Mechanical extension of the same `step`/`mix`
"lower wins" idiom already used for single-winner selection.

**Bombing density compensation — tried, removed.** An earlier version
compensated cell scale by `sqrt(2)` as `bomb` rose, to hold point count
constant. This made `bomb` read as a zoom/density control instead of a
clustering control (cell pitch and jitter rescaled together, identical to
the `density` param itself). Removed — `bomb` now genuinely raises point
density, reintroducing the density/irregularity coupling question already
open in `ideas/seed_distribution_beyond_grid.md`, in exchange for `bomb`
actually meaning "more items."

**Priority sentinel:** each search half's second-sample candidates use
`priX = mix(sentinel, priXr, active_blend)` to force them to lose when
`active_blend=0`. `sentinel` defaults to `5.0` — see Key Findings for why
this can't be tuned into a graded fader.

## Build

Until 2026-10-06 the generic builder could not express this module: `param_connect` (Live's
per-object parameter binding) binds a dial to one named pix object, but most params here reach *two*
differently-named stages at once (e.g. `density` → both search
halves). It is built by `build/build_patcher.py` from `src/f_vf_seeds/definition.py` (build_cleanup
T019, 2026-10-06; before that a dedicated script, `build_seeds_multistage.py`, did):

```
src/f_vf_seeds/definition.py               -- the definition: params, the six-stage chain, the wiring
src/f_vf_seeds/codebox_seeds_search.gen     -- Stage 1a/1b template (salts via .format(), rendered by the definition)
src/f_vf_seeds/codebox_seeds_merge.gen      -- Stage 1c
src/f_vf_seeds/codebox_seeds_render.gen     -- Stage 2/3 template
src/f_vf_seeds/codebox_seeds_composite.gen  -- Stage 4
```

The shipped patcher reproduces from its definition (it came off the never-regenerate list 2026-10-19). To check that it still does:
`build/py.sh build/drift.py -v f_vf_seeds` (must say ok; `tests/build/test_build_seeds_keys.py` also asserts it).

**Wide frames (2026-12-24).** A vecfield's x is a fraction of the frame width, so the search and render stages multiply it by width / height: a mark points along the vector as it looks on screen, and field priority and `mag_weight` use the length on screen, in frame heights. Square frames are unchanged.

**Render size (2026-10-30, T063).** Every stage renders at Vsynth's render size: all six pix objects are `@adapt 0` and the builder's `render_dim` sends them `dim W H` from `r dim`, so there is nothing to set. The two search halves and the two render stages read the aspect for the seed grid and the mark geometry; `dim` reads 1 inside a live `jit.gl.pix`, so they now take internal `width` / `height` Params (`aspect = width / height`) driven by the same message. The merge and the composite read neither. Before, each stage adapted to its first inlet (the vecfield for the search halves, so a small vecfield made a small search); now the whole chain costs the render size whatever the inputs are, which is more at 1080p than a 256-pixel vecfield used to be (not measured). The inputs are assumed render-sized. `codebox_seeds.gen` and the two `codebox_seeds_scratch*.gen` files are not in the build (the pre-Evolution-2 single-codebox versions) and still read `dim`.

## Key Findings

**The field's push on selection is bounded, in grid cells (2026-12-25).**
`priority = d - 3 * field_priority * w / cells^2`, `w = x / (1 + |x|)`,
`x = magnitude * field_gain`, `d` the squared distance on screen in frame
heights, `cells` the grid cells per frame height. The search looks at 3x3
cells, so a term that can outweigh distance makes the window's edge show: the
earlier `mix(d, -magnitude * field_gain, field_priority)` drew large concentric
rectangles on a vortex at 0.5. Offline the 3x3 and 7x7 winners now agree on
smooth fields; a hard step in the field at `field_priority` 1.0 can still cut a
few percent of pixels.

**Selection alone never produces overlap — this took real testing to
confirm, not just reasoning.** Priority-based selection only warps *which
single candidate wins* each pixel; exactly one candidate is ever drawn
regardless of how priority is computed. `mag_weight` (mark size grows
with field magnitude) combined with genuine multi-owner compositing is
what actually produces overlap — cranking `field_priority`/`field_gain`
alone, with `mag_weight=0`, shows zero overlap no matter how far it's
pushed.

**`bomb`/`active_blend` behaves as an on/off toggle, not a graded fader —
confirmed empirically, not a bug.** Real priority magnitude scales with
`density`/`jitter`/`field_gain`/`field_priority` together; no single
fixed `sentinel` constant stays correctly scaled relative to that moving
target. Tried `sentinel=1000` and `sentinel=5` — both produced a
near-hard-switch right at `active_blend≈1.0` rather than a smooth
transition across the whole range. Fixing this properly would mean
computing `sentinel` dynamically from the current priority range — real
added complexity for a control most performers would use fully-on or
fully-off anyway. Left as a toggle.

**A structurally-valid, JSON-verified patch can still be functionally
broken at runtime — twice, this session, in two different ways.** (1) The
compile-ceiling discovery (ADR 8) — a shader that never finished
compiling left `jit.gl.pix` in a broken state that looked like a render
bug. (2) A `route`/`prepend` message-rename chain that validated
perfectly as a box graph but silently dropped its value in Max — found
only by placing a `print` object in the chain and watching the console.
Neither was visible from JSON inspection alone.

**Direct-`attrui`-binding beats message renaming.** An `attrui`'s
*output* name comes from its own `attr` property, not from whatever fed
its inlet — so `bomb`'s dial can display/save/automate as "Bomb" while
feeding an `attrui` bound directly to `active_blend`, with no rename
message chain at all. Simpler and more reliable than the `route`/
`prepend` approach it replaced.

## Open Questions

- **Bug: a zero field at Strength 1 fills whole cells.** Direction normalizes to (0, 0), so every pixel of the cell samples the center of the shape and passes the gate: white cells with a white shape. Strength 0.99 avoids it (seen live, Claude, 2026-12-28, `f_demo_fields`; cause read from `codebox_seeds_render.gen`, inferred). Not fixed.

- **fps at higher bombing depth or 4K** — confirmed 60+fps at the current
  K=2/N=2 configuration; not tested beyond that.
- **Mark shape/edge AA quality** — smoothstep-only antialiasing is rough;
  blocked on whether GenExpr exposes `ddx`/`ddy` screen-space derivatives
  (unconfirmed — see `ideas/line_edge_antialiasing.md`).
- **Density/irregularity coupling** reintroduced by removing bombing's
  density compensation — same open question as
  `ideas/seed_distribution_beyond_grid.md`, not resolved by this work,
  just no longer masked by compensation math.
- **Compositing depth beyond N=2** not attempted — would need its own
  fps measurement, not assumed to scale linearly from N=2's cost.
- **Mod-tex-driven per-seed softness/low-pass control** — queued
  near-term enhancement, not scoped.

## Source File

`patchers/f_vf_seeds.maxpat`

## References

GPU Gems Ch. 20, "Texture Bombing" (Vol. 1) — the multi-sample-per-cell
mechanism and its cell-scale/density-compensation formula, adapted (and
ultimately partially reverted — see Architecture) for this module's
selection-based rather than pure-scatter placement model.

`docs/f-reference/f_vecfield_type.md` — float32/signed-value texture
convention followed for the inter-stage coordinate textures carrying
signed `dx`/`dy` offsets.

## Provenance

- **Used:**
  - "Texture Bombing", GPU Gems chapter 20: multiple samples per cell and the cell-scale formula, adapted and partly reverted.
- **Also ours:** the color driving inlet came out of our earlier `f_dither_grain` attempt
  (`.specify/stable/f_vf_seeds/dither_grain_spec.md`).
- **License and notices:** Cited; NVIDIA's terms were not examined. The sine hash is a common idiom.
- **Ours:** The selection-based placement model.
- **How known:** recorded at the time; checked in the source audit of 2026-12-11 and 12 (Claude, offline; a search of likely sources, not proof).
