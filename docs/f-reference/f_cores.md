# f_cores

**Name:** `f_cores`, called `f_defects` until 2026-11-29 (Matt). Physics, and the `f_cgl` and `f_nematic` docs, call these points *defects*; here they are *cores*, the center of each swirl.

**Type:** Processor: stateless, three pix stages. One texture in (a signed 2-vector field), two textures out (marks, signed marks).
**Status:** Built 2026-11-28 to 2026-11-29. Tier 1 mirror 16/16, codebox bench 7/7, module contract bench 2/2 (logs below). Live looks passed (Matt, chat, 2026-11-28 and 2026-11-29: marks sit on the `f_cgl` cores and come in pairs; out0 into `f_vf_stamp` "yes"; a derived vecfield "interesting"; "panel checks out"; on `f_nematic` Plus marks travel farther than Minus marks). No dial, range or default was changed after the looks. Menu category provisional (`G-menu`).

_Reference written 2026-11-29 from `src/f_cores/` (definition and three codeboxes), `.specify/stable/f_cores/{spec,plan,tasks}.md` (decisions D1 to D9, ADR-1 to ADR-6), `ideas/f_defects_spike.md` and the module's tests._

---

## What it does

In plain terms: a pattern that swirls has points it swirls *around*, and the module puts a dot on each. Examples:

- **A spiral core** (`f_cgl`): the pattern is made of spiral waves, and the core is the center of each spiral, where all the colors meet, like the eye of a whirlpool. In the Phase view it is the point at the middle of each color pinwheel.
- **A nematic defect** (`f_nematic`): the module draws oriented streaks, like combed hair or wood grain. Where the streaks cannot all line up, there are points they bend around. They look like the **loops and triangles in a fingerprint**: the loop kind (a +1/2 defect, the "comet") is the one that moves; the triangle kind (−1/2) has streaks fanning out three ways and mostly stays put.
- **A zero of a vecfield** (any `f_vf_*` output): a vecfield is an arrow at every pixel, like wind or a current. A zero is a point where the arrow vanishes: the middle of a whirlpool, a spot water flows out of or into, or a saddle where the flow splits.

You do not need to recognize the shapes: the module finds the points, and Plus and Minus say which way each one turns (counterclockwise or clockwise). They always come in pairs.

Technically, it finds the **defects** of a field and draws them. A defect is a point where a signed 2-vector field has no direction: a **spiral core** in an `f_cgl` field, a **+1/2 comet or −1/2 three-armed defect** in an `f_nematic` director field, or any **zero of a vecfield** (a source, sink, centre or saddle). Each defect carries a charge, plus or minus, and defects are born and die in plus-and-minus pairs, so the two counts are always equal on a wrapping frame.

- **Inlet 0** is the field: a texture whose R and G are a signed 2-vector, `0.5 + 0.5 * (x, y)`, zero = 0.5. That is the encoding of `f_cgl` outlet 1 (A as a vecfield), `f_nematic` outlet 1 (the packed tensor, whose R, G is already the angle-doubled director) and every `f_vecfield`. It must be at the **render size**, which the `f_` solver outlets are. Control messages arrive here too.
- **Outlet 0, marks:** white soft discs on black (luma), both charges unless Charge says otherwise. Shaped to feed `f_vf_stamp` as its stamp texture, which is what the looks tried.
- **Outlet 1, signed marks:** R = plus marks, G = minus marks, B = 0, A = 1. Not a vecfield.

The module keeps nothing: no feedback, no frame memory, no identity of a defect from one frame to the next. Persistence is downstream (`f_vf_advect`, `f_vf_fluid`, `f_vf_stamp`).

Why a reader and not a threshold: thresholding `|A|` (or `|q|`, the order) finds the amplitude dips, and they are not the defects in a busy field. In the NumPy spike, about 1 blob in 5 on `f_cgl` defect turbulence and about 1 in 4 on active `f_nematic` carried no defect, and cores merged into shared blobs when dense (`ideas/f_defects_spike.md`).

---

## Signal Flow

Inlet 0: the field plus control messages. Outlet 0: marks. Outlet 1: signed marks. Three `jit.gl.pix` stages, all at the render size (`render_dim`: `dim` reads 1 in a live pix, so the stages read `width` and `height` Params that Vsynth drives).

```
field -> detect -> hdist -> shade -> outlet 0 (marks), outlet 1 (signed marks)
```

| Stage | Reads | Writes |
|---|---|---|
| `detect` | the field | R = 1 where the 2 x 2 loop winds +1, G = 1 where it winds −1 (one texel per defect) |
| `hdist` | the marks | per texel, the smallest horizontal distance to a plus mark and to a minus mark in its row, within the radius (radius + 1 if none) |
| `shade` | `hdist` | the exact Euclidean distance (the minimum over the rows within the radius of the root of dx squared plus dy squared), the soft disc, the charge filter, both outlets, bypass |

---

## Parameters

| Name | Type | Range | Default | Description |
|---|---|---|---|---|
| `size` (Size) | float | 0 to 3 | 1 | Mark radius as a percent of the frame height. 0 marks single texels. The spread loops are **capped at 16 texels each side**, so on a tall frame the dial stops growing the marks (about 1.5 percent at 1080p). |
| `soft` (Soft) | float | 0 to 1 | 0.5 | Edge softness: the share of the radius used as a smooth falloff. 0 is a hard disc. A numbox. |
| `charge` (Charge) | menu | Both / Plus / Minus | Both | Which defects to mark. Plus is a counterclockwise winding of the field: a **+1/2 defect on `f_nematic`**, the self-propelled one. |
| `bypass` | toggle | 0/1 | 0 | Both outlets go to the neutral, black with alpha 1 (not a passthrough of the input). Through `bypass_gate` in `shade`; `detect` and `hdist` keep running. The native `bypass 1` message has no effect. |

Internal, never set by hand: `width`, `height` (the render size, driven by Vsynth).

---

## Algorithm

**The winding.** Around each 2 x 2 loop of texels (this texel, the next column, the next row and column, the next row; wrapping at the edges) the module counts signed crossings of the positive real axis by the vector (x, y). An edge from a to b counts +1 for a counterclockwise crossing (y goes from at most 0 to above 0 with a positive cross product) and −1 for a clockwise one; the sum is the loop's winding. There is **no `atan2`** (`f_cgl` spec D12 bans it in a codebox). Ties on y = 0 are half-open: any consistent tie rule gives the same result away from exact zero vectors, and dropping ties loses a crossing (the mutation check).

**Sign.** The loop order is counterclockwise in array coordinates, the order of `nematic_mirror.winding()`, so a plus mark is the mirror's +1/2 defect. The simulation, not the screen, fixes this: tier 1 requires plus to equal `winding() > 0` on every plaquette of a nematic run, and in the mirror the Plus marks move about 2.5 times as fast as the Minus marks (7 to 8 cells per time unit against about 3 at Active 2, `tests/records/spike_defects_swim.py`), as +1/2 defects do. Matt confirmed live that Plus marks travel farther. The spike's scratch codebox walked the opposite order and its signs were swapped.

**The spread.** `size` is a percent of the frame height, `size_texels = min(size / 100 * height, 16)`, radius = ceil of that. `hdist` and `shade` are a two-pass separable distance, exact inside the radius, so each mark becomes a round disc: 1 inside `size * (1 - soft)`, 0 at and beyond `size`, a smoothstep between.

---

## Notes and limits

- **The input must be at the render size.** The stages follow the render size; a smaller vecfield is read at the wrong pitch and its marks are wrong. Watch this with a vecfield from a module that does not follow the render size.
- **Exact zero vectors have no defined winding.** A plaquette that contains one, and an edge between two adjacent y = 0 texels of opposite x sign (which passes through the origin), can show a lone mark. A uniform, neutral or `vs_black` field has no marks (tested). A field that is mostly exact zeros with a few nonzero texels has undefined marks.
- **Non-finite components** map to 0 and make no mark in a uniform field (tested).
- **Dense fields at render size.** The loop at render size reads a bilinearly upsampled field. On `f_cgl` the counts matched the solver grid exactly; on dense `f_nematic` (scale 192) they showed up to 3 percent extra plus-and-minus pairs (cause not examined). The module marks what it finds and states no count.
- **The cap.** Past 16 texels each side the discs stop growing (tested on the GPU at radius 16 and with `size` asking for more).
- **Not built:** a defect-count (density) outlet, tracking of defect identity, a raw-tensor input decode, an analytic-source (Kinem) check.
- Index of a vecfield's zeros: sources, sinks and centres should wind +1 and saddles −1 *(inferred; the live look on a derived vecfield said "interesting" and did not check this)*.

---

## Verification

- **Tier 1:** `tests/modules/cores/test_cores.py`, 16/16 (`tests/logs/20261128-230009-offline.log`): a vortex pair at known plaquettes, conjugation flips signs, phase rotation and periodic roll change nothing, net charge zero, uniform and neutral fields, a wrapped-phase-sum reference on a short `f_cgl` run, `f_nematic`'s `winding()` on a short nematic run (the sign), the distance against brute force (worst error under 1e-9), the disc against the lattice-point count, the cap, and five mutations each caught.
- **Tier 2:** `tests/modules/cores/bench_cores.py`, 7/7 (`tests/logs/20261128-232107-bench.log`): GPU against mirror for each stage (detect and hdist exact; shade within 9e-8), a non-square frame, the sign at known plaquettes, `size`, `soft` and `charge` at non-default values, the cap, end to end, bypass. The first run was 3/6 on a compile error (a function after a `Param`), fixed. Module contract bench 2/2 (`tests/logs/20261128-232500-bench.log`). Both re-run after the rename to `f_cores` on 2026-11-29: stage bench 7/7 (`tests/logs/20261129-002459-bench.log`), contract bench 2/2 (`tests/logs/20261129-002505-bench.log`).
- **Cost** (`bench_cores_cost.py`, `tests/logs/20261128-232114-bench.log`; ms per pass; a record, not a gate; most rows are upper bounds at the bench's per-frame floor): 256 x 256 about 0.25 to 0.46 per stage, all upper bounds; 1920 x 1080 at size 1% about 0.73 per stage, upper bounds; **at the cap (radius 16) at 1080p: hdist 1.035 and shade 1.096, resolved**, detect still an upper bound at 0.734, so the whole chain is at most about 2.9 ms per frame there. For orientation `f_cgl` is 3.47 ms and `f_ks` 2.39 ms.
- **Live (Matt):** see Status. The helpfile was looked at and approved by Matt, live, 2026-11-29.

---

## Related

`f_cgl` (outlet 1 is the natural input; its spec D11 parked a defect-marks outlet, which this module answers), `f_nematic` (outlet 1), `f_vf_stamp` (out0 as the stamp), `f_vf_advect`, `f_vf_fluid`. `ideas/field_object_bridge.md` (why: fields and the objects inside them), `ideas/f_defects_spike.md` (the evidence).

---

## References

The charge of a defect is the winding number of the field around it, and the index of a zero of a vector field; the +1/2 and -1/2 defects of a line field (a nematic director) are the standard half-integer charges. These are textbook facts, not looked up for this module.

- **The detector** (signed crossings of the positive real axis around each 2 x 2 loop, no `atan2`): derived in development, no outside source. Checked against a wrapped-phase-sum winding on `f_cgl` states and against `f_nematic`'s own `winding()`, in NumPy and on the GPU (`ideas/f_defects_spike.md`, `tests/modules/cores/`).
- **The spread** (a two-pass separable exact Euclidean distance): a standard construction, written here from scratch; checked against a brute-force distance.
- **Sign convention:** plus = the mirror's +1/2 defect of `f_nematic`, checked by motion (the plus marks move about 2.5 times as fast as the minus marks in the mirror, and Matt saw the plus marks travel farther live).
