---
theme: standalone
status: concept
checked: 2026-12-21
summary: Test whether jit.web can run a WebGPU simulation and hand it to Vsynth as a texture. A route question, not a module proposal yet.
axes: n/a
---

# Browser solver

_History: 2026-12-21, Claude with Matt in chat, one of the 22 candidates in `beyond_pix.md` (Matt: "Capture all 22"). Written offline; nothing was built, run or seen in Max. Overlap grades are inferred from module descriptions._

## Gist

`jit.web` renders a web page, including WebGL and WebGPU, to a texture or matrix (refpage). WebGPU has compute shaders, which can write to any location, the thing a pix cannot do. If it is fast enough, crowds of agents and other scatter-heavy systems become possible without the mesh workaround.

## How it might work (inferred)

- **Spike:** a page with a simple compute-shader particle system, loaded in `jit.web`, its texture sent into a Vsynth chain.
- **Record:** whether WebGPU is actually available in the embedded browser, frame rate, delay, pixel format, and how controls get in.
- **Stop if** WebGPU is unavailable or the texture is 8-bit only and the use needs float.

## What already overlaps

- `web_shim_candidates.md` and `P-web-shim` go the other way, from f_ to the browser.
- `f_particles` and `f_caustic` already scatter through a mesh.
- `jit_vision.md`: the Vision package runs its web engine inside a headless `jit.web`, a working precedent for the embedding.

## Gates touched

`P-web-shim` is related, but nothing here clears it. The constitution's codebox-first rule has exceptions for scatter and for reads a pix cannot do. A finished module here may need another; Matt's call. `G-menu` applies to any built module.

## Open questions

- Would a module built this way still feel like f_, given that its code is JavaScript and WGSL?
- Is the extra browser process acceptable in a live set?

## Sources

- Matt and Claude, chat 2026-12-21; the list and its reasoning are in `beyond_pix.md`.
- Max 9.2.0 refpages (Cycling '74), installed `docs/refpages/` and bundled packages: `jit.web`, read 2026-12-21 (digest and description only). License: not checked. Took: idea.
- `docs/f-reference/module-inventory.md`, `docs/max-reference/jit_fx.md` and `jit_fx_vs_ideas.md`, read 2026-12-21 for overlap. Took: nothing.
- WebGPU compute shaders and storage writes: from model memory, not checked.
