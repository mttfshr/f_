# f_vf_repulse

**Type:** Processor (texture in, f_vecfield out)
**Status:** Working. Open: what bypass should give (see Notes), a cost figure, and Matt's sign-off. _Last updated 2026-12-25; ports count from 0._

---

## What it does

Texture-driven repulsion vecfield. For each pixel, samples 16 evenly-spaced points around a ring at radius `reach` and accumulates vectors pointing away from bright (above `threshold`) regions into a single f_vecfield output. Single-pass, stateless per frame — no feedback, no multipass propagation. Supersedes an earlier sobel+dilate approach that needed edge detection and multipass spreading; this ring-sample architecture produces correct omnidirectional outward flow from arbitrary shapes directly.

Primary use case: any texture source → f_vf_repulse → f_vf_advect, producing fluid motion flowing away from bright shapes. Multiple instances produce interacting repulsion fields.

All params are meaningful with negative values (not just their nominal positive range) — negative `gain` gives attraction instead of repulsion, negative `reach` samples inside shapes instead of around them, negative `threshold` repulses from dark regions instead of bright ones. Do not clamp these externally.

---

## Signal Flow

```
inlet 0 (texture, messages) → repulse_pix → outlet 0 (f_vecfield, float32)
```

Pure processor: single texture inlet, single vecfield outlet, no feedback/textureset.

---

## Parameters

| Param | Range | Default | Description |
|---|---|---|---|
| `gain` | -10–10 | 4.0 | Field magnitude. Negative = attraction instead of repulsion. (Called `strength` in spec.md — the shipped param name is `gain`.) |
| `reach` | -0.5–0.5 | 0.1 | Ring sample radius, normalized UV. Negative samples inside shapes. |
| `threshold` | -1–1 | 0.3 | Luma threshold for repulsion contribution. Negative = repulse from dark regions. |
| `mode` | menu (0–3) | 0 | Accumulation mode — Cancel / Max / Abs Add / Turbulent. |
| `bypass` | 0/1 | 0 | Toggle only, no message. Native bypass: the input picture passes through as it is, not a neutral field (see Notes) |

**Prefix:** `repulse` — **Object name:** `#0_repulse_pix`

---

## Accumulation Modes

| Mode | Name | Behavior |
|---|---|---|
| 0 | Cancel | Straight vector accumulation; opposing contributions from surrounding bright regions neutralize, producing stagnation zones between blobs. |
| 1 | Max | Strongest single ring sample wins; no cancellation — nearest/brightest bright region dominates at each pixel. |
| 2 | Abs Add | Accumulates magnitudes regardless of direction, then normalizes to the direction of the (mode-0-style) cancel vector — fields reinforce rather than cancel. |
| 3 | Turbulent | Cancel behavior, plus injected curl (perpendicular to the cancel vector) scaled by how much cancellation is occurring relative to total magnitude — rotation appears specifically in stagnation zones. |

Branching is a per-pixel `if/else` on `floor(mode)` — only the active mode's math runs.

---

## Algorithm

```
z = norm * (1 - 2*reach) + reach     // for positive reach the ring stays inside the frame; samples outside it count for nothing
for i in 0..15 (16 evenly-spaced unit directions):
    luma_i = rec601_luma(sample(source, z + dir_i * reach))
    w_i    = max(luma_i - threshold, 0.0)

// mode 0 (Cancel): fx,fy = Σ(-dir_i * w_i)
// mode 1 (Max):     fx,fy = strongest single (-dir_i * w_i) by weight
// mode 2 (Abs Add): fx,fy = normalize(cancel_vec) * Σ(w_i)
// mode 3 (Turbulent): fx,fy = cancel_vec + perp(cancel_vec) * turb_amt
//   where turb_amt = clamp((Σw_i / |cancel_vec| - 1) * 0.2, 0, 1)

gu = fx * gain; gv = fy * gain; kk = 1 / max(|gu|, |gv|, 1)   // scale so the larger component is at most 1; direction kept
field = gu * kk * 0.5 + 0.5, gv * kk * 0.5 + 0.5
out = vec(field, 0.5, 1.0)     // the shader's own neutral bypass mix never runs from the toggle, see Notes
```

Luma weighting is Rec. 601 (`0.299R + 0.587G + 0.114B`).

---

## Notes

- A previously-planned `f_vf_dilate` module (sobel + dilate propagation) is not needed for this use case — deprioritized per spec.md, though it remains specced as potentially useful for spreading other vecfields (vortex, fieldmap) rather than texture-driven repulsion specifically. Confirmed still unbuilt (`patchers/` has no `f_vf_dilate.maxpat`; `.specify/f_vf_dilate/` has spec/tasks only, no definition.py).
- **Bypass passes the picture, though a neutral field was meant.** The toggle drives Max's native `@bypass`, which skips the shader, so the shader's neutral mix never runs. The contract bench expects a bypassed processor to give its input exactly and reported no issue for this module (`tests/logs/20261225-010921-bench.log`). A picture read as a vecfield pushes whatever is downstream. The notes of 2026-06-18 (`dc478ed3`, `95acb7e5`) call this wrong and record a fix in the shader, which the native toggle bypasses. Whether to change it is Matt's call (gate `G-bypass-native`).
- **The field is slightly zoomed against the picture.** The remap above reads each point up to `reach` closer to the center: no shift at the center, a shift of `reach` at the frame's edge (read from the shader, 2026-12-25).
- Two instances feeding one field, the original reason for the module, are recorded as not tested (notes of 2026-06-18); no later test is on record.
- See `docs/f-reference/f_vecfield_type.md` for the f_vecfield type contract.

## References

No outside source is recorded. The ring of 16 samples replaced an earlier edge-detect and spread design, worked out in this project on 2026-06-18. Luma weights are Rec. 601.

## Provenance

- **Used:** no source recorded.
- **License and notices:** none needed that we know of.
- **Ours:** the ring of samples, the threshold weighting and the four modes; no source consulted that we know of.
- **How known:** the session notes of 2026-06-18 (`HANDOFF.md` at `dc478ed3` and `95acb7e5`) describe the design being worked out and name no source. The source audit of 2026-12-11 and 12 found nothing (Claude, offline; a search of likely sources, not proof).
