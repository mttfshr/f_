# Drawing a script's mesh into a texture

_Created 2026-12-23 (Claude). For modules where a `v8` script keeps a list (points, segments, drops) and draws it: `jit.gl.mesh` into a `jit.gl.node` with `@capture 1`, then a codebox turns the capture into a picture. Checked at 1280 x 720 in Matt's runs of 2026-12-22 and 2026-12-23, each picture compared with an exact answer: `.specify/stable/f_meander/spike/zigzag_result.txt`, `.specify/max_probes/draw_result_1.txt`. Script speed is a separate matter: `v8_script_speed.md`._

## Setup that worked

- Capture: `jit.gl.node vsynth @name X @capture 1 @type float32 @adapt 0 @dim 1280 720 @erase_color 0 0 0 0`.
- Mesh: `jit.gl.mesh X @draw_mode triangles @usebvh 0 @auto_normals 0 @auto_colors 0 @lighting_enable 0 @cull_face 0 @transform_reset 2`. Positions run -1 to 1, y up.
- Inlets of the mesh: 0 positions (3 planes), 1 texture places (2), 3 colors (4). Send positions last. Color matrices are R, G, B, A; a readback is A, R, G, B.
- **Colors that differ between the corners of a triangle need `@smooth_shading 1`.** Without it each triangle takes the color of its last corner. Lines fading to 0 at the edge, with the dark corner last, draw nothing at all, with no error. Seen in Max 2026-12-23 (Claude, `.specify/max_probes/bisect_result_2.txt`): blank flat, drawn smooth, and drawn flat with the lit corner last. Faint light (.01) and moving data draw fine. One color per triangle needs nothing.
- Change matrix sizes in steps (500 items) and collapse unused triangles to one point.

## What holds

| Question | Answer |
|---|---|
| Do colors arrive exactly? | Yes, bit-exact float32, with blending off. Read them with `nearest`. |
| How much fits in one capture? | Both ends of a line, its width and its brightness: `(whole number + fraction) / 256` in one channel holds a width or brightness beside a coordinate. Codebox: `.specify/max_probes/codebox_show.gen`. |
| Does adding work? | Yes: `@blend_enable 1 @blend_mode 1 1 @depth_enable 0`. Sums above 1 are kept. |
| Which way is nearer? | Larger z (0.5 passes, -0.5 fails). |
| Which line wins where two overlap? | Set z to the distance inside the line's own outline, on one scale for all lines: 1 wrong pixel at 4,000 segments. Without the depth test about half of the line pixels are wrong (offline). |
| Inside of a closed line? | One triangle per link from the frame center, added into R or G by direction; `mod(r + g, 2)`. No wrong pixels away from the line at 3,000 points. The edge is hard. |
| Upside down? | No, upright in every check. |
| Antialias? | `antialias 0` changed nothing in the mask check. Other values were not tried. |

## Textured patches

- Color times texture (`@texture name`, a float32 `jit.gl.texture` filled from a matrix) adds up with an error of .04 on a highest sum of 3.2. The same drawing offline gives .001; the rest is probably the graphics card's texture reading (inferred).
- **A four-cornered patch cannot carry a pear or any shape that widens:** flat triangles bend the texture. Split along the middle, the largest error offline is .20 with 4 slices, .11 with 8, .05 with 16. Max gave .12 with 8.

## Not tested


GPU cost of any of this, 1080p, other computers, and any of it inside a built module.

## Sources

- Our own probes: `.specify/max_probes/`, `.specify/stable/f_meander/spike/`.
- Attribute names: Max's reference pages for `jit.gl.mesh` and `jit.gl.node`. Additive settings: `src/f_caustic/scatter_scene.py`.
- Counting triangles from one point for an inside test: from model memory, checked against an exact test.
