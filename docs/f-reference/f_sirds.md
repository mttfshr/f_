# f_sirds — Bpatcher Spec

_Last updated: 2026-12-25_
_Status: Working_

## Concept

Single Image Random Dot Stereogram (SIRDS) generator. Strip-based real-time
construction per Policarpo, "Real-Time Stereograms," GPU Gems Ch. 41 (2004).
A grayscale depth texture drives horizontal pixel displacement of a
repeating pattern texture; when correctly converged, the viewer perceives
a 3D shape encoded in the depth map.

Named `sirds` rather than `stereogram` deliberately — this is one specific
construction technique (single-image, strip-based, random-dot). Stereo-pair
or anaglyph techniques would be a different, separate module if built later.

## Parameters

| Name | Type | Description |
|------|------|-------------|
| `bypass` | toggle | Bypass — shows the raw pattern texture, undisplaced (0/1) |
| `depth_factor` | float | Depth → horizontal displacement scaling — -0.3–0.3 |

Range tightened from the theoretical -1..1 to the practical -0.3..0.3 —
values beyond that mostly just distort rather than adding usable depth
(confirmed empirically). Sign flips displacement direction. This differs
from GPU Gems' `abs()` + depth-inversion convention for negative values —
not yet reconciled, see Open Questions.

`num_strips` is **not** a live parameter — fixed at build time (12,
proven working empirically). See Architecture below.

## Inlets

| Inlet | Type | Description |
|---|---|---|
| 0 | texture (required) | Pattern — the repeating visual content carrying the illusion. Stochastic, isotropic sources strongly preferred (structured/anisotropic sources disrupt the uniform-noise appearance the illusion needs). **Animate this, even subtly — see Key Findings.** |
| 1 | texture (optional, `vs_black` fallback) | Depth — luma-read, near/far. Unconnected = zero displacement everywhere, degrades gracefully to the flat tiled pattern. |

## Architecture

Forward chain of 13 `jit.gl.pix` stages — no `jit.gl.node`/`jit.gl.pass`
needed, confirmed delay-free at all 13 (bench on the shipped patcher, Claude,
2026-12-25).

- **Stage 0 (reference/seed):** tiles the pattern periodically via
  `mod(uv.x, strip_width) / strip_width`. No depth involvement, no masking
  outside its own strip — the pattern tile is periodic and has no real
  edge to run out of.
- **Stages 1–12 (depth-driven):** each reads the *previous* stage's
  already-resolved output, displaced by depth within its own strip region,
  passing through everywhere else. Byte-identical codebox apart from a
  baked `stage_index` constant.
- A stage cannot read the strip it is drawing. With a positive
  `depth * depth_factor` the read at the right end of a strip falls inside it,
  so it steps back one repeat more. The chain is read in whole texels, so the
  dots stay sharp. (Both 2026-12-25; before, such reads got unwritten dots and
  show as vertical stripes in the raised shape.)
- `strip_width = 1/(num_strips+1) = 1/13 ≈ 0.0769` — baked as a literal at
  build time into every stage, not a runtime param.
- `depth_factor` is broadcast to **every** depth-driven stage, not just the
  final one.
- **The module draws at the render size** (2026-12-25; before that, at the
  pattern texture's size): `r dim` goes into all 13 stages (`@adapt 0`), so
  the pattern and depth textures can be any size. Stages 1 to 12 also
  get the width as `Param render_w`: `dim` read 0 in them in the module
  (live bench, 2026-12-25), though the same codebox reads it correctly alone.
- **Bypass is Max's own `@bypass`** (gate `G-bypass-native`): the toggle
  sends `bypass 1` to all 13 `jit.gl.pix` objects, stage 0 included, so each
  hands its inlet 0 on and the module outputs the pattern at the render size,
  not tiled. The depth stages also declare a `Param bypass` and multiply their
  gate by `(1.0 - bypass)`; the toggle does not drive it (inferred from the
  wiring and the gate row, read 2026-12-25). The tier-1 mirror's bypass case
  tests that Param, not the toggle.
- Depth-map sampling uses a remapped coordinate, not the raw output `uv.x`:
  `depth_uv_x = (uv.x - strip_width) / (1.0 - strip_width)` — linearly
  stretches everything except the reference strip to cover the full depth
  map. Sampling `uv` directly is a bug (confirmed against the GPU Gems
  primary source), not a valid simplification.

## Build

**Not built via `tools/build_patcher.py`.** That script's `pix_chain`
mechanism only wires live params to a single "primary" node — this module
needs `depth_factor`, `bypass`, and the depth texture reaching all 12
depth-driven stages. Built instead via a dedicated script, following the
`f_vf_advect` precedent (custom builder, `definition.py` stays the
documented source of truth even though it isn't literally consumed by
`build_patcher.py`):

```
src/f_sirds/definition.py       — documented source of truth
src/f_sirds/codebox_stage0.gen  — reference stage template
src/f_sirds/codebox_stage_n.gen — depth-driven stage template
                                        ({stage_index}/{strip_width}
                                        baked in via .format() per instance)
src/f_sirds/build_sirds.py      — generates package/patchers/f_sirds.maxpat
```

Run: `python3 src/f_sirds/build_sirds.py`
Validate: `build/py.sh build/drift.py f_sirds`

Registered in `f_modules` under Processors — `build/generate_menu.py`
from `src/f_modules/menu.py`, and `javascript/f_addmod.js`'s `SIZES` dict (`"sirds": [190, 130]`).

## Key Findings

**`num_strips` must be large (12 works) — not a small number like 4.**
Strips are repeat units tied to comfortable eye-convergence distance, not
content divisions. Fewer/wider strips means larger per-strip displacement
and far fewer repeats — not enough repeat density to fuse at all. GPU Gems
is explicit: more strips means *less* displacement needed per strip. At
`num_strips=4`, only ~2.5 visible copies of a test depth feature appeared;
at 12, a clean single-circle illusion reads correctly.

**Animating the pattern (not just the depth map) dramatically improves
fusion stability, especially under motion.** With frozen noise, the
illusion was prone to breaking into multiple overlapping copies once
anything animated — traced to spurious coincidental matches in static
noise competing with the true, shift-math-guaranteed match. Animating the
pattern washes these out: a false match is luck-based and doesn't survive
frame to frame, degrading into shimmer, while the true match regenerates
correctly every frame and stays sharp. Same principle as Julesz's original
*dynamic* random-dot stereograms. **Practical recommendation: keep the
pattern source animating, even subtly, in live use — frozen noise may be
the harder case to fuse, not the easier one.**

Depth map can also animate successfully with smooth/gradual motion
(tested: sine-driven WFG).

**Measured 2026-12-25** (Claude, live bench, Max 9.2.2; `.specify/stable/f_sirds/tasks.md`
T001):

- A new pattern or depth map reaches all 13 strips on the same frame.
- The whole chain costs 1.7 ms a copy at 1920 x 1080 and 11.5 ms at 4K (render
  size, char textures). An earlier build measured 5.1 and 20.7 ms with float32
  inputs, which its stages took on (inferred).
- A read left of the picture (strip 1 at a negative `depth_factor`) wraps to
  the right-hand side.

**Each strip shows the whole pattern squeezed to 1/13 of the width** (from the
stage 0 codebox), so for even dots on screen the pattern's cells should be
about 13 times wider than tall.

## Open Questions

- **Viewing mode convention.** White=near matches wall-eyed/divergent
  viewing (the common published-SIRDS convention). Not yet decided how to
  communicate/design for viewer convergence in a live-performance context
  with no instruction card.
- **`depth_factor` sign semantics differ from GPU Gems.** Their source
  uses `abs(depth_factor)` for magnitude plus depth inversion
  (`1.0 - tex.x`) when negative; ours just flips displacement direction.
  Not reconciled.
- **Strip count ceiling above 12** unexplored — this build is fixed at 12,
  a rebuild is required to test a different count (no live control).
- `depth_blur` (internal depth preconditioning, mentioned in the original
  spec draft) was never built or tested this round — deferred.
- Circular screen masking is explicitly out of scope for this module —
  handled downstream.

## Source File

`package/patchers/f_sirds.maxpat`

## References

Algorithm based on: Policarpo, F. "Real-Time Stereograms," GPU Gems Ch. 41
(2004). https://developer.nvidia.com/gpugems/gpugems/part-vi-beyond-triangles/chapter-41-real-time-stereograms
— strip-based construction, depth-map remap formula, and shift formula
used directly (confirmed against the chapter's embedded Cg fragment shader
source).

Otuyama, J.M. "Stereogram Tutorial." https://www.ime.usp.br/~otuyama/stereogram/basic/index.html
— cross-checked the classic recursive row-construction algorithm and
depth/shift polarity convention.

Wikipedia, "Autostereogram." https://en.wikipedia.org/wiki/Autostereogram
— viewing-mode (wall-eyed/cross-eyed) background and history context
(Julesz, dynamic RDS — informed the animated-pattern fusion-stability
finding above).

## Provenance

- **Used:**
  - Policarpo, "Real-Time Stereograms", GPU Gems chapter 41 (https://developer.nvidia.com/gpugems/gpugems/part-vi-beyond-triangles/chapter-41-real-time-stereograms): strip construction, depth remap and shift formula used directly, checked against the chapter's Cg shader.
  - J. M. Otuyama, "Stereogram Tutorial" (https://www.ime.usp.br/~otuyama/stereogram/basic/index.html): cross-check of the row construction and depth polarity.
  - Wikipedia, "Autostereogram" (https://en.wikipedia.org/wiki/Autostereogram): background.
- **Earlier descriptions of the method (looked up 2026-12-25 after the build; not used to build, no code or constants taken):**
  - Thimbleby, Inglis and Witten, "Displaying 3D Images: Algorithms for Single-Image Random-Dot Stereograms", *IEEE Computer* 27(10), 1994, 38-48 ([copy read](https://www2.cs.sfu.ca/CourseCentral/414/li/material/refs/SIRDS-Computer-94.pdf); © 1994 IEEE). Claude read pp. 38-40 and 42. Pairs of pixels a depth-dependent separation apart must match, built one scan line at a time; nearer points get a smaller separation, s = E(1 - µz)/(2 - µz). Their algorithm is symmetric and differs from ours. It credits Tyler and Clarke with an earlier "simple but asymmetric" algorithm.
  - Tyler and Clarke, "The Autostereogram", Proc. SPIE 1256, 1990, [doi:10.1117/12.19904](https://doi.org/10.1117/12.19904). Existence and abstract seen in search results only; text not read.
- **License and notices:** Matt chose to keep the module as is (2026-12-11). Published terms, read 2026-12-25 (Claude, web fetch by a subagent); Matt's call (2026-12-25): the terms don't matter here and the module is fine to release.
  - The [chapter page](https://developer.nvidia.com/gpugems/gpugems/part-vi-beyond-triangles/chapter-41-real-time-stereograms) and the book's [copyright page](https://developer.nvidia.com/gpugems/gpugems/copyright): "Copyright © 2004 by NVIDIA Corporation", "All rights reserved", with requests to use material from the work to go to Pearson Education, Rights and Contracts. No license for the code on either.
  - The [CD index](https://http.download.nvidia.com/developer/GPU_Gems/CD_Image/Index.html) says the CD holds sample code "as provided by the contributors". Its "Legal Terms of Use" section has a warranty disclaimer and a limit of liability, and no grant or redistribution clause.
  - [NVIDIA developer terms](https://developer.nvidia.com/legal/terms) (dated August 20, 2026): a limited, revocable license to NVIDIA content "unless" a separate agreement applies, with limits on derivative works and distribution. The page does not say whether it covers the 2004 book or CD.
  - Not opened: the CD zips (`GPU_Gems_code.zip`, `Beyond_Triangles/Stereograms.zip`), so a license file inside them, if any, is unread.
- **Code comparison (2026-12-25, Claude, offline):** `codebox_stage0.gen`, `codebox_stage_n.gen` and `definition.py` against the chapter's Cg shader (Example 41-1). The shader was read through a subagent's statement-by-statement account with short quotes, not a verbatim listing.
  - Same: the depth-map coordinate (same value, written differently) and the shift formula when `depth_factor` is positive. Both follow from the strip layout.
  - Different: negative `depth_factor` (they invert the depth map, ours reverses the shift), depth value (red channel there, weighted RGB here), first strip (one tile there, tiled across the frame here), feedback (copy into a result texture there, a chain of 12 `jit.gl.pix` here), strip selection (one strip drawn at a time there, a mask here).
  - Only ours: the extra repeat for reads within the current strip, whole-texel reads, edge wrapping, bypass.
  - Shared names: `uv` and `depth_factor` (the latter kept from the chapter on purpose, per `.specify/stable/f_sirds/stereogram_spec.md`).
  - No copied code found. Our docs' wording was not compared with the chapter's text.
- **Ours:** The GenExpr module, its pattern handling and animation.
- **How known:** recorded at the time; checked in the source audit of 2026-12-11 and 12 (Claude, offline; a search of likely sources, not proof).
