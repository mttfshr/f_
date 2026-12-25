# jit.fx against the ideas files — overlap reading

_Written 2026-11-25. Offline reading by Claude; nothing was run in Max._
_Companion to [jit_fx.md](jit_fx.md) (the catalog). Labels: **(read)** = seen in a file this
session; **(inferred)** = worked out, not observed; **(not read)** = I did not open it._

## Scope, stated up front

`ideas/` has 109 files. I did **not** read them all. I read the first lines of 24 candidate
notes and passages of about 8 more, picked by keyword search against the jit.fx catalog and
the index. Notes read only for a head or passage are named in each row. Files that had
keyword hits but that I did **not** open: `audio_inspired_visual`, `xray_package_candidates`,
`cross_synthesis`, `gpu_gems_research`, `dspless_control_modules`, `CV_TRIGGER_INVENTORY`,
`web_shim_candidates`, `entrainment`, `f_tf_backlog`, `vsynth_gaps` (read for three lines
only). Paused modules (`.specify/paused/`) were left out per `CLAUDE.md`.

Already done once: `ideas/f_tf_research.md` section 4 is a jit.fx platform audit from
2026-10-17 (the tensor family: kuwahara, directional, flowfield, tp.filter, sobel, repos,
bilateral, co.glow). This reading does not redo it; it covers the rest of the ideas.

## New facts from reading source (they change two open questions in jit_fx.md)

- **`an.min/max/mean` output a 1×1 texture, not a number (read).** `jit.fx.an.mean.js`
  halves the width, then the height, by averaging texel pairs until the texture is 1×1,
  and sends that texture name out. Getting a scalar still needs a readback.
  The pair read uses explicit texel coordinates, which is the pattern `f_deflicker.md`
  says it needed (`sample()` does not interpolate here; build reductions from nearest
  reads). Whether `an.mean` is exact on odd sizes: **read in source 2026-11-29 (Claude, offline, `code/fx/js/jit.fx.an.mean.js` and `jxs/jit.fx.an.mean.h.jxs`; not run): not exact when a stage is odd.** Each stage outputs `floor(w/2 + 0.5)` texels, each the average of texel `x` and `x+1` (`(a+b)*0.5`), so an odd width's last texel reads one past the edge. Whether that read clamps (last column counted twice) or returns 0 depends on the rectangle texture's border mode: not checked. 1080 goes 540, 270, 135 (odd), 68, 34, 17 (odd), 9, 5, 3, 2, 1; 1920 reaches 15 (odd). Power-of-two sizes are exact (halving is exact in binary). The output type follows `autotype` of the input.
- **`tp.delay` is a 3D-texture ring (read).** One `jit.gl.texture` of size
  `w × h × max_delay`, written at `count % max_delay`, read at a fractional slice.
  Changing the input size or `max_delay` reassigns the texture's dims; that probably
  discards the history **(inferred)**. Texture type follows the input (`autotype`).
- **`slide` and `conway` are one-slab feedback loops on `fdbkTex` (read).**
  `slide`: input plus the previous output into `tp.slide.jxs`. `conway`: a combine pass
  (input thresholded by `amt`, merged with the previous state) then an evolve pass, with
  nearest filtering on the feedback texture.

## Reading, idea by idea

Overlap is graded **covers**, **partial**, **building block**, or **none**.

| Idea (status in INDEX) | jit.fx candidate | Grade | What it covers, and what it does not |
|---|---|---|---|
| `f_deflicker` ⚪ | `an.mean` + `slide` (or `tp.filter`) | building block | The note's step 1 (reduce the frame to 1×1 per channel) is what `an.mean` does. Step 2 (a 1×1 tracker moving ~0.005 per frame) fits a one-pole `slide` on the 1×1 **only if** `slide_up` and `slide_down` can be set equal; the maxref gives defaults 0 and 1 and I did not read `tp.slide.jxs` for their meaning. Step 3 (rescale `in × usual/current`, capped) is not any jit.fx: custom pix. Latency and per-channel vs luma-only are the module's own. Could shorten the build and replace the T075 reduction chain **(inferred)**. |
| `f_ca` ⚪ | `conway` | partial | `conway` is Life only; state is "luminance above `amt`" (binary) from the input, merged with its own feedback. The note wants a rule menu (Life, Ising, forest fire, river), age trails and multi-state; none of that is exposed. A fine reference implementation of the loop, not a substitute. Built 2026-12-17 as `f_ca` (no river rule). |
| `f_adapt` ⚪ | `slide`, `tp.filter`, `co.difference` | partial | Habituation, novelty (`0.5 + current − memory`), cascade (slides in series) and temporal band-pass (two lags subtracted) are all compositions of a per-pixel one-pole plus a difference **(inferred)**. Change-gated memory and the rotating resonator pair are not covered. The deciding question is whether `slide`'s up/down split behaves as a plain one-pole at equal settings. |
| `f_vf_temporal_smooth` ⚪ (gate P-tensor-vecfield-ops) | `slide`, `tp.filter` | partial, with a caution | A per-channel one-pole on an encoded vecfield (0.5 = zero) is linear in the encoding, so symmetric smoothing works **(inferred)**. An asymmetric up/down split would bias the vectors, so only equal settings are valid. `tp.filter` is the same recurrence as `f_tf_smooth` (already audited in `f_tf_research.md`). Does not remove the note's reason for existing: float32 guarantees and neutral-input gating. |
| `f_vf_mix` ⚪ (same gate) | `tr.xfade`, `co.average`, `co.normal` | partial | A crossfade between two encoded fields is linear, so `tr.xfade` or `co.average` should do it **(inferred)**. Additive mixing does not: `co.additive` adds the encodings, so the neutral 0.5 + 0.5 = 1.0 (a large constant offset). The note's "additive" mode needs `a + b − 0.5`, which is not a jit.fx. Output type of the slab/pix (float32?) not checked. |
| `f_texture_sampler`, `variable_framerate`, `f_loop_to_cycle` ⚪ (gate P-feasibility) | `tp.delay` | building block | `tp.delay` is a GPU-resident ring with fractional read and `interp`, the delay-line half of the sampler. Not covered: triggered record, slots/choke, rate and direction, loop points. It is another working example for the gate's question (GPU-resident frames), next to `vs_frame_delay` and `jit.gl.textureset`, and it follows the input texture type. Not a feasibility proof for float32 vecfields: not tested. |
| `f_mosh` ⚪ | `repos`, `tp.delay` | partial (one step) | The note's "predict" step (sample the held image at `uv − block_vector`) is a displacement by a vector texture: `repos` (second input displaces the first, `mode` 0 = absolute offsets) may do it **(inferred, mode semantics unread)**. Block-constant vectors, nearest sampling, the held-reference feedback and key-frame refresh are not in jit.fx. Motion vectors come from `f_vf_lk`, not jit.fx. |
| `f_raster` ⚪ | `ameba` (name only) | none likely | `f_raster` is a clean downsample then nearest or bilinear upsample. `ameba` is described as "downsample/upsample with non-obvious results" with `steps`, `mode` (wrap) and `gain`: a stylized variant. I read its maxref but **not** its genjit. The clean version is a plain `jit.gl.slab` with `@dim`, not a jit.fx. |
| `f_util_analysis` ⚪ | `an.mean`, `an.min`, `an.max` | partial | Global mean, min and max are covered as 1×1 textures. `f_util_profile` (1×N), centroid, regional contrast and dominant frequency are not. Variance and motion energy look like short compositions (square-then-mean; `co.difference` then `an.mean`) **(inferred)**. `f_util_envelope` is explicitly scalars-only, so it sits downstream of the readback, not of `an.*`. |
| `godray_radial_accumulation` 🔵 (tabled, "composition not a module") | `cf.radial` | building block | `cf.radial` has `amt`, `center`, `mode` radial or spin: a radial blur about a point. The note's technique steps toward a light with a per-sample decay and a threshold pass; `cf.radial` lists no decay or weight control, so it is the base, not the effect **(inferred from the attribute list)**. |
| `glow_profile_and_afterimage` 🔵 | `blur`, `wake`, `slide` | partial | Separable Gaussian is `blur` (two passes, `amt`). Afterimage and persistence: `wake` (`ff`, `fb`, `bleed`, `gain`) and `slide` are the shipped versions of feedback with a kernel and a per-pixel one-pole. The note's "glow profile" (a shaped falloff) is not exposed by `blur`. |
| `incremental_gaussian_taps` 🔵 | none | none | An optimization inside the library's own tap loops. jit.fx `blur` does not help with `f_vf_glow`'s anisotropic loop. |
| `f_vf_smear` ⚪ | `cf.directional`, `ge.flowfield` | none for the goal | Already assessed in `f_tf_research.md` §4: `cf.directional` is a fixed-direction 3-tap, `ge.flowfield` draws lines from a field but is not LIC. No jit.fx convolves noise along a per-pixel field. |
| `f_gabor` ⚪ | `sobel` | none | Per the earlier audit, `sobel` is magnitude only; no jit.fx has an oriented band-pass kernel. |
| `f_print_styles` ⚪ (stages 1–3 built) | `bitcrush`, `threshold`, `blur`, `grain` | partial, minor | `f_halftone` and `f_vf_erode` are built, so this is mostly moot. Still: "blur then re-threshold" (dot gain) is `blur` then `threshold` with a `smoothness`; `bitcrush` has dithering modes that overlap `f_halftone`'s Bayer; `grain` is film grain, which from its digest is not the low-frequency mottle the note wants **(inferred)**. |
| `lut_curve_and_color_controls` 🔵 (read head only) | `brcosa`, `hue`, `lin2srgb`/`srgb2lin`, `rgb2luma` | partial | The library already has `f_channel_grader`, `f_tone_curve`, `f_hue_processor`, `f_luma_processor`. jit.fx adds a brightness/contrast/saturation trio, hue rotate, and explicit sRGB↔linear converters; the last is the one the library lacks per this read (not checked against all modules). |
| `f_anamorph_unnamed` ⚪ (read head only) | `rota` | partial | The static, fixed-axis squeeze is an anisotropic `zoom` (2 values) plus `anchor`, with `theta` for the axis. Order of rotate versus scale was not checked. The field-driven version needs custom code. |
| `f_lens_tiltshift_split`, `f_lens` | `cf.tiltshift`, `camera` | covers (tilt) | Already resolved and gated as P-focus; see jit_fx.md. `camera` (zoom, `lookat`, `tilt`, motion `blur_amount`, `boundmode`) is a separate shipped object not discussed in those notes. |
| `f_sparkle` ⚪ | `threshold` (gate only) | none | No jit.fx draws star or cross glints. `threshold` could supply the highlight mask; `co.glow` is isotropic. |
| `f_vf_channelmap` ⚪ | none | none | `dimmap` remaps texture *dimensions*, not channels. |

## Things in jit.fx the ideas files do not mention (in what I read)

Search of `ideas/` found no note for: pixel sorting (`pixelsorting`, `bsort`), CRT or VHS
looks, `kuwahara` as a look (only as tensor precedent), Voronoi/Delaunay from an image
(`ge.pattern`, `ge.lineinterp`, `ge.randlines`), `bilateral`, `tp.warp` (luminance-driven
time displacement), transitions (`tr.*`), keying (`co.chromakey`, `co.lumakey`), `multiplex`
and `concat`. `vsynth_gaps.md` says compositing, color processing, keying and mixing are
already comprehensive in Vsynth **(per the docs; three lines read)**, so `co.*` and `tr.*`
are probably redundant. The rest are candidate "wrap it with an f_ UI" items, which is the
same shape as the shelved `f_focus` (gate P-focus: "a UI wrapper around one native object").
`ge.pattern` may touch `voronoi_vs_texture_bombing.md` and `f_grain`'s Voronoi; **not read**.

## Gates touched (scanned `.specify/gates.md` by name, 2026-11-25)

- **P-focus:** `cf.tiltshift` facts in jit_fx.md are the candidate gap list. Nothing cleared.
- **P-tensor-vecfield-ops** (`f_vf_temporal_smooth` and `f_vf_mix` tabled): this reading says
  a symmetric `slide` or `tp.filter` and a `tr.xfade` / `co.average` cover the simple cases of
  both, **inferred**. The row's tripwire (a chain needs a vecfield smooth or mix) is unchanged;
  what changes is the cost of meeting it. Nothing cleared.
- **P-feasibility** (`f_texture_sampler` and kin): `tp.delay` is one more GPU-resident ring to
  weigh. Nothing cleared.
- Rows for `f_deflicker`, `f_adapt`, `f_ca`, `f_mosh`, `f_raster`, `f_sparkle`, `f_gabor`: no
  gates row found by name.

## Addendum 2026-11-27 — six ideas notes written after this reading

Offline, Claude, from this file and `jit_fx.md`; nothing run in Max. Six notes were added
to `ideas/` on 2026-11-27 and were checked against jit.fx. No grade above changed.

| Idea (status in INDEX) | jit.fx candidate | Grade | What it covers, and what it does not |
|---|---|---|---|
| `media_artifacts_map` 🔵 | `crt`, `vhs`, `bitcrush`, `grain`, `pixelsorting`, `bsort`, `tp.delay`, `tp.warp`, `repos`, `wake`, `slide` | partial (the stock looks) | `crt` (curvature, scanlines, grille, aberration, interference, noise, roll bar, vignette) and `vhs` (smear, wiggle) are shipped, judged from attribute names only. Not covered: dropouts, tracking band, head switching, held-block faults, key-frame loss, generation loss with a degrade step, moiré. `tp.warp` and `repos` are possible building blocks for `f_mosh` and motion-dependent artifacts (**inferred**) |
| `f_cgl` ⚪ | none | none | No jit.fx is a PDE solver or complex-field generator |
| `f_nematic` ⚪ | `cf.kuwahara` (internal structure-tensor pass) | none | Derived from an image, not a generator; no jit.fx emits a tensor texture |
| `f_solver_outlets` 🔵 | `ge.pattern` (channel-packed faces) | precedent only | jit.fx packs several faces into one texture's channels; f_ uses separate typed outlets |
| `phenomena_survey` 🔵 | `conway`, `wake`, `slide`, `ge.pattern` | partial, minor | `conway` is Life only; the feedback loops are precedents for a local-stencil loop. Nothing covers waves, thin film, nematics, sandpiles or coupled map lattices |
| `axes_of_investigation` 🔵 | none | none | A framing note, not a module idea |

Added to "Things in jit.fx the ideas files do not mention": CRT and VHS looks and pixel
sorting are now named in `ideas/media_artifacts_map.md`, which does not recommend building
them (they ship in Jitter Tools).

## Addendum 2026-12-21: the `beyond_pix.md` set

Offline, Claude, from this file and `jit_fx.md`; nothing run in Max. Twenty-two ideas not centered on
`jit.gl.pix` were checked. No grade above changed. Only these have a jit.fx neighbor:

| Idea | jit.fx candidate | Grade | What it covers, and what it does not |
|---|---|---|---|
| `streamline_pathline_streakline` (lines as strokes) | `ge.flowfield` | partial (inferred) | Draws lines from an input image; keeps no line as an object, no pathline or streakline |
| `one_line_picture` | `ge.randlines`, `ge.lineinterp` | none likely | Lines from an image, no single route (judged from attributes) |
| `seed_distribution_beyond_grid` (relaxed points) | `ge.pattern` | building block | One mode outputs cell ID, distance and center coordinates; its point placement was not read |
| `homeostat` | `an.mean`, `co.difference` | building block | Could measure activity; the result is a 1x1 texture and still needs a readback |
| `point_morph` | `tr.*` | none | Transitions mix in place; none moves material |

## What would settle the inferred items (live, in Max)

1. `slide` at equal up/down on a flat-then-step input: is it a plain one-pole, and what
   rate does a given value give? (Decides `f_deflicker` step 2, `f_adapt`, vecfield smooth.)
2. `an.mean` on a 1×1 target after a known gradient: exact, and what type does it return
   for a float32 input? (Decides whether `f_deflicker` can skip building the reduction.)
3. `tr.xfade` / `co.average` on two vecfield textures: float32 preserved? (`tr.xfade` on two tensors: yes by eye, not read back, Claude, in Max, 2026-12-24; vecfields and `co.average` not tried.) Output equals
   the expected linear mix? (Decides the simple case of `f_vf_mix`.)
4. `repos` with a block-constant vector texture, `mode 0`: does it reproduce a nearest-sample
   displacement? (Decides whether `f_mosh` needs its own predict pass.)
5. `tp.delay` with `max_delay` changed mid-run: history lost or kept?
