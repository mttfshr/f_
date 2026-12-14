# f_convolve

Convolves a picture with an **impulse response** (IR), a second texture: every bright feature of the picture becomes a copy of the IR, the image version of convolution reverb. The multiply happens between 256 x 256 Fourier spectra on the GPU, so any large, non-separable IR costs the same, and the result is soft.

Written 2026-12-14 (Claude, offline) from `src/f_convolve/{definition.py, codebox_min_src.gen, codebox_min_ir.gen, codebox_mul.gen, codebox_out.gen}`, `tests/modules/convolve/convolve_mirror.py` and `.specify/f_convolve/{spec,tasks}.md`.

## Inputs and outputs

| Port | Type | What it is |
|---|---|---|
| Inlet 0 | texture + control | the source; also the dry picture for Mix and the bypass output |
| Inlet 1 | texture | the impulse response, read as luma and shared by all three color channels. Optional: nothing connected means no change (the picture passes through the grid, softened) |
| Outlet 0 | texture, float32 | the convolved picture at render size, clamped 0 to 1, alpha 1. Bypass: the source |

Ports are counted from 0.

## Parameters

| Control | Range | Meaning |
|---|---|---|
| Gain | 0 to 32, default 1 | multiplies the convolved picture before the mix. A normalized IR on a sparse source peaks at a few percent of the source, so bold results often need 8 to 30 |
| Mix (`mix_pct`, message `mix`) | 0 to 100, default 100 | dry / wet in percent |
| Edge (`edge_mode`) | Wrap, Pad (default Wrap) | Wrap: the frame is a torus, so a feature at the right edge leaks onto the left. Pad: picture and IR are halved into the middle of the grid, so nothing wraps, at half the resolution |
| Normalize (`ir_normalize`) | Off, On (default On) | On divides the IR by its sum so the picture keeps its brightness (a zero or negative sum counts as no IR). Off uses the IR raw |
| Bypass | | the source on the outlet; the transform stages keep running |

## How it works

Ten `jit.gl.pix` stages, a forward chain with no feedback and no frame delay, all at 256 x 256 float32 except `out`:

`smin` / `imin` (box-minify the source RGB and the IR luma to the grid) -> `sfx`, `sfy` and `ifx`, `ify` (forward transforms) -> `mul` (complex multiply per bin, IR centered by `(-1)^(kx + ky)`, normalized by its DC bin) -> `iy`, `ix` (inverse) -> `out` (bilinear magnify, gain, mix, clamp, bypass).

R and G ride one complex field as its real and imaginary parts and B another; because the IR is real, the two do not mix.

## Notes and limits

- **Use bold IRs on sparse sources** (a star, a ring, a few bright dots). A wide IR on a dense photograph is just a blur.
- A small IR is a blur, a ring a halo, a star or polygon a glint. A living pattern (`f_ks`, `f_wc`, `f_wave_field`) can serve as a changing IR (suggestion, not tried).
- One IR for the whole frame: it cannot vary from feature to feature. Oriented marks that do are `f_vf_seeds`' job.
- **Cost is not resolved:** within a 60 fps frame at 512 squared, 1080p and 4K (the bench's period sits at its cap), so the real cost cannot be read (T034, log `tests/logs/20261209-212420-bench.log`).

## Status

- Built 2026-12-09 and **parked as not stable** by Matt the same day (gate `P-convolve`): unclear what it is best for. He opened `package/examples/f_demo_convolve.maxpat` and it worked.
- Bench (live, 2026-12-09, per `gates.md`): 9/9, contract 2/2. Not re-run for this doc.
- Not done: Matt's live looks at IR choices and edge modes (closed 2026-12-10 without a look, defaults kept), the helpfile.

## Provenance

- The convolution theorem (multiply spectra to convolve) is textbook; audio convolution reverb is the analogy. Nothing taken from an outside implementation.
- Convolution bloom for glints, and padding against wrap-around: [Unreal Engine bloom documentation](https://dev.epicgames.com/documentation/en-us/unreal-engine/bloom-in-unreal-engine), recorded in `ideas/cross_synthesis.md` from web search excerpts 2026-11-24. Took: the idea only, no code.
- The DFT stages are the library's own direct sum, copied from `src/f_vf_fluid/gen_dft.py`.
