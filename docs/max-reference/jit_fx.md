# jit.fx — Reference

_Last updated: 2026-11-25_
_Status: **Offline read by Claude, 2026-11-25.** Every fact below comes from files
installed with Max (the Jitter Tools package, version 1.3.0), read as text. Nothing
was run in Max. Items marked **(inferred)** were worked out from reading code and
are not confirmed by a run or a live look. Items marked **(per the docs)** are
repo statements this file did not re-check._

## What it is

`jit.fx.*` is a set of 83 texture-in, texture-out effect objects shipped in the
**Jitter Tools** package (`package-info.json`: author Cycling '74, version 1.3.0,
`max_version_min` 9.0). They are not externals. Each name is a *mapping* to a
`jit.gl.slab`, `jit.gl.pix` or `v8` script, defined in `init/jitter-tools-objectmappings.txt`.

Install root (all paths below are relative to it):
`/Applications/Max.app/Contents/Resources/C74/packages/Jitter Tools/`

| What | Where |
|---|---|
| Name → implementation mapping | `init/jitter-tools-objectmappings.txt` |
| Reference pages (the maxref XML) | `docs/jit.fx/jit.fx.<name>.maxref.xml` (83) |
| Help patchers | `help/jit.fx-help/jit.fx.<name>.maxhelp` (83) |
| v8 wrappers | `code/fx/js/*.js` |
| Shared wrapper includes | `code/fx/js/jit.fx.include.{js,base.js,attrs.js,input.js}` |
| Shaders (slab) | `code/fx/jxs/*.jxs`; composite ops `co.*.jxs` are mapped by bare filename |
| Gen (pix) | `code/fx/gen/fx.*.genjit` |

Aliases: `jit.fx.blur` = `jit.fx.cf.gaussian.js`; `jit.fx.delay` = `jit.fx.tp.delay.js`.
Two shaders have irregular names: `jit.fx.alphaglue` → `cc.alphaglue.jxs`,
`jit.fx.repos` → `jit.fx.td.repos.jxs`.

## Three implementation kinds

This decides which attributes and behaviors an object has, so check it first.

| Kind | Mapping | Objects | Behaves like |
|---|---|---|---|
| **v8 wrapper** | `v8 jit.fx.<x>.js` | blur/cf.gaussian, cf.radial, cf.directional, cf.tiltshift, cf.kuwahara, an.*, tp.*/delay, ge.*, slide, wake, brass, conway, rota, pixelsorting, bsort, camera, concat, multiplex, subtexture, dimmap, tr.huefade/rotfade/slide/zoomfade | A JS object that owns one or more `jit.gl.slab` (and sometimes `jit.gl.texture`) peers and renders multi-pass. Not a `jit.gl.slab` itself. |
| **Slab** | `jit.gl.slab @file <x>.jxs @inputs N` | threshold, sobel, hue, bitcrush, grain, crt, vhs, repos, lin2srgb, srgb2lin, rgb2luma, alphaglue, cf.sharpen, cf.bilateral, all `co.*`, tr.dissolve/gridwipe/shrinkwipe/vignettes | A plain `jit.gl.slab`: single pass, shader params are the attributes. |
| **Pix** | `jit.gl.pix @gen fx.<x>.genjit` | brcosa, altern, ameba, eclipse, tr.xfade, co.alphablend | A plain `jit.gl.pix` running a gen patcher. |

Consequence: the slab and pix ones have `jit.gl.slab`/`jit.gl.pix` behavior and
attributes on top of what the maxref lists (not confirmed by this read: the maxrefs
list only the effect params plus `adapt`, `bypass`, `dim`). The v8 ones are
different objects and have only what their script declares.

## v8 wrapper behavior (read from the include files)

`jit.fx.include.js` is three includes: base, attrs, input. What they set up:

- **Outlet:** one, type `jit_gl_texture`; the message is `jit_gl_texture <texname>`.
- **Context:** `drawto` is found implicitly (`implicit.context.js`), or set with `@drawto`.
  `drawto` is forwarded to every peer object.
- **Inputs:** a `jit_gl_texture` or `jit_matrix` message on inlet 0 is the main input.
  A matrix is first uploaded through a `jit.gl.texture`. Inlet 1 (two-input effects)
  goes to the slab's second input (`activeinput = 1`).
- **Rendering is input-driven (inferred):** `drawfx(name)` is called from the
  `jit_gl_texture` handler on inlet 0. No `qmetro` or `draw` handling exists in the
  include. So a new frame of output follows a new message on inlet 0, and a `bang`
  re-runs it on the last texture name.
- **`enable 0`:** all input is ignored and no output is sent.
- **`bypass 1`:** the inlet-0 texture name is passed straight to the outlet; inlet 1 is
  ignored; peers are disabled. (A bypassed temporal effect's state therefore stops
  updating **(inferred)**.)
- **`adapt` / `dim`:** `adapt 1` (default) makes the output dims follow the leftmost
  input; `dim w h` is the output size otherwise (clamped to at least 1).
- The maxref pages do not all list the five common attributes: `tp.filter`, `tp.warp`
  and `multiplex` list only `bypass` and `drawto`; `concat` lists `bypass`, `drawto`,
  `enable`; `subtexture` lacks `adapt`. Whether the object lacks them or the page omits
  them was not checked.

## Catalog

Attribute defaults are the values in the **source `var`** where this read could check
it, which can differ from the maxref (see Discrepancies). `—` means the maxref gave no
default and the source was not checked. Slab/pix params in the tables below have no
declared ranges in the maxref unless a range is shown.

### cf — convolution / spatial filters

| Object | Kind | Inputs | Attributes (defaults) |
|---|---|---|---|
| `jit.fx.blur` / `cf.gaussian` | v8 | 1 | `amt` (src 0). Two separable passes (h, v). |
| `cf.directional` | v8 | 1 | `amt` (src 0), `angle` degrees (src 0) |
| `cf.radial` | v8 | 1 | `amt` (src 0), `center` 0.5 0.5, `mode` radial\|spin |
| `cf.tiltshift` | v8 | 1 | `blur_amount` 1 (0–100), `slope` 1 (0–100), `angle` deg 0, `center` 0 0, `mode` radial\|linear |
| `cf.kuwahara` | v8 | 1 | `kernel_size` 14 (2–20), `pre_blur` 4 (0–10), `sharpness` 10 (0–100), `hardness` 1 (0–1). Anisotropic; has gaussian and structure-tensor sub-passes (`kuwahara.tensor.jxs`). |
| `cf.sharpen` | slab | 1 | `amt` |
| `cf.bilateral` | slab | 1 | none listed |

`cf.tiltshift` mechanics (from `jit.fx.cf.tiltshift.js`): a mask slab builds a focus
mask, then **5 iterations** of vertical + horizontal blur, with the blur amount
multiplied by 1.3333 each iteration (tile offset `128 * i`). Cost is roughly 11
passes per frame; treat that as a count read from the script, not a measurement.

### co — composite (two texture inputs, slab)

Same shape each: `amount` (float4, per-plane blend, 0 = left input, 1 = full effect).
Members: `accum` (`erase_color`), `additive`, `average`, `brightlight`, `burn`,
`darken`, `difference`, `dodge`, `exclude`, `freeze`, `glow`, `hardlight`, `heat`,
`inverse`, `lighten`, `multiply`, `negate`, `normal`, `overlay`, `reflect`, `screen`,
`softlight`, `stamp`, `subtractive`.
Keying ones differ: `chromakey` (`color` rgba, `tol`, `fade`, `invert`, `mode`, `binary`),
`lumakey` (`luma`, `lumcoeff`, `tol`, `fade`, `invert`, `mode`, `binary`),
`alphablend` (pix; `invert`).

### tr — transitions (two texture inputs)

| Object | Kind | Attributes |
|---|---|---|
| `tr.xfade` | pix | `xfade` (outside 0–1 allowed, per the docs). With no `@type`, a float32 tensor looked the same as with `@type float32` (Claude, in Max, screenshots, 2026-12-24) |
| `tr.dissolve` | slab | `amt`, `fade`, `freq` |
| `tr.gridwipe` | slab | `wipe` (2), `fade` (2), `scale` (2), `origin` (2), `invert` |
| `tr.shrinkwipe` | slab | `wipe` (2), `fade` (2), `scale` (2), `invert` |
| `tr.vignettes` | slab | `wipe`, `fade`, `scale` (2), `invert` |
| `tr.huefade` | v8 | `amt` 0–1 |
| `tr.rotfade` | v8 | `amt`, `rotation` 45°, `motionblur` on/off, `bluramount` 1 |
| `tr.slide` | v8 | `amt`, `slidedir` horizontal\|vertical, `motionblur`, `bluramount` |
| `tr.zoomfade` | v8 | `amt`, `zoom` 1, `motionblur`, `bluramount` |

### tp — temporal

| Object | Kind | Inputs | Attributes (src defaults) |
|---|---|---|---|
| `tp.delay` / `jit.fx.delay` | v8 | 1 | `delay` frames 0, `max_delay` frames 30 (sets memory), `interp` 1 (linear between frames) |
| `tp.filter` | v8 | 1 | `filtertype` lowpass\|hipass\|bandpass\|bandreject, `cutoff` 2, `q` 0.2 (min 0.02), `fps` 30 |
| `tp.warp` | v8 | 2 | `num_slices` 80 (min 1; memory). Second input's luminance drives time. |
| `slide` | v8 | 1 | `slide_up` 0, `slide_down` 1. Per-pixel temporal envelope follower (per the maxref digest). |
| `wake` | v8 | 1 | `ff` 1, `fb` 0, `gain` 0, `bleed` 0. Feedback with a convolution stage. |

`tp.filter` internals (from `jit.fx.tp.filter.js`): coefficients `a0 a1 a2 b1 b2` are
computed in JS from `cutoff`, `q`, `fps` and passed as slab params; the slab has
**5 inputs and 4 outputs**, with `texIn0.type = float32` and the five state textures
defaulting to black. Recurrence as given in `f_tf_smooth.md`:
`out = in0·a0 + in1·a1 + in2·a2 − in3·b1 − in4·b2`. 
### ge — generative, drawn from the input image

| Object | Attributes (src defaults) |
|---|---|
| `ge.flowfield` | `rotation` 0.5, `step` 1, `indimscale` 0.25 0.25, `filter` 0, `randomness` 0, `alpha` 0.05, `fade` 0, `blend` (add, multiply, screen, exclusion, colorblend, alphablend, coloradd, alphaadd; default alphablend) |
| `ge.randlines` | `amt` 0.5, `radius` 100, `alpha` 0.2, `indimscale` 0.5 0.5, `blend` (same list) |
| `ge.lineinterp` | `range` 0 0.5, `rangemode` (hue, saturation, luminance, red, green, blue, alpha, edge), `dimmode` (horizontal, vertical, primary_diagonal, secondary_diagonal), `colormode` (interp, sort_up, sort_down), `outputmode` mix\|effect |
| `ge.pattern` | `mode` (voronoi, delaunay, vor(R)+del(G), cellID(R)+distance(G)+centerUVs(BA)), `amt` 0.5, `radius` 0.3, `randomness` 0.01, `num_edges` 25 (3–100), `line_width` 1, `line_growth` 0, `line_fade` 1, `fraction` 1, `start_angle` 0 (in the source; not in the maxref), `indimscale` 1 1, `colorize` 1 |

### an — analysis (one texture in; reports values)

`an.min`, `an.max`, `an.mean`: report per-plane values for the input texture
(horizontal then vertical reduction passes in the `.h`/`.v` jxs). No attributes beyond
the common ones. **How and where the values are output is not documented in the
maxref, and the outlet declared by the wrapper base is `jit_gl_texture` — read the
help patcher before relying on these as scalar sources.**

### Color, tone and look (single input)

| Object | Kind | Attributes |
|---|---|---|
| `brcosa` | pix | `brightness` 1, `contrast` 1, `saturation` 1, `luma` 0.62 0.62 0.62 (from the gen patcher) |
| `hue` | slab | `hue` degrees; luminance preserved |
| `threshold` | slab | `amt`, `smoothness` |
| `bitcrush` | slab | `color_levels` 256, `dithering` (algorithm select) |
| `grain` | slab | `amt` 0.5, `size` 3, `colored` 1, `color_tint` 0.6 |
| `rgb2luma` | slab | `rscale` .299, `gscale` .587, `bscale` .114, `ascale` 0 |
| `lin2srgb`, `srgb2lin` | slab | none |
| `sobel` | slab | `threshold` |
| `brass` | v8 | `width` 1, `offset` rgba 0.5 0.5 0.5 0.5 (emboss + tint) |
| `crt` | slab | `warp_amount` .1, `scan_line_strength` 8, `grille_amount` .1, `grille_scale` .15 .15, `aberation_amount` .5 (sic), `interference_amount` .2, `noise_amount` .03, `roll_line_amount` .3, `roll_speed` 1, `vignette_amount` .6, `vignette_intensity` .4, `filter` (enum) |
| `vhs` | slab | `smear` 1, `wiggle` .3, `wiggle_speed` 25, `filter` (enum) |
| `altern` | pix | `bgcolor`, `interval` 1 1, `width` 1 1 |
| `ameba` | pix | `steps` 2 2, `mode` (0 = wrap), `gain` 1 |
| `eclipse` | pix | 2 inputs; `steps` 1 1, `mode`, `enable_tint` |
| `conway` | v8 | `amt` 0.5 (luminance threshold for "alive") |
| `pixelsorting` | v8 | `threshold` 0.5 (on the red channel), `invert`, `dimmode` horizontal\|vertical, `sortdir` ascending\|descending, `max_iterations` 1000 |
| `bsort` | v8 | `dimmode` horizontal\|vertical, `max_iterations` 1000 (-1 = by texture size, per the docs) |

### Geometry, layout, utility

| Object | Kind | Inputs | Attributes |
|---|---|---|---|
| `rota` | v8 | 1 | `theta` **radians** 0, `anchor` 0 0 (the maxref says 0.5 0.5), `offset` **pixels** 0 0, `zoom` 1 1, `boundmode` 0–4 |
| `camera` | v8 | 1 | `zoom` 0 (−100–100), `lookat` 0 0, `tilt`, `blur_amount` 1 (0–100), `boundmode` clamp\|repeat\|clampedge\|clampborder\|mirroredrepeat |
| `repos` | slab | 2 | `amt`, `mode` (0 absolute offsets), `channel` 0 1, `boundmode`. Displaces tex 0 by tex 1. |
| `alphaglue` | slab | 2 | `plane`, `thresh`, `fade`, `lum2alpha`, `lumcoeff` |
| `concat` | v8 | 2 | `concatdim` horizontal\|vertical |
| `multiplex` | v8 | 2 | `multiplexdim` horizontal\|vertical (interleave) |
| `subtexture` | v8 | 1 | `offset` ints 0 0 (output size from `dim`) |
| `dimmap` | v8 | 1 | `map`, `invert` (remap or flip dimensions) |

## Discrepancies and traps found in this read

Each is a difference between two shipped files, or between a file and its own text.
None was tested live.

1. **Blur-family defaults disagree.** For `blur`/`cf.gaussian`, `cf.radial` and
   `cf.directional` the source has `var amt = 0` (and calls the setter with it), while
   `declareattribute` declares `default: 1.0` and the maxref says "default = 0" in the
   description and `1` in the attribute metadata. **(inferred)** the object starts at 0
   (no blur); set `amt` explicitly instead of trusting either default.
2. **`ge.flowfield`:** source vars are `filter 0`, `randomness 0`, `fade 0`, while the
   maxref metadata gives 1 for each.
3. **`rota` `anchor`:** maxref text says 0.5 0.5, source and metadata say 0 0.
   `theta` is radians; `offset` is pixels, not normalized.
4. **`bsort`:** source initial value is the misspelling `"horizonal"`, which is not in
   the enum. Effect unknown; set `dimmode` explicitly.
5. **`cf.tiltshift` `center`** defaults to `0 0` in the source; the radial mode's
   frame of reference for `center` was not checked.
6. **Missing text:** `crt` and `vhs` `filter` have a placeholder description, and
   `crt`'s `aberation_amount` is misspelled in the attribute name (use it as spelled).
   Many `tr.*`, `rgb2luma` and `*2*` pages have empty or truncated descriptions.
7. **Enum values hidden in the XML:** the maxref lists `style="enum"` without the
   values for many attributes; the values in this file come from the scripts.
8. **`jit.fx.delay` and `jit.fx.tp.delay` are the same script.**
9. **Max 9.0+ only.** The package declares `max_version_min` 9.0 (see Packaging below).

## What this means for f_

Sourced from this repo's own docs and `.specify/`; this file did not re-verify them.

- **Tilt-shift:** `f_lens` once used `jit.fx.cf.tiltshift` downstream of `lens_pix`; the
  stage was removed 2026-09-23 (`docs/f-reference/f_lens.md`). The spec says it was
  "empirically confirmed working inside a Vsynth-context bpatcher"
  (`.specify/stable/f_lens/spec.md`, per the docs). `.specify/gates.md` row **P-focus**
  (`f_focus` shelved: "a UI wrapper around one native object") is the gate this
  reference touches; its tripwire is a concrete gap in the native object, and the
  facts above (fixed 5 iterations, `blur_amount` 0–100, `center` default 0 0,
  `mode` radial|linear only) are the candidate gaps to check against.
- **Temporal smoothing:** `f_tf_smooth` positions itself against `jit.fx.tp.filter`
  and lists its float32 handling, five-knob interface and no-`vs_black` gating as the
  gaps (`docs/f-reference/f_tf_smooth.md`). `.specify/stable/f_dynamics/spec.md` G6 (CLOSED
  2026-11-24, Claude, offline) records the same biquad read.
- **Precedents cited as design sources:** `jit.fx.cf.directional` (3-tap line integral,
  `f_tf_aniso_blur.md`), `jit.fx.cf.kuwahara` (in-pixel tensor decode, `f_tf_glyph.md`),
  `jit.fx.cf.sharpen` (naming, `f_tf_sharpen/spec.md`).
- **Tensor and vector data:** these objects are built for display textures. The repo
  notes `tp.filter` "garbage-in-garbage-outs on tensor data" (`f_tf_smooth.md`). Assume
  the same for any other `jit.fx` that gets signed or non-image data (not tested).
- **Dependency cost:** `jit.fx.*` exist only if the user has Jitter Tools (Max 9+).
  `.specify/packaging/tasks.md` T010 notes the library's own 9.0.0 minimum is
  unverified, so a `jit.fx` dependency is one more thing to test on 9.0.x.
- **Chain integration:** because v8 wrappers and slabs emit/accept `jit_gl_texture`
  names, they sit in a texture chain like any `jit.gl.slab`, but they own their own
  `jit.gl.texture` peers and render when input arrives. How that interacts with the
  library's bypass convention, `@type` guarantees and the Vsynth texture contract has
  not been checked here.

## Open questions (to settle in Max, not by reading)

- Output texture type and size for each v8 wrapper: float32 pass-through or char?
- `an.*` output: **partly answered 2026-11-25, read in source:** `an.mean` reduces to a 1×1
  texture and outputs that texture's name (see `jit_fx_vs_ideas.md`). Whether it is exact
  and what type it returns are still open.
- Whether two instances of a v8 wrapper in one patcher collide on any named peer.
- Whether `adapt 1` plus a changing input size reallocates the temporal state: for
  `tp.delay` the script reassigns the 3D texture's dims when input size or `max_delay`
  changes (history probably lost, **inferred**); `tp.filter` and `wake` not checked.
- Whether the maxref defaults or the source `var` values win at load (item 1 above).

## Related

- `docs/max-reference/jit_gl_pass_architecture.md`, `temporal_synthesis_architecture.md`
  (slab/pix chaining and feedback behavior).
- The Jitter Tools help folder (`help/jit.fx-help/`) is the place to look first for
  working usage of any single object.
