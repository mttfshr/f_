# f_tf_blend

**Type:** Processor (f_tensor operator)
**Status:** Built 2026-12-24. NumPy mirror 12/12 (offline); GPU bench 4/4 and module bench 2/2, 2026-12-24 (Claude, in Max). About 1.0 ms at 1080p, measured in Fill and in Turn. All four modes kept by Matt, 2026-12-24. Tried in Max on one movie (Claude, from screenshots).

---

## What it does

Combines two **line fields** into one, before any strokes are drawn. A is the base, usually a picture's edges from `f_tf_tensormap`. B is the layer, usually a field set by hand in `f_tf_author`. The mode says how B changes A, and Mix is how much of that shows, like the opacity of a layer in `f_blend`.

Use it to put grain on a picture's flat walls, bend a whole picture around a point, cut a figure out of another field's strokes, or turn a picture's own strokes. For a plain fade between two fields, use Vsynth's `vs_crssfade`; it carries tensors.

---

## Signal Flow

```
in0 (tensor A), in1 (tensor B) -> Level -> Mode -> Mix, scaled by in2 (picture, optional) -> two outlets
```

One stage, stateless, at the render size.

---

## Modes

| Value | Mode | What comes out | Good for |
|---|---|---|---|
| 0 | Fill | A where it is strong and has a clear direction, B elsewhere, with a soft change between | Grain on flat walls and empty sky; the picture stays readable |
| 1 | Add | A plus B; both pull on the lines | Bending a whole picture around B |
| 2 | Direction | A's strength with B's lines | A figure cut out of B's strokes. Raise Floor in `f_tf_hatch` to about 0.5 |
| 3 | Turn | A, with its lines turned by the angle of B's | Swirling a picture's strokes around B's points. Fine detail and faces get lost |

**Turn starts from flat.** Where B's lines are flat, A doesn't change; where they lie at 30 degrees, A's lines turn by 30. With no points on in Author, its Angle turns the whole picture's strokes together.

---

## Parameters

| Param | Range | Default | Description |
|---|---|---|---|
| `mode` | Fill, Add, Direction, Turn (0-3) | Fill | How B changes A. |
| `level` | Off, On (0-1) | On | Brings both sides to a strength between 0 and 1 first, so strong picture edges don't drown B. Direction and directionality don't change. |
| `mix` | 0-100 | 100 | How much of the blend shows, in percent. 0 is A. A picture on inlet 2 scales it from place to place. |
| `bypass` | 0/1 | 0 | A passes through. |

**Prefix:** `tfblend` - **Type:** `@type float32`. The names above are the messages inlet 0 takes, except `bypass`, which is the panel switch only. Inside the patcher `mix` is `mix_pct`.

---

## Inlets

| Inlet | Content | Unconnected |
|---|---|---|
| 0 | Raw tensor A, the base; messages | B passes through |
| 1 | Raw tensor B, the layer | A passes through |
| 2 | Mix picture (optional): bright shows the blend, black shows A | Full Mix everywhere |

Both tensors must be raw. A packed tensor can't be blended (`f_tensor_type.md`). With only one tensor patched in, Mix does nothing, but Level still applies.

---

## Outlets

| Outlet | Content | Bypassed |
|---|---|---|
| 0 | Raw tensor (`f_tensor_type.md`), not clipped | A, exactly |
| 1 | The same, packed: doubled angle, strength, directionality. Not a vecfield; go through `f_tf_axisflow` | A, packed |

---

## How it works

A tensor is kept as its strength t = Jxx + Jyy and a pair (p, q) = (Jxx - Jyy, 2 Jxy). The pair points at twice the angle across the lines, and is as long as strength times directionality. Opposite directions are then the same line, so averaging never cancels a line against itself.

- **Level:** each side is divided by 1 + t.
- **Fill:** A's hold is its leveled strength times its directionality, taken through a smooth step from 0.1 to 0.5. B gets the rest. This uses leveled strength even with Level off.
- **Add:** t, p and q of the two sides are summed, B's scaled by Mix.
- **Direction:** A's t, with B's (p, q) divided by B's t.
- **Turn:** A's pair times B's as complex numbers, with flat lines counted as no turn. No angle is ever read back, so there is no seam.

Direction and Turn act only as far as B has strength, up to 1, so where B is masked off A stays as it is.

An unpatched tensor inlet is all zeros, which no real tensor is (zero strength is 0.5 in green), so the shader sees it without a connected flag.

---

## Typical use

```
picture -> f_tf_tensormap -> f_tf_blend inlet 0 -> f_tf_hatch
           f_tf_author    -> f_tf_blend inlet 1
gradient or shape         -> f_tf_blend inlet 2
```

In Turn, send `angle` to `f_tf_author` from an LFO: the picture's strokes swivel in place.

---

## Notes and limits

- **Direction with Hatch's Floor at its default (0.1) looks almost like B alone.** Hatch hides only the weakest areas there. Near 0.5 A's shapes appear.
- **Crossed lines of equal strength cancel in Add.** They leave strength with no direction: circles in `f_tf_glyph`. Part-way Mix in Direction and Turn can do the same.
- **Mix 0 with Level on is A leveled,** not A as it came in. For A itself, turn Level off or use Bypass.
- **With Level on, strength never passes 1 in Fill, Direction and Turn, or 2 in Add.** A module with a strength dial, such as `f_tf_aniso_blur`, may want it at 1 (inferred, not tried).
- **With Level off, the balance follows each source's own strength.** `f_tf_tensormap` goes far above 1 on strong edges at its default, and `f_tf_author` puts out 1.
- **If Fill flickers** where a noisy picture is near the switch, put `f_tf_smooth` on A first (not tried).
- Not tried by Claude in Max: riding Mix, Level off, a live camera.

---

## References

- Averaging tensors part by part, and adding angles by multiplying doubled angles: from memory, not checked against a source.
- Level, Fill, Direction and Turn as used here were worked out here; no source consulted that we know of. No code was taken from other implementations.

---

## Source Files

`src/f_tf_blend/{definition.py,codebox_blend.gen}`, `package/patchers/f_tf_blend.maxpat`. Spec, plan, tasks: `.specify/f_tf_blend/`. Tests: `tests/modules/tf_blend/`. Demo: `package/examples/f_demo_tf_blend.maxpat`.

## Provenance

- **Used:** model memory for averaging tensors part by part and for multiplying doubled angles. This library's own `f_blend` (base, layer and Mix) and `f_tensor_type.md` (formats).
- **License and notices:** none needed; no code or constants taken.
- **Ours:** Level, the four modes as written here, the reach by B's strength and the codebox; no source consulted that we know of.
- **How known:** recorded at the time (2026-12-24), in `.specify/f_tf_blend/spec.md`.
