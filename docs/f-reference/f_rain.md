# f_rain

**Type:** Processor with memory (five outlets); a second picture is optional
**Status:** Built 2026-12-23, three outlets added or changed 2026-12-24. Benches pass (`.specify/stable/f_rain/tasks.md` T016, T027 to T030). Matt
looked at it live on 2026-12-24 (T017 to T019). Closed the same day. Panel name: Rain.

_Written 2026-12-24 from `src/f_rain/`, `package/javascript/f_rain.js` and the bench runs._

## What it does

Rain on a pane of glass in front of your picture. Drops land, grow, join when they touch and run when they get heavy, leaving trails that
break into beads. Each drop is a small lens that bends the picture behind it.

You play the weather: more or less rain, wind, a gust on a beat, a finger that wipes the glass. The picture can steer it too, so that drops gather or
let go in its bright or dark parts. The rain can also drive other modules: a dot flashes where each drop lands, one field follows the drops as
they run, and another carries the way each drop bends light.

## Inlets

| Inlet | What |
|---|---|
| 0 | The picture behind the glass, and control messages |
| 1 | A steering picture (optional), read as brightness, for Land and Slip. With nothing here the picture behind steers |

## Outlets

| Outlet | What |
|---|---|
| out0 | The picture seen through the water |
| out1 | Landings, gray: a soft dot flashes where each drop lands, three times the drop's radius, and fades in a quarter of a second |
| out2 | Motion, an f_vecfield: which way and how fast the drops run. Zero where nothing is running |
| out3 | The rain alone, black and transparent between the drops. Mix brings the picture in |
| out4 | Lens, an f_vecfield: how each drop bends what is behind it, still drops included. Zero on dry glass |

Outlet 1 can be a stamp for `f_vf_stamp`. Outlet 2 goes into `f_vf_advect` or `f_vf_fluid`. Outlet 4 goes into `f_vf_warp`, to put the same drops in
front of another picture: Gain 0.5 there bends as Lens 1 does here.

Bypass passes the picture on outlets 0 and 3, makes outlet 1 black and outlets 2 and 4 the zero field, and stops the rain where it is.

## Controls

| Control | Message | What it does |
|---|---|---|
| Rain | `rain 0-1000` | How many drops land each second. More rain sets more of them running; at 0 the pane calms and slowly dries |
| Size | `size 0.7-2.5` | How large the drops are. Larger ones also cover more of the glass |
| Grip | `grip 0.25-4` | How firmly drops hold to the glass. Low lets small ones run, high holds them until they are large |
| Wind | `wind -3-3` | Pushes the drops sideways: above 0 to the right, below 0 to the left |
| Lens | `lens 0-3` | How strongly the drops bend the picture. Does not change outlet 4 |
| Land | `land -1-1` | Where drops land: above 0 in the bright parts of the steering picture, below 0 in the dark parts |
| Slip | `slip -1-1` | Where drops let go: above 0 in the bright parts, below 0 in the dark parts |
| Dry | `dry 0-20` | How fast standing drops dry up |
| Edge | `edge 0-1` | Darkens the rim of each drop, so it shows over plain parts of the picture |
| Gain | `gain -4-4` | Strength of outlet 2. Below 0 it points back the way the drops came |
| Mix | `mix 0-100` | Outlet 3 only: how much of the picture shows between the drops. 0 is the rain alone, 100 is the same as outlet 0 |
| Clear | `clear` | Wipes all the water off the glass |
| | `gust <strength> [seconds]` | Blows sideways for a moment: strength -5 to 5, and 2.2 seconds unless you say |
| | `finger <across> <down>` | Puts a finger on the glass, or drags it there from its last place, sweeping the water aside |
| | `lift` | Takes the finger off; what it had gathered drips from there |
| | `fingersize 0.01-0.4` | The finger's radius, as a share of the frame height |
| | `drop <across> <down> [size]` | Places one drop. Size 0.1 to 3; at 1 it is about ready to run |

Places run 0 to 1 from the top left.

Defaults: Rain 250, Size 1, Grip 1, Wind 0, Lens 1, Land 0, Slip 0, Dry 1, Edge 0.5, Gain 1, Mix 0, finger size 0.09.

`timing 1` prints the script's time per frame to the Max console every 5 seconds; `timing 0` stops it.

## How it works

A script keeps every drop in a list, with its place, speed, amount of water and stretch. In each frame drops take on mist and dry a little. One whose
weight along the glass beats its grip starts to run; the grip is uneven, and weaker where the glass is already wet, so later drops tend to follow
earlier ones. Drops that touch become one and keep all their water. A running drop leaves small beads behind.

The script draws each drop as a soft bump, and all the bumps are added up. Where the sum passes a threshold there is water, so drops that come close
are joined by a neck. A thin film stays where a drop has run and dries unevenly, which breaks the trail up.

The slope of the water moves the place where the picture is read. Where a drop squeezes the picture, a smaller copy of it is read, so
drops do not sparkle when the picture moves.

A second drawing carries the motion: a short streak behind each running drop for outlet 2, and a dot at each landing for outlet 1.

## Notes and limits

- **It settles by itself.** At any rain rate the glass ends up about equally wet; Rain changes how much is going on, not how much water there is.
- **Plain parts of a picture hide the drops,** because there is little to bend. Edge is for that.
- **With no picture** outlets 0 and 3 are black; outlets 1, 2 and 4 still work.
- **Land and Slip answer a frame or more late,** because the picture is read back from the graphics card. Land shows slowly on a wet pane.
- **Outlet 1 marks the rain and placed drops only,** not the beads in a trail or water pushed aside by the finger. At the default rain about 60 dots
  show at once.
- **At most 2,000 drops.** Rain waits from 1,900 on; nothing already on the glass is taken away.
- **A change of frame shape starts over;** a change of size does not.
- **The height of the water has no outlet.** Outlet 4 is its slope, as the lens uses it.
- **Cost** at 1080p in Max: one copy adds about 6.7 ms to a frame and holds 60 frames a second, and so do two at the defaults. The script is about 1 to
  1.6 ms of that. The rest, some 5.4 ms, is an estimate by subtraction, just over the library's 5 ms target for heavy modules.

## References

No published method or code is used. The rule for when a drop starts to run was written from memory and compared afterward with:

- Stern, Tadmor, Miron, Vinod (2025). A paper on the Furmidge equation, Langmuir. https://pmc.ncbi.nlm.nih.gov/articles/PMC12080332/ (a drop slides when its
  weight along the glass beats a hold that grows with its width)

## Provenance

- **Used:** how drops hold, slip, join and leave beads, outlines from summed bumps, and bending by slope, all from model memory (2026-12-22). The paper
  https://pmc.ncbi.nlm.nih.gov/articles/PMC12080332/ was read on 2026-12-23, before the script was written; it supports the rule we had, and nothing was
  changed because of it.
- **Looked at, nothing taken:** Rain & Water Effect Experiments (Lucas Bebber, Codrops),
  https://tympanus.net/codrops/2015/11/04/rain-water-effect-experiments/ and its repository https://github.com/codrops/RainEffect; Rain drops on screen
  (eliemichel), as explained at https://greentec.github.io/rain-drops-en; Raindrops on glass (Godot4me), https://godotshaders.com/shader/raindrops-on-glass/.
  A reading agent reported on them in words. The first also keeps large drops in a list, joins them by a threshold and bends a picture by an offset. The
  best-known shader, Heartfelt (Martijn Steinrucken), did not open and was not read.
- **License and notices:** none needed; no code, numbers or text taken.
- **Ours:** the script, the codeboxes and every constant; the film that thins into trails; steering by a picture; the finger; the landings, motion and
  lens outlets.
- **How known:** recorded at the time (2026-12-22 to 24), in `.specify/stable/f_rain/spec.md` and `ideas/rain_on_glass.md`.
