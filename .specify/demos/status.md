# Demo status

The one table of demo state (stage, last look, note), moved here from `README.md` on 2026-12-24.
A new patcher in `package/patchers/` gets an `unbuilt` stub row here in the same change, named `demo_<module>`.

**All lessons reopened (Matt, 2026-12-28):** none counts as passed while the curriculum and its contents are being rethought
([list.md](list.md)). Every built row went back to `untriaged`; Last look and Note keep what was seen before.

Stages: `unbuilt` (stub, no patcher yet) > `untriaged` > `needs-work` > `polishing` > `done`. Edit Stage, Last look and Note by hand.
Last look = date Matt opened it live in Max. Note = what he saw. Patchers are `package/examples/f_<demo>.maxpat`.
Modules were read from the patcher text by Claude 2026-12-26 (`f_lfo` included where used).
Concepts and intent: [spec.md](spec.md). The demos and their plan are in [list.md](list.md). Rows for the earlier patches,
now in `archive/`, and the old `unbuilt` stubs are in [archive/status_archived.md](archive/status_archived.md).

| Demo | Stage | Last look | Preset | Modules | Note |
|---|---|---|---|---|---|
| demo_uv_what | untriaged | 2026-12-28 | no | f_droste | intro group; built 2026-12-27 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_crossed | untriaged | 2026-12-28 | no | f_vf_vortex, f_vf_warp, f_halftone, f_tf_glyph, f_tf_tensormap | intro group; built 2026-12-27 and cords laid out top to bottom after Matt found it unclear; Matt, live, 2026-12-27: clear. Matt, 2026-12-28: seen the demos, great. |
| demo_two_cords | untriaged |  | no | f_vf_warp, f_vf_vortex | opens chapter 1; built 2026-12-28 by script (Claude) and seen running in Max by Claude: Displacement and Warp match at equal amounts except at the edges. Matt has not looked yet. 2026-12-28: the hidden curl LFO is now a `vs_lfo` in view; seen in Max by Claude; 1 crossing (two sources into the same two modules). |
| demo_vec_what | untriaged | 2026-12-28 | no | f_vf_vortex, f_vf_seeds, f_vf_warp | rebuilt 2026-12-28 (step 2 of chapter 1): new wording, two `vs_lfo` in view on Cx and Cy, `vs_wfg_3` bars. Seen running in Max by Claude (two lines of text changed after); 0 crossing, 0 behind, 0 clipped. Matt's look open (the old one: seen, great). |
| demo_tensor_what | untriaged | 2026-12-28 | no | f_tf_author, f_lfo, f_tf_glyph, f_tf_hatch | intro group; built 2026-12-27 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_compare | untriaged | 2026-12-28 | no | f_vf_fieldmap, f_tf_tensormap, f_vf_seeds, f_tf_glyph | intro group; built 2026-12-27 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_which_way | untriaged |  | no | f_vf_warp, f_vf_seeds | step 3 of chapter 1; built 2026-12-28 by script (Claude) and seen running in Max by Claude, all four directions checked; cords 0 crossing, 0 behind. Matt asked to see where the arrows' color comes from: now an RGB mixer in view, moved by the direction messages. Then (Matt) the LFO on Gain put on screen and the text rewritten adult to adult; dials and motion seen in Max by Claude. Matt, 2026-12-28: voice is right. LFO is now `vs_lfo` (Claude, seen in Max); Matt's look at that open. |
| demo_one_field | untriaged | 2026-12-28 | no | f_vf_vortex, f_vf_warp, f_vf_advect, f_caustic | rebuilt 2026-12-28 (step 5 of chapter 1): `vs_lfo` in view on Curl, a note per module, cords tidied. Seen running in Max by Claude; 0 crossing, 0 behind, 0 clipped. Matt's look open. |
| demo_carry | untriaged |  | no | f_vf_advect, f_vf_warp, f_vf_seeds, f_lfo | step 1 of chapter 2; built 2026-12-28 by script (Claude) and seen running in Max by Claude: right and down checked, Advect goes with the arrows and Warp against them; left and up not looked at. Cords 1 crossing (the field and Warp's picture, unavoidable), 0 behind, 0 clipped. Matt's look open. |
| demo_stir | untriaged | 2026-12-28 | no | f_vf_lk, f_vf_fluid, f_vf_advect | built 2026-12-26; Not seen with the camera: Claude ran a copy with an oscillator standing in. Matt, 2026-12-28: seen the demos, great. |
| demo_wake | untriaged | 2026-12-28 | no | f_vf_lbm, f_vf_advect, f_vf_warp | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_two_fluids | untriaged | 2026-12-28 | no | f_vf_vortex, f_vf_fluid, f_vf_ch, f_vf_advect | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_plumes | untriaged | 2026-12-28 | no | f_rt | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_stretch | untriaged | 2026-12-28 | no | f_vf_vortex_multi, f_lfo, f_tf_strain, f_tf_hatch, f_tf_tensormap, f_tf_axisflow, f_vf_advect | built 2026-12-26 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_fields | untriaged | 2026-12-28 | no | f_vf_fieldmap, f_vf_repulse, f_vf_warp, f_vf_seeds | reworked 2026-12-28 as step 4 of chapter 1: two field makers, each shown as arrows and as a pushed grid; Split and Prism dropped. Seen running in Max by Claude, slider checked; 0 crossing, 0 behind, 0 clipped. Matt, 2026-12-28: these are great, tone is good; keep the slider. |
| demo_vf_split | unbuilt |  | no | f_vf_split | left without a lesson when demo_fields was reworked, 2026-12-28; place it when Examples is settled |
| demo_vf_prism | unbuilt |  | no | f_vf_prism | left without a lesson when demo_fields was reworked, 2026-12-28; place it when Examples is settled |
| demo_stamp | untriaged | 2026-12-28 | no | f_vf_stamp, f_vf_fluid, f_vf_vorticity, f_vf_vortex_multi, f_vf_resonate, f_vf_streak | built 2026-12-26 and judged from a running screenshot by Claude; the vorticity panel is busy color noise. Matt, 2026-12-28: seen the demos, great. |
| demo_soap | untriaged | 2026-12-28 | no | f_soap, f_lfo, f_vf_warp, f_vf_advect | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_rain | untriaged | 2026-12-28 | no | f_rain, f_lfo, f_vf_warp | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_cracks | untriaged | 2026-12-28 | no | f_crack, f_vf_warp, f_vf_glow | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_dish | untriaged | 2026-12-28 | no | f_faraday, f_caustic, f_vf_warp | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_sand | untriaged | 2026-12-28 | no | f_chladni, f_particles | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_ink | untriaged | 2026-12-28 | no | f_vf_erode, f_vf_vortex | built 2026-12-26, reworked the same day (painted strokes on a shaped and a flat sheet) and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_woven | untriaged | 2026-12-28 | no | f_vf_flow, f_masonry, f_vf_warp, f_vf_vortex_multi, f_vf_potential, f_weave, f_grain, f_stipple | built 2026-12-26 and judged from a running screenshot by Claude; four separate looks. Matt, 2026-12-28: seen the demos, great. |
| demo_brushwork | untriaged | 2026-12-28 | no | f_nematic, f_tf_hatch, f_singularities | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_strokes | untriaged | 2026-12-28 | no | f_tf_tensormap, f_tf_author, f_tf_blend, f_tf_hatch | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_press | untriaged | 2026-12-28 | no | f_separate, f_halftone, f_engrave | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_crowd | untriaged | 2026-12-28 | no | f_vf_vortex, f_jam, f_vf_seeds | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_grain_read | untriaged | 2026-12-28 | no | f_tf_tensormap, f_tf_glyph, f_tf_smooth, f_tf_sharpen, f_tf_aniso_blur | built 2026-12-26 and judged from a running screenshot by Claude; sharpening shows clearly; smoothing and the blur along edges are subtle in a still. Matt, 2026-12-28: seen the demos, great. |
| demo_zoom | untriaged | 2026-12-28 | no | f_droste, f_lfo, f_poincare, f_mobius | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_echoes | untriaged | 2026-12-28 | no | f_fn, f_timemap | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_dynamics | untriaged | 2026-12-28 | no | f_dynamics | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_bands | untriaged | 2026-12-28 | no | f_crossover, f_halftone | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_selective | untriaged | 2026-12-28 | no | f_hue_processor, f_luma_processor, f_tone_curve | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_lens | untriaged | 2026-12-28 | no | f_channel_grader, f_ngon, f_lens, f_stereo, f_lfo | built 2026-12-26 and judged from a running screenshot by Claude; 2026-12-27: the picture is now a still (`f_still_petals.png`); looks good in Max (Matt, live, 2026-12-27). Matt, 2026-12-28: seen the demos, great. |
| demo_route | untriaged | 2026-12-28 | no | f_texrouter, f_splitscreen, f_lfo, f_blend | built 2026-12-26 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_transplant | untriaged | 2026-12-28 | no | f_convolve, f_phasemag, f_lfo | built 2026-12-26 and judged from a running screenshot by Claude; both halves show their effect. Matt, 2026-12-28: seen the demos, great. |
| demo_hidden | untriaged | 2026-12-28 | no | f_sirds | built 2026-12-26 and judged from a running screenshot by Claude; a stereogram renders; whether the hidden shapes read by eye is not checked. Matt, 2026-12-28: seen the demos, great. |
| demo_sync | untriaged | 2026-12-28 | no | f_slip, f_util_profile | built 2026-12-26 and judged from a running screenshot by Claude; rows slip and roll; a knock was not caught in a still. Matt, 2026-12-28: seen the demos, great. |
| demo_tree | untriaged | 2026-12-28 | no | f_branch, f_vf_glow, f_vf_warp | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_one_byte | untriaged | 2026-12-28 | no | f_rulerow, f_substitution, f_bitfield | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_avalanche | untriaged | 2026-12-28 | no | f_vf_vortex, f_sandpile, f_ca | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_pendulums | untriaged | 2026-12-28 | no | f_pendulum_field, f_timemap | built 2026-12-26 and seen running in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_modulate | untriaged | 2026-12-28 | no | f_pendulum_lfo, f_quasi, f_vf_warp, f_hue_processor, f_util_matrix_2, f_util_vary | built 2026-12-26; `util_matrix_2` (patch bay) and `util_vary` added the same day, seen running and one cell dragged in Max by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_patterns | untriaged | 2026-12-28 | no | f_cgl, f_ks, f_gs, f_wc | built 2026-12-26 and judged from a running screenshot by Claude. Matt, 2026-12-28: seen the demos, great. |
| demo_waves | untriaged | 2026-12-28 | no | f_wave_field, f_wavetable, f_rivalry | built 2026-12-26 and judged from a running screenshot by Claude; Wave Field, the oscillator and rivalry all move. Matt, 2026-12-28: seen the demos, great. |
| demo_hear | untriaged | 2026-12-28 | no | f_a_purr, f_a_ripple, f_a_decorrelate, f_chladni_audio | built 2026-12-26 and judged from a running screenshot by Claude; opened with audio off; **no sound heard or meter seen moving with its own audio**, and Volume starts at 0. Matt, 2026-12-28: seen the demos, great. |
| demo_brush | untriaged | 2026-12-28 | no | f_brush, f_tf_tensormap, f_tf_hatch | built 2026-12-28 by script (Claude) and judged from a running screenshot: plain and brushed strokes side by side, ring brush at load. Clicking the brush messages not checked. Matt, 2026-12-28: seen the demos, great. |
| demo_attractor | untriaged | 2026-12-28 | no | f_attractor, f_lfo | built 2026-12-28 by script (Claude). Matt, live, 2026-12-28: great. |
| demo_meander | untriaged | 2026-12-28 | no | f_meander, f_blend | built 2026-12-28 by script (Claude). Matt, live, 2026-12-28: great. |
| demo_firefly | untriaged | 2026-12-28 | no | f_firefly, f_wave_field | built 2026-12-28; Matt, 2026-12-28: use the texture output directly. Reworked the same day; Matt, live, 2026-12-28: looks good. |
| demo_stylus | untriaged | 2026-12-28 | no | f_stylus, f_lfo | built 2026-12-28 by script (Claude). Matt, live, 2026-12-28: great. |

Coverage (Claude, 2026-12-26, offline from the patcher text): every module in `package/patchers/` is in a row above,
except `f_a_decorrelate_inner` and `f_util_vary_row` (internal parts), `f_modules`, `f_menubar` and `f_search` (left out),
and `f_cmap` and `f_vf_chroma` (paused). `f_lfo` is used inside several demos.
