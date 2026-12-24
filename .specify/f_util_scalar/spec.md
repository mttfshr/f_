# Feature Specification: f_util_scalar (texture-to-scalar reader)

**Created**: 2026-11-23
**Status**: Draft; clarified in chat 2026-11-23 (see Decided); one open question left
**Design record**: the LFO conversation of 2026-11-23, summarized in `ideas/vsynth_lfo_expansion.md`
("The scalar stream", "Overlap with the WFG family"). Companions: `.specify/stable/f_lfo/spec.md`
(the CPU LFO with a display) and `ideas/f_util_envelope.md` (the scalar conditioner).

**What it is.** A small utility that reads one point of any texture and outputs it as a float,
every draw. Set a WFG to spatial frequency 0 and every pixel holds the same value, so the
reader turns a WFG into an LFO that streams a scalar. It is general: it can probe any
module's output texture. Matt's decision (2026-11-23): its own module, separate from `f_lfo`.

**Out of scope for v1:**
- Conditioning the number (smoothing, hold, scaling): that is `f_util_envelope`.
- Image statistics (variance, centroid, bands): the `f_util_analysis` family; `f_util_profile`
  already outputs textures of mean luminance per band, not a Max float.
- Drawing a waveform (`f_lfo` does that from its own math).
- Writing to a texture.

---

## User Stories

### User Story 1 - Turn a texture point into a float (Priority: P1)

A user connects a texture and gets one float per draw, taken from a chosen point.

**Why this priority**: This is the whole module. It makes any existing WFG a scalar source.

**Independent Test**: Feed a constant-color float texture; the float outlet equals that value.
Feed a texture with a known gradient; the outlet equals the gradient's value at the chosen point.

**Verify**: test: contract/bench entry for the module (to be written) -> constant and gradient inputs read exactly; manual: a WFG at spatial frequency 0 into the reader gives a moving float

**Acceptance Scenarios**:
1. **Given** a constant float32 texture of value 0.37, **When** the reader runs, **Then** the outlet is 0.37.
2. **Given** a texture with different values at different points, **When** the point is moved, **Then** the outlet changes to that point's value.
3. **Given** a WFG at spatial frequency 0 into the reader, **When** the WFG animates, **Then** the float outlet follows it.
4. **Given** nothing connected, **When** the module runs, **Then** it outputs its last value (0 at first) and raises no error.

---

### User Story 2 - Keep negative values (Priority: P1)

A float32 texture holding values from -1 to 1 (for example the bipolar WFG) reads back with
its sign and full float precision.

**Why this priority**: Without it a bipolar source (-1..1) cannot be used as a driving
scalar, which was a stated use.

**Independent Test**: Feed a texture of -0.5; the outlet is -0.5.

**Verify**: test: contract/bench entry -> -1, -0.5, 0, 0.5, 1 read exactly; manual: bipolar WFG at frequency 0 swings the outlet through both signs

**Acceptance Scenarios**:
1. **Given** a float32 texture of -0.5, **When** it is read, **Then** the outlet is -0.5, not 0 or 0.5.
2. **Given** an 8-bit (char) texture, **When** it is read, **Then** values come out in 0..1 (the format cannot hold negatives) and the helpfile says so.

---

### User Story 3 - Choose the channel and the point (Priority: P1)

The user sets where to sample (normalized x and y, 0 to 1) and which value to read (red,
green, blue, alpha, or luminance; luminance is the default).

**Why this priority**: The WFG puts its value in a known channel but other sources do not;
the point matters when the texture is not uniform.

**Independent Test**: Texture with distinct values in each channel; each channel setting reads its own.

**Verify**: test: contract/bench entry -> each channel and a table of x/y points read the expected value

**Acceptance Scenarios**:
1. **Given** a texture with R=0.1, G=0.2, B=0.3, A=0.4, **When** the channel is set to each, **Then** the outlet is the matching value.
2. **Given** the luminance setting, **When** the texture is gray, **Then** the outlet equals the gray value.
3. **Given** x or y outside 0..1, **When** applied, **Then** they are clamped to the texture's edge.

---

### User Story 4 - Cheap enough to leave on (Priority: P1)

The reader never brings a full frame back to the CPU. It reads a few pixels at most.

**Why this priority**: A full-frame readback every draw would cost more than the number is worth.

**Independent Test**: Read the patcher: the readback object sees a matrix no larger than the
sample size.

**Verify**: manual: read the patcher and confirm the readback stage is at most N pixels (N from FR-004); manual: Matt records the frame-time cost with it on and off (unmeasured until then)

**Acceptance Scenarios**:
1. **Given** a 1920x1080 input, **When** the reader runs, **Then** the amount read back is the sample size, not the frame.
2. **Given** the reader is disabled, **When** the patch runs, **Then** it does no readback.

---

### User Story 5 - Average a small area (Priority: P2)

The user can average an area around the point instead of reading one pixel, to steady a noisy source.

**Why this priority**: A single-pixel read of a noisy or fine-detailed texture jitters;
an area average is the simple fix. A uniform texture does not need it.

**Independent Test**: Texture of alternating 0 and 1 pixels: a single-pixel read swings; an
area read gives about 0.5.

**Verify**: test: contract/bench entry -> checkerboard reads 0.5 at area size at least 2

**Acceptance Scenarios**:
1. **Given** area size 1, **When** read, **Then** it is the single pixel.
2. **Given** an area larger than the texture, **When** read, **Then** it covers the whole texture without error.

---

### User Story 6 - Sit in a chain without breaking it (Priority: P2)

The texture passes through the module unchanged on an outlet, so the reader can be inserted
mid-chain and the picture keeps flowing.

**Why this priority**: A probe is usually an add-on to an existing chain.

**Independent Test**: Insert between two modules; the downstream picture is unchanged.

**Verify**: manual: Matt compares the downstream output with and without the reader; test: contract/bench entry -> pass-through equals input

**Acceptance Scenarios**:
1. **Given** the reader inserted in a chain, **When** it runs, **Then** the downstream texture equals the upstream texture.
2. **Given** the reader is disabled, **When** the chain runs, **Then** the texture still passes through.

---

### User Story 7 - A line of points (Priority: P3)

The user can read N points along a line (x from one end to the other at a fixed y) and get a
list of N floats.

**Why this priority**: With a WFG whose spatial frequency is not 0, this gives a field of
related values as a list, without a separate field module. Useful but not needed for v1.

**Independent Test**: Texture with a known horizontal ramp; the list is a ramp of N values.

**Verify**: test: contract/bench entry -> N values equal the ramp at the sampled points

**Acceptance Scenarios**:
1. **Given** N set to 8 and a horizontal ramp, **When** read, **Then** the list has 8 increasing values.
2. **Given** N set to 1, **When** read, **Then** the output equals the single-point read.

---

## Requirements

### Functional Requirements

- **FR-001**: The module MUST output a float read from one point of the incoming texture once per draw.
- **FR-002**: It MUST preserve the sign and full float precision of a float32 texture.
- **FR-003**: It MUST offer x and y (0 to 1, clamped) and a channel choice (R, G, B, A, luminance), defaulting to luminance.
- **FR-004**: It MUST NOT read back more than a small sample (default 1 pixel, at most the area size) from the GPU per draw.
- **FR-005**: It MUST output its last value when no texture is connected, with no error.
- **FR-006**: It MUST offer an area average (P2).
- **FR-007**: It MUST pass the texture through unchanged on an outlet (P2). Its only other output is the float: no 1x1 texture outlet.
- **FR-008**: It MUST offer a line-of-points mode that outputs a list (P3).
- **FR-009**: It MUST follow the library's render-trigger convention for CPU-side modules (the gated `r draw` pattern used by `f_stipple`), and not read back when disabled.
- **FR-012**: It MUST be built from a `definition.py` through `build_patcher.py`. If the builder's archetypes cannot express a texture-in, float-out module, that gap goes in the plan (see `ideas/build_patcher_schema_gaps.md`), not a hand-built exception.
- **FR-010**: Settings MUST persist with the patch and presets.
- **FR-011**: It MUST be registered the way every new patcher is: the `f_modules` menu, the README Patches row, an `unbuilt` demo stub row in `.specify/demos/status.md`, a reference doc in `docs/f-reference/` and a helpfile (per `CLAUDE.md`).

### Non-Functional Requirements

- **NF-001**: The value is no more than one frame behind the texture; the helpfile states that.
- **NF-002**: Cost is measured and recorded (frame time with and without) before the module is called done; no target is guessed.
- **NF-003**: The reader's behavior is verifiable without Max where possible (known-texture contract tests).
- **NF-004**: The module follows the library's UI conventions (type dots, dial and number box roles, US spelling).

---

## Success Criteria

1. A constant float texture reads exactly, including negative values, at any input size.
2. An existing WFG at spatial frequency 0 drives a float with no new WFG parts.
3. The readback is at most the sample size, confirmed by reading the patcher.
4. The frame-time cost is recorded by Matt, live.
5. Preflight (`module-preflight`) passes and the helpfile says what the module is for.

---

## Edge Cases

- **Texture size changes while running:** the point stays at the same normalized position; no error.
- **No texture, or an empty one:** the last value holds.
- **NaN or infinity in the texture:** the last valid value holds (the helpfile says so).
- **Point between pixels:** read the nearest pixel unless question 4 says otherwise.
- **1x1 texture:** the point is the pixel; x and y are irrelevant.
- **Area average on a 1x1 texture:** the pixel.
- **Disabled and re-enabled:** the first value after enabling is current, not stale.
- **Two copies in one patch:** neither shares state or names with the other.
- **Texture format is 8-bit:** values 0..1 only (see story 2).

---

## Decided (Matt, 2026-11-23)

1. **Name:** `f_util_scalar`.
2. **Pass-through outlet:** yes (story 6, FR-007).
3. **Outputs:** float only; no 1x1 texture outlet.
5. **Default channel:** luminance.
6. **`f_util_profile`:** left alone.
7. **Build route:** from a `definition.py`.

## Open questions (Matt's to answer)

4. **Sampling.** Nearest pixel or interpolated between pixels at non-center points? Matt does not know. A suggestion, not a decision: nearest for v1. For the main case (a WFG at spatial frequency 0, uniform texture) the two give the same value; interpolation only matters for a point on a gradient. It can be changed later without changing the interface.
