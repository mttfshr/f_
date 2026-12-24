# f_tf_author

**Type:** Generator (f_tensor producer)
**Status:** Built 2026-12-24. NumPy mirror 10/10 (offline); GPU bench 5/5 and module bench 2/2, 2026-12-24 (Claude, in Max). Cost at 1080p with four points and a mask is at most 0.76 ms (an upper bound). Passes Matt's live look with the ranges and defaults below, 2026-12-24.

---

## What it does

Makes a **line field by hand**, for the tensor modules to draw: one overall angle, plus up to four points that bend the lines around them. It needs no picture and no camera, so `f_tf_hatch` and `f_tf_glyph` can be played on their own, with marks that go where you put them.

Fingerprints are built this way: a lean, some loops, and places where three sets of ridges meet. Loop and Delta exist only in line fields. Arrows would clash along a seam there, so no vortex or other vecfield module can make them.

---

## Signal Flow

```
points, Angle, Stretch, Core -> line field -> in1 (mask, optional) scales its strength -> two outlets
```

One stage, stateless, at the render size. It draws with nothing patched in.

---

## Point types

| Type | Turn around the point | Looks like |
|---|---|---|
| Loop | +1/2 | lines bend around the end of a line |
| Delta | -1/2 | three sets of lines meet |
| Whorl | +1 | a star, a spiral or rings, depending on Angle |
| Cross | -1 | four sets of lines meet |

**A Whorl changes with Angle.** With no other point on, it is a star at 0, a spiral in between, rings at 90, and a star again at 180. Other points turn the lines too, so with them on, the same looks come at other angles.

---

## Parameters

| Param | Range | Default | Description |
|---|---|---|---|
| `type1` to `type4` | Off, Loop, Delta, Whorl, Cross (0-4) | Loop, Delta, Off, Off | What each point does. |
| `x1` to `x4` | -0.5-1.5 | 0.5, 0.5, 0.25, 0.75 | How far across each point is, 0 to 1 from the left. |
| `y1` to `y4` | -0.5-1.5 | 0.35, 0.7, 0.5, 0.5 | How far down each point is, 0 to 1 from the top. |
| `angle` | 0-180 | 0 | Turns every line, clockwise. With no points on, it is the angle the marks lie at. 180 is the same as 0. |
| `stretch` | 0-1 | 1 | How one-directional the field is: needles in Glyph at 1, circles at 0. |
| `core` | 0-0.3 | 0.04 | Size of the soft spot at each point, in frame heights. Direction fades out there. |
| `bypass` | 0/1 | 0 | Neutral on both outlets. |

**Prefix:** `author` - **Type:** `@type float32`. The names above are the messages inlet 0 takes, except `bypass`, which is the panel switch only. Inside the patcher the points are lettered: `type_a`, `x_a`, `y_a` and so on.

**The pad** at the bottom of the panel shows the points that are on. Drag one to move it; hold Shift for fine moves. The positions are number boxes left off the panel, and the pad, messages and presets all move the same boxes.

---

## Inlets

| Inlet | Content | Unconnected |
|---|---|---|
| 0 | Messages | - |
| 1 | Mask picture (optional): bright is full strength, black is none. Direction never changes | Full strength everywhere |

---

## Outlets

| Outlet | Content | Neutral |
|---|---|---|
| 0 | Raw tensor (`f_tensor_type.md`), strength 1 times the mask | (0, 0.5, 0, 1) |
| 1 | Packed tensor: doubled angle, strength, directionality. Not a vecfield; go through `f_tf_axisflow` | (0.5, 0.5, 0, 0) |

---

## How it works

A line at angle t is the same line at t + 180 degrees, so the field stores the doubled angle, as a unit complex number m that starts at Angle. Each point multiplies m by the unit vector u from the point to the pixel, or by a relative of it:

- Loop: u. Delta: the conjugate of u. Whorl: u squared. Cross: the conjugate of u squared.

Multiplying never needs an angle read back, so there is no seam. Distances are in frame heights, so a Whorl is round on any frame. Each point also multiplies directionality by r^2 / (r^2 + core^2), which is 0 on the point itself and close to 1 far away. The soft spot is never smaller than half a pixel, so Core 0 is safe.

With strength A (the mask) and directionality C: Jxx = A (1 - C mx) / 2, Jxy = -A C my / 2, Jyy = A (1 + C mx) / 2. The minus signs put the strongest axis across the marks, because the tensor modules draw at 90 degrees to it.

---

## Typical use

```
f_tf_author (outlet 0)                   -> f_tf_hatch
f_tf_author (outlet 0)                   -> f_tf_glyph
gradient or shape -> f_tf_author inlet 1 -> f_tf_hatch
```

Send `angle` from an LFO for a steady turn; going from 180 back to 0 is not a jump.

---

## Notes and limits

- **Moving one point turns lines far away.** That is how these fields work. A Loop and a Delta close together cancel at a distance.
- **Two points in the same place add up:** two Loops make a Whorl.
- **A soft mask gives a clean edge in Hatch and Glyph.** They draw full marks above their Floor and Gate and none below. Those two controls move the edge.
- **Points can sit outside the frame.** Their bend still shows.
- Tried live into Hatch and Glyph only, not into `f_tf_aniso_blur`.
- For points that move by themselves, use `f_nematic`.

---

## References

The angle of the lines is a constant plus half the bearing to each loop, minus half the bearing to each delta.

- Sherlock and Monro (1993). "A Model for Interpreting Fingerprint Topology." Pattern Recognition 26(7). https://doi.org/10.1016/0031-3203(93)90006-I. The same formula, as later papers quote it; the paper itself was not opened.
- Whole turns (Whorl, Cross) and the names loop, delta and whorl: from memory, not checked against a source.
- The complex-number form, the soft spot, the tensor encoding and the pad were worked out here; no source consulted that we know of. No code was taken from other implementations.

---

## Source Files

`src/f_tf_author/{definition.py,codebox_author.gen}`, `package/javascript/f_points_pad.js`, `package/patchers/f_tf_author.maxpat`. Spec, plan, tasks: `.specify/stable/f_tf_author/`. Tests: `tests/modules/tf_author/`. Demo: `package/examples/f_demo_tf_author.maxpat`.

## Provenance

- **Used:** the fingerprint orientation formula of Sherlock and Monro (1993, https://doi.org/10.1016/0031-3203(93)90006-I), known through a web search summary of later papers (Qi, CVPR Workshops 2014, https://openaccess.thecvf.com/content_cvpr_workshops_2014/W01/papers/Qi_A_Robust_Approach_2014_CVPR_paper.pdf, not opened). Whole turns: model memory. This library's own `f_nematic` and `f_tf_tensormap` for the tensor formats and drawing convention.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the complex-number form, the Core softening, the mask, the codebox and the drag pad script; no source consulted that we know of.
- **How known:** recorded at the time (2026-12-24), in `.specify/stable/f_tf_author/spec.md`.
