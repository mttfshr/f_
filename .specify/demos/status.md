# Demo status

The one table of demo state (stage, last look, note), moved here from `README.md` on 2026-12-24.
A new patcher in `package/patchers/` gets an `unbuilt` stub row here in the same change, named `demo_<module>`.

Stages: `unbuilt` (stub, no patcher yet) > `untriaged` > `needs-work` > `polishing` > `done`. Edit Stage, Last look and Note by hand.
Last look = date Matt opened it live in Max. Note = what he saw. Patchers are `package/examples/f_<demo>.maxpat`.
Modules were read from the patcher text by Claude 2026-12-26 (`f_lfo` included where used).
Concepts and intent: [spec.md](spec.md). The demos and their plan are in [list.md](list.md). Rows for the earlier patches,
now in `archive/`, and the old `unbuilt` stubs are in [archive/status_archived.md](archive/status_archived.md).

| Demo | Stage | Last look | Preset | Modules | Note |
|---|---|---|---|---|---|
| demo_uv_what | untriaged | | no | f_droste | intro group; built 2026-12-27 and judged from a running screenshot by Claude; Matt's look open. |
| demo_crossed | untriaged | | no | f_vf_vortex, f_vf_warp, f_halftone, f_tf_glyph, f_tf_tensormap | intro group; built 2026-12-27 and cords laid out top to bottom after Matt found it unclear; Matt, live, 2026-12-27: clear. |
| demo_vec_what | untriaged | | no | f_vf_vortex, f_lfo, f_vf_seeds, f_vf_warp | intro group; built 2026-12-27 and judged from a running screenshot by Claude; Matt's look open. |
| demo_tensor_what | untriaged | | no | f_tf_author, f_lfo, f_tf_glyph, f_tf_hatch | intro group; built 2026-12-27 and judged from a running screenshot by Claude; Matt's look open. |
| demo_compare | untriaged | | no | f_vf_fieldmap, f_tf_tensormap, f_vf_seeds, f_tf_glyph | intro group; built 2026-12-27 and judged from a running screenshot by Claude; Matt's look open. |
| demo_one_field | untriaged | | no | f_vf_vortex, f_vf_warp, f_vf_advect, f_caustic, f_lfo | first of the 2026-12-26 set ([list.md](list.md)); Matt, 2026-12-26: layout good, not expressive or clear; reworked (fine bars, caustic layer alone, f_lfo sweeps curl) and seen running in Max by Claude; Matt's second look open |
| demo_stir | untriaged | | no | f_vf_lk, f_vf_fluid, f_vf_advect | built 2026-12-26; Matt's look open. Not seen with the camera: Claude ran a copy with an oscillator standing in. |
| demo_wake | untriaged | | no | f_vf_lbm, f_vf_advect, f_vf_warp | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_two_fluids | untriaged | | no | f_vf_vortex, f_vf_fluid, f_vf_ch, f_vf_advect | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_plumes | untriaged | | no | f_rt | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_stretch | untriaged | | no | f_vf_vortex_multi, f_lfo, f_tf_strain, f_tf_hatch, f_tf_tensormap, f_tf_axisflow, f_vf_advect | built 2026-12-26 and judged from a running screenshot by Claude; Matt's look open. |
| demo_fields | untriaged | | no | f_vf_fieldmap, f_vf_warp, f_vf_repulse, f_vf_split, f_vf_prism | built 2026-12-26 and judged from a running screenshot by Claude; Matt's look open. |
| demo_stamp | untriaged | | no | f_vf_stamp, f_vf_fluid, f_vf_vorticity, f_vf_vortex_multi, f_vf_resonate, f_vf_streak | built 2026-12-26 and judged from a running screenshot by Claude; the vorticity panel is busy color noise; Matt's look open. |
| demo_soap | untriaged | | no | f_soap, f_lfo, f_vf_warp, f_vf_advect | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_rain | untriaged | | no | f_rain, f_lfo, f_vf_warp | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_cracks | untriaged | | no | f_crack, f_vf_warp, f_vf_glow | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_dish | untriaged | | no | f_faraday, f_caustic, f_vf_warp | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_sand | untriaged | | no | f_chladni, f_particles | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_ink | untriaged | | no | f_vf_erode, f_vf_vortex | built 2026-12-26, reworked the same day (painted strokes on a shaped and a flat sheet) and seen running in Max by Claude; Matt's look open. |
| demo_woven | untriaged | | no | f_vf_flow, f_masonry, f_vf_warp, f_vf_vortex_multi, f_vf_potential, f_weave, f_grain, f_stipple | built 2026-12-26 and judged from a running screenshot by Claude; four separate looks; Matt's look open. |
| demo_brushwork | untriaged | | no | f_nematic, f_tf_hatch, f_singularities | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_strokes | untriaged | | no | f_tf_tensormap, f_tf_author, f_tf_blend, f_tf_hatch | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_press | untriaged | | no | f_separate, f_halftone, f_engrave | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_crowd | untriaged | | no | f_vf_vortex, f_jam, f_vf_seeds | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_grain_read | untriaged | | no | f_tf_tensormap, f_tf_glyph, f_tf_smooth, f_tf_sharpen, f_tf_aniso_blur | built 2026-12-26 and judged from a running screenshot by Claude; sharpening shows clearly; smoothing and the blur along edges are subtle in a still; Matt's look open. |
| demo_zoom | untriaged | | no | f_droste, f_lfo, f_poincare, f_mobius | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_echoes | untriaged | | no | f_fn, f_timemap | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_dynamics | untriaged | | no | f_dynamics | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_bands | untriaged | | no | f_crossover, f_halftone | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_selective | untriaged | | no | f_hue_processor, f_luma_processor, f_tone_curve | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_lens | untriaged | | no | f_channel_grader, f_ngon, f_lens, f_stereo, f_lfo | built 2026-12-26 and judged from a running screenshot by Claude; Matt's look open. 2026-12-27: the picture is now a still (`f_still_petals.png`); looks good in Max (Matt, live, 2026-12-27). |
| demo_route | untriaged | | no | f_texrouter, f_splitscreen, f_lfo, f_blend | built 2026-12-26 and judged from a running screenshot by Claude; Matt's look open. |
| demo_transplant | untriaged | | no | f_convolve, f_phasemag, f_lfo | built 2026-12-26 and judged from a running screenshot by Claude; both halves show their effect; Matt's look open. |
| demo_hidden | untriaged | | no | f_sirds | built 2026-12-26 and judged from a running screenshot by Claude; a stereogram renders; whether the hidden shapes read by eye is not checked; Matt's look open. |
| demo_sync | untriaged | | no | f_slip, f_util_profile | built 2026-12-26 and judged from a running screenshot by Claude; rows slip and roll; a knock was not caught in a still; Matt's look open. |
| demo_tree | untriaged | | no | f_branch, f_vf_glow, f_vf_warp | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_one_byte | untriaged | | no | f_rulerow, f_substitution, f_bitfield | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_avalanche | untriaged | | no | f_vf_vortex, f_sandpile, f_ca | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_pendulums | untriaged | | no | f_pendulum_field, f_timemap | built 2026-12-26 and seen running in Max by Claude; Matt's look open. |
| demo_modulate | untriaged | | no | f_pendulum_lfo, f_quasi, f_vf_warp, f_hue_processor, f_util_matrix_2, f_util_vary | built 2026-12-26; `util_matrix_2` (patch bay) and `util_vary` added the same day, seen running and one cell dragged in Max by Claude; Matt's look open. |
| demo_patterns | untriaged | | no | f_cgl, f_ks, f_gs, f_wc | built 2026-12-26 and judged from a running screenshot by Claude; Matt's look open. |
| demo_waves | untriaged | | no | f_wave_field, f_wavetable, f_rivalry | built 2026-12-26 and judged from a running screenshot by Claude; Wave Field, the oscillator and rivalry all move; Matt's look open. |
| demo_hear | untriaged | | no | f_a_purr, f_a_ripple, f_a_decorrelate, f_chladni_audio | built 2026-12-26 and judged from a running screenshot by Claude; opened with audio off; **no sound heard or meter seen moving with its own audio**, and Volume starts at 0; Matt's look open. |
| demo_brush | untriaged | | no | f_brush, f_tf_tensormap, f_tf_hatch | built 2026-12-28 by script (Claude) and judged from a running screenshot: plain and brushed strokes side by side, ring brush at load. Clicking the brush messages not checked; Matt's look open. |
| demo_attractor | done | 2026-12-28 | no | f_attractor, f_lfo | built 2026-12-28 by script (Claude). Matt, live, 2026-12-28: great. |
| demo_meander | done | 2026-12-28 | no | f_meander, f_blend | built 2026-12-28 by script (Claude). Matt, live, 2026-12-28: great. |
| demo_firefly | done | 2026-12-28 | no | f_firefly, f_wave_field | built 2026-12-28; Matt, 2026-12-28: use the texture output directly. Reworked the same day; Matt, live, 2026-12-28: looks good. |
| demo_stylus | done | 2026-12-28 | no | f_stylus, f_lfo | built 2026-12-28 by script (Claude). Matt, live, 2026-12-28: great. |

Coverage (Claude, 2026-12-26, offline from the patcher text): every module in `package/patchers/` is in a row above,
except `f_a_decorrelate_inner` and `f_util_vary_row` (internal parts), `f_modules`, `f_menubar` and `f_search` (left out),
and `f_cmap` and `f_vf_chroma` (paused). `f_lfo` is used inside several demos.
