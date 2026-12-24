# Plan: f_tf_mix

_2026-12-24, Claude. Spec: `spec.md`. Tasks: `tasks.md`._

## Shape

Stateless, one float32 stage at the render size. Closest relatives: `f_tf_author` (trigger, optional picture), `f_tf_strain` (texture inlet beside `r draw`).

```
r draw ------------------------------------> mix (first inlet)
inlet 0, tensor A and messages -> vs_inState -> mix (second)
inlet 1, tensor B              -> vs_inState -> mix (third)
inlet 2, mix picture           -> vs_inState -> mix (fourth), and its flag -> src_mix
mix -> outlet 0 raw tensor, outlet 1 packed tensor
```

## Decisions

- **ADR-1 `r draw` triggers it, not A.** With A as the driving texture, the module would never draw with only B patched in, which FR-006 needs.
- **ADR-2 An empty tensor inlet is known by content, not by the connected flag.** `vs_black` is all zeros, which decodes to no strength with a
  large cross term. No real tensor can be that, and the zero tensor is (0, 0.5, 0, 1). So there is no lag at load or when a cord is pulled.
  The mix picture does use the flag: a black picture and an empty inlet look the same.
- **ADR-3 A connected side that is zero counts.** Blend at Mix 1 over an empty part of B gives nothing there. Only an unpatched side steps aside.
- **ADR-4 Level is E / (1 + E)** on strength (the trace), and still applies when one side is patched in, so strength doesn't jump when the other
  arrives. Bypass is the exact passthrough.
- **ADR-5 Fill crosses from A to B; it doesn't add B under A.** Adding would leave A's weak, directionless parts in the result. How much A holds its
  place is its leveled strength times its directionality, through a smoothstep. It uses leveled strength even with Level off.
- **ADR-6 No atan2.** The packed direction is (Jxx - Jyy, 2 Jxy) over its length, as in strain and author.
- **ADR-7 `sample()` at the pixel's own place, clamped.** Exact when a source is at the render size, smooth when it is a small solver grid.

## Checks

Tier 1: NumPy mirror against exact answers, and the shader's own text against the mirror. Stills on a real portrait before anything is built
(success criterion 3 can stop this module). Tier 2: GPU against the mirror, and cost. Tier 3: Matt, live.

## Risks

- `r draw` and the textures arrive separately, so it may run one frame behind, as strain does. Not measured.

## Sources

The spec's list. Nothing else consulted.
