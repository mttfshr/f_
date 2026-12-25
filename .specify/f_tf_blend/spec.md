# Spec: f_tf_blend (blend two tensor fields)

_Created 2026-12-24 as `f_tf_mix`; rewritten the same day (Claude) when Matt chose it: "Build f_tf_blend", with Fill, Add, Direction and Turn.
**Status: built, benched and documented; Matt keeps all four modes (`tasks.md` T011). Not closed (T014).** The first draft, a crossfade with Fill, is `git show a2a9997c:.specify/f_tf_mix/spec.md`._
_Backlog entry: `ideas/f_tf_backlog.md`. Hub: `ideas/f_tensorfield.md`. Sibling for pictures: `f_blend`._

Two line fields in, one out. A is the base, usually a picture's edges. B is the layer, usually a hand-set field.
The mode says how B changes A, and Mix is how much of that shows.

## Why

- **Four things a crossfade doesn't do in one step:** fill A's empty places, pull on every line at once, borrow only B's direction, or turn A's lines by B's.
- A plain crossfade is already covered by `vs_crssfade`, which carries tensors in Max (T005b). So there is no crossfade mode here.
- **Chain B** (`ideas/f_tf_backlog.md`): `f_tf_tensormap` and `f_tf_author` into this, then `f_tf_smooth` and `f_tf_hatch`.

## Modes

| Mode | What comes out | Good for |
|---|---|---|
| Fill | A where it is strong and directional, B elsewhere, with a soft change between | grain on flat walls and empty sky |
| Add | A plus B; crossed lines cancel to no direction | bending a whole picture around B |
| Direction | A's strength, B's direction and directionality | a figure cut out of B's strokes |
| Turn | A, with its lines turned by the angle of B's. Flat B lines turn nothing | swirling a picture's own strokes |

## Overlap check

- `vs_crssfade` (Vsynth), `jit.fx.tr.xfade`: a fade between two textures. Not these modes, leveling, or safe empty inlets.
- `jit.fx.co.additive`: adds the stored numbers, so the 0.5 that means zero becomes 1. Wrong for tensors.
- `f_blend`: the same layout for pictures. Its modes work on color, so they misread a tensor.
- `f_tf_author`'s mask inlet: probably near Direction when the mask is an edge picture (inferred, not tried).
- `f_tf_smooth`: blends one tensor with its own past.

## User stories

### 1. Fill in what the picture lacks (P1)
**Verify**: test: A kept where strong and directional, B where A is zero; manual: Matt, on live video.
- **Given** Fill, **then** strokes follow A's edges and B covers the rest.

### 2. Bend, cut out or turn a picture's strokes (P1)
**Verify**: test: each mode against its formula; manual: Matt.
- **Given** Direction, **then** strength is A's and the lines are B's.
- **Given** Turn and B at a constant angle, **then** every line of A turns by that angle.

### 3. Ride Mix, or paint it (P1)
**Verify**: test: Mix 0 is A, a picture scales Mix per pixel; manual: Matt rides Mix in each mode.
- **Given** a picture on inlet 2, **then** white shows the blend and black shows A.

## Requirements

- **FR-001** Inlets: 0 raw tensor A and messages; 1 raw tensor B; 2 a mix picture (optional). Packed tensors can't be blended (`docs/f-reference/f_tensor_type.md`).
- **FR-002** Outlets, float32 at the render size: 0 the raw tensor; 1 the same, packed, for `f_tf_axisflow`.
- **FR-003** Controls: Mode, Level (Off, On), Mix (0 to 100 percent), Bypass. No strength dial per side: a tensor can't have negative strength, and Mix covers B's amount.
- **FR-004** Level turns each side's strength E into E / (1 + E). Direction and directionality don't change.
- **FR-005** Direction and Turn act only as far as B has strength, up to 1. A masked or empty part of B leaves A alone.
- **FR-006** Nothing is clipped in the raw outlet.
- **FR-007** With one tensor patched in, that one passes through whatever Mix says.
- **FR-008** Bypass gives A exactly on outlet 0 and A packed on outlet 1.
- **NF-001** At most 2 ms at 1080p (constitution, Constraint 7).

## Success criteria

1. GPU matches the mirror in every mode, and bypass is exact. Met (`tasks.md` T007, T009).
2. Fill shows no hard line between A's area and B's. Seen on stills and one movie (Claude); Matt's look is open.
3. Matt finds a use for each mode. Met: "Keep all four" (2026-12-24).

## Edge cases

- **Mix 0 with Level on is A leveled,** not A as it came in. Turn Level off, or bypass, for A itself.
- **Direction at Hatch's default Floor (0.1)** looks almost like B alone. Floor near 0.5 shows A's shapes.
- **Lines at 90 degrees, equal strength, in Add:** no direction. Halfway Mix in Direction and Turn can do the same.
- **Level turns every strength into 0 to 1,** so consumers with a strength dial, such as `f_tf_aniso_blur`, want it at 1.
- **Flicker in Fill** where a noisy picture is near the switch: put `f_tf_smooth` on A first. Not tested.

## Out of scope for v1

Agree and Differ (specks on both test pictures, T005c), a crossfade mode, more than two tensors, vecfields.

## Decided

- **D1 Modes:** Fill, Add, Direction, Turn (Matt, 2026-12-24).
- **D2 Opens in Fill, Level on, Mix 100** (Matt accepted Fill and Level for the draft; Mix 100 carries over its "starts at 1").
- **D3 Tensors only** (Matt accepted, 2026-12-24). `f_vf_mix` stays where it is.
- **D4 The packed outlet is in v1** (Matt accepted, 2026-12-24).
- **D5 Panel:** the two menus on top, Mix as the one dial (Matt accepted, 2026-12-24).
- **D6 A is the base, B the layer, Mix is the layer's opacity,** as in `f_blend` (Claude's pick; Matt can change it).

## Gates touched

`P-tensor-vecfield-ops`: D3 answers it for this module only. Nothing cleared.

## Sources

- Idea notes: `ideas/f_tf_backlog.md`, `ideas/shared_tensor_vecfield_operators.md`, `ideas/f_vf_mix.md`. Ours. Took: idea, the empty-inlet rule.
- `docs/f-reference/f_tensor_type.md`, `f_blend`, `docs/max-reference/jit_fx_vs_ideas.md`. Ours. Took: conventions, base and layer layout, overlap.
- Averaging tensors part by part, and adding angles by multiplying doubled angles: from model memory, not checked. Level, Fill, Direction and Turn as used here were worked out here; no source consulted that we know of.
