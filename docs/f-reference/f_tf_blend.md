# f_tf_blend

**Type:** Processor (f_tensor operator)
**Status:** Built 2026-12-24. NumPy mirror 14/14 (offline); GPU bench 4/4 and module bench 2/2, 2026-12-24 (Claude, in Max). About 1.05 ms at 1080p, measured in Fill and in Turn. All four modes kept by Matt, 2026-12-24. Tried in Max on one movie (Claude, from screenshots).

---

## What it does

Combines two **line fields** into one, before any strokes are drawn. A is the base, usually a picture's edges from `f_tf_tensormap`. B is the layer, usually a field set by hand in `f_tf_author`. The mode says how B changes A. The dials are the ones on Vsynth's `vs_blendmode_mixer`: In 1 and In 2 set how much of each side goes in, and Master sets the strength of the result.

Use it to put grain on a picture's flat walls, bend a whole picture around a point, cut a figure out of another field's strokes, or turn a picture's own strokes. For a plain fade on one slider, use Vsynth's `vs_crssfade`; it carries tensors. You can also fade by hand here: in Add, with Level off, turn In 1 down as In 2 goes up.

---

## Signal Flow

```
in0 (tensor A), in1 (tensor B) -> Level -> In 1, In 2 (times the picture on in2) -> Mode -> Master -> two outlets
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

**Turn counts from horizontal.** Where B's lines are horizontal, A doesn't change; where they lie at 30 degrees, A's lines turn by 30. With all four points set to Off in Author, its Angle turns the whole picture's strokes together.

---

## Parameters

| Param | Range | Default | Description |
|---|---|---|---|
| `in1` | -1 to 1 | 1 | Amount of A. Below 0 its lines turn by 90 degrees. |
| `in2` | -1 to 1 | 1 | Amount of B; at 0, A alone. Below 0 its lines turn by 90 degrees. A picture on inlet 2 scales it from place to place. |
| `master` | 0-1 | 1 | Strength of the result. How much it shows depends on the next module; see Notes for Hatch and Glyph. |
| `mode` | Fill, Add, Direction, Turn (0-3) | Fill | How B changes A. |
| `level` | Off, On (0-1) | On | Brings both sides to a strength between 0 and 1 first, so strong picture edges don't drown B. The angle of the lines, and how one-directional they are, stay the same. |
| `bypass` | 0/1 | 0 | A passes through. |

**Prefix:** `tfblend` - **Type:** `@type float32`. The names above are the messages inlet 0 takes, except `bypass`, which is the panel switch only. Inside the patcher `in1`, `in2` and `master` are `lvl_a`, `lvl_b` and `lvl_out`.

**Below 0.** On the mixer a negative amount flips a picture's sign. Line strength can't be negative, so here the sign turns that side's lines by 90 degrees and the size sets its strength. Nothing jumps as the dial crosses 0. In Turn, a negative In 2 adds 90 degrees to the turn. In Direction, A's lines are replaced, so the sign of In 1 shows only where B is weak.

---

## Inlets

| Inlet | Content | Unconnected |
|---|---|---|
| 0 | Raw tensor A, the base; messages | B alone, at In 2 |
| 1 | Raw tensor B, the layer | A alone, at In 1 |
| 2 | Picture that scales In 2 (optional): bright is the full amount, black shows A alone | In 2 everywhere |

Both tensors must be raw. A packed tensor can't be blended (`f_tensor_type.md`). With only one tensor patched in, Mode does nothing. Level and Master still apply.

---

## Outlets

| Outlet | Content | Bypassed |
|---|---|---|
| 0 | Raw tensor (`f_tensor_type.md`), not clipped | A, exactly |
| 1 | The same, packed: doubled angle, strength, directionality. Not a vecfield; go through `f_tf_axisflow` | A, packed |

---

## How it works

A tensor is kept as its strength t = Jxx + Jyy and a pair (p, q) = (Jxx - Jyy, 2 Jxy). The pair points at twice the angle across the lines, and is as long as strength times directionality. Opposite directions are then the same line, so averaging never cancels a line against itself.

- **Level:** each side is divided by 1 + t. In 1 and In 2 come after it; before it, Level would swallow them.
- **In 1, In 2:** t is multiplied by the amount's size, and (p, q) by the amount itself.
- **Fill:** A's hold is In 1 times its leveled strength times its directionality, taken through a smooth step from 0.1 to 0.5. B gets the rest. With In 1 at 0, B is everywhere. This uses leveled strength even with Level off.
- **Add:** t, p and q of the two sides are summed.
- **Direction:** A's t, with B's (p, q) divided by B's t.
- **Turn:** A's pair times B's as complex numbers, with horizontal lines counted as no turn. No angle is ever read back, so there is no seam.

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

- **Master hardly shows in Hatch or Glyph at their defaults.** They draw full marks above a threshold. With Hatch's Floor at 0.1 and Level on, a source of strength 1, such as Author, stays bright until Master is about 0.03; at Floor 0.5 it fades between about 0.75 and 0.25. Glyph's marks go all at once, near 0.1. (Worked out from their code, not tried in Max.)
- **Where B is strong but has no direction,** such as the soft spot at an Author point, Direction and Turn leave A with none either.
- **Direction with Hatch's Floor at its default (0.1) looks almost like B alone.** Hatch hides only the weakest areas there. Near 0.5 A's shapes appear.
- **Crossed lines of equal strength cancel in Add.** They leave strength with no direction: circles in `f_tf_glyph`. In 2 part-way in Direction and Turn can do the same.
- **In 2 at 0 with Level on is A leveled,** not A as it came in. For A itself, turn Level off or use Bypass.
- **With Level on, strength never passes 1 in Fill, Direction and Turn, or 2 in Add.** If the next module has a strength dial, as `f_tf_aniso_blur` does, try that dial at 1 (inferred, not tried).
- **With Level off, the balance follows each source's own strength.** `f_tf_tensormap` goes far above 1 on strong edges at its default, and `f_tf_author` puts out 1.
- **If Fill flickers** where a noisy picture is near the switch, put `f_tf_smooth` on A first (not tried).
- Not tried by Claude in Max: Level off, a live camera.

---

## References

- Averaging tensors part by part, and adding angles by multiplying doubled angles: from memory, not checked against a source.
- The In 1, In 2 and Master dials follow Vsynth's `vs_blendmode_mixer`.
- Level and the four modes as used here were worked out here; no source consulted that we know of. No code was taken from other implementations.

---

## Source Files

`src/f_tf_blend/{definition.py,codebox_blend.gen}`, `package/patchers/f_tf_blend.maxpat`. Spec, plan, tasks: `.specify/stable/f_tf_blend/`. Tests: `tests/modules/tf_blend/`. Demo: `package/examples/f_demo_tf_blend.maxpat`.

## Provenance

- **Used:** model memory for averaging tensors part by part and for multiplying doubled angles. This library's own `f_blend` (base and layer) and `f_tensor_type.md` (formats). Vsynth's `vs_blendmode_mixer`, read in the installed package, for the three dials, their ranges and layout.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the 90-degree meaning of a negative amount, Level, the four modes as written here, the reach by B's strength and the codebox; no source consulted that we know of.
- **How known:** recorded at the time (2026-12-24), in `.specify/stable/f_tf_blend/spec.md`.
