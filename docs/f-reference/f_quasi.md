# f_quasi

**Type:** Generator (dual-mode: optional texture inlet, three outlets) — stateless; the clock lives in the patcher
**Status:** Built, benched and live-checked (Matt, 2026-10-26: the built module, "ship it"). That was the earlier set of constants: the wave offsets, the defaults and the banded look were replaced on 2026-12-11 (see Chosen constants); the new ones pass the mirror (14/14) and the codebox bench (8/8, 2026-12-11), and the new defaults look good live (Matt, 2026-12-11). The open items are under Known issues.

_Working name kept (gate G1, 2026-10-26). Reference written 2026-10-26 from `src/f_quasi/` (definition + codebox), `.specify/stable/f_quasi/{spec,tasks}.md` and the module's tests. Where the spec and the shipped module differ, this doc follows the module._

---

## What it does

A **Shepard-zoom quasicrystal generator**: a sum of cosine plane waves (`Waves`: 1 to 7, default 5, at directions 180°/n apart) over seven octaves, with the octave weights a Gaussian in log2 scale. Because the weight envelope is fixed in absolute scale, advancing `Zoom` by one octave only swaps which octave is loudest, so the pattern keeps its character as it scales: an endless zoom, the visual analogue of a Shepard tone. At the default 5 waves the pattern is ten-fold and never repeats; 1 is stripes, 2 a square grid, 3 hexagons, and values in between morph from one to the next.

It is **stateless**: no feedback, no memory. Everything animates from parameters; a small patcher-side clock (the **Z.rate** and **D.rate** dials) advances `Zoom` and `Drift` for you, and `Zoom` and `Drift` stay plain dials so a mod source or LFO can drive them too.

Three outlets come from one pass: a **banded look** of the potential, the potential's **exact analytic gradient as an `f_vecfield`**, and the **potential itself** as a 0–1 texture.

Typical use: patch it alone as a living contour texture; patch the vecfield outlet into `f_caustic` or `f_vf_warp` for a field that is not tied to an image; raise `Gain` to use more of the vecfield's range.

Related, not replaced: `f_chladni` (a fixed modal figure, audio-driven, no zoom) and `f_ks` (chaotic, no zoom coherence).

---

## Outlets

| # | Type | Content |
|---|---|---|
| 0 | tex (float32, A = 1) | Banded look: `abs(fract((P/2 + 1/2) * bands) * 2 - 1)^2`, a squared triangle-folded contour map of the potential |
| 1 | f_vecfield (float32) | `grad P` divided by the weighted total frequency, so `|v| <= 1`; encoded `v * gain * 0.5 + 0.5` with x also divided by width / height (a fraction of the frame width, 2026-12-24), B = 0.5, A = 1 |
| 2 | tex (float32, A = 1) | The potential `P` in [-1, 1] mapped to `P/2 + 0.5`, as gray |

Bypass (`bypass_gate`, never the native `@bypass`): outlets 0 and 2 black with A = 1, outlet 1 the neutral vecfield (0.5 / 0.5 / 0.5 / 1). The pass still runs underneath.

---

## Signal Flow

One inlet (control messages and an optional texture), one `jit.gl.pix`, three outlets. The inlet follows the library's dual-mode generator pattern: `vs_inState` feeds the pix a texture, or `vs_black` when nothing is connected. `vs_black` alone does not make the pix draw, so a raw `r draw` cord goes straight to the pix (as in `f_grain`) and the module renders every frame with nothing on the inlet (fixed 2026-10-30 after it drew nothing unconnected; a connected texture also triggers the pix, so there are two cheap passes per frame). The codebox does not read that texture; the **aspect comes from the render size** (internal `width` / `height` Params, see "Render size" below), and the patcher's own `src_mode` flag (`vs_inState`'s connected / not connected) is declared and unused.

The clock, in raw boxes, one per dial:

```
[r draw] -> [f] -> [+ rate] -> [expr $f1 - floor($f1)] -> [f] right inlet   (store the new phase)
                                                        -> [prepend param zoom_clk] -> pix
```

`Z.rate` (octaves per frame) and `D.rate` (turns per frame) go to the right inlet of each `[+ ]` and have no cord to the pix (`pix_wire: False`). The wrap is `x - floor(x)`: **Max has no control-rate `[wrap]`**, and the expression is exact for a value already in [0, 1), so a rate of 0 freezes the phase exactly. The codebox adds `zoom_clk` to the `Zoom` dial and `drift_clk` to the `Drift` dial and wraps each sum.

The clock is **frame-based** like the other `rate` dials: the speed depends on the frame rate.

---

## Parameters

Panel 227 × 164, ten controls. Control tokens are the route names and the codebox Param names.

| Label | Token | Type | Range | Default | Description |
|---|---|---|---|---|---|
| Zoom | `zoom` | float | 0.0–1.0 (cyclic) | 0.0 | Pattern scale: one full turn is one octave and wraps with no seam. The clock adds to it |
| Z.rate | `zoom_rate` | float | -0.02–0.02 | 0.002 | Zoom clock, octaves per frame, either direction (0.002 = one octave in about 8 s at 60 fps). 0 freezes the zoom exactly |
| Drift | `drift` | float | 0.0–1.0 (cyclic) | 0.0 | Phase of the waves, in turns: one full turn is the identical frame. The clock adds to it |
| D.rate | `drift_rate` | float | -0.02–0.02 | 0.001 | Drift clock, turns per frame, either direction (0.001 = one turn in about 17 s at 60 fps). 0 freezes the phase exactly |
| Dens | `density` | float | 1.0–12.0 | 2.0 | Cycles per frame height at the base scale: finer or coarser texture |
| Env | `envelope` | float | 0.25–0.7 | 0.6 | Sigma of the octave envelope: low = one scale dominates, high = a wider mix. The top of the range keeps the zoom loop seamless (Notes) |
| Bands | `bands` | float | 1.0–12.0 | 3.0 | Contour count in outlet 0 |
| Angle | `angle` | float | 0.0–180.0 | 0.0 | Rotates the five wave directions together, degrees |
| Waves | `waves` | float | 1.0–7.0 | 5.0 | Number of plane waves. Continuous: the newest wave fades in (weight `clamp(n - k, 0, 1)`) as the others turn to make room |
| Gain | `gain` | float | 0.0–8.0 | 1.0 | Strength of the vecfield outlet. At 1 the bounded field fills only part of the range (Notes); 0 is the neutral field |
| Bypass | — | toggle | 0 / 1 | 0 | `bypass_gate`: neutral values on every outlet |

Driven by the module, never by a control: `zoom_clk`, `drift_clk` (the clock's wrapped phases), `src_mode` (declared, unread), `bypass_gate`.

The `bypass 1` control **message** is not routed (as in most generated modules); use the toggle.

---

## Algorithm

With n = `waves` orientations (every sum over `k` = 0 .. 6 is weighted by `a_k = clamp(n - k, 0, 1)`), M = 7 octaves, frame-height units, `x = (norm.x - 0.5) * aspect`, `y = norm.y - 0.5`:

```
zw     = frac(zoom + zoom_clk)            dw = frac(drift + drift_clk)
e_i    = zw + i                           i = 0 .. 6
s_i    = exp(e_i * ln 2)                  w_i = exp(-0.5 * ((e_i - 3) / envelope)^2)
phi_k  = k * pi / n + angle               beta_k = frac((k + 1) / golden)  (turns; literals in the codebox)
psi_ik = 2 pi beta_k * s_i + 2 pi dw + (cos phi_k * x + sin phi_k * y) * 2 pi B s_i      B = density
P      = sum_i w_i sum_k cos(psi_ik) / (n * sum_i w_i)                     in [-1, 1]
grad P = -2 pi B sum_i w_i s_i sum_k sin(psi_ik) dir_k / (n * sum_i w_i)
v      = -sum_i w_i s_i sum_k sin(psi_ik) dir_k / (n * sum_i w_i s_i)      |v| <= 1
```

### Chosen constants

Picked in this repo on 2026-12-11 (offline, from renders of the mirror).

- **Wave offsets:** `beta_k = frac((k + 1) / golden ratio)` turns (0.618, 0.236, 0.854, 0.472, 0.090, 0.708, 0.326 for waves 0 to 6). Golden-ratio multiples mod 1 spread evenly round the circle. A shift of the whole pattern can only change the five phases by combinations of `cos(k pi / 5)` and `sin(k pi / 5)`, and these offsets have a part of norm 0.51 turns outside those, so at 5 waves they never all peak at one point (checked at 5 only).
- **Dens 2:** the loudest octave (scale 8) then draws 16 cycles per frame height, and the contour shapes stay legible.
- **Env 0.6:** the two neighboring octaves weigh one quarter of the middle one.
- **Bands 3**, counted on the potential outlet's own 0–1 value (`P/2 + 1/2`).
- **Exponent 2:** the fold is squared, which gives thin bright contours on a dark ground.

Exact and bounded: `v` is the gradient divided by `2 pi B` times the weighted mean frequency, so it needs no per-setting scale.

---

## Notes

- **Units.** `Dens` is cycles per frame **height** (only `x` is scaled by the aspect), so rings stay round and the pattern is the same at any aspect. The first spec said frame width; the mirror's convention is height.
- **The zoom loop is seamless only if the envelope is narrow.** The octave that leaves (scale 128) has weight `exp(-8/sigma^2)` and the one that enters (scale 1) `exp(-4.5/sigma^2)`. The residual between `Zoom` just below 1 and 0 measured (mirror, 2026-12-11) 1.9e-8 at `Env` 0.5, 3.9e-6 at the default 0.6, 9.1e-5 at 0.7, 6.4e-3 at 1.0 (visible). The dial stops at 0.7, where the residual is under half an 8-bit level of the banded texture at 12 bands.
- **Drift is a phase in turns, applied as `2 pi dw` to every octave alike**, exactly periodic: one turn is the identical frame. A plain unbounded phase scaled by each octave's scale lost half an output level of precision by a value of 1e4, hence the wrapped phase. It was first scaled by `2^i` (the octave's slot in the loop); the zoom wrap re-indexes the octaves, so with Drift running the whole pattern jumped at every zoom wrap (`P` by up to 1.5, found live 2026-10-30; the earlier wrap checks ran at drift 0 and at one fixed zoom). A shared phase cannot jump, at the cost of the old character: the octaves now move in lockstep in phase, so a fine octave travels a shorter distance than a coarse one instead of the same distance. Drift speed does not scale with `Zoom`.
- **Precision.** With the earlier offsets, the GPU potential matched a float64 evaluation to 3.7e-5 (twelve parameter sets), the same size as float32 NumPy (2.6e-5), with no argument reduction. With the current offsets (bench 2026-12-11, four parameter sets) the GPU matched the float32 mirror within 1.9e-5 in the scalar outlet, 1.8e-5 in the vecfield and 1.9e-4 in the look.
- **The vecfield is bounded but loose.** Over a parameter sweep the largest `|v|` was 0.64 (median 0.19, 99th percentile 0.43 and maximum 0.53 at the defaults; mirror, 2026-12-11), so at `Gain` 1 and the defaults the encoded R and G occupy about 0.26–0.76 of their range. `Gain` above 1 uses more. A fixed scale would not serve every setting: the true gradient's peak spans 32 to 393 across the sweep. A fixed-scale alternative was not shipped.
- **No Nyquist fade.** At 1080p, inside the ranges, the highest octave that carries weight (at least 1e-3 of the peak) reaches only 0.50 cycles per pixel (density 12, `Env` 0.7), so nothing aliases. Aliasing appears at small render sizes (a 270-pixel-tall frame at high density). The tested candidate is a per-octave smooth fade on cycles per pixel, not renormalised (a renormalised or global fade performed worse); it is not shipped.
- **Wave count cost.** All seven waves are computed at every setting. A 2026-12-11 probe at 1920×1080 could not separate it from the five-wave codebox: both passes stayed under about 1.0 ms, the resolution of that run (`tests/records/spike_quasi_nwaves_cost.py`, `tests/logs/20261211-184603-bench.log`).
- **Cost.** (five-wave codebox) One pass at 1920×1080 is under 0.21 ms (under 0.82 ms at 3840×2160) on the M3 Max, an upper bound set by the bench's resolution; the M1 is unmeasured. Skipping low-weight octaves was not worth a branch.
- **Aspect comes from the render size** (internal `width` / `height` Params), not from the first inlet's texture. The bench pins them to its render (256 x 144) and checks the aspect follows them.

**Render size (2026-10-30).** The module renders at Vsynth's render size: the pix is `@adapt 0`, and the internal `width` / `height` Params (the aspect; `dim` reads 1 inside a live `jit.gl.pix`, so the codebox used to read `dim.x / dim.y`) are driven by it through the builder's `render_dim`, so there is nothing to set. The first inlet's texture is never read, so it no longer sets the size either.

---

## Known issues / open

- **Tuning is first-look.** Ranges and defaults are as built; the `Gain` default (1), the zoom and drift speeds, and the bounded versus fixed-scale vecfield have not had a tuning pass beyond Matt's first live look.
- **No Nyquist fade** for small render sizes (above).
- **The clock is frame-based**: its speed follows the frame rate, and drift speed is independent of zoom.
- **`bypass` message not routed**; the toggle works.
- **M1 cost unmeasured.**
- **No helpfile preset table or menu recipe yet**; this module sits in the `f_modules` menu under Patterns.

---

## Verification

- Demo patch: `package/examples/f_demo_quasi.maxpat` (+ `.json`, preset slot 1): one `f_quasi` feeding `f_vf_warp` and `f_vf_advect` with its vecfield (camera as the texture), plus previews of the banded look and the potential. Written 2026-10-30; starting values, not tuned; never opened in Max when written.
- `tests/modules/quasi/test_quasi.py` — NumPy mirror (`quasi_mirror.py`), 14/14, against an independent scalar float64 reference: potential bounded, octave shift, wrap weights, drift period, rotation covariance, analytic gradient against a finite difference (1.8e-6), vecfield bound, banded look closed form, offsets not cancelled by a shift, five mutations caught, and the zoom wrap is seamless with drift running (2026-10-30).
- `tests/modules/quasi/bench_quasi.py` — the real codebox on the GPU; 8/8 with the current constants (2026-12-11, Max 9.2.0, `tests/logs/20261211-183848-bench.log`): all three outlets against the mirror, exact bypass neutrals, gain 0, zoom and drift wraps, clock phases add, `src_mode` inert, and the aspect following `width` / `height`.
- Records: `tests/records/spike_quasi_{float32,gradient,wrap,nyquist,cost}.py`.
- Module contract bench (`tests/contracts/bench_modules.py`), 2/2 over all 47 modules with no unexpected issue; offline contracts 9/9 (`src_mode` is a documented unread Param); drift 0 (reproduces exactly from the definition).

---

## References

- Shepard (1964). "Circularity in Judgments of Relative Pitch." Journal of the Acoustical Society of America 36(12):2346–2353. The octave-weighted envelope here is the same idea, in space.
- Mermin & Troian (1985). "Mean-field theory of quasicrystalline order." Physical Review Letters 54(14):1524–1527. Quasicrystalline order as a sum of plane waves at fivefold angles; this module is a visual construction, not a physical model.
- Michael Rule's webgpgpu (`github.com/michaelerule/webgpgpu`), `Example_27`, `Example_28`, `Example_31`, `Example_33`: the origin of the idea, which the project first followed, including several of its constants. The five wave offsets, the default density, envelope and band count, the banding offset and its exponent were later replaced by the values under Chosen constants (2026-12-11). Five waves at fivefold angles, a stack of octaves and a Gaussian octave envelope are kept as the general construction. The exact gradient, the weighted-total-frequency normalization, the wrapped drift phase and the frame-height coordinates are original to this repo.
- Related: `f_chladni.md`, `f_ks.md`, `f_caustic.md`, `f_vf_warp.md`, `ideas/f_quasi.md`.

---

## Source Files

`src/f_quasi/definition.py`, `src/f_quasi/codebox_quasi.gen`, `package/patchers/f_quasi.maxpat`, `package/help/f_quasi.maxhelp`, `.specify/stable/f_quasi/{spec,tasks}.md`, `tests/modules/quasi/`.

## Provenance

- **Used:**
  - Michael Rule, webgpgpu `Example_27`, `28`, `31` and `33` (https://github.com/michaelerule/webgpgpu): the idea. Kept: five waves at fivefold angles, seven octaves, a Gaussian octave weight centered on 3, the per-wave phase offset multiplied by the octave scale, and the loop structure.
  - Mermin and Troian (1985), Phys. Rev. Lett. 54: quasicrystalline order as plane waves at fivefold angles.
  - Shepard (1964), J. Acoust. Soc. Am. 36: the octave-weighted envelope.
- **License and notices:** webgpgpu's README gives GPLv3 for source code; how that applies here is undecided.
- **Ours:** The five wave offsets, the default density, envelope and band count, the banding offset and exponent (all replaced 2026-12-11), the exact gradient, the normalization, the wrapped drift phase and the frame-height coordinates.
- **How known:** the source was read before the spec was written (traced 2026-12-12); source audit of 2026-12-11 and 12 (Claude, offline; a search of likely sources, not proof).
