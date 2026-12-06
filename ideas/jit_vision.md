# jit_vision: what could the Vision package (`jit.vis.*`) do for f_, and which spikes would find out?

_Written 2026-12-06 by Claude, offline, at Matt's request after Max 9.2 shipped the package. Status: 🔵 research and spike plan, **nothing decided, nothing built, nothing run in Max**. Facts about the objects are in `docs/max-reference/jit_vision.md` (read that first; items there marked inferred stay inferred here). Every decision below is Matt's._

## The question

Vision turns a camera or movie frame into **semantic data on the CPU**: hand and body landmarks, face meshes and blendshapes, a person mask, a depth map, labeled regions, boxes, text. f_ is a GPU texture chain with no semantic input at all. Where does one meet the other, and is the meeting a module, a demo, or neither?

## What already overlaps (checked 2026-12-06 offline; per `CLAUDE.md`)

- **f_ library** (`docs/f-reference/module-inventory.md`, grepped for camera, depth, segment, mask, track, optical, not read in full): motion exists (`f_vf_lk`, `f_vf_optical_flow`). **Nothing takes a landmark list, a per-person mask, or a depth map as a first-class input.** Several modules have inlets that *could be fed* by Vision with no change (below).
- **jit.fx** (`docs/max-reference/jit_fx.md`, `jit_fx_vs_ideas.md`): `chromakey` and `lumakey` are the only keying; no person, depth, pose or detection. `jit_fx_vs_ideas.md` was not searched for a Vision idea (about 24 of 109 ideas read there).
- **cv.jit** (`docs/max-reference/cv_jit.md`): classical blob and tracking tools on the CPU. Different job. **Does not change `P-cores-sibling-reader`.**
- **Vsynth** (`docs/vsynth-reference/module-inventory.md`): not searched for camera or tracking this session.
- **Ideas notes:** not grepped this session beyond the index for `sirds` and `particles`; a prior note on camera input or tracking may exist (`ideas/INDEX.md` was not scanned for it). Do that before promoting anything.

## Where it plugs into what exists (no new module needed, inferred until a demo runs)

| Vision output | Existing f_ inlet | What you would see | Needs |
|---|---|---|---|
| `depth` map | `f_sirds` depth inlet (optional) | a stereogram of the camera scene | normalize and flip to match what the inlet expects (not checked), upload |
| `depth` map | `f_vf_fieldmap`, `f_tf_tensormap` (scalar-dominant tex in) | gradient field or structure tensor of the scene's relief | upload |
| `depth` map | `f_vf_erode` terrain inlet | ink or water pooling in a relief estimated from a photo | upload; check terrain's expected range |
| person mask (`bgsubtract`) | `f_vf_lbm` obstacle mask | wind flows around the performer, a wake sheds | threshold, upload |
| person mask | `f_particles` source, `f_vf_seeds` shape inlet, `f_vf_fluid` force via a mask-times-field step | particles or marks emitted from the body | upload; the force case needs a small mask-to-vecfield step |
| `segment` label map | any inlet via a "pick class N" step | per-region treatment (sky vs skin) | a label-pick step (does not exist as a module; a pix one-liner, inferred) |
| `hands` / `body` landmarks | `f_vf_vortex` position, `f_wave_field` force, `f_wc` pulse, `f_vf_fluid` stir | a fingertip stirs a fluid, a wrist drops ripples | **a points-to-texture or points-to-params adapter (the gap)** |
| `facemesh` blendshapes, `gesture` features | any dial through the library's modulation path | face or hand shape as an LFO | route numbers to Params; check the signal model in the vsynth-bpatcher skill |

## The candidate spikes

Each is small, offline-plannable, and has a stop rule. Order is my lean; Matt decides. Spikes V1 and V2 are **live Max looks** by Matt (I cannot run Max here); the others can be built as scratch patches by Claude and then looked at.

**V0. Facts first (live, Matt, about 20 minutes).** Open the `jit.vis.depth`, `jit.vis.bgsubtract` and `jit.vis.hands` help patchers on the Mac. Record: output dimensions and data type of each; whether `apple` works; fps at the camera's size; latency with `async` on and off; depth range and flicker; with the network off, whether `web` still works after the Model Manager has cached. Fills the five unknowns in `docs/max-reference/jit_vision.md`. **Stop rule:** if `apple` does not run on this Mac, drop to web-only assumptions and say so in the doc; if hands is under about 20 fps at 640 x 480 on either engine, V3 and V4 become a performance question first.

**V1. Depth into existing modules (scratch patch).** `jit.grab` into `jit.vis.depth` into an upload into `f_sirds`, `f_vf_fieldmap` and `f_vf_erode`'s terrain inlet. Question: does a monocular depth map make a legible stereogram, a believable relief for erode, a useful gradient field? **Stop rule:** if frame-to-frame flicker makes the stereogram unreadable, try `smooth`-like temporal averaging with an existing `jit.fx.slide` (cheap) before calling depth unusable; if still unreadable, park depth.

**V2. Person mask as obstacle and source.** `bgsubtract` into `f_vf_lbm`'s obstacle inlet, and into `f_particles`' source. Question: is the mask's edge clean enough for an obstacle without shimmer, and does its latency feel wrong against the live video? **Stop rule:** if the lag is large enough that the obstacle visibly trails the person with `async` off, the feature is a performance piece (mask without video behind it), not a compositing one; record that and stop.

**V3. The landmark adapter (the one real build question).** Smallest version: a scratch patch that turns the hands matrix into a small texture (a few pixels, one per fingertip, position in RG) and a pix stage that reads it, then drives `f_vf_vortex` position and a `f_wave_field` force. Alternative: skip the texture and turn matrix cells into Max messages for Params. Question: which of the two is simpler and steadier, and is the gap a module or a recipe? **Stop rule:** if the message route covers vortex, stir and pulse without a texture, no module is needed; write it as a recipe in a demo and close the question.

**V4. Face and gesture as modulation.** `facemesh` blendshapes (web only) or `gesture` (pinch, curl, palm normal) onto three dials of one existing module. Question: usable as a control source, or too jittery and too slow? **Stop rule:** latency or jitter that `smooth` cannot tame closes it.

**V5. Depth or segmentation of f_ output (analysis direction).** Run `depth` on a generated texture (via `jit.gl.asyncread`) and use the result as a relief or a mask for the next stage. Question: does it do anything a generator's own gradient does not? Inferred: probably not worth the readback cost, which is why it is last. **Stop rule:** skip unless V1 shows depth maps give a strikingly good relief from a photo, then try one painting.

## Not worth a spike now (and why)

- `objectdetect`, `text`: the useful output is labels in a dictionary, and f_ has no label consumers. Revisit if a module wants "what is in the frame".
- `posemap`: drives a rigged `jit.gl.model`, which is 3D and outside the texture chain.
- `holistic`: one person, web only; only matters if V3 wants body and hands in one pass.
- `.parts` help variants and `jit.vis.tondc`: not read; open them when V3 starts.

## Gates and conventions this touches

- **`G-packaging`:** Vision is a separate package with a Max 9.2 floor, Mac-only apple engine, and a web engine that downloads at runtime. Any shipped module that *contains* a `jit.vis.*` object adds a dependency. Demos and recipes in the docs do not. **Decision for Matt (D1): is Vision acceptable as an optional dependency, as `cv.jit` would have been?**
- **Demos rule** (`CLAUDE.md` "Demos"): a new patcher in `package/patchers/` needs a `demo_<module>` stub row. Scratch patches outside the package do not. A shipped adapter would.
- **Not touched:** `P-cores-sibling-reader` (different job), `P-optflow`, `G-m4l` (the apple engine would not run in an M4L device context, inferred and unchecked), `G-ui-density`.

## Decisions for Matt

| ID | Question | Claude's lean |
|---|---|---|
| D1 | Vision as an optional dependency for shipped modules? | Not for v1: demos and recipes only, until V0 to V3 say an adapter is worth shipping |
| D2 | Which spikes, and in what order? | V0 first (live, short), then V1 and V2 together, then V3 |
| D3 | If V3 finds a gap, module or recipe? | Recipe first; a module only if the message route is awkward |
| D4 | Who owns scratch patches? | Claude builds them under `scratch/experiments/` (gitignored, like earlier spikes), Matt looks live |

## Records

Tasks, if any spike is chosen, go in `.specify/jit_vision/tasks.md` (not created); a gate row in `.specify/gates.md` only once something is blocked on a decision. Nothing is listed there yet.
