# f_tf_sharpen

**Type:** Processor (f_tensor stage — raw in, raw out)
**Status:** In stable since 2026-12-25; defaults accepted by Matt (chat, that day; no itemized live look). Mirror 17/17 and bench 7/7, 2026-12-24, after the clipping fix.

---

## What it does

An **eigengap exaggerator/relaxer**. Per pixel it decodes the incoming raw tensor to its
eigenvalues, scales the gap between them by γ while holding the trace fixed, and
re-encodes the same raw outlet-0 contract:

```
λ1' = trace/2 + γ·(λ1 − trace/2)
λ2' = trace/2 + γ·(λ2 − trace/2)      (same PLUS sign for both — see Notes)
Jxy' = γ·Jxy,   θ' = θ                (axis rides through untouched)
```

- **γ > 1:** anisotropy exaggerated — hesitant edges commit toward line-like tensors.
- **γ < 1:** the field relaxes toward the isotropic identity; γ = 0 is the exact
  isotropic tensor with the trace preserved.
- **γ = 1:** passthrough (0.0 in the tier-1 mirror; the GPU round-trip in the bench is
  exact within its 1e-6 tolerance).

It is the tensor-space analog of a contrast dial applied to the anisotropy axis rather
than the luminance axis. Every downstream renderer's character shifts with it (`f_tf_glyph`
marks snap toward needles, `f_tf_aniso_blur` kernels stretch, `f_tf_hatch` strokes run longer).

**The relax branch is never a negative gap.** A literal negative γ would swap the
eigenvalues and silently rotate every axis by 90°; `g = max(γ, 0)` plus the isotropic
mix is the correct form (plan ADR-2; guarded forever by mirror tests T006/T009a).

## Signal Flow

```
in0 (raw tensor, f_tf_tensormap outlet 0) -> routepass -> sharpen_pix in0
sharpen_pix out0 -> outlet 0
```

Single pass, stateless, per-pixel, no neighborhood reads. One `@type float32` codebox:
decode → component-space gap scale (`g = max(γ,0)` mix, limited at coherence 1) → floor gate → re-encode
(no clamp). **No `atan2` anywhere** — the decode idiom
(`.specify/stable/f_tf_glyph/plan.md` ADR-2, copied into the codebox with a citation) works on
the raw components in closed form and the axis rides through in component space, which
sidesteps the ±π branch-cut class entirely.

## Parameters

| Param | Range | Default | Description |
|---|---|---|---|
| `sharpen` | 0–4 (linear, one-sided) | 1.0 | The gap multiplier γ. 1 = neutral; <1 relaxes toward isotropy; >1 exaggerates. The mapping is accepted (Matt, 2026-12-25); bipolar −2/+2 and a log curve were the alternatives (spec OQ1). |
| `bypass` | 0/1 | 0 | Exact passthrough (codebox `bypass_gate`, not the native @bypass). |

**No `floor` dial** (plan ADR-3): the trace floor below which the operator passes the
pixel through untouched is a fixed internal `eps_trace = 1e-6`, the tensormap T019
convention. "Flat regions pass through unchanged by design." A floor dial is a recorded
v2 option if performers reach for it in tier 3.

**Prefix:** `sharpen` — **Object name:** `sharpen_pix` — **Type:** `@type float32`

`sharpen` does not need width/height params: there are no neighborhood taps, so the
texel-step problem tensormap solved never arises here. This is the smallest definition in
the family — single node, one inlet, one outlet.

## Outlets

| Outlet | R | G | B | A |
|---|---|---|---|---|
| 0 raw tensor (gap-scaled) | Jxx′·strength | Jxy′·strength·0.5 + 0.5 | Jyy′·strength | 1 |

Raw in, raw out, same encoding as the input (`docs/f-reference/f_tensor_type.md`
outlet 0): consumers downstream need no special handling when `f_tf_sharpen` is inserted
or removed mid-chain at γ = 1. Unconnected inlet (`vs_black`, all zeros) is a **fixed
point**: trace 0 hits the floor at every γ, so output = input exactly.

## The gap limit

The output is **not clamped**, like `f_tf_tensormap` outlet 0, whose strong edges go far above 1.

The gap grows with γ until coherence reaches 1 and then stops: `g = min(γ, max(1/coherence, 1))`. So at any γ the trace
and the axis are kept, coherence comes out as `min(γ · coherence, 1)`, and no eigenvalue goes negative. Checked in the mirror on weak
and strong tensors (`test_gap_limit`, `test_strong_tensor_gamma_one_is_identity`).

**Until 2026-12-24** the output was clamped to 0 to 1. Strong edges lost or swung their direction, even at γ = 1, and past
coherence 1 an eigenvalue went negative, which `f_tf_aniso_blur` treats as no direction (`tasks.md` T030). Patches made before
then will look different on strong edges. The fix passes the GPU bench (2026-12-24, Claude); not judged live.

## The strength/floor caveat

The floor is an **absolute threshold in encoded units** (post-strength). The effective
pre-gain floor is `eps_trace / strength`:

| tensormap `strength` | effective pre-gain floor |
|---|---|
| 1 | trace 1e-6 |
| 100 (default) | trace 1e-8 |
| 1000 | trace 1e-9 |

So dialing tensormap's `strength` up moves pixels *out of* the floor and into sharpen's
gamma range. Away from the floor the operator commutes with a uniform scale
(measured 2.9e-7 relative at scale factors 1/10/1000 — the glyph-idiom gain-free
identity holds); **only the floor gate breaks the commutation**, and that is by design
(measured: the exact analytic break `k·|γ−1|·trace/2` on a sub-floor tensor scaled ×1000).
If a rig's flat regions start showing gamma-scaled noise, lower tensormap `strength`
before reaching for anything else.

## Typical use

```
jit.gl.bfg -> f_tf_tensormap (outlet 0) -> f_tf_smooth -> f_tf_sharpen -> f_tf_glyph
```

One dial moves the whole rig's commitment: sharpen feeds the family renderers on chain A
(smooth before sharpen — sharpening smooths, not raw, per the triage's flicker argument;
live confirmation pending). Insert/remove-at-γ=1 is free: raw in, raw out.

## Notes

- Tier-1 NumPy mirror: `tests/modules/tf_sharpen/test_tf_sharpen.py` (17/17 pass, 2026-12-24; ground truth
  `np.linalg.eigh`, labeled-Rayleigh no-swap check, two mutation checks — dropped
  `max(γ,0)` and swapped gap sign — both caught). Spec/plan/tasks: `.specify/stable/f_tf_sharpen/`.
- Spec prose sign slip (caught by the mirror's trace invariance test, 2026-10-17): the
  spec's original `λ2' = trace/2 − gap·(λ2 − trace/2)` collapses λ1′==λ2′ for every γ≠1
  and breaks trace preservation. The trace-preserving form is the PLUS sign for both
  eigenvalues (as above). Corrected in the codebox/mirror/docs; spec text fixed via
  `.specify/stable/f_tf_sharpen/REGISTRATION_NOTES.md`.
- Tier-2 bench file exists (`tests/modules/tf_sharpen/bench_tf_sharpen.py`, registered in benchdeps per
  T014) — passed 6/6 on 2026-10-17; it has a new strong-tensor test (T030) that has not run yet.
- The obvious no-swap test is vacuous: `np.linalg.eigh` sorts, so it can never see a
  swap. The mirror checks labeled Rayleigh quotients along the input's major axis —
  note for anyone extending the tests.
- The name collides with image-sharpening vocabulary (spec OQ4); it stays as shipped
  (2026-12-25). It does not sharpen images.
- Decode idiom citation: `.specify/stable/f_tf_glyph/plan.md` ADR-2. Consumers of sharpen's
  output keep that idiom's θ+180° symmetry caveat in mind; sharpen itself never
  reconstructs an angle.

## Provenance

- **Used:** Frangi and others (1998), "Multiscale vessel enhancement filtering": the precedent for gating out weak structure. The gate here is a different one.
- **License and notices:** none needed that we know of; methods and precedents, cited.
- **Ours:** The eigengap operator at fixed trace; no source consulted that we know of. The eigenvalue algebra is standard.
- **How known:** recorded at the time (`.specify/stable/f_tf_sharpen/spec.md`, Sources).

## References

- Frangi et al. (1998). "Multiscale vessel enhancement filtering." MICCAI. The
  precedent for gating out low-magnitude background. Their gate is a smooth
  weighting by the Hessian norm, not the hard trace epsilon used here.
- The isotropic-mix form of the relax branch follows the glyph plan's strength-cancellation
  identity (`.specify/stable/f_tf_glyph/plan.md` ADR-2); the eigengap operator itself is this
  library's own (audit `ideas/f_tf_research.md` §4: eigen-gap operators are open ground).