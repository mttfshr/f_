# f_chladni — Bpatcher Reference (As-Built)

_Last updated: 2026-12-25 (ports now counted from 0)_
_Status: Working — three outlets confirmed in Max; in stable since 2026-12-25_

## Role

Single-resonance audio-to-vecfield transducer. A `note` (MIDI 0–127) selects
one dominant Chladni mode out of 8, `amp` scales output brightness. Physically
faithful to a real Chladni plate — driven at one frequency at a time, not an
8-band superposition — which gives the pattern identity per mode rather than
visualizer-style spectral legibility.

As with the earlier framing, this is an **ingredient**, not necessarily a
final display layer — useful as a modulation source (vecfield outlet) or a
raw-energy signal (magnitude outlet) as much as a direct visual.

## Concept

Circular plate Chladni figure. Superimposes up to 8 circular membrane modes
using a stylized radial term: it borrows the large-x Bessel envelope
`sqrt(2/(pi r))` and uses Bessel zeros as phase offsets, so it is not an
approximation of the membrane modes themselves. `mode` selects
between two mode-selection behaviors:

- **`mode=0` (linear interp)** — `note` maps linearly across the Bessel zero
  span (z0=2.4048 – z7=11.0864); active mode is a weighted blend of the two
  adjacent modes.
- **`mode=1` (Gaussian resonance snap)** — each Bessel zero is a resonance
  peak; active amplitude follows a Gaussian falloff (`spread` controls width)
  centered on the nearest zero. Stronger per-mode identity, more sculptural.

**Round on any frame (2026-12-24, Matt).** The plate fits the frame's shorter side, so on a wide frame it is as tall as
the frame, with nothing beside it (black on the magnitude outlet). Before, it was stretched to the frame. The strip view fills the frame.
Checked in the live module at 640 x 360 against the mirror (Claude, bench, 2026-12-24, `tests/logs/20261224-142152-bench.log`).
A square frame is unchanged.

Per-mode contribution:
```
(env*cos(r - z_m) + reflectamt*env*cos(radius - r - z_m)) * cos(m*θ + ph0)
```
where `env = sqrt(2/(π*r))`.

## Outlets

| Outlet | Content | Bypass behavior |
|---|---|---|
| outlet 0 | luma — nodal line pattern (`1 - clamp(sqrt(abs(total))*linesharpness, 0, 1)`) | black |
| outlet 1 | float32 f_vecfield — central-difference gradient of `total` as it lies on screen, one frame height long, its x a fraction of the frame width (since 2026-12-24, so it crosses the lines squarely on a wide frame; on a frame taller than wide the vector is shortened to fit the range, direction kept; 0.5=zero vector), blue 0.5 (it was 0 until 2026-12-24, so modules that check blue, such as `f_vf_fluid` and `f_jam`, took it for an empty inlet; contract bench passed, Claude, 2026-12-24, `tests/logs/20261224-133858-bench.log`; blue read back as 0.5 while running, same day; outlet 1 now moves `f_vf_fluid`, Matt, live, 2026-12-24); the slope of the signed total: it points toward positive crests and away from negative ones, so it crosses the nodal lines and does not gather on them | neutral (0.5, 0.5, 0.5, 1) |
| outlet 2 | unsigned magnitude scalar — `clamp(abs(total) * gain, 0, 1)`; raw modal interference energy, distinct from both other outlets (outlet 0 is lossily compressed via `sqrt`, outlet 1 discards magnitude entirely) | black |

Outlet 2 was added 2026-07-12 per `.specify/stable/f_chladni/plan.md` Decision 7 —
see `ideas/dry_wet_gain_and_novel_field_outlet.md` finding 6 for the
"novel-signal" heuristic that motivated it. `gain=1.0` confirmed visually
correct in Max (not blown out, not too dim) — no further tuning needed.

## Parameters

| Name | Type | Range | Default | Description |
|---|---|---|---|---|
| `note` | float | 0–127 | 60.0 | MIDI note — selects Bessel mode position |
| `amp` | float | 0–1 | 1.0 | Amplitude envelope — scales output brightness |
| `dishradius` | float | 0.1–4.0 | 1.0 | Plate radius — scales field in both view modes |
| `reflectamt` | float | 0–1 | 0.0 | Boundary reflection amount — adds reflected wave |
| `linesharpness` | float | 0.1–100 | 10.0 | Nodal line sharpness — higher = thinner lines |
| `ph0` | float | -2π–2π | 0.0 | Global phase offset — rotates nodal pattern |
| `spread` | float | 0.1–1.0 | 0.3 | Mode B (Gaussian snap) falloff width — 0.1=snap, 0.5=broad |
| `mode` | float | 0–1 | 0.0 | 0=linear interp between modes, 1=Gaussian resonance snap |
| `view_mode` | float | 0–1 | 0.0 | 0=circular plate, 1=unwrapped strip (for f_stereo routing) |
| `gain` | float | 0–20 | 1.0 | Scales outlet 2 only — no effect on outlets 0 and 1 (confirmed empirically 2026-07-12) |
| `bypass` | bypass | — | 0 | All three outlets go to their bypass state |

## Geometry

Circular plate only, Bessel functions (J_m) on radial coordinate. Strip
view mode retained for f_stereo routing. Rectangular/sine-mode boundary
would be a separate module, not a mode switch.

Near-center singularity (`sqrt(2/πr)` diverges at origin) is accepted —
characteristic of real Chladni images.

## Signal Chain Recipes

```
f_chladni outlet 1 (vecfield) → f_vf_fluid field inlet — moves the fluid (Matt, live, 2026-12-24)
f_chladni outlet 1 (vecfield) → f_caustic field inlet  — light gathers on positive crests (inferred from the direction above)
f_chladni outlet 1 (vecfield) → f_vf_warp field inlet  — a source texture bends along the figure's slope
f_chladni outlet 2 (magnitude) → f_weave scalar inlet      — matches f_vf_potential's existing
                                                          vecfield-in/scalar-out precedent
```

## Companion Patches (the shipped audio patch does not fit this module; EEG not built)

This module's interface is `note` + `amp` only (much simpler than the superseded 8-band
filterbank contract). Neither planned companion that speaks it exists:

- **Planned, not built:** a `note` / `amp` audio companion (`sigmund~` or a pitch follower → `note`; `peakamp~` → `slide~` → `amp`; master gain; task T123).
- **Planned, not built:** `f_chladni_eeg.maxpat` — dominant band or weighted centroid → `note`; total power → `amp`.
- **Shipped, but a different thing:** `package/patchers/f_chladni_audio.maxpat` is the *superseded 8-band filterbank* version. It splits audio into eight resonant bands and sends `m0amp`–`m7amp`, which this module no longer accepts. See `f_chladni_audio.md`.

## Loose Threads

- EEG companion patch not built — interface is stable and ready for it whenever wanted. The shipped `f_chladni_audio` emits the old `m0amp`–`m7amp` contract, so there is currently no working audio companion for `note` / `amp` (T123 open; T140 unverified)
- Preferred MIDI playing range not empirically pinned down beyond "1–2 octaves is the expected expressive range"
- `view_mode` reaches every outlet in both modes since 2026-10-26 (`5ee86606`; read in the code 2026-12-25). Before that it reached only mode 1's own total.

## Superseded

The original 8-mode filterbank architecture (`m0amp`–`m7amp`, `z0`–`z7`,
`ph1`–`ph7`, per-mode EEG band mapping) was replaced by the 2026-06-17
single-resonance reframe. See `.specify/stable/f_chladni/spec.md` for the full
rationale and the superseded-parameter list.

## References

Circular-membrane modes (Chladni figures) are standard physics; no specific source was consulted beyond the classical formulation. The radial term is stylized: it borrows the large-x Bessel envelope and uses Bessel zeros as phase offsets, not the order-dependent asymptotic phase. The radial standing-wave model with edge reflection (`reflectamt`), the angular harmonic terms `cos(n*theta + ph0)`, and mode B's Gaussian resonance weighting are this module's own construction.

The shipped audio patch (`f_chladni_audio`, an eight-band filterbank sending `m0amp`–`m7amp`) is original wiring and does not speak this module's `note` / `amp` contract; its verification task remains open (`.specify/stable/f_chladni/T140`). The planned `sigmund~` / `peakamp~` companion is not built (T123).

See `docs/f-reference/f_chladni.md` (this file) for the full algorithm, outlet contract, and companion-patch notes.

## Provenance

- **Used:** no source recorded. Circular-membrane modes and Bessel zeros are standard physics.
- **License and notices:** none needed that we know of.
- **Ours:** the stylized radial term, the edge reflection, the two ways of choosing a mode and the slope outlet; no source consulted that we know of.
- **How known:** the source audit of 2026-12-11 and 12 found nothing (Claude, offline; a search of likely sources, not proof).

## Source File

`package/patchers/f_chladni.maxpat`
