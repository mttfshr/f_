# f_tensor - Tensor Field Type Contract

_Created: 2026-10-16_
_Status: producers `f_tf_tensormap`, `f_tf_strain`, `f_tf_author` and `f_nematic`, one bridge (`f_tf_axisflow`), and the raw-tensor modules in Family members below_

---

## What this document is

The encoding contract for textures produced by the `f_tf_` family. Sibling of `docs/f-reference/f_vecfield_type.md`. **Neither tensor outlet is an f_vecfield** and must not be labeled or wired as one.

---

## Why not a vecfield

A structure tensor describes an *unoriented line field*: the orientation of local structure and how confident it is, with no direction of travel (θ and θ+180° are the same structure). A vecfield stores a signed vector. Forcing one into the other either invents a sign (a hard seam in the field) or hides line data in unused vecfield channels, which was explicitly rejected (it would create two ordinary-looking vecfields that are not interchangeable).

---

## Textures

Both `float32`, from every producer below. Formulas are written for `f_tf_tensormap`.

### Raw tensor (outlet 0)

| Channel | Content |
|---|---|
| R | Jxx * strength (>= 0) |
| G | Jxy * strength * 0.5 + 0.5 (signed; 0.5 = zero) |
| B | Jyy * strength (>= 0) |
| A | 1 |

Neutral = zero tensor = (0, 0.5, 0, 1). Lossless apart from the gain, no angle doubling, sign-safe. Decode: Jxx = R/strength, Jxy = (G - 0.5) * 2/strength, Jyy = B/strength.

### Packed (outlet 1)

| Channel | Content |
|---|---|
| R | cos 2θ * 0.5 + 0.5 |
| G | sin 2θ * 0.5 + 0.5 |
| B | clamp(trace * strength) |
| A | coherence = (λ1-λ2)/(λ1+λ2), 0-1, no gain |

Neutral = (0.5, 0.5, 0, 0). θ is the dominant **gradient** direction, i.e. **across** the edge; along the edge is θ + 90°. R and G are signed with 0.5 = zero, like vecfield components, and decode with `(sample - 0.5) * 2`.

---

## Why angle-doubled

Storing (cos θ, sin θ) of an unoriented axis forces an arbitrary sign, and the stored value flips discontinuously where the axis crosses the chosen branch. (cos 2θ, sin 2θ) is the same for θ and θ+180°, so the stored field is continuous. The cost is that R/G are no longer a vector in screen space: a line at 45° stores as a vector pointing at 90°.

---

## Consumer rules

1. **Never feed outlet 1's R/G directly to a sign-sensitive consumer.** That is any module that displaces, accumulates, or forces along a direction: `f_vf_advect`, `f_vf_warp`, `f_caustic`, `f_vf_fluid`, `f_vf_potential`, `f_vf_streak`, and (inferred) `f_vf_chroma`/`f_vf_prism`. The doubled angle moves them the wrong way, and the decoded sign flips at the branch cut.
2. **To drive them, go through `f_tf_axisflow`**, which turns the axis into a continuous vecfield without picking a sign.
3. **Axis-blind uses are fine as-is:** B (trace) and A (coherence) as scalar mattes or modulation inputs; `f_vf_split` on outlet 1 returns cos 2θ and sin 2θ as scalar textures.
4. **A consumer that needs θ itself** decodes `θ = 0.5 * atan2(G', R')` (G', R' decoded to -1..1). GenExpr `atan2` on sampled-texture input is verified safe on the GPU, with a benign ±pi difference exactly at the branch cut. The recovered θ flips by 180° where the true axis crosses vertical; use it only where the algorithm is symmetric to that.
5. **Unconnected inputs** are `vs_black` (all zeros), which decodes to c2 = s2 = -1, not neutral. Gate on content or the in-state flag; `f_tf_axisflow` rejects |(c2, s2)| > 1.05. **The same trap exists on outlet 0 in a different form** (found 2026-10-17 during glyph/aniso_blur spec coordination): all-zeros through the outlet 0 decode gives Jxy = -1/strength - i.e. trace 0 but root = 2/strength, lambda1 = 1/strength, lambda2 = -1/strength, a non-SPD phantom with a plausible atan2(-2, 0) axis. It *looks like structure* to any gate on eigenvalue energy; a trace-gated consumer is incidentally safe, an energy-gated consumer needs the SPD/root test as its primary unconnected-input defense (see `.specify/stable/f_tf_aniso_blur/spec.md` "Unconnected-tensor guard").
6. **Two GPU-math facts from the 2026-10-17 tier-2 bench runs** (full evidence in
   `.specify/stable/f_tf_glyph/plan.md` ADR-2 amendment): (a) **runtime `atan2(0,0)` returns NaN**
   on the bench GPU — never feed it possibly-(0,0) args; bias the denominator arg (+1e-7)
   instead of guarding after (a `mix()` with a NaN operand propagates the NaN: NaN·0 = NaN).
   (b) **`sample()` is NOT bilinear when its coordinate is data-dependent and jumps** between
   neighboring pixels (hardware minification falls back to nearest) — decodes sampled at
   cell-lattice coordinates need the four-tap `nearest()` hand-bilinear idiom
   (`skills/jit-gen-codebox`). Residual cross-implementation tolerance: 8-bit interpolation
   weights give ~2e-4 per stacked read.
   **Refactor record (same session):** the rule is not glyph-specific — `f_tf_aniso_blur`'s
   cell-center read and every kernel tap read at cell-coherent coordinates had the same
   latent silent-fallback (its 64×64 bench passed on boundary-fraction luck). Both reads now
   use the four-tap idiom; the 97×64 spot-check went from silently broken to 4.4e-6. Any
   future consumer reading at cell/lattice coordinates copies the idiom from the start.

---

## Family members

| Patch | Role | Notes |
|---|---|---|
| `f_tf_tensormap` | Producer | Image/scalar texture -> raw tensor + packed |
| `f_tf_strain` | Producer | Vecfield -> raw tensor + packed, from where the flow stretches; marks lie along the stretch. Plus spreading and spin (gray, outlets 2 and 3) |
| `f_tf_author` | Producer (generator) | Set by hand: an angle plus up to four points -> raw tensor + packed, strength 1 times an optional mask. Exact values are known everywhere, so it can test the others |
| `f_tf_blend` | Operator | Two raw tensors -> raw tensor + packed: Fill, Add, Direction or Turn, with Level and the mixer's In 1, In 2 and Master. An unpatched side is told by its all-zero content |
| `f_nematic` | Producer (generator) | No texture input: active-nematic Q-tensor generator -> raw tensor (outlet 0) + packed tensor (outlet 1) + schlieren look (outlet 2). Temporal. See `f_nematic.md` |
| `f_tf_axisflow` | Bridge | Packed tensor -> vecfield (projection of a reference direction onto the edge line) |
| `f_tf_smooth` | Processor | Raw tensor -> raw tensor, smoothed over time |
| `f_tf_sharpen` | Processor | Raw tensor -> raw tensor, eigengap scaled |
| `f_tf_aniso_blur` | Consumer | Raw tensor + source texture -> source blurred along the structure |
| `f_tf_glyph` | Consumer (renderer) | Raw tensor -> one oriented glyph per cell |
| `f_tf_hatch` | Consumer (renderer) | Raw tensor (outlet 0) -> streaks, or (Lines style) unbroken lines from a feedback loop. Decodes in-pixel; marches along the axis, coherence sets how faithfully each step follows it. Outputs luma only, never a tensor or vecfield |
| `f_tf_tracer` | Consumer (renderer) | Raw tensor (outlet 0) -> moving dots along the marks. Reads a small grid back to a script. Outputs luma only |
| `f_stipple` | Consumer (optional inlet) | Raw tensor on inlet 1 -> its grain runs along the lines. Reads direction and directionality only, not strength |

Planned consumers (hub: `ideas/f_tensorfield.md`): `f_vf_glow` anisotropy inlet, confidence-scaled marks in `f_vf_seeds`.
