# f_branch

**Type:** Generator with memory (four outlets); a picture is optional
**Status:** Built 2026-12-23. Benches pass (`.specify/stable/f_branch/tasks.md` T014, T018). Matt looked at it live the same day and kept the
defaults (T015 to T017). Closed 2026-12-23. Panel name: Branch.

_Written 2026-12-23 from `src/f_branch/`, `package/javascript/f_branch.js` and the bench runs._

## What it does

A tree grows from a root into the bright parts of a picture. When the light leaves, the branches it held pull back along their own path.
The tree is an object you can handle: drag it by the root, cut it, plant it somewhere else. It can be used as a picture, and it can drive
other modules: a field runs along the branches from the root outward, a dot sits on every tip, and a flash marks what has just grown.

With nothing patched it reaches for two slow lights of its own. Patch a picture and it follows that instead; there is no switch to set.
A few bright shapes on a dark ground work best. A mostly bright picture fills with even twigs, and Level thins it.

## Inlets

| Inlet | What |
|---|---|
| 0 | Control messages. A texture patched here is ignored |
| 1 | The picture (optional), read as brightness |

## Outlets

| Outlet | What |
|---|---|
| out0 | The branches, white and gray over black, with soft edges: thicker toward the root, brighter where new |
| out1 | Tips, gray: a soft dot at the end of every branch, brighter when it is new |
| out2 | Flow, an f_vecfield near the branches: runs along them, from the root outward |
| out3 | Flash, gray: white around a branch that has just grown, then fading. Black when nothing is growing |

Outlet 2 goes into any vecfield inlet, such as `f_vf_advect`, `f_vf_warp` or `f_particles`. Outlets 1 and 3 go wherever a picture sets
something off, such as the force inlet of `f_wave_field`.

Bypass makes outlets 0, 1 and 3 black and 2 the zero field, and stops the tree where it is.

## Controls

| Control | Message | What it does |
|---|---|---|
| Speed | `speed 0-3` | How fast branches grow, in frame heights a second. 0 holds the tree still |
| Linger | `linger 0-5` | How long a branch stays after its light has gone, in seconds. High holds two lights that take turns |
| Level | `level 0-0.9` | The brightness where the picture starts to attract branches. High leaves only the brightest parts |
| Density | `density 0.05-1` | How closely the branches fill the light. More is finer, and slower |
| Width | `width 0.3-5` | How thick the branches are drawn |
| Reach | `reach 2-60` | How far from a branch the flow and the flash are felt, where 720 would be the frame's height |
| Gain | `gain -4-4` | Strength of the flow. Below 0 it runs toward the root |
| Fade | `fade 0.05-5` | How long the flash lasts, in seconds |
| Cut | `cut [across] [down]` | Cuts the nearest branch: all beyond it falls, and the stump grows again. With no numbers it picks a place on the trunk, as the button does |
| Restart | `restart` | Starts over from the root, with new points to grow toward |
| | `root <across> <down>` | Drags the tree by its root; the rest follows like a rope |
| | `replant <across> <down>` | Drops the tree and starts another there |

Places run 0 to 1 from the top left. The root starts at .5 .99, the middle of the bottom edge.

Defaults: Speed 1, Linger .15, Level .3, Density .5, Width 1, Reach 20, Gain 1, Fade .5.

`timing 1` prints the script's time per frame to the Max console every 5 seconds; `timing 0` stops it.

## How it works

Points are scattered over the frame, and one counts while the picture is bright where it lies. Each such point pulls on the nearest place on the
tree. A place that is pulled grows a short new piece in the average direction of its points, and a point is used up when a branch comes
close. That is enough to give a tree that forks. A tip that no longer holds or follows a lit point is taken off after Linger, then the
piece behind it, and so on, which is the pulling back.

When the root is dragged, every piece keeps its length and is pulled along by the one before it. A cut takes a branch and all it carries out of the
tree; it falls, turns a little and fades over about a second.

A script does this and writes every piece as triangles that carry its two ends, thickness and age. The shaders work out the distance to the
nearest piece from those, which gives the soft lines, the flow and the flash.

For the picture, the average brightness of each cell in a grid 90 cells high, and as wide as the frame's shape asks, is measured on the graphics
card and read back.

## Notes and limits

- **One root, and usually one trunk** that forks on the way. For two trees use two copies, each with its own `root`; with the same picture they reach for
  the same light and overlap.
- **Speed and Linger show only when light moves.** Under a still picture the tree settles, and outlet 3 goes black.
- **With no light at all** the tree withdraws to its root, one dot, and waits.
- **At most 4,000 pieces.** Past that growth waits, pulling back goes on, and the panel says so. Lower Density or raise Level.
- **A busy picture can reach that limit** before it is filled: on one handheld clip, 66 percent of the bright points were reached at Density .5.
- **Cutting or replanting faster than it grows** keeps the tree small.
- **A change of frame shape starts over;** a change of size does not.
- **The tree answers a picture a frame or more late,** because the brightness is read back.
- **The flow changes direction at once where two branches meet,** and at a joint the older piece has the outside of the bend.
- **Cost** at 1080p in Max: the script takes 1 to 1.5 ms per frame at the defaults and 5 to 5.7 at the 4,000 limit. Two copies hold 60 frames a
  second at the defaults. At the limit one copy holds 60, with little left for other modules, and two run at 43. The shaders take at most
  about 2.4 ms at 1080p, an upper bound; drawing the branches and tips on the graphics card is not in that and has not been measured by itself.

## References

- Runions, Lane, Prusinkiewicz (2007). "Modeling Trees with a Space Colonization Algorithm." Eurographics Workshop on Natural Phenomena,
  pp. 63-70. https://algorithmicbotany.org/papers/colonization.egwnp2007.pdf (the way it grows: points pull their nearest node and are used up
  when it gets close. Written here from memory and checked against the paper afterward; no code was read)

## Provenance

- **Used:** space colonization growth, from model memory (2026-12-22). The paper
  (https://algorithmicbotany.org/papers/colonization.egwnp2007.pdf) was read on 2026-12-23, sections 1 to 4, after the growth was written; its
  three core rules are the same, and nothing was changed because of it. Our width, a constant plus the square root of the tips carried, is
  close to the paper's pipe model with exponent 2. Finding the nearest line by drawing sloped shapes with a depth test, from model memory,
  shared with `f_crack`.
- **License and notices:** none needed; a published method, no code or constants taken. The paper itself is copyright The Eurographics
  Association 2007.
- **Ours:** points that come and go with a picture, pulling back, dragging as a rope, cutting and falling, how the lines are drawn, the tips, flow
  and flash outlets, every constant, the script and the codeboxes. Shedding branches in the dark is not claimed as new: the paper names
  earlier work on it (Takenaka 1994; Mech and Prusinkiewicz 1996), which was not read.
- **How known:** recorded at the time (2026-12-22 and 23), in `.specify/stable/f_branch/spec.md` and `ideas/dendrites_fractal_growth.md`.
