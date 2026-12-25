# Plan: f_tf_blend

_2026-12-24, Claude. Spec: `spec.md`. Tasks: `tasks.md`._

## Shape

Stateless, one float32 stage at the render size. Closest relatives: `f_tf_author` (trigger, optional picture), `f_blend` (base and layer).

```
r draw ------------------------------------> blend (first inlet)
inlet 0, tensor A and messages -> vs_inState -> blend (second)
inlet 1, tensor B              -> vs_inState -> blend (third)
inlet 2, picture for In 2      -> vs_inState -> blend (fourth), and its flag -> src_pic
blend -> outlet 0 raw tensor, outlet 1 packed tensor
```

## Decisions

- **ADR-1 `r draw` triggers it, not A.** With A as the driving texture, the module would never draw with only B patched in, which FR-007 needs.
- **ADR-2 An empty tensor inlet is known by content, not by the connected flag.** `vs_black` is all zeros, which decodes to no strength with a
  large cross term. No real tensor can be that, and the zero tensor is (0, 0.5, 0, 1). So there is no lag at load or when a cord is pulled.
  The picture does use the flag: a black picture and an empty inlet look the same.
- **ADR-3 A connected side that is zero counts.** Only an unpatched side steps aside.
- **ADR-4 Level is E / (1 + E)** on strength (the trace), and still applies when one side is patched in, so strength doesn't jump when the other
  arrives. Bypass is the exact passthrough.
- **ADR-5 Fill crosses from A to B; it doesn't add B under A.** Adding would leave A's weak, directionless parts in the result. How much A holds its
  place is its leveled strength times its directionality, through a smoothstep from 0.1 to 0.5 (T004). It uses leveled strength even with Level off.
- **ADR-6 No atan2.** A tensor is kept as strength and (p, q) = (Jxx - Jyy, 2 Jxy), which points at twice the line's angle. Turn is one product of
  two such pairs, with a flat line as "no turn".
- **ADR-7 `sample()` at the pixel's own place, clamped.** Exact when a source is at the render size (bench), smooth when it is a small solver grid.
- **ADR-8 Direction and Turn reach as far as B has strength.** Without it, a masked B would strip A of its direction (Direction) or turn it by noise (Turn).
- **ADR-9 Bypassed, outlet 0 is A's own numbers.** Rebuilding them from strength, p and q was off by 6e-8 in the module bench.
- **ADR-10 In 1 and In 2 come after Level.** Before it, E / (1 + E) would swallow them on strong edges. A negative amount scales t by its size and
  (p, q) by itself, so the result stays a valid tensor and passes smoothly through 0. In Fill, In 1 also scales A's hold, so turning A down lets B in.

## Risks

- `r draw` and the textures arrive separately, so it may run one frame behind, as strain does. Not measured.

## Sources

The spec's list. Nothing else consulted.
