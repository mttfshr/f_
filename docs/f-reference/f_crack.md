# f_crack

**Type:** Generator with memory (four outlets); a picture is optional
**Status:** Built 2026-12-23. Benches pass (`.specify/stable/f_crack/tasks.md` T024, T029). Matt played it live while it was being built
and asked for the changes that made it what it is; the finished module, with its flow and flash outlets, he has not looked at yet
(T014, T015). Panel name: Crack.

_Written 2026-12-23 from `src/f_crack/`, `package/javascript/f_crack.js` and the bench runs._

## What it does

A thin film dries, shrinks and cracks. Cracks run, join and widen, and close again where the film is wetted. The lines can be
used as a picture, but the module is mainly for driving other modules with them: one field pushes away from the cracks, another
runs along them like water in channels, and a flash marks each place where a crack has just opened.

With nothing patched the film cracks once, settles and holds. Hit it, wet it, turn a control or patch a picture to set it going again.
A picture heals the film where it is bright and lets it break where it is dark, so a moving picture keeps the network changing.

## Inlets

| Inlet | What |
|---|---|
| 0 | Control messages. A texture patched here is ignored |
| 1 | The picture (optional), read as brightness |

## Outlets

| Outlet | What |
|---|---|
| out0 | The cracks, white over black, with soft edges and varying width |
| out1 | Pull, an f_vecfield over the whole frame: how far the film has been drawn away. Points away from the cracks and flips across each one |
| out2 | Flow, an f_vecfield near the cracks: runs along them, the way each one ran when it opened. It stays on in a settled film |
| out3 | Flash, gray: white around a crack that has just opened, then fading. Black in a settled film |

Outlets 1 and 2 go into any vecfield inlet, such as `f_vf_advect`, `f_vf_warp` or `f_particles`. Outlet 3 goes wherever a picture
sets something off, such as the force inlet of `f_wave_field`.

Bypass makes outlets 0 and 3 black and 1 and 2 the zero field, and stops the film where it is.

## Controls

| Control | Message | What it does |
|---|---|---|
| Shrink | `shrink 0-0.2` | How far the film pulls in as it dries. More opens more cracks, and wider ones |
| Bond | `bond 0.01-0.2` | How firmly the film holds to the surface. More makes more, smaller plates |
| Dry | `dry 0-1` | How quickly wet film dries and cracks again: about 15 seconds at 0, 1.5 at .5, 1 at 1 |
| Run | `run 0.3-1` | How easily a crack goes on from its end. Low runs far, 1 leaves scattered dashes |
| Level | `level 0-1` | The brightness where the picture changes from breaking the film to healing it |
| Spacing | `spacing 16-60` | Size of the film's grain. Small is finer and slower. A change starts over |
| Width | `width 0.1-3` | How wide the cracks are drawn |
| Gain | `gain -4-4` | Strength of both fields. Below 0, outlet 1 points toward the cracks and outlet 2 runs backward |
| Reach | `reach 2-60` | How far from a crack the flow and the flash are felt, where 720 would be the frame's height |
| Fade | `fade 0.05-5` | How long the flash lasts, in seconds |
| Heal | `heal 0/1` | On: cracks close where the picture is brighter than Level |
| Steer | `steer 0/1` | On: dark parts of the picture are weaker, so cracks follow them |
| Hit | `hit [across] [down]` | Breaks the film around a point, 0 to 1 from the top left. With no numbers it picks a place, as the button does |
| Wet | `wet` | Closes every crack; the film dries and cracks again from there |
| Restart | `restart` | Starts over with a new film |

Defaults: Shrink .1, Bond .1, Dry .5, Run .5, Level .5, Spacing 40, Width .3, Gain 1, Reach 20, Fade .5, Heal on, Steer off.

`timing 1` prints the script's time per frame to the Max console every 5 seconds; `timing 0` stops it.

## How it works

A script holds the film as a loose net of points. Each point is tied to the surface below it and to its neighbors. Drying shortens
the ties between neighbors, and one stretched past its strength breaks. Strengths are random, and a tie beside a break is weaker,
which is what makes a crack run on instead of leaving scattered dashes. Wetting mends the ties, each with a new strength, so a
crack does not always come back in the same place.

The broken ties are joined into smooth lines, as wide as the gap they stand in, and drawn on the graphics card. The script also notes
when each one broke and which way the crack was running. Outlets 2 and 3 are drawn from that.

The flow leaves what was cracked already and goes into new film. Where a crack meets an older one, the flow carries on along the
older one.

For the picture, the average brightness of each cell in a 64 by 64 grid is measured on the graphics card and read back.

## Notes and limits

- **Hits work best on a film that has just been wetted.** Half a second after Wet, a hit sends cracks out like a star. On a film
  that is already cracked it only shatters the spot, because new cracks stop at the nearest old one.
- **A still picture settles.** The network then holds until the picture changes.
- **A very bright picture heals everything** and the outlets go quiet; a dark one cracks and then holds. Level is the way out.
- **The flow turns around in places.** It runs straight on through about 75 to 84 percent of the joints along a crack; at the rest it starts,
  ends or turns back.
- **The pull is gentler in the middle of a plate** than beside a crack. A few cracks shut again by themselves, and there it does not flip.
- **The top half of Dry does little.** Most of its range is below the middle.
- **At most 6,000 line pieces are drawn.** Past that the thinnest cracks are left out and the panel says so. Raise Spacing.
- **A change of frame shape starts over;** a change of size does not.
- **The film answers a picture a frame or more late,** because the brightness is read back.
- **Cost:** the script took .8 to 2 ms per frame at the defaults, over five minutes in Max. Spacing 16 with Shrink and Bond at the
  top is several times that. The shaders take at most about 2.4 ms at 1080p, an upper bound; drawing the lines and the film on
  the graphics card is not in that and has not been measured.

## References

A net of springs that breaks past a limit is a standard way to model cracks in a drying layer. It was written here from memory and
compared with these papers afterward; nothing was taken from them, and no code.

- Leung, Neda (2000). "Pattern formation and selection in quasi-static fracture." Phys. Rev. Lett. 85, 662.
  https://arxiv.org/abs/cond-mat/0006061 (the same family of model: blocks joined by springs on a surface that holds them)
- Tarasevich, Eserkepov, Burmistrov (2026). "Algorithms for generating planar networks simulating hierarchical patterns of cracks
  formed during film drying." Phys. Rev. E 114, 014314. https://arxiv.org/abs/2603.24171 (ways to draw such networks without
  forces; notes that spring nets take on the shape of their grid)

## Provenance

- **Used:** breaking a net of springs, joining scattered points into triangles, and finding the nearest line by drawing sloped
  shapes with a depth test, all from model memory (2026-12-22). The irregular net was our own idea, noted on 2026-12-21 before either
  paper was found. Search summaries of both papers were seen on 2026-12-22, the day the film was first written; the one for Tarasevich and
  others (https://arxiv.org/pdf/2603.24171) agreed that the pattern depends on the net's shape. The papers themselves were read on
  2026-12-23, after the film was written (the second without its appendix), and nothing was changed because of them.
- **License and notices:** none needed; no code or constants taken.
- **Ours:** the weaker tie beside a break (Run), healing by a picture, the wetting and the hit, how the lines are smoothed and
  drawn, the pull, flow and flash outlets, every constant, the script and the codeboxes.
- **How known:** recorded at the time (2026-12-22 and 23), in `.specify/stable/f_crack/spec.md` and `ideas/cracks_craquelure.md`.
