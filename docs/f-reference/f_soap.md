# f_soap

**Type:** Generator (optional vecfield, picture and mask inlets; color, thickness and flow vecfield out). **Temporal: has memory.**
**Status:** Built and benched; looked at live and the defaults kept (Matt, 2026-12-25; `.specify/stable/f_soap/tasks.md`, T018 to T020).

_Written 2026-12-25 (Claude) from `src/f_soap/`, `package/javascript/f_soap.js`, `.specify/stable/f_soap/` and `tests/modules/soap/`.
Inlets and outlets count from 0._

---

## What it does

A film of soapy water stands in a frame. Thick parts sink, thin parts rise, and the color comes from how thick the film is. It
drains and is fed from the top, so it keeps moving with nothing patched in.

Play it: pop a hole in it, push it with a finger or a controller, tilt the frame, blow on it with a vecfield, thin it with a
picture, or wall it into a shape with a mask.

Use it as a picture that is never still, as a thickness map for a color map of your own (outlet 1), or as a flow to carry another
picture (outlet 2 into `f_vf_advect`).

Overlap: `f_vf_fluid` has the same kind of flow, but no weight, draining or holes, and it comes to rest when left alone. `f_rt` is
heavy fluid falling through light, once per drop or poured; its flow wraps at the edges, and this one has walls.

## Inlets and outlets

| Port | What it is |
|---|---|
| inlet 0 | control messages |
| inlet 1 | vecfield (optional): pushes the film, as hard as Push in says |
| inlet 2 | picture (optional): its bright parts thin the film, as firmly as Hold says |
| inlet 3 | mask (optional): white holds film, black is a wall it cannot leave, gray slows it. See Notes |
| outlet 0 | the film in color |
| outlet 1 | its thickness, gray: 0 to 2 microns is black to white |
| outlet 2 | its flow as an `f_vecfield`, in frame widths and heights a second times Flow out. Past full length an arrow is shortened and keeps its direction |

All outlets are the render size.

## Parameters

| Name | Type | Range | Default | Description |
|---|---|---|---|---|
| `light` | menu | White, Lamp (0, 1) | Lamp | White gives soap colors. Lamp is one yellow lamp: black and amber |
| `weight` | float | 0–2 | 1 | How strongly thick film sinks and thin film rises. At 0 the film calms down |
| `tilt` | float | -180–180 | 0 | Turns the frame, in degrees: down moves, and film comes in from the edges now on top |
| `drain` | float | 0–1 | 0.5 | How fast the film gets thinner by itself. With Feed at 0 it goes black |
| `feed` | float | 0–1 | 0.5 | How much new liquid runs in from the edges: thick from the top, thin from the bottom |
| `heal` | float | 0.5–10 | 3 | Seconds a popped hole takes to close |
| `hold` | float | 0–4 | 1.5 | How firmly the picture on inlet 2 shapes the film. Nothing without a picture |
| `force` (label Push in) | float | 0–5 | 1 | How hard the vecfield on inlet 1 pushes. Nothing without one |
| `flow` (label Flow out) | float | -4–4 | 1 | Strength of outlet 2. Below 0 it points backward. The film itself does not change |
| `pop x y` | message | 0–1 each | — | Opens a hole there. Four at most; a fifth replaces the oldest |
| `push x y dx dy` | message | 0–1, -1–1 | — | A soft round push at x y. dx dy is how far the hand moved, 1 being the whole frame |
| `pushsize` | message | 0.005–0.5 | 0.03 | Radius of a push, as a share of the long side |
| `restart` | button / message | — | — | A fresh film, thin at the top and thick at the bottom |
| `bypass` | toggle | 0/1 | 0 | Outlets 0 and 1 black, outlet 2 neutral. The film keeps moving underneath |

Places run 0 to 1 from the top left. The script takes `tilt`, `heal`, `pop`, `push`, `pushsize` and `restart` and sends numbers to
the stages; it draws nothing. Set by the module, never by hand: `src_picture`, `src_mask`, `bypass_gate`, and everything the script
sends.

## Signal flow

```
script -> numbers for the frame
table (thickness to color)      wall (the mask, at the film's grid)
vhold -> carry -> fx -> fy -> spec -> iy -> ix        the flow, 256 cells on the long side
ohold -> hole                                         distance to the edge of each of four holes, 512
fhold -> film                                         the thickness, 512
look (render size) -> outlets
```

Each `hold` copies what its loop made on the last frame. The grid follows the frame's shape, so cells are square and holes round.

| Stage | Job |
|---|---|
| `carry` | The flow carries itself; weight, the vecfield and pushes are added; the mask slows it |
| `fx` `fy`, `iy` `ix` | Sine and cosine transforms, one axis each, which give the frame its walls. The 128 longest waves are kept |
| `spec` | Keeps the flow from piling liquid up, then damps it |
| `hole` | Opens and closes the holes |
| `film` | Carries the thickness; drains, feeds, thins by the picture, piles up a rim around an opening hole |
| `look` | Color through the table, read with a smooth curve; the mask's edge at the render size |

## Algorithm

- **Weight:** acceleration `0.5 weight (h − 0.3) / max(h, 0.3)` along gravity, `h` in microns, lengths in long sides.
- **Flow:** drag 1 a second and viscosity 0.0005, as exact exponentials.
- **Draining:** `dh/dt = −0.25 drain h^(5/2)`, so thick film drains much faster than thin.
- **Color:** light from the front and the back of the film (index 1.33) adds up or cancels, summed over 390 to 720 nm and weighted by
  the eye's response. The lamp is a single wavelength, 589 nm.
- **Holes** open for half a second, slower in thick film, then close at a speed set by Heal.
- **Picture:** pulls the thickness toward 0.65 microns where it is black and 0.05 where it is white, at `hold` a second.
- **Mask:** gray `m` drags the flow by `4 (1 − m) / m` a second. Only below a quarter gray does it count as wall and feed film.
- **Time** is measured in seconds, a frame counting as at most 1/30 s. At under 30 frames a second it runs slow.

## Notes

- **Very thin film is nearly black,** as in life. With Feed at 0 and Drain up, the film ends there. Feed or Restart brings it back.
- **A picture reads as contours.** Faces are hard to recognize.
- **Mask:** the film stays in the shape and new film runs in from the shape's own edges. Gray slows it by time: .8 leaves 69% of the
  speed, .4 leaves 21%, .1 leaves 5% (Claude, in Max, 2026-12-25). Gray also dims all three outlets, so a soft mask fades out as it slows.
- **A moving mask leaves streaks** behind it. Known, and left for later (Matt, 2026-12-24).
- **Tilt shows slowly,** since the film has to run there.
- **A resize to a new shape** starts a fresh film; a new size of the same shape does not.
- **Cost at 1080p** (Claude, in Max, M3 Max, 2026-12-24): 1.9 ms a copy, 2.8 at most in a square frame with four holes
  (`tests/logs/20261224-222955-bench.log`). The mask stage added since costs about .4 more, mask or not; the slowest reading with
  it was 3.9 ms (`tests/logs/20261224-233339-bench.log`).
- **Not tested:** the finished module for five minutes in a bench. Bounded for five minutes on the offline script only.

## Verification

- `tests/modules/soap/test_soap.py`: NumPy mirror, the script, and the codeboxes' own text; 32 tests.
- `tests/modules/soap/bench_soap.py`: each stage and whole frames on the GPU against the mirror, cost.
- `tests/modules/soap/bench_soap_module.py`: the built patcher: load, pops, pushes, Tilt, inlets, masks, two copies, cost.
- `tests/contracts/bench_modules.py`: outlets and bypass.

## Source files

`src/f_soap/definition.py`, `src/f_soap/codebox_*.gen` (the transforms from `gen_dst.py`), `package/javascript/f_soap.js`,
`package/patchers/f_soap.maxpat`, `.specify/stable/f_soap/{spec,plan,tasks}.md`, `ideas/thin_film.md`, `ideas/soap_film_spike.py`.
Demo: `package/examples/f_demo_soap.maxpat`.

## Provenance

- **Used:**
  - Chris Wyman, Peter-Pike Sloan and Peter Shirley, "Simple Analytic Approximations to the CIE XYZ Color Matching Functions"
    (JCGT 2(2), 2013), https://jcgt.org/published/0002/02/01/: equation 2 and its fitted numbers, for the White light. Not its code.
  - "Thin-film interference" (Wikipedia, CC BY-SA 4.0), https://en.wikipedia.org/wiki/Thin-film_interference: the formula.
  - Monier, Gutierrez, Claudet, Celestini, Brouzet and Raufaste, "Soap Film Drainage Using a Centrifugal Thin Film Balance"
    (CC BY 4.0), https://arxiv.org/html/2511.08194v2: thinning as thickness to the 5/2, and the pull on a patch by its thickness contrast.
  - Monier, Gauci, Claudet, Celestini, Brouzet and Raufaste, "Self-similar and Universal Dynamics in Drainage of Mobile Soap
    Films", https://ar5iv.labs.arxiv.org/html/2401.03931: thin film forms at the frame and rises; the range of thickness.
  - Petit, Le Merrer and Biance, "Holes and cracks in rigid foam films", https://ar5iv.arxiv.org/html/1503.06197: how the speed of
    an opening hole depends on thickness (Taylor and Culick).
  - Jos Stam's flow solver, through `f_vf_fluid`: the order of the steps.
- **License and notices:** none needed. The Wyman paper is CC BY-ND 3.0; a formula from it is used, not its text, figures or code
  (checked 2026-12-25, a reading and not legal advice; `.specify/stable/f_soap/tasks.md`, T022).
- **From model memory, not checked:** index 1.33, the XYZ to sRGB matrix, the sine and cosine transforms (checked against SciPy),
  Catmull-Rom reading, growing a hole by a ring of reads.
- **Ours:** the codeboxes and script, the walls, the feed, the holes' clocks, the mask as a wall, the constants.
- **How known:** recorded at the time (`ideas/soap_film_spike.py`, header). The papers and pages were read by a subagent, except
  Wyman's, reread for its license and equation 2.

## Sources

- As listed under Provenance.
