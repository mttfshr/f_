# f_tf_strain

**Type:** Processor (f_tensor producer)
**Status:** Built 2026-12-24; NumPy mirror 10/10 (offline). GPU bench 5/5 and module bench pass, 2026-12-24 (Claude). Cost at 1080p is not measured: the bench only gives an upper bound, 3.2 ms summed over four stages, which is its own overhead. Accepted without timing (Matt, 2026-12-24). The fluid demo passes Matt's live look, 2026-12-24; `f_rt` and a camera were not looked at (skipped, Matt, same day).

---

## What it does

Reads any vecfield and puts out **where the flow stretches and squeezes**, as a tensor that the tensor modules can draw. Feed it a fluid, a camera's motion or a solver, and `f_tf_hatch` or `f_tf_glyph` draws marks that line up with the stretch: they fan out from points and meet in three-way junctions, where hatching along the flow itself would make rings.

It is a pattern driven by motion, not a picture of motion. Flow that moves evenly, or only turns, gives nothing. It shows the stretch at this instant, so it doesn't trace the threads dye is drawn into.

---

## Signal Flow

```
in0 (vecfield) -> a   reads the flow either side of each place -> stretch tensor; spreading and spin
               -> bh, bv   average the tensor across, then down
               -> c   Axis, Gain, Floor -> four outlets
```

Stateless, at the render size.

---

## Parameters

| Param | Range | Default | Description |
|---|---|---|---|
| `axis` | Stretch, Squeeze | Stretch | Which way marks lie. The two are 90 degrees apart. |
| `gain` | 0-4 | 0.2 | Strength of the tensor, spreading and spin. Never changes direction. |
| `size` | 0.002-0.05 | 0.008 | How far apart the flow is read, in frame heights. Low follows fine detail, high only broad movement. |
| `average` | 0-0.08 | 0.03 | How far neighboring readings are blended, in frame heights. 0 is off. |
| `floor` | 0-1 | 0.1 | Hides stretch weaker than this, fading in up to twice this. Measured after Gain. |
| `bypass` | 0/1 | 0 | Neutral on every outlet. |

**Prefix:** `strain` - **Type:** `@type float32`. Ranges and defaults passed a live look on a fluid (Matt, 2026-12-24).

### Average

A flow that neither spreads nor gathers, which is most fluid solvers, always stretches in one clear direction at every place, so at Average 0 every glyph is a needle and directionality is 1 everywhere. Averaging lets neighbors disagree, and marks loosen there. Its cost is the same at any setting. Past about 8 times Size the readings are farther apart than the detail and may show as texture (inferred, not seen).

### Which vectors it expects

A vector's x is a fraction of the frame's width and its y a fraction of the height, as [`f_vecfield_type.md`](f_vecfield_type.md) says. A source that breaks the rule would make plain turning read as stretch on a wide frame. The library's vecfield producers were brought in line with it on 2026-12-24.

---

## Outlets

| Outlet | Content | Neutral |
|---|---|---|
| 0 | Raw tensor, not clipped (`f_tensor_type.md`) | (0, 0.5, 0, 1) |
| 1 | Packed tensor: doubled angle, strength, directionality. Not a vecfield; go through `f_tf_axisflow` | (0.5, 0.5, 0, 0) |
| 2 | Spreading, gray: above 0.5 spreads, below gathers | 0.5 |
| 3 | Spin, gray: above 0.5 clockwise, below counterclockwise | 0.5 |

Outlets 2 and 3 follow Gain but not Average, Floor or Axis. The tensor alone can't say whether a place spreads or gathers; outlet 2 does.

---

## How it works

From the four slopes of the flow (how each component changes across and down), the symmetric part S is the stretch and the rest is spin. With p = |Sxx + Syy| / 2 and d = hypot((Sxx - Syy) / 2, Sxy):

- strength = p + d, directionality = d / (p + d);
- Jxx = strength/2 - (Sxx - Syy)/4, Jxy = -Sxy/2, Jyy = strength/2 + (Sxx - Syy)/4.

Squeezing is negative and a tensor can't hold that, so its size goes into the strength and its axis into the tensor. The strongest axis is the greatest squeeze, because the tensor modules draw at 90 degrees to it.

---

## Typical use

```
f_vf_fluid                   -> f_tf_strain (outlet 0) -> f_tf_hatch
f_rt (outlet 1)              -> f_tf_strain (outlet 0) -> f_tf_glyph
camera -> f_vf_lk (outlet 0) -> f_tf_strain (outlet 0) -> f_tf_smooth -> f_tf_hatch
```

---

## Notes and limits

- **Too busy or full frame:** raise Floor or lower Gain first. On the test fluid, strain covered 96% of the frame before Floor.
- **Blocky flows:** solvers often run small and are scaled up. Raise Size if their grid shows.
- **Limited vectors:** a source that caps long vectors leaves false stretch around the capped area. Turn that source's Gain down.
- **Flows that flip,** such as `f_crack` outlet 1 across a crack, read as strong stretch there.
- May run one frame behind its source (inferred from the wiring, not measured).
- Spec, plan, tasks: `.specify/stable/f_tf_strain/`. Tests: `tests/modules/tf_strain/`.

---

## References

- Strain rate as the symmetric part of a velocity gradient: standard fluid mechanics, from memory, no source consulted.
- The strength and directionality encoding was worked out here; no source consulted that we know of. No code was taken from other implementations.

---

## Provenance

- **Used:** strain rate as the symmetric part of a velocity gradient, from model memory, not checked against a source (2026-12-24). This library's own `f_tf_tensormap`, `f_vf_fluid` and `f_nematic` for the tensor formats, the unconnected gate and the drawing convention.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the encoding of stretch as a tensor, the averaging, the Floor fade and the codeboxes; no source consulted that we know of.
- **How known:** recorded at the time (2026-12-24), in `.specify/stable/f_tf_strain/spec.md`.
- **Listed in the tensor family's shared idea notes, nothing taken for this module:** http://people.cs.uchicago.edu/~glk/pubs/pdf/Kindlmann-Superquad1-Table2-VisSym-2004.pdf, https://arxiv.org/pdf/1503.00992, https://collaborate.princeton.edu/en/publications/real-time-hatching-2, https://courses.cs.duke.edu/spring03/cps296.8/papers/cabralLineIntegralConvolutions.pdf, https://cycling74.com/releases/max/9.0.0, https://datalearner.com/academic/journal-papers/0920-5691/volumes-and-issues/31/paper-detail/12739, https://diglib.eg.org/items/9865e5fe-3d23-470e-8cf6-e571bebafb9b/full, https://dl.acm.org/doi/abs/10.1145/1572614.1572622, https://docs.cycling74.com/max8/refpages/jit.convolve, https://docs.cycling74.com/max8/refpages/jit.gl.mesh, https://docs.cycling74.com/max8/refpages/jit.gl.pass, https://docs.cycling74.com/max8/refpages/jit.sobel, https://docs.cycling74.com/userguide/max_define, https://github.com/Cycling74/cv.jit, https://github.com/papadanku/CShade/blob/main/shaders/cFlow.fx, https://gmic.eu/oldtutorial/_structuretensors.html, https://homepages.inf.ed.ac.uk/rbf/CVonline/LOCAL_COPIES/MORDOHAI/tensorvoting.html, https://kyprianidis.com/p/pg2009/jkyprian-pg2009.pdf, https://map-projections.net/tissot.php, https://mitra.stanford.edu/kundaje/marinovg/oak/various/programs/skimage/filters/ridges.py, https://perso.liris.cnrs.fr/victor.ostromoukhov/publications/pdf/SIGGRAPH95_ArtisticScreening.pdf, https://plugins.qgis.org/plugins/tiss, https://pmc.ncbi.nlm.nih.gov/articles/PMC2169197, https://tschumperle.users.greyc.fr/slides/slides_icip2011.pdf, https://umsl.edu/~kangh/Papers/kang_cgf09.pdf, https://umsl.edu/~kangh/Papers/kang_gm2011.pdf, https://unstats.un.org/unsd/geoinfo/ungegn/docs/_data_ICAcourses/_pdf/selfstudy/s06/S06_02b.pdf, https://vtk.org/doc/nightly/html/classvtkLineIntegralConvolution2D.html, https://www.cs.princeton.edu/courses/archive/spring16/cos426/papers/Kang09.pdf, https://www.cs.ubc.ca/labs/imager/tr/2002/secord2002b/secord.2002b.pdf, https://www.doi.org/10.1007/BFB0056195, https://www.mia.uni-saarland.de/weickert/Abstracts/ced-col.html, https://www.mia.uni-saarland.de/weickert/Papers/book.pdf, https://www.shadertoy.com/view/Md23DV, https://www2.cs.sfu.ca/~hamarneh/ecopy/spiemi2007c.pdf.
