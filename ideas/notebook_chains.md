# Notebook chains: running several NumPy mirrors as one signal chain

_Started 2026-12-03._ Status: 🟡 one offline spike run (`notebook_chains_spike.py`); no chain runner, no
page, nothing decided. Gate: `P-web-shim` (the open notebook).

## Question

The notebook presents one mirror per cell. What is the delta to presenting longer signal chains?

Overlap: extends the live-cell contract (`.specify/notebook/contract.md`) and touches the
producer-to-consumer graph in `walkthrough_and_capture.md`. Not a Max module, so no jit.fx overlap was
checked.

## What exists (read in `build/notebook/`, 2026-12-03)

- All mirrors run in Python, so stages can pass float arrays inside one worker.
- Cell inputs are already typed (image, vecfield, tensor, scalar), which can serve as wiring rules.
- The `tensor` source is built by running the `tf_tensormap` mirror on an image (per the contract), so the
  `tf_hatch` cell is already a hidden two-stage chain.

## What is missing

| Piece | Today | Needed |
|---|---|---|
| Outputs | `render` returns an 8-bit display image | `outputs()` per adapter: each outlet as a typed float texture |
| Inputs | always a synthetic source | a source or an upstream outlet |
| Runner | one adapter, one state | a list of stages in order, one-frame delay on feedback wires |
| Page | one set of controls | controls grouped by stage, intermediate outputs viewable |
| Checking | `check_cell.py` per cell | the same checks per chain |

`outputs()` is needed only on cells that feed something. Fixed, hand-picked chains look small (estimate:
about a hundred lines of runner, not written). A patch-it-yourself graph editor is a much larger, mostly UI,
project.

## Spike: `f_vf_fluid` into `f_particles` (2026-12-03, Claude, offline, native Python)

Both mirrors unmodified, 180 frames, values finite in all three runs. Median per frame:

| Solver field | Particles | Fluid step (3 solver steps) | Field encode | Particles and draw | Total |
|---|---|---|---|---|---|
| 256² | 128² | 44.5 ms | 6.2 ms | 2.9 ms | 53.6 ms (about 19 fps) |
| 128² | 128² | 11.3 ms | 1.6 ms | 2.9 ms | 15.8 ms (about 63 fps) |
| 256² | 256² | 44.8 ms | 6.3 ms | 10.6 ms | 61.6 ms (about 16 fps) |

- Particles gathered into filaments (seen on contact sheets by Claude, not by Matt as a live cell).
- The unchanged `particles` adapter raises `ValueError` on a 256² field with 128² particles. The limit is
  the adapter (field size tied to particle count); the mirror takes them separately. So stages do not need a
  common size.
- The `fluid` adapter has no float outlet; the spike called the mirror's `enc` from outside.
- The adapter draws particles over the raw field colors, which wash out. A chain view wants black or a
  dimmed field.
- Speed is the limit; the fluid solver is 83% of the 256² frame. A 128² solver gives a visibly different
  flow by frame 90, so shrinking it is not a free fix.

## Limits and open questions

- Not compared against Max. Mirrors test one module's math, not the wiring (sampling between sizes,
  unconnected inputs, vecfield validity, where the frame delay falls). A chain page should say it is
  illustrative.
- Adapters that add their own math (`particles` splat and seed) can end a chain; their picture should not
  feed another stage as module output.
- Not timed in a browser. One solver step per frame instead of 3 would likely cut the fluid time to about a
  third (inferred, not run), with slower evolution.
- Which chains are worth showing: not discussed.

## Second direction: a JavaScript library (discussed 2026-12-03, nothing built)

Question: is there a pathway to exporting this work to a `.js` library for a browser?

Only `definition.py` to patcher is generated. The codebox and the mirror are both written by hand and held
together by the bench (`particles_mirror.py`: "nothing parses the codebox"). So a JS library would derive
from the codebox and definition, with the mirror as the reference answer.

| Direction | Derived from | What you get | Main catch |
|---|---|---|---|
| Manifest | `definition.py` | JSON of params, ranges, inlets, outlets for web controls | runs nothing |
| Shader translation | codebox | WebGL2 or WebGPU shaders in a small JS wrapper, GPU speed | needs a GenExpr translator plus pass and feedback wiring |
| `exportcode` | live `jit.gl.pix` | Max's own WebGL or ISF output | needs Max running; gaps below |
| Hand port | codebox, read by a person | clean JS or shaders for chosen modules | a third copy to keep in step |
| NumPy to JS | mirrors | CPU JavaScript | little gain over running the mirrors in Pyodide |

- **Mirrors as the check:** they can produce fixed input and output arrays that a JS port must match within a
  tolerance, without Max.
- **`exportcode` was tried** on `f_vf_split` (2026-10-12; report in `scratch/`, uncommitted): the page compiled
  and ran, only one of two outputs survived, and all inputs were wired to the webcam (first 90 lines of the
  report read). Matt decided 2026-11-29 it is not the path for the notebook (`P-web-shim`).
- **Size of a translator (rough text count, not a parse):** 179 `.gen` files, about 14,800 lines; common calls
  are `sample`, `mix`, `nearest`, `switch`, `smoothstep`, `wrap`. Codebox written inline in definitions was not
  counted.
- **Likely hard parts (inferred):** matching edge sampling, float precision and `noise`; multi-pass order and
  feedback, which live outside the codebox (not checked how fully definitions describe them); non-pix stages
  such as the `f_particles` GPU scatter.
- **For chains:** stages would pass GPU textures directly, so the NumPy fluid speed limit would not carry
  over (inferred; no browser GPU timing).

**Possible first spike (not decided):** a throwaway translator on three modules (`f_vf_split`, one with
feedback, one with several passes), each compared against its mirror, to see whether this is a small tool or a
long tail of special cases. This is the full-speed GPU case in the `P-web-shim` tripwire, so taking it up would
reopen that gate.

## Third direction: importing into Hydra or Gibber (2026-12-03, nothing built or run)

Question: can some of this work be imported into browser live-coding tools? Read from docs and source by
Claude (through a web-fetch subagent) on 2026-12-03; nothing was run in either host.

| Host | How code gets in | What it accepts |
|---|---|---|
| Gibber | `use("https://…")` adds the URL as a script tag; `use('hydra')` and `use('p5')` are built in | any plain browser script |
| Hydra | `await loadScript(url)`, then `setFunction` registers GLSL | single functions: `src`, `color`, `coord`, `combine`, `combineCoord` |

Fit of `f_` modules (judged from what the modules do, not from their codeboxes):

- **Good:** single-pass modules. Coordinate warps (`f_mobius`, `f_droste`, `f_ngon`) as `coord`, generators as
  `src`, color processors as `color`.
- **Awkward:** several outputs or neighbor sampling. A Hydra function returns one value. The
  `hydra-convolutions` extension suggests neighbor sampling is possible (how: not confirmed).
- **Poor:** multi-pass or stateful modules (fluid, particles, `f_cgl`). Hydra's source warns render passes are
  not supported. They would run on their own canvas, handed to the host as a video source (not checked).
- **Not checked:** the bit depth of Hydra's buffers, which matters for vecfields and tensors between stages.
- **Gibber and Hydra from user code:** that `setFunction` is reachable through Gibber's Hydra object is
  inferred.

Possible shape: a plain JavaScript library that can run on its own canvas (works in Gibber or elsewhere),
plus thin Hydra wrappers for the single-pass modules.

**Licensing:** we would need to look at this before publishing any port (see `LICENSE`).

**Smallest test (not decided):** hand-port `f_mobius` as one Hydra function, then load the same file in Gibber
with `use()`. Needs no translator, so it can come before the three-module translator spike above.

Sources: [Hydra custom GLSL](https://hydra.ojack.xyz/docs/docs/learning/extending-hydra/glsl),
[Hydra extensions](https://hydra.ojack.xyz/docs/docs/learning/extending-hydra/extensions/),
[hydra-synth](https://github.com/hydra-synth/hydra-synth),
[its shader builder](https://github.com/hydra-synth/hydra-synth/blob/main/src/glsl-source.js),
[Gibber `environment.js`](https://github.com/gibber-cc/gibber/blob/main/playground/environment.js)

## Fourth direction: just a JavaScript runtime (discussed 2026-12-03, nothing built)

A small runtime of our own that follows the signal conventions, which the three directions above would sit
on. Estimates and API choices here are judgment, not checked.

**What it needs**

- **Nodes:** a shader plus its params, named inlets and outlets, several outputs where a module has them.
- **Wiring:** outlets to inlets, a defined run order, feedback as an explicit previous-frame read.
- **Textures:** float formats, a size per node, 1×1 textures for control values.
- **Conventions:** a connected flag on optional inlets, the vecfield and tensor encodings, shared time and
  render size, param smoothing.
- **Beyond one full-screen shader:** repeated passes for solvers and FFTs, point drawing for particles.
- **Edges:** image, video, camera and canvas in; canvas out, so Hydra or Gibber could take it as a source
  (not checked).

**Left out at first:** visual patcher, panels, audio, presets, translator. Modules are hand-written shaders.

**Size and base:** guess of a few hundred lines on WebGL2, perhaps over `twgl` or `regl`. WebGPU suits solvers
better but is more setup, and what Hydra or Gibber accept from it is not checked. Float render targets and
filtering vary by device, so test those first.

**Let three modules define it**, each compared against its mirror:

| Test module | What it forces |
|---|---|
| `f_vf_split` | two outputs |
| `f_cmap` (or another feedback module) | previous-frame state, float precision |
| `f_particles` | state texture, point drawing, optional field inlet |

Second milestone: `f_vf_fluid` into `f_particles`, to set beside the NumPy chain above.

**Where it would live:** perhaps a separate repo, clear of the Max package. Licensing for it and for any ported
shaders falls under the note above.

## RNBO: audio only (2026-12-04, search results and docs summaries; nothing run)

RNBO exports DSP and MIDI, not Jitter, so no `jit.gl.pix` module can go through it. Its web target compiles
to WebAssembly (by a cloud compiler, so the patch is sent to Cycling '74) and runs from JavaScript.
`gallery_playback_hardware.md` already lists it as audio only.

| Module | Fit |
|---|---|
| `f_a_ripple` | best candidate: a `gen~` generator; rebuild inside `rnbo~`, codebox syntax differs a little |
| `f_a_decorrelate` | harder: uses `pfft~`, which RNBO does not provide; rewrite with its FFT objects |
| `f_a_purr` | not checked |

- Hear the modules in Max before porting any (not yet heard as of the 2026-11-30 handoff).
- Needs an RNBO license. Export license terms go on the same "need to look at" list.
- Possible pairing (not checked): RNBO for audio, the JS runtime for textures, a thin control-value bridge.

Sources: [key differences](https://rnbo.cycling74.com/learn/key-differences),
[web export target](https://rnbo.cycling74.com/learn/the-web-export-target),
[using the FFT](https://rnbo.cycling74.com/learn/using-the-fft), [codebox](https://rnbo.cycling74.com/codebox),
[export license FAQ](https://support.cycling74.com/hc/en-us/articles/10730637742483)

## Other shader targets (2026-12-04, partial search, not a survey; nothing run)

**ISF first.** A file format: GLSL with a JSON header.

- The header declares params, which could be generated from `definition.py`.
- Multiple passes and persistent buffers, with a float option, so feedback and some solvers could fit.
- A JavaScript renderer for the browser; also used by desktop VJ software such as VDMX.
- `exportcode isf` produced a file in the `f_vf_split` trial; not known to have been run in an ISF host.
- Open: whether the JS renderer honors float buffers; two-output modules (probably one file per output, from
  memory); point-scatter stages likely do not fit.

| Target | What it is | Worth it? | Basis |
|---|---|---|---|
| cables.gl | browser visual patcher, custom ops, standalone export | second; closest in feel to patching | docs search; multipass and float not confirmed |
| three.js | 3D library | a place to embed shaders, on demand | memory |
| p5.js | creative coding library, loadable by Gibber | thin wrappers for single-pass modules | memory, apart from Gibber's loader |
| Shadertoy | shader sharing site with buffer passes | showing single pieces, not a library target | mostly memory |
| `regl`, `twgl` | WebGL helpers | bases for our runtime, not targets | memory |

**Possible order (not decided):** `f_mobius` by hand as ISF and as a Hydra function; then a feedback module in
ISF with a float buffer. If that holds, ISF could be a translator's main output, with our own runtime for what
it cannot express.

Sources: [ISF multipass](https://docs.isf.video/ref_multipass),
[persistent buffers](https://docs.isf.video/primer_chapter_7),
[ISF JS renderer](https://www.github.com/msfeldstein/interactive-shader-format-js),
[VDMX on ISF](https://vdmx.vidvox.net/blog/isf),
[cables shaders](https://cables.gl/docs/5_writing_ops/shader/shader),
[cables standalone export](https://cables.gl/docs/4_export_embed/dev_embed/export_standalone/export_standalone)

