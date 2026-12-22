# Cracks as a net of breakable springs: offline NumPy exploration (2026-12-22)

## Limits (written before the first run; not to be loosened)

1. **Not a grid.** Irregular net, uniform strength field, same loading: base, net rotated 30 deg, net re-seeded.
   Length-weighted histogram of crack segment directions (dual edges, mod 180, 12 bins): no bin above 2.0x the
   mean in any of the three; and the histogram must not follow the rotation. "Follows" = the base histogram is
   anisotropic (max/mean > 1.25) and its correlation with the rotated run's histogram, shifted back 2 bins
   (30 deg), is above 0.7. The regular net is run through the same measure and must fail it.
2. **Steerable.** Picture with dark (< 0.5) and bright areas: crack length per area dark / bright >= 3.0.
3. **Connected.** >= 70% of crack length in connected components (dual edges sharing an end) of >= 5 links.
4. **Size.** All of the above at <= 3,000 points. 1,000 shown for comparison.
5. **Keeps going.** Long run with a keep-alive mechanism: in the last third, the broken set changes (Jaccard
   distance between the broken sets at the start and end of the last third >= 0.25, and the mean distance between
   successive samples > 0), and broken share stays within 3% to 60% of links at every sample there.

A clear fail is a result. About 8 design variations at most.

---

_Everything below was written after the runs. Claude, offline NumPy, 2026-12-22. Nothing was run or seen in Max._

## Verdict

A shrinking film **bonded** to a fixed surface, on an irregular net of about 3,000 points, reads as dried mud or
craquelure. It passes all five limits, **but only with one rule that is not spring physics** (the crack-tip rule),
and only with one kind of keep-alive (a wet band). Recommendation: worth building as a spike.

## The crack-tip rule (the thing to know)

A link in a triangle that already has exactly one broken link has its strength multiplied by 0.5. Without it the
plain spring net gives scattered short dashes: connected share 0.42 (3,000 points), 0.47 with a much tighter
solver and one break at a time, and 0.38 to 0.49 across the tuning grid. With it, 0.95. Inferred reason: a net
this coarse concentrates too little stress at a crack tip for cracks to run. The rule is designed, not derived.

## Results against the limits

Main case: bonded, tip rule.

| Limit | Result | Numbers |
|---|---|---|
| 1 Not a grid | pass | Max/mean bin: base 1.34, rot30 1.13, reseed 1.26. Base is over 1.25, but shifted correlation is 0.13 (limit 0.7). Seeds 3 to 10: 1.13 to 1.31. Regular triangular net: 2.19, 2.14, 2.19, correlation 0.99: fails, so the measure catches it |
| 2 Steerable | pass | Dark/bright 4.39 (3,002 points), 4.97 (993), 3.73 (2,969) |
| 3 Connected | pass (static) | 0.95, rot30 0.97, reseed 0.96, picture 0.96; 1,000 points 0.98 |
| 4 Size | pass | The main table used n=3000, which gives 3,002 points, 2 over. Rerun at 2,969 (`under.py`): max/mean 1.20 and 1.18 (rot30), connected 0.97, ratio 3.73 |
| 5 Keeps going | pass (wet band) | See below |

FREE (no substrate):

| Case | Not a grid | Steerable | Connected |
|---|---|---|---|
| Edges held, film shrinks | pass: 1.67 / 1.71 / 1.33 | **fail**: 1.78 (3,000), 2.71 (1,000) | pass: 0.92 |
| Left and right edges pulled | **fail**: 2.13 / 2.14 / 1.68 (cracks all run across the pull; correlation 0.26, so from the load, not the net) | pass: 25.8 | pass: 0.84 |

Keep-alive (1,200 frames, 10 relaxation iterations and at most 8 breaks per frame; "last third" is frames 800 on).

| Mechanism | Changed, end to end (>= 0.25) | Successive samples | Broken share | Connected | Limits 3 and 5 |
|---|---|---|---|---|---|
| None (control) | 0.00 | 0.000 | 15.4% | 0.96 | fails 5 |
| Heal by age, rest length = present length, creeps back | 0.75 | 0.063 | 20.7 to 21.6% | 0.65 to 0.69 | **fails 3**: decays to dashes |
| Same, with a moving dark disc | 0.79 | 0.063 | 19.0 to 19.8% | 0.67 to 0.69 | **fails 3** |
| Heal by age, original rest length | 0.37 | 0.022 | 18.4 to 19.3% | 0.85 to 0.89 | passes; old network persists, with debris |
| **Wet band sweeps down, heals and unloads what it covers** | 0.79 | 0.062 | 7.9 to 13.4% | 0.95 to 0.96 | **passes, and looks best** |
| Wet band, 1,000 points | 0.92 | 0.071 | 5.2 to 11.5% | 0.91 to 0.96 | passes |

Shares over time: `long_share.png`, `long_metrics.json`. Slow cycling of the shrinkage was not tried: without
healing a broken link stays broken, so it cannot renew the pattern (reasoning, not run).

## What it looks like (Claude's reading of the PNGs; Matt has not seen them)

- **Bonded, tip rule:** cracked mud or coarse craquelure. T junctions, cracks that stop short, cells of varied
  size. Not a Voronoi diagram (it has loose ends) and not a broken grid.
  Weak points: a wiggle at the net's spacing, short debris especially near the frame edge, nearly uniform width.
- **1,000 points:** readable but coarse, only a handful of cells.
- **Picture:** the dark disc and band are visible as finer, denser cracking.
- **Regular net:** plainly a triangle lattice.
- **Free:** a few long zigzag tears. Edges held: most cracking is a frayed frame along the border.
- **Wet band:** cracks run ahead as the band leaves, with rungs filling in behind. A directional look, which
  comes from the drying front.
- **Lines against links:** the smoothed dual edges read as cracks. Drawing only the surviving links reads as a
  mesh with pieces missing; the net itself dominates the picture (`sheet_render_compare.png`).

## FREE against BONDED

The expectation from memory held. Bonded gives many cells with a typical size that falls as the anchor spring
`ks` rises (`tune_bonded.png`: 0.02 large, 0.08 small). Free gives one to a few long tears. Bonded is the one to
build. It also converges locally, which suits a fixed iteration budget (inferred; the frame runs used 10).

## Rough cost (not a Max timing)

- Net at 3,000: 8,828 links. One iteration is one pass over all links and points.
- Run to completion, velocity tolerance 0.002 spacing: 1,260 breaks, 14,519 iterations, 11.5 per break with up to
  2 breaks per relax. A 10x tighter tolerance and 1 break per relax took 43 per break with the same shares and
  connectivity.
- Live: 10 iterations per frame (about 88,000 link updates) plus one strength check over all links, plus
  building the dual edges. 1,000 points is about a third of that.
- NumPy: 0.26 ms per iteration. This says nothing about v8.

## Method and constants

- Points: random in the square, 12 rounds of pairwise push apart to spacing h = sqrt(2 / (sqrt(3) n)). Links:
  Delaunay; triangles with a side over 2.2 h dropped. Regular case: triangular lattice.
- Springs: stiffness 1, rest length L0 (1 - s). Bonded: each point also tied to its start position, `ks` 0.05.
- Relaxation: damped Jacobi with momentum 0.85, step = force / (0.75 x (degree + ks)).
- Strength (breaking strain): 0.08 x Weibull(12) per link. Picture: x0.55 in dark, x1.6 in bright, read at the
  link midpoint. Tip rule x0.5.
- Loading: s rises 0 to 0.10 in 60 steps; at each, relax and break the most overstretched links, at most 2 per
  round and never two sharing a point, until none is over.
- Frame runs: s rises over 150 frames; up to 8 breaks per frame. Age healing: life 250 frames x uniform 0.6 to
  1.4, new random strength; creep 0.02 per frame. Wet band: height 0.2, one pass per 400 frames from frame 150.
- Crack geometry: for each broken link, a segment joining the centroids of its two triangles (its midpoint at
  the border). Segments are chained, averaged once and corner cut 3 times. Width grows with the gap opening.
- Histogram and length measures use the unstretched positions, midpoints inside 0.05 to 0.95. "Connected":
  components of segments sharing an end, 5 segments or more. Dark/bright is crack length per area.

## Design variations tried

Eight: regular net, free shrink, free pull, bonded without the tip rule, bonded with it, age healing with creep
(with and without a moving picture), age healing to original rest, wet band. Before those comparisons there was
one untuned run of free and bonded, and an 8-cell parameter grid (`tune.py`: disorder 6 or 20, tip 1 or 0.5,
`ks` 0.02 or 0.08) used to pick the constants. The wet band was added after the age healing failed limit 3.

## Rerun

From `/Users/matt/Github/f_/scratch/cracks` (`R="uv run --no-project --with numpy --with scipy --with pillow python3"`):

```
$R main.py    # static cases: metrics.json, sheet_rotation, sheet_picture_size, sheet_render_compare
$R long.py    # keep-alive: long_metrics.json, long_share, long_strip, long_*.gif
$R strip2.py  # long_keepalive_strip.png (needs long.py's GIFs)
$R tune.py    # tune_bonded.png
$R check.py   # tight solver, seeds 3 to 10, NumPy time per iteration
$R under.py   # main case under 3,000 points
$R first.py   # first untuned run (now runs with the tip rule off by default)
```

The GIFs include the growth from an uncracked film (frames 0 to about 200).

## Not tested

- Anything in Max or `v8`: speed, memory, drawing the lines with the renderer in `ideas/beyond_pix.md`.
- A non-square frame (16:9 at equal spacing needs about 1.8 times the points, or larger spacing).
- A real or video picture; only hard two-tone shapes. A moving picture was run only with the mechanism that
  failed limit 3, so whether cracks follow a video cleanly is open.
- Sensitivity to the tip factor other than 0.5 and 1.
- Limit 1 and 2 on the long runs.
- Width, color or age-based drawing; hierarchical widths as in real craquelure.

## Sources

One web search, 2026-12-22; only the search summary was read, no page opened, no code copied.

- Algorithms for generating planar networks simulating hierarchical patterns of cracks formed during film drying,
  https://arxiv.org/pdf/2603.24171, search summary 2026-12-22. License: not checked. Took: idea (note that
  spring-network patterns depend strongly on the net's geometry).
- Leung and Néda (2000), Pattern formation and selection in quasi-static fracture,
  https://arxiv.org/abs/cond-mat/0006061, search summary 2026-12-22. License: not checked. Took: nothing (it
  supports the bonded film giving cells of a set size).
- Spring-block and spring-network fracture, damped Jacobi relaxation, Weibull strengths: from model memory, not
  checked. The crack-tip rule and the wet band were made up for this run; no source consulted that we know of.
- Idea note: `ideas/cracks_craquelure.md`.
