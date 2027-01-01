# Stage plan: f_blur (T002)

2026-12-31 (Claude, offline). From the T001 mirror (`tests/modules/blur/blur_mirror.py`). **Nothing here has run in
Max.** Read first: `docs/max-reference/intraframe_multipass_architecture.md` (a forward chain of pix has no frame delay),
`build/spec.md` (`render_dim`), `src/f_jam/definition.py` (a script drives its pix).

## Stages

Ten pix: `down1` to `down7`, `blur_h`, `blur_v`, `out` (primary). All `@adapt 0 @type float32`. With `L` halvings
only `L + 3` of them render.

```
source -> gate0 --(L = 0)--------------------------------------> blur_h -> blur_v -> out (inlet 0)
             \--> down1 -> gate1 --(L = 1)--------------------> blur_h
                             \--> down2 -> gate2 ... down7 ---> blur_h
source ----------------------------------------------------------------------------> out (inlet 1, for bypass)
```

A gate is `gate 2` holding an int from the script, so a stage past `L` gets no texture and costs nothing. A size chosen
inside the codebox would not do this: a pix renders its whole output. The source reaches `out` inlet 1 before it enters
the chain (`t l l`, right first).

## Sizes

`W x H` is the render size (`r dim`), `L` as in `tasks.md` T001, capped at 7.

| Stage | Size on each axis, `n` = W or H |
|---|---|
| `down l`, `l <= L` | `ceil(n / 2^l) + 15 * 2^(L - l)` |
| `down l`, `l > L` | not resized (it does not render) |
| `blur_h`, `blur_v` | the size of `down L`; `n` if `L = 0` |
| `out` | `n` |

Seven stages reach 2560 rows (2160 needs all seven). Above that the script holds sigma at 512 pixels, so Width stops
growing.

## Who sets what: `f_blur.js`

A `v8` script in `package/javascript/`, run only when a message arrives, not per frame. In: `r dim` (plus
`loadbang -> s trig_res`) and Width. It computes `sigma = Width * H` (at most 512), `L`, the small sigma and the sizes
(the mirror's `plan`), then sends gates, then `dim`, then Params. `dim` goes only to stages whose size changed, so
moving Width inside one level sends Params alone. Gain, Charge and bypass go straight to `out`. Width is a
`pix_wire: False` param, as `f_jam`'s controls are.

The builder's `render_dim` follows the render size only, so these boxes are `raw_boxes`, written in the definition.

## Codeboxes (T003)

Sizes come in as Params because `dim` reads 1 in a live pix. Every read mirrors at the edge of the texture
read, by hand (the native mirror wraps on y).

| Codebox | Params | Reads per pixel |
|---|---|---|
| `down` (one file, seven pix) | input size, output size | 16 point reads, source texels `2j - 1` to `2j + 2` (T003) |
| `blur` (one file, axis baked in) | texture size, sigma | 25 point reads (T003) |
| `out` | texture size, render size, level, gain, charge, bypass_gate | 4 bilinear (B-spline), 1 at level 0; plus the source for bypass |

For `down1` the input size is `W x H`, whatever the source's own size. Folds are on texel indices. `sample()` reads
like `nearest()` when shrinking, so `down` and `blur` use `nearest()` and blend in the shader (built in T003; only
`out` reads with `sample()`).

## Cost (T004) and what is still open

Under 2 ms at 1080p at every Width tried, 0.5 to 1.6 ms (`tasks.md`, T004); the dearest is no halving. Still open:

- A single slow frame when a level change resizes the textures. Only the average over a one-pixel resize was measured.
- The first frame after a resize has not been checked for garbage (a T006 case: change Width across a level and read).

## For T005, not checked

How the Width dial and the `width` message reach a script through the builder (`f_jam` is the precedent). The Params
for the render size are not named `width` or `height`, since `width` is the control's name.
