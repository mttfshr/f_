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
| demo_uv_what | done | 2026-12-28 | no | f_droste | intro group; built 2026-12-27 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_crossed | done | 2026-12-28 | no | f_vf_vortex, f_vf_warp, f_halftone, f_tf_glyph, f_tf_tensormap | intro group; built 2026-12-27 and cords laid out top to bottom after Matt found it unclear; Matt, live, 2026-12-27: clear. Matt, 2026-12-28: seen the demos, great. |
| demo_two_cords | polishing |  | no | f_vf_warp, f_vf_vortex, f_lfo | opens chapter 1; built 2026-12-28 by script (Claude) and seen running in Max by Claude: Displacement and Warp match at equal amounts except at the edges. Matt has not looked yet. |
| demo_vec_what | done | 2026-12-28 | no | f_vf_vortex, f_lfo, f_vf_seeds, f_vf_warp | intro group; built 2026-12-27 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_tensor_what | done | 2026-12-28 | no | f_tf_author, f_lfo, f_tf_glyph, f_tf_hatch | intro group; built 2026-12-27 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_compare | done | 2026-12-28 | no | f_vf_fieldmap, f_tf_tensormap, f_vf_seeds, f_tf_glyph | intro group; built 2026-12-27 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_one_field | done | 2026-12-28 | no | f_vf_vortex, f_vf_warp, f_vf_advect, f_caustic, f_lfo | first of the 2026-12-26 set ([list.md](list.md)); Matt, 2026-12-26: layout good, not expressive or clear; reworked (fine bars, caustic layer alone, f_lfo sweeps curl) and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_stir | done | 2026-12-28 | no | f_vf_lk, f_vf_fluid, f_vf_advect | built 2026-12-26; Not seen with the camera: Claude ran a copy with an oscillator standing in. Matt, 2026-12-28: seen the demos, great. |
| demo_wake | done | 2026-12-28 | no | f_vf_lbm, f_vf_advect, f_vf_warp | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_two_fluids | done | 2026-12-28 | no | f_vf_vortex, f_vf_fluid, f_vf_ch, f_vf_advect | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_plumes | done | 2026-12-28 | no | f_rt | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_stretch | done | 2026-12-28 | no | f_vf_vortex_multi, f_lfo, f_tf_strain, f_tf_hatch, f_tf_tensormap, f_tf_axisflow, f_vf_advect | built 2026-12-26 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_fields | done | 2026-12-28 | no | f_vf_fieldmap, f_vf_warp, f_vf_repulse, f_vf_split, f_vf_prism | built 2026-12-26 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_stamp | done | 2026-12-28 | no | f_vf_stamp, f_vf_fluid, f_vf_vorticity, f_vf_vortex_multi, f_vf_resonate, f_vf_streak | built 2026-12-26 and judged from a running screenshot by Claude; the vorticity panel is busy color noise. Matt, 2026-12-28: seen the demos, great. |
| demo_soap | done | 2026-12-28 | no | f_soap, f_lfo, f_vf_warp, f_vf_advect | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_rain | done | 2026-12-28 | no | f_rain, f_lfo, f_vf_warp | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_cracks | done | 2026-12-28 | no | f_crack, f_vf_warp, f_vf_glow | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_dish | done | 2026-12-28 | no | f_faraday, f_caustic, f_vf_warp | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_sand | done | 2026-12-28 | no | f_chladni, f_particles | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_ink | done | 2026-12-28 | no | f_vf_erode, f_vf_vortex | built 2026-12-26, reworked the same day (painted strokes on a shaped and a flat sheet) and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_woven | done | 2026-12-28 | no | f_vf_flow, f_masonry, f_vf_warp, f_vf_vortex_multi, f_vf_potential, f_weave, f_grain, f_stipple | built 2026-12-26 and judged from a running screenshot by Claude; four separate looks. Matt, 2026-12-28: seen the demos, great. |
| demo_brushwork | done | 2026-12-28 | no | f_nematic, f_tf_hatch, f_singularities | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_strokes | done | 2026-12-28 | no | f_tf_tensormap, f_tf_author, f_tf_blend, f_tf_hatch | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_press | done | 2026-12-28 | no | f_separate, f_halftone, f_engrave | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_crowd | done | 2026-12-28 | no | f_vf_vortex, f_jam, f_vf_seeds | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_grain_read | done | 2026-12-28 | no | f_tf_tensormap, f_tf_glyph, f_tf_smooth, f_tf_sharpen, f_tf_aniso_blur | built 2026-12-26 and judged from a running screenshot by Claude; sharpening shows clearly; smoothing and the blur along edges are subtle in a still. Matt, 2026-12-28: seen the demos, great. |
| demo_zoom | done | 2026-12-28 | no | f_droste, f_lfo, f_poincare, f_mobius | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_echoes | done | 2026-12-28 | no | f_fn, f_timemap | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_dynamics | done | 2026-12-28 | no | f_dynamics | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_bands | done | 2026-12-28 | no | f_crossover, f_halftone | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_selective | done | 2026-12-28 | no | f_hue_processor, f_luma_processor, f_tone_curve | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_lens | done | 2026-12-28 | no | f_channel_grader, f_ngon, f_lens, f_stereo, f_lfo | built 2026-12-26 and judged from a running screenshot by Claude; 2026-12-27: the picture is now a still (`f_still_petals.png`); looks good in Max (Matt, live, 2026-12-27). Matt, 2026-12-28: seen the demos, great. |
| demo_route | done | 2026-12-28 | no | f_texrouter, f_splitscreen, f_lfo, f_blend | built 2026-12-26 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_transplant | done | 2026-12-28 | no | f_convolve, f_phasemag, f_lfo | built 2026-12-26 and judged from a running screenshot by Claude; both halves show their effect. Matt, 2026-12-28: seen the demos, great. |
| demo_hidden | done | 2026-12-28 | no | f_sirds | built 2026-12-26 and judged from a running screenshot by Claude; a stereogram renders; whether the hidden shapes read by eye is not checked. Matt, 2026-12-28: seen the demos, great. |
| demo_sync | done | 2026-12-28 | no | f_slip, f_util_profile | built 2026-12-26 and judged from a running screenshot by Claude; rows slip and roll; a knock was not caught in a still. Matt, 2026-12-28: seen the demos, great. |
| demo_tree | done | 2026-12-28 | no | f_branch, f_vf_glow, f_vf_warp | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_one_byte | done | 2026-12-28 | no | f_rulerow, f_substitution, f_bitfield | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_avalanche | done | 2026-12-28 | no | f_vf_vortex, f_sandpile, f_ca | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_pendulums | done | 2026-12-28 | no | f_pendulum_field, f_timemap | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_modulate | done | 2026-12-28 | no | f_pendulum_lfo, f_quasi, f_vf_warp, f_hue_processor, f_util_matrix_2, f_util_vary | built 2026-12-26; `util_matrix_2` (patch bay) and `util_vary` added the same day, seen running and one cell dragged in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_patterns | done | 2026-12-28 | no | f_cgl, f_ks, f_gs, f_wc | built 2026-12-26 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_waves | done | 2026-12-28 | no | f_wave_field, f_wavetable, f_rivalry | built 2026-12-26 and judged from a running screenshot by Claude; Wave Field, the oscillator and rivalry all move. Matt, 2026-12-28: seen the demos, great. |
| demo_hear | done | 2026-12-28 | no | f_a_purr, f_a_ripple, f_a_decorrelate, f_chladni_audio | built 2026-12-26 and judged from a running screenshot by Claude; opened with audio off; **no sound heard or meter seen moving with its own audio**, and Volume starts at 0. Matt, 2026-12-28: seen the demos, great. |
| demo_brush | done | 2026-12-28 | no | f_brush, f_tf_tensormap, f_tf_hatch | built 2026-12-28 by script (Claude) and judged from a running screenshot: plain and brushed strokes side by side, ring brush at load. Clicking the brush messages not checked. Matt, 2026-12-28: seen the demos, great. |
| demo_attractor | done | 2026-12-28 | no | f_attractor, f_lfo | built 2026-12-28 by script (Claude). Matt, live, 2026-12-28: great. |
| demo_meander | done | 2026-12-28 | no | f_meander, f_blend | built 2026-12-28 by script (Claude). Matt, live, 2026-12-28: great. |
| demo_firefly | done | 2026-12-28 | no | f_firefly, f_wave_field | built 2026-12-28; Matt, 2026-12-28: use the texture output directly. Reworked the same day; Matt, live, 2026-12-28: looks good. |
| demo_stylus | done | 2026-12-28 | no | f_stylus, f_lfo | built 2026-12-28 by script (Claude). Matt, live, 2026-12-28: great. |

Coverage (Claude, 2026-12-26, offline from the patcher text): every module in `package/patchers/` is in a row above,
except `f_a_decorrelate_inner` and `f_util_vary_row` (internal parts), `f_modules`, `f_menubar` and `f_search` (left out),
and `f_cmap` and `f_vf_chroma` (paused). `f_lfo` is used inside several demos.
