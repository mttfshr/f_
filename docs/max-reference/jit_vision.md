# The Vision package, `jit.vis.*` (what is installed, what each object does)

_Written 2026-12-06 by Claude, offline, from the installed package (`~/Documents/Max 9/Packages/Vision`, version 1.0.2: `package-info.json`, the 12 refpages in `docs/`, comments in the help patchers in `help/`, `code/vision-models.json`, the `code/web/*.html` and `loader.js` URL strings) and the Cycling '74 [package page](https://cycling74.com/packages/vision) and [forum announcement](https://cycling74.com/forums/introducing-the-vision-package) (seen only as a search summary, second-hand). **Nothing here was run in Max.** Statements are the refpages' own words unless marked inferred. Not read: the example patchers in `patchers/examples/`, `jit.vis.draw.js`, `jit.vis.skeleton.js`, `jit.vis.tondc.maxpat`, `vis_rect_hands.jxs`, the face-morpher page, `jit.vis.web.track.js`, and every `.parts` help patcher beyond its filename._

## Where it is

- A **separate package, not part of Max**: author Cycling '74, "Vision" 1.0.2, `max_version_min` **9.2.0**. macOS x64 and aarch64, Windows x64 only (`package-info.json`). Same dependency standing as `cv.jit` (`docs/max-reference/cv_jit.md`): the earlier rule "assume Jitter is present" does not cover it.
- One external, `jit.vision` (`.mxo` and `.mxe64`), plus JS and HTML in `code/`. The objects share one UI and output convention ("simple, common UI and output behavior", per `description`).
- Naming: `jit.vis.<thing>`. The help folder also has `.parts` variants (`body.parts`, `face.parts`, `facemesh.parts`, `hands.parts`, `holistic.parts`); their contents were not read. The hands help comment says "check out `jit.vis.hands.parts(.left|.right)`" (inferred: they split the matrix into named parts).

## Two engines

| | `apple` | `web` |
|---|---|---|
| Runs | Apple's Vision framework, or a CoreML model loaded with `read`, on the Neural Engine or GPU | Google MediaPipe or a Hugging Face Transformers.js model, inside a headless `jit.web` |
| Platforms | macOS only; the default there | Cross-platform; the only engine off macOS |
| Dependencies | none ("no external dependencies") | JS and WASM runtimes, fetched from `cdn.jsdelivr.net` **on every launch unless a local copy exists**; MediaPipe `.task` models from `storage.googleapis.com`; Transformers.js models from `huggingface.co` (URLs read from `loader.js` and the `web/*.html`) |
| `async` | works (default on) | **disabled**: inference is already in a separate process |
| `z` of landmarks | **always 0** | relative depth from the wrist |
| `resolution` | ignored (CoreML input size is baked in) | caps the longest side the model runs at; "the largest speed control these objects have" |
| Custom model | `read` a CoreML file on the Max search path | `read` a Hugging Face repo id |

- The `engine` menu "lists only supported engines", so it is a single entry where only one works.
- `facemesh` and `holistic` are **web engine only**. `bgsubtract` and `segment` have a `quality` attribute that is apple only.
- `vision-models.js` and `vision-models.json` are a Model Manager that downloads runtimes and models into a local folder so the web engine does not fetch on every launch. The swappable objects are `depth`, `segment`, `objectdetect`. Not opened beyond the JSON's group names.
- `confidence` scales differ between engines; a `minconfidence` tuned on one may need retuning on the other (refpages).

## Common pattern

Input: a 4-plane char ARGB matrix (stated for `hands`; the others say the same or similar, not all re-read). Output on the left outlet is a **matrix** (CPU `jit.matrix`, not a texture). The middle outlet is an optional **dictionary** (`outputdict`, default on for the landmark objects). The last outlet answers queries. Common attributes: `async` (default 1), `smooth` (adaptive Kalman, 0 to 0.99, default 0), `mirrored` (set when the image is a selfie flip; handedness is read off the image), `minconfidence`, `count` (read-only), `debugdraw` with `drawto` (overlay into a GL context). `getskeleton` sends a dictionary of joint names (matrix row order) and bone pairs out the dump outlet.

Latency note (help comment on `hands`): "for lowest latency tracking set `smooth` to 0 and disable `async` (on apple engine)". With `async` on, each frame outputs "the most recent completed result", with smoothing and prediction filling the gap. **No latency figures are published; none measured.**

## The objects

| Object | Digest | Output | Limits and notes |
|---|---|---|---|
| `jit.vis.hands` | 21 landmarks per hand | float32, **21 x 2**, planes x y z confidence; row 0 left hand, row 1 right; all-zero row = hand absent; x, y in 0 to 1, top-left origin | up to 2 hands; apple z = 0; MediaPipe order: wrist, then thumb, index, middle, ring, little in fours |
| `jit.vis.gesture` | static hand gestures from the `hands` matrix | per hand: finger curl, finger spread, pinch distances, palm position and normal, plus a label (fist, point, peace) | needs `aspect` (help: "Input aspect ratio is required"); `calibrate` message; thresholds `curlthresh`, `pinchthresh`, `hysteresis`, `hold`; `use3d`, `palmtemplate` |
| `jit.vis.body` | 19 joints per person | matrix, one row per person | up to **6 people**; COCO 17 keypoints in COCO order (rows 0 to 16) plus neck (17) and root (18); `pose3d` attribute |
| `jit.vis.face` | 12 landmark regions per face | matrix | up to 4 faces; eyes, pupils, eyebrows, nose, lips, contour, median line |
| `jit.vis.facemesh` | 478 landmarks per face | matrix, plus a dictionary of **52 named blendshape scores and a 4x4 head transform** | up to 4 faces; **web only** |
| `jit.vis.holistic` | body, face and both hands in one pass | one **73-joint** matrix plus a named-joint dictionary | **one person**; web only; same joints and order as `body`, `face`, `hands` |
| `jit.vis.posemap` | pose to rigged-model bone orientations | to `jit.gl.model` | one row of a `body` or `holistic` matrix in; messages `bind`, `getbones`, `offset`, `mute`; attributes include `rootmotion`, `stabilize`, `rollbleed` (not read in detail) |
| `jit.vis.bgsubtract` | person segmentation | **single-plane** mask ("grayscale alpha matte"); data type not stated in the refpage | `quality` apple only; the help has only a source-select comment |
| `jit.vis.segment` | multi-class segmentation (background, hair, skin, clothing ...) | 1-plane **label map**, or with `colorize` a 4-plane char ARGB image | `model`, `resolution`; `instances` applies only to instance models, with an internal tracker keeping an index on its object across frames; defaults apple `DeepLabV3`, web `Xenova/segformer-b0-finetuned-ade-512-512` |
| `jit.vis.depth` | monocular depth estimation | **1-plane float32** matrix | defaults apple `DepthAnythingV2SmallF16P6`, web `onnx-community/depth-anything-v2-small`; the help builds a `jit.gl.mesh` plane from it. Whether values are relative or metric is **not stated** (inferred: relative, as monocular models are) |
| `jit.vis.objectdetect` | boxes and class labels | matrix of normalized boxes plus confidence; labels **only in the dictionary** | up to **64** objects; `sparsematrix` writes each detection to the row of its id so an object keeps its row; defaults apple `YOLOv3TinyFP16`, web `Xenova/yolos-tiny`; `count` 0 to 64 |
| `jit.vis.text` | OCR | matrix of boxes plus confidence; strings in the dictionary | up to 64 regions; `quality` apple only |

## Helpers in the package

`jit.vis.models` (Model Manager patcher), `jit.vis.tondc` (name suggests a conversion to normalized device coordinates; **inferred, not opened**), `jit-vis-grab-ui`, `Vision.maxpat` (home patcher). Examples shipped: hand synths (`dataknot-hand-synth`, `palm-synth`, `pinchtronomes`, `pinch-frame`), `infinite-video-trails`, `unpack.finger`, `face-morpher` (three.js page driven by facemesh blendshapes), `vis-gesture-rungler.json`, `jit.vis.web.trackers`. Not opened.

## Overlaps and non-overlaps (checked offline 2026-12-06)

- **jit.fx** (`docs/max-reference/jit_fx.md`): `chromakey` and `lumakey` key on color or luma. `bgsubtract` keys on "person", which neither does. No jit.fx object does pose, depth, detection or OCR (grep of `jit_fx.md` for depth, segment, track, face, hand, vision found nothing relevant).
- **cv.jit** (`docs/max-reference/cv_jit.md`): classic OpenCV-style CPU tools (`label`, `blobs.centroids`, `track`, optical flow). Vision is learned-model recognition, so it answers "where is a hand", not "what are the blobs in this threshold". It does **not** replace `cv.jit.label` for the `f_singularities` / `f_peaks` blob route.
- **f_ library**: `f_vf_lk` and `f_vf_optical_flow` estimate motion; Vision supplies semantics. No f_ module takes a landmark list or a per-person mask (module-inventory was grepped, not read in full).

## What a chain module would have to deal with

- Output is CPU matrices: a texture needs an upload (`jit.matrix` to `jit.gl.texture`), and the matrix's dimensions follow the model or the input, not the render size (inferred; resample to `render_dim`).
- Analyzing f_ output (running Vision on a generated texture) needs a GPU readback first: `docs/max-reference/jit_gl_asyncread_architecture.md`.
- `async` plus the web engine's separate process mean tracked data arrives later than the video it came from; a chain that composites a mask over the live frame will show a lag unless both are delayed (inferred).

## Not verified (everything), highest-value unknowns first

1. Real output dimensions and data types: `bgsubtract` mask (char or float), `segment` label map, `depth` size versus input size.
2. Whether the `apple` engine works on Matt's Mac at the OS version here, and the frame rate at 640 x 480 for `hands`, `bgsubtract`, `depth`.
3. Whether the web engine works with no network after the Model Manager has cached everything.
4. Latency, with `async` on and off.
5. Whether `depth` values are stable frame to frame (flicker) and in what range.
