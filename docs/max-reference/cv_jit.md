# cv.jit and Jitter's particle objects (what is installed, what each one does)

_Written 2026-11-29 by Claude, offline, from the installed package and refpage text and the help patcher comments. **Nothing here was run in Max**; behavior statements are the docs' own words, and anything worked out from a name or an attribute list is marked inferred. Part of the check Matt asked for during the `f_peaks` and `f_particles` spikes (`ideas/f_peaks_spike.md`, `ideas/f_particles_spike.md`)._

## Where things are

- **`cv.jit` 2.0.2** is installed as a package: `~/Documents/Max 9/Packages/cv.jit` (author Jean-Marc Pelletier, copyright 2021 Cycling '74; the package folder holds `gpl-3.0.txt` and `lgpl.txt`; **which license covers the externals was not determined**; source on `github.com/Cycling74/cv.jit` per its `package-info.json`). It is a **separate package, not part of Max**, so an f_ module that used it would add a dependency; Matt's earlier rule ("we can assume presence of jitter always") covers Jitter, not this package. Its objects are CPU `jit.matrix` objects. No `jit.cv` objects exist in Max itself (the refpage folder has none).
- **Jitter's own particle objects** are `jit.p.shiva`, `jit.p.vishnu`, `jit.p.bounds` (refpages in `/Applications/Max.app/Contents/Resources/C74/docs/refpages/jit-ref/`, help in `.../C74/help/jitter/`).
- **"Gen CV Tools"** (`~/Documents/Max 9/Packages/Gen CV Tools`) is NOT computer vision: CV there is control voltage for modular synths. Irrelevant here.

## cv.jit objects relevant to f_ ideas (help text read; none run)

| Object | What the help says | Note for f_ |
|---|---|---|
| `cv.jit.label` | Finds each connected component (blob) of a binary image and marks it with a unique value. Up to 2024 components in long output; in char mode only the first 255 (mode 0, from the top left) or the largest 255 by size rank (mode 1). Outputs the blob count or the largest blob's size. | The blob labelling the `f_peaks` NumPy reference did by hand. CPU, a matrix in. |
| `cv.jit.blobs.centroids` | Takes `cv.jit.label`'s output, which MUST be char type, and outputs a single-row, 3-plane CHAR matrix, one cell per blob: plane 1 x, plane 2 y, plane 3 area. | One center of mass per blob, which suits flat-topped droplets better than a peak. **Inferred, not read:** 8-bit planes would cap coordinates and area at 255, so a 256-wide solver grid may fit and a render-size frame would not; check before relying on it. At most 255 blobs. |
| `cv.jit.centroids` | Center of mass and mass of a greyscale or binary image. | One global centroid, not per blob. |
| `cv.jit.extrema` | The help patcher only says it is used by `cv.jit.hough2lines`. | **Its own behavior is not documented in the help.** The name suggests local extrema (inferred, not verified; by Baker and Herczka 2004, modified 2006). Needs a test patch to learn what it does. |
| `cv.jit.track` | A Lucas-Kanade pyramid tracker (Bouguet) that tracks chosen points through frames; output planes x, y, status. | Tracks image feature points, not defect cores (inferred). It is a candidate for the held "track defect identity" idea only if cores behave as trackable features, which was not tested. |
| `cv.jit.features2track`, `cv.jit.kalman` | `features2track` finds corner-like points to start `track`; `kalman` smooths a noisy measurement sequence. | `kalman` could smooth a count or centroid sequence; not needed for `f_singularities`. |
| `cv.jit.lkflow`, `cv.jit.opticalflow`, `cv.jit.hsflow` | Optical flow objects (names only; help not read). | The library already has `f_vf_optical_flow`; not read for overlap. |
| others by name | `findcontours`, `floodfill`, `threshold`, `erode`, `dilate`, `moments`, `hough`, `faces`, ... | Not read. |

## Jitter particle objects (help read)

| Object | Digest | What it does and does not do |
|---|---|---|
| `jit.p.shiva` | Generate/eliminate particles | Emits and retires particles by `emit`, `life` and their variances; `init` values per plane in mode 1. |
| `jit.p.vishnu` | Apply single force to particles | One constant world force per plane plus newborn position, speed, direction. **Not a force looked up from a field at each particle's position** (the help says an attractive force is "some math" with `jit.op`). |
| `jit.p.bounds` | Limit particles to a region of space | `bounds_lo`, `bounds_hi`, a boundary mode, `squish` for bounce. |
| particle matrix | float32 or float64, 2-D, x by 2 | Plane 0 ID, plane 1 age, planes 2 to 4 x y z, planes 5 to 7 velocity, up to 30 free planes; row 2 keeps the previous value of row 1. |

## What this changed

- **`f_peaks` (item 4, parked):** its overlap check (`ideas/f_peaks_spike.md`) listed the f_ inventory, jit.fx and Vsynth and missed `cv.jit`. A CPU route to droplets as blobs exists (`cv.jit.label` then `cv.jit.blobs.centroids` on a thresholded mask read back from the GPU). It does not change the GPU result (a bare 3x3 peak test is wrong for flat-topped droplets), and it carries a dependency and the char limits above; whether it reopens the park is Matt's call.
- **`f_particles` (item 5):** nothing in `cv.jit` pushes particles by a field; the Jitter `jit.p.*` objects are in `ideas/f_particles_spike.md`.
