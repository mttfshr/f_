# Spec: f_tf_mix (blend two tensor fields)

_Created: 2026-12-24 (Claude, offline, on Matt's "let's do all 4 suggestions"). **Status: D1 to D5 accepted by Matt, 2026-12-24 ("Accept all four"). Shader written and tested offline; no module. Vsynth's and Max's crossfades tried in Max (T005b). Stopped at success criterion 3 for Matt: `tasks.md` T006.**_
_Backlog entry: `f_tf_mix` in `ideas/f_tf_backlog.md`. Hub: `ideas/f_tensorfield.md`._

Two tensors in, one out. Fade from a hand-set grain to a live picture's edges and the marks turn from one to the other.
Or let the hand-set grain fill only the places where the picture has no direction of its own.

## Why

- **Directions blend properly.** Two opposite arrows average to nothing. Two matching lines never do.
- **Fill is the reason for a module.** A plain fade could be done with a stock crossfade. Letting each side win where it is sure of its direction can't: that needs both eigenvalues.
- **Chain B needs it** (`ideas/f_tf_backlog.md`): `f_tf_tensormap` and `f_tf_author` into this, then `f_tf_smooth` and `f_tf_hatch`.

## Checked so far (offline NumPy, Claude, 2026-12-24, `.specify/stable/f_tf_strain/spike/spec_math_check.py`)

**A plain fade fails on real sources.** Tensor strengths differ a lot: `f_tf_author` and `f_nematic` put out 1, while
`f_tf_tensormap` at its default goes far above 1 on strong edges. With side B turned 60 degrees from side A, at an equal mix:

| Strength of A (B is 1) | Plain fade turns toward B by | With each side leveled first |
|---|---|---|
| 1 | 30° | 30° |
| 5 | 5° | 18° |
| 64 | 0.4° | 15° |

So a plain fade would sit on A and jump to B at the very end. Leveling (strength `E` becomes `E / (1 + E)`, direction and
directionality unchanged) fixes most of it. **Not tested:** Fill, any picture, Max.

## Overlap check

- `jit.fx.tr.xfade`: a plain fade between the two textures (`docs/max-reference/jit_fx_vs_ideas.md`, inferred). It would match Blend with Level off. Not leveling, Fill, or safe unconnected inlets.
- `vs_crssfade` (Vsynth): the same fade, with a slider; missed here until Matt asked, 2026-12-24. Keeps tensors as well as the float32 stock object (`tasks.md` T005b).
- `jit.fx.co.additive`: adds the stored numbers, so the 0.5 that means zero becomes 1. Wrong for tensors.
- `f_tf_smooth`: blends one tensor with its own past.
- `f_vf_mix` (idea, parked): the vecfield twin. See Gates.

## User stories

### 1. Fade between two fields (P1)
**Why**: the basic gesture.
**Independent test**: two `f_tf_author` copies at different angles into this and `f_tf_glyph`.
**Verify**: test: ends are exact, halfway between equal fields is the halfway angle; manual: Matt rides Mix
- **Given** Mix 0 with Level off, **then** the output is A exactly; at 1, B exactly.
- **Given** two equally strong fields 60 degrees apart, **when** Mix is halfway, **then** marks lie 30 degrees from each.
- **Given** a strong picture tensor and a hand-set one with Level on, **then** the marks keep turning across the whole dial.

### 2. Fill in what the picture lacks (P1)
**Why**: flat walls and empty sky get grain, and edges keep their own.
**Independent test**: a portrait's tensor on A, `f_tf_author` on B, into `f_tf_hatch`.
**Verify**: test: A is kept where it is strong and directional, B appears where A is zero; manual: Matt looks at a face and at live video
- **Given** Fill, **then** strokes follow A's edges and B's grain covers the rest, with a soft change between.
- **Given** Mix goes down to 0 in Fill, **then** B goes away and A is left.

### 3. Mix by picture (P2)
**Why**: choose where each field shows.
**Verify**: test: per-pixel Mix against the formula; manual: Matt patches a gradient
- **Given** a picture on inlet 2, **then** white shows B and black shows A, scaled by Mix.

## Modes

| Mode | What comes out |
|---|---|
| Blend | A fades to B |
| Add | A plus Mix times B: both sets of edges count. Crossed lines cancel to no direction |
| Fill | A where A is strong and directional, B elsewhere, as much as Mix says |

## Requirements

- **FR-001** Inlets: 0 raw tensor A and messages; 1 raw tensor B; 2 a mix picture (optional). Raw only: packed tensors can't be blended (`docs/f-reference/f_tensor_type.md`).
- **FR-002** Outlets, float32 at the render size: 0 the mixed raw tensor; 1 the same, packed, so `f_tf_axisflow` can follow it.
- **FR-003** Controls: Mode (Blend, Add, Fill); Mix (0 to 1); Level (on or off); Bypass.
- **FR-004** Level changes each side's strength only, never its direction or directionality.
- **FR-005** Nothing is clipped in the raw outlet.
- **FR-006** With only one tensor connected, that one passes through whatever Mix says. Zeros from an empty inlet are never read as a tensor.
- **FR-007** Bypass passes A through exactly, on both outlets.
- **NF-001** At most 2 ms at 1080p (constitution, Constraint 7, typical).

## Success criteria

1. Ends, halfway angles and one-side-connected cases match the formula within the bench tolerance.
2. Fill shows no hard line between A's area and B's on a real picture.
3. Matt prefers Fill to a stock crossfade for chain B. **If he doesn't, use `vs_crssfade` and don't build this.**

## Edge cases

- **Equal fields at 90 degrees, halfway:** no direction, so round glyphs. Correct; the helpfile should say so.
- **Level turns every strength into 0 to 1**, so consumers with a strength dial, such as `f_tf_aniso_blur`, want it at 1.
- **Without Level, sides made at different `strength` settings** mix unevenly.
- **Flicker in Fill:** where a noisy picture is near the switch, B can come and go. Put `f_tf_smooth` on A first.

## Out of scope for v1

More than two tensors, masks per side, blend curves, blending over time (`f_tf_smooth`), vecfields.

## Decided

Matt, 2026-12-24, on Claude's proposals: "Accept all four".

- **D1 Three modes:** Blend, Add, Fill.
- **D2 It opens in Fill, with Level on.** Mix starts at 1, so a patched B shows at once.
- **D3 Tensors only.** You haven't decided whether smooth and mix should also take vecfields. Fill and Level need a tensor, so this spec keeps mix in the tensor family and leaves `f_vf_mix` where it is.
- **D4 The packed outlet is in v1.** Without it, a mixed tensor can't reach `f_tf_axisflow`; only `f_tf_tensormap` and `f_nematic` put out packed today.
- **D5 Panel:** Mode menu and Level switch on top, Mix as the one dial.

## Gates touched

`P-tensor-vecfield-ops`: D3 answers it for mix only, if accepted. Smooth and the vecfield twins stay as they are. Nothing cleared.

## Sources

- Idea notes: `ideas/f_tf_backlog.md`, `ideas/shared_tensor_vecfield_operators.md`, `ideas/f_vf_mix.md`. Ours. Took: idea, the empty-inlet rule.
- `docs/f-reference/f_tensor_type.md`, `docs/max-reference/jit_fx_vs_ideas.md`; the tensormap and sharpen codeboxes, read 2026-12-24. Ours. Took: conventions, overlap.
- Averaging tensors part by part: from model memory, not checked. Level and Fill were worked out here; no source consulted that we know of.
