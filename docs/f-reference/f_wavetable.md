# f_wavetable

A waveform generator whose waveform is a texture. One cycle of the wave is read along the x axis of a table, a stack of frames lies along y, and the result draws as stripes (aspect-correct, rotatable) the way `vs_wfg_3` does. It is a **generator**: with nothing patched it draws stripes from a built-in table.

Written 2026-11-25 (Claude, offline) from `src/f_wavetable/definition.py`, `src/f_wavetable/codebox_wavetable.gen`, `.specify/stable/f_wavetable/{spec,plan,tasks}.md` and the mirror `tests/modules/wavetable/wavetable_mirror.py`. **Not looked at in Max.** Codebox benched 10/10 (`tests/logs/20261125-192655-bench.log`).

---

## Inputs and outputs

| Port | Type | What it is |
|---|---|---|
| Inlet 1 | texture + control | **table A**: x is one cycle of the wave, y is a stack of frames. Nothing patched = the built-in table |
| Inlet 2 | texture (optional) | **table B**, crossfaded in by `blend`. Ignored without table A |
| Inlet 3 | texture (optional) | **position modulation**: added to `position` per pixel |
| Inlet 4 | texture (optional) | **FM**: frequency times `1 + fm * input` |
| Inlet 5 | texture (optional) | **PM**: phase shifted by `pm * input` cycles |
| Inlet 6 | texture (optional) | **PWM**: skews the cycle, see below |
| Outlet 1 | texture, float32 | the waveform, 0 to 1 replicated to RGB, A = 1 |
| Outlet 2 | texture, float32 | `1 - outlet 1`, A = 1 |

Each optional inlet has its own `vs_inState`; unconnected, it reads black = 0 = no modulation. The flag lags about 180 ms at connect and disconnect (G15), so patching or unpatching a table shows a brief wrong table. The output is the **render size** (`render_dim`).

## The table convention

- **x is the wave**, one full cycle, left to right. **y is the frame** index; `position` 0 is the first row, 1 the last, linear between, clamped.
- The read is a **wrapped linear interpolation** of two texels at texel centers (the wave is periodic: the last texel blends into the first). A table that is not periodic has a visible seam once per stripe; there is no seam crossfade in v1 (G10).
- Values are taken as given and the output is clamped to 0..1. `Table: Bipolar` maps -1..1 to 0..1 first (`0.5 + 0.5 v`) and applies to a patched table only.
- **Use a `float32` table.** A `char` table quantizes the wave to 256 levels (visible stepping).
- A one-frame table (a 128 x 1 `f_util_profile` row) makes `position` do nothing.
- **Table size is a control.** A codebox cannot read a texture's size, so `Tbl W` and `Tbl H` must be set to the table's real width and height in texels (defaults 128 x 1). A wrong size reads the wrong texels. Table B is read at the same size values (so A and B must be the same size in this version).

## Parameters

| Param | Range | Default | Meaning |
|---|---|---|---|
| `wt_mode` (Mode) | menu: Wavetable, Additive | Wavetable | Additive: texel k - 1 of the row is the amplitude of harmonic k |
| `tbl_pol` (Table) | menu: Unipolar, Bipolar | Unipolar | polarity of a patched table |
| `freq` | 0 to 40 | 6 | cycles across the frame height |
| `rotation` | 0 to 360 | 0 | stripe angle in degrees |
| `position` (Pos; pix Param `frame_pos`) | 0 to 1 | 0 | frame scan; the position inlet adds to it; clamps |
| `blend` (pix Param `tbl_blend`) | 0 to 1 | 0 | table A to table B; no effect without table B |
| `harmonics` | 1 to 64 | 16 | Additive: harmonics summed. The sum is divided by the sum of the amplitudes, so the wave stays in 0..1 |
| `fm` | 0 to 5 | 0 | FM depth |
| `pm` | 0 to 5 | 0 | PM depth (cycles) |
| `pwm` | -1 to 1 | 0 | PWM depth; 0 is the plain read |
| `phase` | 0 to 1 | 0 | phase offset in cycles |
| `speed` | -10 to 10 | 0 | animation speed through Vsynth's `vs_newTime` (global time times speed, wrapped); 0 freezes; `trig_res` resets. Units: Hz (Matt, 2026-11-25, stated; not measured by Claude) |
| `table_w`, `table_h` | 1 to 4096 | 128, 1 | the table's size in texels |
| bypass | pill | off | outlet 1 black, outlet 2 white (a generator has no source) |

## Formulas

```
p  = fract(x*freq*(1 + fm*in_fm) + pm*in_pm - phase + time)     x = rotated, aspect-correct stripe axis
w  = clamp(0.5 + pwm*in_pwm, 0.02, 0.98);  p' = p < w ? 0.5 p/w : 0.5 + 0.5 (p - w)/(1 - w)
Wavetable: value = wrapped linear read of row(position) at p'
Additive:  s = sum_k a_k sin(2 pi k p') / max(sum a_k, 1e-6), a_k = max(texel k-1, 0); value = 0.5 + 0.5 s
out1 = clamp(value, 0, 1), non-finite -> 0;  out2 = 1 - out1
```

## Built-in table

Nothing on inlet 1: four frames, sine, triangle, saw, pulse (duty 0.5), scanned by `position` with linear interpolation (position 0 sine, 1 pulse). In Additive mode with no table the amplitudes are 1 / k (a saw spectrum). `table`, `table_w`, `table_h` and `blend` do not apply.

## Limits and notes

- **No anti-aliasing** in v1: Additive at a high harmonic count and a high `freq` aliases (G17).
- Additive cost grows with `harmonics` (max 64 sines per pixel per table).
- Time comes from `vs_newTime` (`speed`, global `trig_res` reset); not yet seen moving in Max.
- Sync messages from `vs_sync`, as `vs_wfg_3` (no panel control): `sync_lock` 0 to 3 sets `rotation` to 0, 45, 90, 135 (so it overrides the dial); `time` is a time-division index 0 to 10 that sets `speed` (through `vs_oldTime` and `timediv.txt`); `sync_invert` 1 flips its sign. Wired offline, not seen live.
- NaN and infinite table texels are contained: the output stays finite and in 0..1.

## Status

Claude, 2026-11-25: bench 10/10, contract bench 2/2, mirror 28/28 (`tests/modules/wavetable`), drift 16/16, contracts clean for this module. See `.specify/stable/f_wavetable/tasks.md` for bench and live results.

## References

- Wavetable synthesis: a standard technique. Here: wrapped linear interpolation of a table row, and a normalized harmonic sum for Additive mode (algorithms used directly, written from the closed forms above).
- Stripes, FM, PM, time and sync follow the Vsynth WFG `vs_wfg_3` (Kevin Kripper, 2020; read offline from the installed package).
- The pulse-width phase warp and the additive normalization are original to this module, derived in development, not from an external source.
