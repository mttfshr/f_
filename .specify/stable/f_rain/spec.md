# Spec: f_rain (drops on glass in front of a picture)

_Created: 2026-12-22 (Claude, on Matt's "it looks really great -- write that spec"). **Status: built, benched, looked at live by Matt and closed 2026-12-24. D1 to D10 decided by Matt.**_
_Idea note: `ideas/rain_on_glass.md` (tests and numbers)._

Drops land on a pane, grow, join when they touch, and run when they get heavy, leaving trails that break into beads. Each one is
a small lens on the picture behind. You play the rain, the wind and a finger on the glass, and the picture can steer the drops.

## Seen so far (offline; `scratch/experiments/look/rain_glass.mp4`, local)

- **Matt, 2026-12-22, on the clip: "it looks really great".**
- **It settles and stays there:** 700 to 1,065 drops at any rain rate over five minutes, with 17 to 18% of the glass covered.
- **Rain rate changes the activity, not the amount of water on the glass:** about 2, 7 and 16 drops run at once at 60, 250 and 600 landing a second.
- **Trails and joined outlines are what make it water.** The older version, with round drops and no trails, still looks like glass beads (Claude, from stills).
- **Playable moves:** gusts (seen at once, the strongest), rain up and down, and a picture that sets grip. A picture that sets where drops land just passes, and shows slowly on a wet pane.
- **The finger is the weak one:** seen within 0.5 s, but it changes 33% of the picture within 3 s, against a limit of 40%. The wiped path is narrow.
- **Weak spots in the stills (Claude):** drops nearly vanish over plain areas, some trails show faint cross-ridges, and fast drops can look like shards.
- **Not tested:** the script's speed in Max, drawing and GPU cost, the late readback of the picture, hands on it live.

## Overlap check

- `f_jam`: discs with contact, kept as a list and drawn into a float texture. They never merge, leave trails or bend a picture. Its drawing route is the starting point.
- `f_vf_ch`: droplets that join inside a field, with no gravity or list. `f_particles`: a crowd with no merging. `f_lens`: no drops.
- `f_vf_fieldmap` into `f_vf_warp`: the same bending of a picture by a height. Outlet 4 lets you patch the bend into `f_vf_warp` directly (D9).
- jit.fx and Vsynth: no drops that land, join and run found in our notes (text search, not run).

## User stories

### 1. Rain that lives by itself (P1)
**Why**: this is the effect, before anyone touches it.
**Verify**: test: `ideas/rain_glass_spike.py numbers` limits on the module's own script (drops bounded, cover steady within 20%, water accounted for); manual: Matt watches it over live video
- **Given** a picture and defaults, **then** drops land, join, run and leave trails without end, neither flooding nor drying out.
- **Given** a running drop, **then** its trail stays joined behind it and breaks into beads within about two seconds.
- **Given** two drops that touch, **then** they join by a neck and become one.

### 2. Play the weather (P1)
**Verify**: test: the script's gesture limits (10% change within 0.5 s, 40% within 3 s); manual: Matt rides Rain and Wind
- **Given** Rain rises, **then** more drops run. **Given** it goes to 0, **then** the pane calms and slowly dries.
- **Given** a gust, **then** drops across the whole pane let go and streak sideways, and settle when it passes.

### 3. Let the picture steer it (P1)
**Verify**: test: cover in the bright third against the dark third, at least 2 to 1; manual: Matt patches live video
- **Given** Land is turned toward dark or bright, **then** drops gather there.
- **Given** Grip follows the picture, **then** drops let go in the bright parts, and the movement of the picture sets them running.

### 4. Wipe the glass (P2)
**Verify**: test: the wipe reaches 28% within 3 s with the wider finger (D4; first written as 40%, see T018), and a wiped strip refills within 20 s; manual: Matt draws on it
- **Given** a finger position, **then** the drops under it are swept aside, bead along the edges and drip from where it lifts.

### 5. Feed other modules (P2)
**Verify**: test: outlet 4 through `f_vf_warp`'s sum bends as Lens does, and a placed drop's dot is where it landed; manual: Matt patches outlets 1, 2 and 4 on
- **Given** outlets 1, 2 and 4, **then** they carry the landings, the drops' motion and their bend.

## Requirements

- **FR-001** Inlet 0: picture behind the glass, and control messages. Inlet 1: steering picture (optional); when unconnected, the picture behind is used.
- **FR-002** Outlets at the render size: 0 the picture seen through the water; 1 a dot where each drop lands (D10); 2 an `f_vecfield` of how the drops move (D8); 3 the drops alone, with Mix percent of the picture between them (D9); 4 an `f_vecfield` of how each drop bends (D9).
- **FR-003** Drops keep their place, size, speed and stretch from frame to frame. Joining adds their water; nothing is lost except what dries or runs off.
- **FR-004** Drops sag, stretch while running, and share one outline when close. They are not perfect circles.
- **FR-005** The glass between drops stays sharp: no blur or fog.
- **FR-006** Small drops do not sparkle as the picture moves behind them.
- **FR-007** Controls (first proposal): Rain, Size, Grip, Dry, Wind, Lens (strength of the bending), Edge (faint shading, down to none), Land and Slip (how much the steering picture sets landing and grip, each toward dark or bright), Clear (button).
- **FR-008** Messages: `gust` with a strength and optional length; `finger x y` and `lift`; `drop x y size` to place one.
- **FR-009** Speeds are in seconds and do not change with the frame rate. Drops are the same size across and down at any frame shape.
- **FR-010** At most 2,000 drops. At the limit, new rain waits; nothing already there disappears.
- **FR-011** Bypass passes the picture through and stops the script. Outlet 3 is then the picture too, outlet 1 black, outlets 2 and 4 the zero field. Two instances do not affect each other.
- **NF-001** The list step takes at most 3 ms per frame in Max's script engine. Measured in Max, moving and drawing together: at most 1.6 ms a frame with two copies at 1080p (T020).
- **NF-002** GPU cost at most 5 ms at 1080p (constitution, Constraint 7, heavy). About 5.4 by subtraction, not measured by itself (T029); one copy holds 60. Accepted by Matt, 2026-12-24, and logged in `P-cost-over`.

## Edge cases

- **Plain areas of a picture:** there is little to bend, so drops nearly vanish. True of real glass; the shaded edge (D5) answers it.
- **Steering picture read late:** landing and grip change slowly enough that a frame or two should not show (inferred).
- **A long gust at high rain:** much of the water runs off, then the pane refills.
- **Rendering stopped, then started:** carries on from the same drops.
- **No picture:** black out of outlet 0; outlets 1, 2 and 4 still work.

## Out of scope for v1

Fog and breath on the glass, splashes, blurred backgrounds, colored water, lightning or other scenery, sound, tilting in 3D.

## Decided

Matt, 2026-12-22, on Claude's proposals: "Agree with all seven".

- **D1** The name is `f_rain`, panel name Rain.
- **D2** First look: steady rain (250 a second), no wind, the picture not steering yet.
- **D3** The second outlet is the water's height.
- **D4** The finger stays, wider, its size set by a message. Tested offline first.
- **D5** Drops over plain areas get a faint shaded edge, with a dial that goes to none.
- **D6** One steering picture, with a dial for landing and a dial for grip.
- **D7** The codebox-first rule's fourth exception is widened from lines to drops: a script keeps the list, a mesh draws it, everything after that stays in codeboxes. Recorded in `.specify/constitution.md`.

- **D8** (Matt, 2026-12-23: "we need a vecfield out I think", then "Add motion field") Outlet 2 carries the motion of the drops, not the slope of the water, with a Gain number box. The slope is outlet 4 (D9).
- **D9** (Matt, 2026-12-24, "Build both") Outlet 3: the drops cut out of the picture, black and transparent between them, with a Mix number box that brings the picture in (0 rain alone, 100 outlet 0). Outlet 4: the bend as an `f_vecfield`, in place of drops lit on their own.
- **D10** (Matt, 2026-12-24: "show locations where drops are falling, like singularities, rather than water height", then "i mean where it lands") Outlet 1: a soft white dot flashes where each drop lands and fades. It replaces the water's height, which stays inside the module (D3, FR-002, story 5 as first written).

Matt, 2026-12-23, on Claude's proposals: "Use your picks":

- **Found 2026-12-23 (T011):** the finger at .09 averages 39% within 3 s over 12 seeds, so it misses the 40% limit more often than not. Settled 2026-12-24 (T018): Matt passed the finger live as it is; the offline check stays at 28%.
- **D4, D5 settled:** the finger's radius is .09 of the frame height by default, and Edge starts at half (`tasks.md` T003).

## Gates touched

- The constitution's codebox-first rule (D7, decided by Matt).
- `P-cost-over`: `f_rain` is listed there as an accepted overage (Matt, 2026-12-24).

## For the plan (inferred, not decided)

- Before anything else, a scratch patch in Max: the list step at 1,000 drops in `v8`, inside one function, and additive drawing into a float capture.
- The test drew a pear shape per drop, so each needs its own corners in one mesh, not a shared sprite.
- FR-006 needs smaller copies of the picture, which a codebox does not have by itself.
- The trails are one feedback pass plus a stroke per running drop; the line mesh in `ideas/beyond_pix.md` may serve.

## Sources

- `ideas/rain_on_glass.md`, `ideas/rain_glass_spike.py`, `ideas/moving_dots_spike.py`, `ideas/beyond_pix.md`. Ours.
- `docs/f-reference/f_jam.md` (in part), `docs/f-reference/module-inventory.md` (search), `.specify/constitution.md` (in part), read 2026-12-22. Took: conventions, overlap, limits.
- How drops hold, slip, join and leave beads; outlines from summed bumps; bending by slope: from model memory, not checked. No shader or page was opened. Rain-on-glass shaders are common, so the closest ones were looked for on 2026-12-23, before the script was written (T004). The pages below were read by a reading agent that reported in words; no code or numbers came across.
- Rain & Water Effect Experiments (Lucas Bebber, Codrops), https://tympanus.net/codrops/2015/11/04/rain-water-effect-experiments/, read 2026-12-23. License: the repository, https://github.com/codrops/RainEffect, says "Integrate or build upon it for free in your personal or commercial projects. Don't republish, redistribute or sell "as-is"." Took: nothing. Alike in idea: large drops kept as a list, drops joined by a threshold, a picture bent by an offset. Unlike: its trails are small drops wiped away, ours a film that thins.
- Rain drops on screen (eliemichel, Shadertoy ldSBWW), as explained at https://greentec.github.io/rain-drops-en, read 2026-12-23. License: none stated. Took: nothing (drops made per grid cell, no list).
- Raindrops on glass (Godot4me), https://godotshaders.com/shader/raindrops-on-glass/, read 2026-12-23. License: CC0, as the page states. Took: nothing (per cell too).
- Heartfelt (Martijn Steinrucken / BigWings), https://www.shadertoy.com/view/ltffzl: did not open (403), so not read. License: not checked. Took: nothing.
- Furmidge equation paper (Stern, Tadmor, Miron, Vinod, Langmuir 2025), https://pmc.ncbi.nlm.nih.gov/articles/PMC12080332/, read 2026-12-23. License: CC BY 4.0. Took: nothing new; it supports the rule we had: a drop slides when its weight along the glass beats a hold that grows with its width. That the test is then radius squared (weight as radius cubed over width) is our step.
