# f_vf_advect

**Type:** Processor (f_vecfield consumer) — **temporal / has memory**
**Status:** Complete

---

## What it does

Temporal fluid advection. Each frame, samples the source texture backward along the vecfield and feeds it through a one-frame feedback loop — content injected into the field spreads, advects, and dissipates across many frames rather than being displaced once. Unlike f_vf_streak/f_vf_warp (stateless single-pass), f_vf_advect's visual character depends on accumulated history, not just the current frame — genuinely excitable/amplifying at `decay > 1.0`.

Architecture: two chained `jit.gl.pix` inside one bpatcher (Pattern 1, shared with any other temporal f_ module) — `pass_pix` holds the previous frame's composite output as a stable texture reference (GL's one-frame pipeline latency makes this stable) and applies the `separate`/`mode` chroma stage to it; `advect_pix` reads the source, the vecfield, and the previous frame, and computes the new state.

Compatible with any f_vf_ producer on the vecfield inlet.

---

## Signal Flow

```
in0 (texture + control) → routepass → advect_pix in0        [source, gen in1]
  unmatched → route dt decay injection gain mix separate mode trail → dials → prepend param <name> → advect_pix in0

in1 (vecfield) → vs_inState
  vs_inState out0 (texture or vs_black) → advect_pix in1     [gen in2]
  vs_inState out1 (0/1) → prepend param src_vecfield → advect_pix in0

pass_pix out0 → advect_pix in2                                [previous frame, gen in3]
advect_pix out0 → pass_pix in0                                [feedback]
advect_pix out0 → out0 (composite)
advect_pix out1 → out1 (advected, pre-mix)
advect_pix out2 → out2 (vecfield gradient of the accumulated flow)
```

`src_vecfield` suppresses the displacement artifact that `vs_black`'s all-zero fallback would otherwise introduce (a zero-texture sample remaps to `(-1,-1)`, a nonzero displacement toward the corner, not a neutral one) — same pattern as f_vf_warp/f_vf_streak's `src_vecfield`/`src_vecfield` suppression params.

---

## Parameters

| Param | Range | Default | Description |
|---|---|---|---|
| `dt` | 0–0.05 | 0.01 | Displacement step size per frame — larger = faster flow. |
| `decay` | 0.8–1.5 | 0.97 | Frame retention. <1.0 fades, >1.0 amplifies (excitable regime). 1.0 never fades. `trail` stretches how long the fade takes. |
| `injection` | 0–0.2 | 0.02 | Source bleed-in amount per frame. |
| `trail` | 0–120 | 0 | Persistence multiplier on the classic loop (reworked 2026-10-31; the 2026-10-28 form was an absolute half-life that jumped at trail = 1). `m = 1 + trail` and `decay_eff = decay^(1/m)`, so trails last `m` times as long as `decay` alone makes them (half-life = `ln 0.5 / ln decay × m`): 0 = off, exactly the classic loop; 1 = twice as long; 3 = four times; 9 = ten times. Continuous in `trail` everywhere. `injection` is rescaled by `(1 − decay_eff) / (1 − decay)` (limit `1/m` within 0.001 of decay 1.0), so the level a still source settles at stays the classic `injection / (1 − decay)` whatever the trail: longer trails no longer wash to white. At `decay` > 1 it divides the growth rate by `m`. At `decay` exactly 1.0 nothing fades, so `trail` has nothing to lengthen. The dial has a cubic taper (like `injection`). |
| `gain` | 0–4.0 | 1.0 | Scales the accumulated flow before the wet/dry blend. |
| `mix` | 0–100% | 100 | Wet/dry crossfade — 0 = source only, 100 = fully advected. |
| `separate` | −2.0–2.0 | 0.0 | Pass-stage chroma separation amount; 0 is exact identity in every mode. |
| `mode` | Ride/Hold/Snap | Ride | Selects the pass stage's chroma behavior. |
| `src_vecfield` | internal | — | Driven by vs_inState; suppresses vs_black displacement artifact. Not user-facing. |
| `bypass` | 0/1 | 0 | Passes source unmodified; feedback loop keeps running underneath (state isn't reset). |

**Prefix:** `vfadvect` — **Object names:** `#0_advect_pix` (advect stage), `#0_advect_pass` (separate stage: Ride/Hold/Snap chroma processing, not an identity)

---

## Algorithm

```
field_xy = (sample(vecfield, uv) - 0.5) * 2.0 * step(0.5, src_vecfield)   // suppressed when unconnected
src_uv   = uv - field_xy * dt
advected = sample(previous_frame, src_uv) * decay
out      = clamp(advected + sample(source, uv) * injection, 0.0, 1.0)
driven    = clamp(out * gain, 0.0, 1.0)
composite = mix(source, driven, mix_pct / 100.0)                          // wet/dry
composite = mix(composite, source, bypass_gate)
```

Backward displacement (pulling from source rather than pushing to destination) avoids holes and is the standard fluid-sim/video-warp convention. Steady-state amplitude at equilibrium is approximately `injection / (1 - decay)`. With `trail` on, `decay_eff = decay^(1/(1 + trail))` and `injection` is rescaled by `(1 − decay_eff) / (1 − decay)`, so the equilibrium stays `injection / (1 − decay)` and independent of the trail (tests/modules/vf_advect/test_vf_advect.py, bench_vf_advect.py).

---

## Notes

- `injection`/`decay` reach an equilibrium amplitude at typical settings — no runaway blowout at defaults, confirmed empirically.
- `mix` is the final wet/dry lever, independent of `injection`: `injection` controls what enters the flow; `mix` controls how much of the *output* is flow vs. raw source. `gain` scales the accumulated flow before blending.
- Bypass does not collapse the feedback loop to black, but the state stage's first outlet feeds `pass_pix` the raw source while bypassed, so the accumulated flow is replaced by source content over time rather than preserved — bypassing for many frames flushes it.
- No wrap/mirror at the UV edge (clamp-to-edge, with texel-safe bounds 0.001 / 0.999 since 2026-10-20, so the right and low-y edges read their own edge texel; exact 0 / 1 bounds read the opposite edge on the GPU, probe P9, and the loop re-injected it every frame); no divergence correction (incompressible-flow mass conservation is not enforced — density variation is treated as expressive, not a bug); no explicit reset trigger (the decay dial floors at 0.8, so there is no instant-reset value; only patching the param below the dial range clears the frame in one pass).
- The gradient outlet samples the same number of pixels across and down, and its x is divided by width / height, so it pushes evenly on a wide frame (2026-12-24). Square frames are unchanged.
- `dt` upper bound (0.05 in `definition.py`, described as provisional 0.1 in spec.md) may still be revisited — a dial-range change only, not an architecture change.
- See `docs/f-reference/f_vecfield_type.md` for the f_vecfield type contract.
