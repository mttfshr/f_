# Spec: f_slip (a picture that loses its lock and catches it again; working name)

_Created: 2026-12-22 (Claude, on Matt's "write up the spec for all three"). **Status: draft. Nothing built or run in Max. Matt has judged an offline clip only. D1 to D5 are Claude's proposals.**_
_Idea note: `ideas/sync_loss_state.md` (test and numbers)._

Every row of the picture is placed by a loop that tries to stay in step. Hit it, detune it, or let the picture's own brightness
pull on it, and rows slide, hunt and settle. Nothing is drawn on: only the picture's own rows move.

## Seen so far (offline; `scratch/experiments/look/sync_played.mp4`, local)

- **Matt, 2026-12-22, on this clip and two others: "these are all outstanding".** Claude had read its strong settings from stills as close to a stock TV fault and suggested dropping it. Matt's look decides: every move in the clip stays.
- **Perfectly still when locked** (0.00 px).
- **Grip sets recovery** after a hit: 3.6 s at the weakest, 0.17 s at the strongest.
- **The picture matters:** two clips bend differently (alikeness .07 to .17), and the same frame bends differently after different pasts, for about half a second.
- **Slipping now and then is a narrow spot:** 2% of the Detune dial at Grip .5, 22% at Grip .2 (limit 15%).
- **Missing pulses** do nothing unless it is also detuned.
- **Not tested:** color, other row counts, 60 frames a second (the test ran at 30), a one-frame delay in the picture's pull.

## Overlap check

- `jit.fx crt` and `vhs`: overlays by their attribute names. Here the bend comes from a loop with memory.
- `vs_sync`: chooses how a module follows time. Unrelated.
- `f_vf_warp` with a row-shaped field could show a bend, but has no lock, slip or recovery.
- `f_firefly` (planned): clocks that pull each other into step. Same theme, a trigger source.

## User stories

### 1. Knock it and watch it recover (P1)
**Why**: the hit and its recovery are the most direct thing to play.
**Verify**: test: `ideas/sync_loss_spike.py` limits (still when locked, recovery range of at least 10 to 1) on the module's own script; manual: Matt hits it on a beat
- **Given** a locked picture, **then** it is exactly still.
- **Given** `hit`, **then** the picture whips sideways on that frame and settles, quickly with strong Grip, slowly with weak.
- **Given** low Damping, **then** it overshoots and rings before settling.

### 2. Let the picture disturb itself (P1)
**Verify**: test: two clips give bends less than 30% alike; manual: Matt raises Pull on live video
- **Given** Pull rises, **then** the picture bends according to its own brightness.
- **Given** Feedback is on, **then** the bent picture is what disturbs it next.

### 3. Lose it and catch it (P1)
**Verify**: test: Detune up, then to 0, and the time to lock again; manual: Matt rides Detune
- **Given** Detune rises past what Grip can hold, **then** rows slide away again and again.
- **Given** Detune returns to 0, **then** it catches and becomes still.
- **Given** Roll rises, **then** the frame rolls up or down, and catches when let go.

### 4. Drive other modules (P2)
**Verify**: test: outlet 1 equals the shift used on each row; manual: Matt patches it into another module
- **Given** outlet 1, **then** it carries each row's shift.

## Requirements

- **FR-001** Inlet 0: picture and control messages. The picture is required.
- **FR-002** Outlets at the render size: 0 the moved picture, in color; 1 each row's shift as a gray float map, 0.5 meaning none (D3).
- **FR-003** All color channels move together. No fringing, noise, lines or bars are ever added.
- **FR-004** Rows leaving one side return on the other. Shifts fall between pixels smoothly.
- **FR-005** The loop runs over 540 rows whatever the render height, and rows between are interpolated.
- **FR-006** Recovery times are in seconds and do not change with the frame rate.
- **FR-007** Controls (first proposal): Grip, Damping, Pull, Detune, Roll, Feedback (toggle), Hit (button). `hit` takes an optional strength and direction.
- **FR-008** Detune is shaped so the now-and-then zone covers at least 15% of its travel at any Grip (D4). How is a plan question, tested offline first.
- **FR-009** The picture's brightness is read back from the GPU, so its pull arrives a frame or more late. Only the strip used is read.
- **FR-010** Bypass passes the picture through untouched. Two instances do not affect each other.
- **NF-001** The loop takes at most 1 ms per frame in Max's script engine. Not measured; it took about 0.02 ms compiled, offline.
- **NF-002** GPU cost at most 2 ms at 1080p (constitution, Constraint 7).

## Edge cases

- **The delay in FR-009** could change how Pull and Feedback feel. Test it offline before the plan.
- **A black or flat picture:** no pull; hits and Detune still work.
- **Wide frames:** the shift is a share of the width.
- **Hits faster than recovery:** they add up, and the picture may slip a whole width before catching. Accepted.
- **Rendering stopped, then started:** carries on from where it was.

## Out of scope for v1

Scanlines, noise, color effects, dropouts as a control (they only show with Detune), columns instead of rows, tearing within a
single row, audio-rate loops.

## Questions for Matt

| | Question | Proposal |
|---|---|---|
| **D1** | Name | `f_slip`, panel name Slip |
| **D2** | What it does when first patched | Pull at 0.3, so the picture bends gently by itself |
| **D3** | Second outlet | Each row's shift, to drive other modules |
| **D4** | Widen the now-and-then zone on Detune? | Yes; it is the most alive spot and is now easy to miss |
| **D5** | Sideways and vertical together? | Yes. A hit knocks both, as in the clip; Roll has its own dial |

## Gates touched

None found. The loop is a script that fills a small texture, and the picture is moved in a codebox. The plan checks this against the codebox-first rule.

## Sources

- `ideas/sync_loss_state.md`, `ideas/media_artifacts_map.md`, `ideas/sync_loss_spike.py`. Ours.
- `docs/f-reference/module-inventory.md`, `docs/vsynth-reference/module-inventory.md` (search), read 2026-12-22. Took: overlap.
- Lock loops and how a TV finds its rows: from model memory, not checked. To be read and credited before anything is built.
