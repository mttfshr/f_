# Spec: f_branch (branches that reach for light and let go when it leaves; working name)

_Created: 2026-12-22 (Claude, on Matt's "Write the spec"). **Status: draft. Nothing built or run in Max. Matt has judged offline clips only. D1 to D6 are Claude's proposals.**_
_Idea note: `ideas/dendrites_fractal_growth.md` (tests and numbers, not all repeated here). Line drawing: `ideas/beyond_pix.md`, "The shared point and line renderer". Sibling: `.specify/f_meander/spec.md`._

A tree grows from a root into the bright parts of a picture. When the light leaves, the branches it held pull back along their
own path. The tree is an object you can handle: drag it by the root, cut it, replant it.

## Seen so far (offline; clips in `scratch/experiments/look/`, local)

- **Matt, 2026-12-22:** "Feels expressive" (reaching and pulling back, `branches_light.mp4`); "all these effects are great" (`branches_played.mp4`: drag, swing, cuts with falling pieces, lights trading places with and without Linger, speed in bursts, replanting).
- **Pulling back is essential.** Without it the frame fills and 89% of tips stand in the dark.
- **It follows pictures:** 89 to 100% of bright points reached, steady size over two minutes with a swept light. Tips on dark areas against chance: 11 against 90% for a light, 3 against 35% and 5 against 13% on two of the videos.
- **It is quick:** a new light shows in 0.07 s; one 0.9 of the frame height away is half filled in 0.8 to 2.9 s, depending on speed; 90% has pulled back 1.2 s after it goes.
- **Speed in Node, not Max:** growth takes 0.3 to 0.6 ms on a typical frame, 15 ms on the worst (a whole-frame flash), and matches the mirror's segment count on every frame. Dragging and cutting were not timed.
- **Best on a few bright shapes over dark** (Claude, stills). A mostly bright picture fills with even twigs and is hard to recognize. Matt has not said whether it is worth using on video.

## Overlap check

- `f_meander` (planned): one closed line that folds and never branches. Same drawing, same kind of input; different growth.
- `f_rt` Finger: branching fluid fingers, as a field. They do not seek light, let go, or have a root.
- `f_frost` (planned): ferns that grow in the dark, as a field. Near opposite; the two could share a picture.
- `f_particles` with a trail: networks without a trunk, order or cut.
- jit.fx and Vsynth: no branching entry found (search for "branch" in `jit_fx.md`, `jit_fx_vs_ideas.md` and Vsynth's `module-inventory.md`, 2026-12-22).

## User stories

### 1. Reach for light and let go (P1)
**Why**: this is the effect, and what Matt called expressive.
**Verify**: test: the limits of `light_branches_spike.py` on its three clips (at least 70% of bright points reached, at most 15% of tips in the dark, no growth in size over two minutes); manual: Matt sweeps a light in Max
- **Given** a new bright area, **then** branches head for it within 0.5 s.
- **Given** the light leaves, **then** the branches it held pull back from their tips, and the parts that still carry other lit branches stay.
- **Given** a brighter area, **then** its branches are denser than in a dimmer one.
- **Given** no light at all, **then** the tree withdraws to its root and waits.

### 2. Handle it (P1)
**Why**: Matt called these moves great; no other line or growth module can be held.
**Verify**: test: `light_branches_play.py` limits (each move seen within 0.5 s and 40% different within 3 s under a moving light; no segment over 1.5 times its set length; after a cut near the root 70% of bright points reached again within 2 s); manual: Matt plays it from a controller
- **Given** `root x y` changes, **then** the tree follows like a rope: nothing stretches, and it reaches its light again within a second of stopping.
- **Given** `cut x y`, **then** the nearest segment and all beyond it come away, fall and fade, and the stump regrows.
- **Given** `cut` alone, **then** a random place on the trunk is cut, so a beat can drive it.
- **Given** `replant x y`, **then** a new root starts there and the old tree falls.

### 3. Alive with nothing patched (P1)
**Verify**: test: five minutes, never empty and never still; manual: Matt loads it unconnected
- **Given** defaults and no input, **then** a tree is reaching for two slowly moving lights within two seconds.
- **Given** a picture is patched in, **then** the tree follows it instead, with no switch to set.

### 4. Shape how it behaves (P2)
**Verify**: test: both ends of every control for five minutes, finite and under the cap; manual: Matt plays it
- **Given** Speed 0, **then** the tree holds still and stays visible.
- **Given** Linger is high, **then** branches stay after the light goes, so two alternating lights are both held.
- **Given** Level rises, **then** only the brightest parts attract branches, which thins a bright picture.
- **Given** Speed or Linger changes under a still light, **then** little changes. This is expected: both show when light moves.

### 5. Drive other modules (P2)
**Verify**: test: every tip has a mark at its position; manual: Matt patches outlet 1 into another module
- **Given** outlet 1, **then** it shows a soft dot at each tip, brighter where the tip is new.

## Requirements

- **FR-001** Inlet 0: control messages. Inlet 1: picture (optional), read as brightness.
- **FR-002** Outlets, at the render size: 0 the branches, white over black with soft edges, new growth brighter and thicker toward the root; 1 the tips (D3).
- **FR-003** Positions run 0 to 1 across and down. Widths and lengths are shares of the frame height, so the look does not change with the render size. A change of frame shape starts over.
- **FR-004** Messages: `root x y`, `cut x y`, `cut`, `replant x y`, `restart`.
- **FR-005** Controls (first proposal; roles by the panel rules at plan time): Speed, Linger, Level, Density (how closely branches fill the light), Width, Restart.
- **FR-006** Cut pieces fall, turn slightly and fade over about a second. They count toward the cap (FR-007).
- **FR-007** The number of segments is capped (D5). At the cap growth waits, pulling back goes on, and the panel says so.
- **FR-008** Growth is timed in seconds, not frames. After a pause it carries on with no burst of catch-up steps.
- **FR-009** The picture is read back from the GPU, so the tree answers a frame or more late.
- **FR-010** Bypass outputs black on both outlets and stops the growth.
- **FR-011** Two instances in one patch do not affect each other.
- **NF-001** Growth and drawing scripts together: at most 4 ms per frame at 1,500 segments, and 60 fps held at the cap, in Max. **Not measured.** The line patch's drawing script took 2.8 ms at 3,000 segments, so about 1.4 ms at 1,500 (inferred).
- **NF-002** GPU cost at most 5 ms at 1080p (constitution, Constraint 7, heavy). Not measured.
- **NF-003** The line drawing is shared with `f_meander`, whichever is built first, not written twice.

## Success criteria

1. The Max script grows the same number of segments as the mirror from the same pictures and points.
2. Stories 1 to 3 pass at the shipped defaults.
3. Matt plays it live with a light and a controller, and wants to keep it.

## Edge cases

- **Sudden bright picture:** thousands of points wait at once, the 15 ms worst case. Limit how many join per frame (not tried).
- **Script speed:** the whole script must sit inside one function. As a top-level script in a test that imitates Max, it was up to about 10 times slower (`light_branches_speed.js`).
- **Coiled trunk:** after swinging, slack loops stay until the light moves or a cut clears them (D4).
- **Cut or replant faster than it regrows:** the tree stays small. Accepted.
- **Branch width:** thickness varies along the tree, but the line patch was only proven with one width per drawing. Needs a probe before the plan is final.
- **A light at the very edge, or a root dragged outside the frame:** the root is held inside. Not tested.

## Out of scope for v1

Several roots at once (a second root did nothing on its own: the grown tree is always nearer), leaves or color, wind or a
vecfield push, branches that avoid each other, sound, recorded gestures.

## Questions for Matt

| | Question | Proposal |
|---|---|---|
| **D1** | Name | `f_branch`, panel name Branch |
| **D2** | Unpatched | Two slowly moving lights, as decided for `f_meander` |
| **D3** | Second outlet | The tips, to drive other modules. The other choice is the bare lines at one width |
| **D4** | Should a coiled trunk slowly straighten by itself? | No; it stays, as in the clip |
| **D5** | Cap | 4,000 segments: enough for lights and the camera clips (3,945 at most); fast handheld video reached 6,560 and would thin out |
| **D6** | Is video a main use, or lights and simple shapes? | Lights and simple shapes first; video works but is not what defaults are tuned for |

## Gates touched

`P-pattern-gen` (Matt asked for this spec). No codebox-first change: Matt's exception for a line grown by a script and drawn as a mesh (`f_meander` D5) was worded to cover the other line ideas.

## Sources

- Idea note: `ideas/dendrites_fractal_growth.md`. Tests: `ideas/light_branches_spike.py`, `ideas/light_branches_speed.js`, `ideas/light_branches_play.py`. Ours.
- `.specify/f_meander/spec.md`, `ideas/beyond_pix.md`, `docs/f-reference/f_jam.md`, `docs/f-reference/module-inventory.md` (search), `.specify/constitution.md` (in part), read 2026-12-22. Took: form, drawing route, conventions, overlap.
- Space colonization growth: from model memory, not checked. To be read and credited before anything is built. Took: idea.
- Pulling back, the brightness-to-density rule, dragging as a rope, and cutting: ours; not checked for earlier work.
