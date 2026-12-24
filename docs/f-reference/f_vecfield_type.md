# f_vecfield — Vector Field Type Contract

_Created: 2026-06-06_
_Status: Draft — f_vf_vortex and f_vf_vortex_multi complete; consumer contracts (f_caustic, f_lens field inlet) pending_

---

## What this document is

A type contract for the f_vecfield texture format. Any patch that produces or consumes a vector field texture must conform to this contract. The contract is independent of which patch produced the field — consumers do not need to know the source.

This is analogous to Vsynth's own texture type conventions. The f_vecfield format is an extension of those conventions for a specific two-channel semantic.

---

## Definition

A vector field texture is a **jointly-computed two-channel (RG = XY) float32 texture** where both channels are derived from the same underlying mathematical structure. This joint computation is what gives the field coherent spatial properties: divergence, curl, streamlines, and predictable fixed-point topology.

This is categorically different from patching two independent textures into the x mod and y mod inlets of vs_displacement. Those are two unrelated scalars that happen to be read together. A vector field texture encodes a single geometric quantity at every pixel — a vector — and the relationship between neighboring vectors is meaningful.

---

## Encoding

| Property | Value |
|---|---|
| Max type | `float32` |
| Channels used | R (X component), G (Y component) |
| Range | 0.0 – 1.0 |
| Zero vector | R = 0.5, G = 0.5 |
| Full positive | R = 1.0, G = 1.0 |
| Full negative | R = 0.0, G = 0.0 |
| B and A channels | Unused by convention — set to 0.5 and 1.0 respectively |

**Encoding formula (producer):** to encode a signed vector component `v` in range -1.0 to +1.0:

```
encoded = v * 0.5 + 0.5
```

**Decoding formula (consumer):** to recover a signed component from an encoded pixel value `p`:

```
v = (p - 0.5) * 2.0
```

This is the same encoding convention used by Vsynth's displacement modulation inlets, confirmed against `vs_displacement` and `vs_xyz_disp` source. Both remap 0–1 texture input to -1–1 internally via `scale 0. 1. -1. 1.`.

---

## Coordinate frame

Vector components are expressed in **normalized screen coordinates**: the frame width and height are both 1.0. A vector of (R=1.0, G=0.5) decodes to (X=+1.0, Y=0.0) — a full-frame-width displacement to the right.

Coordinate axes follow jit.gl convention: X increases right, Y increases down.

So on a frame that is not square, equal X and Y are not 45 degrees on screen. With A = width / height (2026-12-24; benched the same day; judged live by Matt in `f_demo_lbm` only; the last five modules, `f_vf_vorticity`, `f_vf_prism`, `f_vf_potential`, `f_chladni` and `f_wave_field`, benched later that day and not yet judged live):

- **A producer that works out a direction or slope on screen divides X by A on the way out**, before any limit that keeps the direction: `f_vf_fieldmap`, `f_vf_flow`, `f_rt`, `f_gs`, `f_quasi`, `f_vf_stamp` (only the push it makes from the stamp's shape; a connected vecfield passes as it is), `f_vf_advect` (the gradient outlet), `f_chladni` and `f_wave_field` (the slope only; both patterns stay stretched to the frame) and `f_vf_lbm` (always 192 / 108, its fixed grid, so a square frame changes too). `f_vf_lk` already did.
- **A consumer that uses the vector as a direction or push on screen multiplies X by A on the way in**: `f_vf_seeds`, `f_engrave`, `f_particles` (Push = Field), `f_jam`, `f_vf_erode`, `f_sandpile`, `f_vf_potential` (only the length it adds up).
- **A module that does both** multiplies X by A, works on screen, and divides again: `f_vf_vorticity` (the swirl and the push it adds) and `f_vf_prism` (Spread's turn and Feather's direction; without them its lookup is in frame fractions already).
- **A consumer that adds the vector to a 0 to 1 coordinate needs no change**: `f_vf_warp`, `f_vf_advect`, `f_caustic`.
- **Every vecfield port states which of these it is** in the `UNITS` table of `tests/contracts/test_vecfield_ports.py`; a port without a line fails. A port marked `open` there is known to be off on a wide frame; none is since 2026-12-24.

---

## Magnitude semantics

Producers output **relative field strength** — magnitude is not in absolute pixel units. Each consumer applies its own amount or strength parameter to scale the field's effect. This follows Vsynth's modulation convention: the source produces a normalized signal, the consumer controls how much it matters.

A producer should use the full 0–1 range meaningfully. A field that never exceeds ±0.1 normalized (encoded as 0.4–0.6) wastes dynamic range and gives consumers less to work with.

---

## Derived quantities — what is and isn't stored

The vector field texture stores only the XY vector at each pixel. The following quantities are **not stored** — they are computed by consumers from the texture via finite differences:

- **Divergence** — spatial derivative of the field: ∂Fx/∂x + ∂Fy/∂y. Negative divergence = convergence zone (where caustic bright bands accumulate). Positive = divergence zone.
- **Curl** — rotational component: ∂Fy/∂x - ∂Fx/∂y. Non-zero curl indicates rotational field character.
- **Streamlines** — paths that follow field vectors across the image plane. Computed by iterative integration (stepping along field direction per pixel).

Finite difference quality scales with texture resolution. At low resolutions, derived quantities become coarse. This is a known constraint — stated here so consumers can document their resolution sensitivity.

---

## Producer conventions

Any patch in the f_vecfield family must:

1. Output `@type float32` texture
2. Encode XY components in 0–1 range with 0.5 = zero
3. Set B channel to 0.5, A channel to 1.0
4. Use `vs_black` as the fallback for unconnected modulation inlets — but note `vs_black` is **all zeros**, which decodes to a full −1 field, NOT the neutral 0.5. Gate it: with the `src_vecfield` flag from `vs_inState` (which lags ~180 ms at load/disconnect) and, for state-holding modules, also by content (a real vecfield has B = 0.5; `vs_black` has B = 0 — `f_vf_fluid` does this)
5. Accept a texture inlet for structural modulation (what the inlet modulates is mode-specific — documented per patch)

---

## Consumer conventions

Any patch with a vector field inlet must:

1. Accept a float32 texture on the vector field inlet
2. Start the inlet's comment with `vecfield:` and give it `"type": "vec"` in the definition; the same for a producer's outlet (`tests/contracts/test_vecfield_ports.py`)
3. Decode via `(sample - 0.5) * 2.0` before any field computation
4. Apply its own amount/strength parameter to scale the decoded field — do not assume producer magnitude is calibrated to the consumer's needs
5. `vs_black` (all 0.0, decoding to −1) is the fallback for an unconnected vector field inlet — gate it with `src_vecfield` (see the producer note above) so it produces zero field effect

---

## Compatibility with core Vsynth modules

`vs_displacement` and `vs_xyz_disp` will accept a vector field texture and produce displacement behavior. They remap 0–1 to -1–1 internally, so the encoding is compatible. However, these modules treat the texture as two independent scalar channels — they do not compute divergence, curl, or streamlines. Patching a vector field into vs_displacement is valid and may produce interesting results, but uses the field as a dumb two-channel texture, not as a coherent field.

---

## Family members

### Producers (f_vecfield family)

| Patch | Status | Description |
|---|---|---|
| `f_vf_vortex` | **Complete** | Single fixed-point vortex field — position, convergence, curl; 4 mod inlets |
| `f_vf_vortex_multi` | **Complete** | Three-site additive vortex field — per-site position/conv/curl via control inlet; 4 global mod inlets |
| `f_vf_fieldmap` | **Complete** | Scalar texture → vecfield via spatial derivative; replaces f_vortex_turbulence concept |
| `f_vf_fluid` | **Complete** | Spectral incompressible-flow velocity solver — force vecfield in, persistent evolving velocity vecfield out; viscosity, projection and drag controls; 256² solver at any render size |
| `f_vf_flow` | **Built** | Texture-driven direction field: the input's red channel sets direction (needs a texture) |
| `f_vf_repulse` | **Built** | Texture → vecfield pointing away from (or toward) bright regions |
| `f_vf_lk` | **Built** | Lucas-Kanade motion between frames → vecfield + confidence outlet |
| `f_vf_lbm` | **Built** | Lattice Boltzmann channel flow around a mask obstacle; temporal |
| `f_tf_axisflow` | **Built** | Bridge from the tensor family: `f_tf_tensormap` outlet 1 -> seam-free vecfield along or across image edges. See `f_tensor_type.md` |
| `f_branch` | **Built** | Outlet 2: runs along the branches of a growing tree, from the root outward; negative `gain` runs toward the root |
| `f_crack` | **Built** | Outlet 1: how far a cracking film has been pulled. Points away from the cracks and flips across them; negative `gain` points toward them. Outlet 2: runs along the cracks, the way each one ran when it opened |
| `f_rain` | **Built** | Outlet 2: which way and how fast drops run down the glass, zero elsewhere; negative `gain` points back. Outlet 4: how each drop bends what is behind it, zero on dry glass; `f_vf_warp` at Gain 0.5 bends as the module's Lens 1 |
| `f_vf_chladni` | Planned | Modal superposition, audio-driven; vecfield outlet to be added to existing f_chladni |
| `f_vf_cymascope` | Planned | FDTD wave propagation, audio-driven |

### Consumers

| Patch | Status | Notes |
|---|---|---|
| `f_vf_seeds` | **Built** | Required vecfield orients each seed's mark |
| `f_vf_erode` | **Built** | Vecfield pushes ink across the terrain; temporal |
| `f_tf_strain` | **Built** | Reads the field's slopes and puts out its stretch as a tensor, plus spreading and spin |
| `f_caustic` | **Complete** | Streamline accumulation — requires coherent field; divergence-sensitive |
| `f_lens` | Partial | Field inlet planned for spatial aberration modulation |
| `vs_displacement` | Existing | Compatible encoding; treats as scalar pair, not coherent field |
| `vs_xyz_disp` | Existing | Same as vs_displacement |

---

## Open questions

- **f_caustic step size:** streamline integration needs a step size parameter. Should this be expressed in normalized screen coordinates (consistent with field encoding) or in pixels? Normalized is cleaner but resolution-dependent in practice.
- **f_lens field inlet:** what structural parameter does the field modulate — aberration axis, distortion center, or something else? To be resolved when f_lens field inlet is designed.
- **Multi-channel extension:** if a future patch needs a 3D field (XYZ), does this contract extend naturally to RGB, or does it require a new type document?
