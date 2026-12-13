# Draft `needs:` lines

Claude's draft, 2026-12-13, from gate rows and note text. Nothing here is applied; Matt confirms,
changes or drops each line. Delete this file once the lines are in the notes.

## A. A note or gate row says so, and the note has a header

| Note | needs | Where it is said |
|---|---|---|
| `f_gs` | `f_rd_stepper_spike` | its summary |
| `f_excitable` | `f_rd_stepper_spike` | the spike: it gates this note |
| `f_turing` | `f_rd_stepper_spike` | the spike: it gates this note |
| `f_tensorfield` | `G-tensor-t3` | the gate row: live-feel gates on four `f_tf_` modules |

## B. A note or gate row says so, but the note has no header yet

Each needs a header first (the `f-idea-note` migration).

| Note | needs | Where it is said |
|---|---|---|
| `f_util_compound_dial` | `G-ui-density` | its status line and the gate row |
| `mod_depth_ui_density` | `G-ui-density` | the gate row |
| `m4l_ui_design` | `G-m4l`, `G-ui-density` | its status line |
| `f_loop_to_cycle` | `f_texture_sampler` | `f_texture_sampler`: its probe unblocks it |
| `cross_synthesis` | `G-cross-synth` | the gate row (the unbuilt specs) |

## C. Judgment calls

| Note | needs | Why it is doubtful | Claude suggests |
|---|---|---|---|
| `f_turing` | also `f_gs` | the summary says "probably" on its stepper | leave out |
| `vecfield_aware_uv_warps` | `P-uv-vecfield` | waits for a use case, not on any work | include |
| `f_vf_mix` | `P-tensor-vecfield-ops` | waits for a chain that needs it | include |
| `variable_framerate` | `P-feasibility` | its route through the WFG needs no new infrastructure | leave out |
| `f_texture_sampler` | `P-feasibility` | its own probe is what clears the row | leave out |

Including the two "waits for a need" lines means other parked notes of that kind should get one too;
the view would color them apart from decisions and missing capabilities.
