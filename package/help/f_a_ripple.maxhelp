{
	"patcher": {
		"fileversion": 1,
		"appversion": {
			"major": 9,
			"minor": 1,
			"revision": 4,
			"architecture": "x64",
			"modernui": 1
		},
		"classnamespace": "box",
		"gridonopen": 2,
		"toolbarvisible": 0,
		"helpsidebarclosed": 1,
		"autosave": 0,
		"rect": [
			100.0,
			99.0,
			871.0,
			800.0
		],
		"boxes": [
			{
				"box": {
					"id": "h-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						15.0,
						270.0,
						50.0
					],
					"text": "Ripple",
					"fontname": "Ableton Sans Medium",
					"fontsize": 36.0,
					"fontface": 0,
					"varname": "autohelp_top_digest[4]",
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"id": "h-2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						75.0,
						270.0,
						56.0
					],
					"text": "A test sound whose frequency bands never move together: a new random one every few seconds",
					"fontname": "Ableton Sans Light",
					"fontsize": 14.0,
					"fontface": 0,
					"varname": "autohelp_top_digest[3]",
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"id": "d-8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						145.0,
						270.0,
						282.0
					],
					"text": "External Control Messages\n\nband [1 \u2013 7]\nmod_type [0 AM / 1 PM]\ndepth [0 \u2013 1]\ntmr [0.1 \u2013 256] Hz\nsmr_mean [0 \u2013 12]\nsmr_range [0 \u2013 12]\nsmr_cycle [1 \u2013 60] s\npm_turns [0.5 \u2013 8]\nf0_lo, f0_hi [50 \u2013 400] Hz\nstim_dur [1 \u2013 30] s\nramp_pct [5 \u2013 50]\nhearing_profile [0 \u2013 3]\ngain [0 \u2013 1]\nbypass [0 / 1]",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"linecount": 16,
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"id": "i-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						441.0,
						270.0,
						95.0
					],
					"text": "No audio input. Keep the level low: listen\nwell under 60% of device volume, at most\nan hour at a time.\nA hearing profile boosts, so it is much\nlouder.",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"linecount": 5,
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"id": "r-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						550.0,
						270.0,
						106.0
					],
					"text": "References\n\nYukhnovich et al. (2025), Hearing Research\n464,\ndoi:10.1016/j.heares.2025.109335\nFull notes: docs/f-reference/f_a_ripple.md",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"fontface": 0,
					"linecount": 6,
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"id": "d-4",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						24.0,
						265.0,
						322.0
					],
					"name": "f_a_ripple.maxpat",
					"bgmode": 0,
					"border": 0,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mul",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						376.0,
						44.0,
						22.0
					],
					"text": "*~",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "dac",
					"maxclass": "ezdac~",
					"numinlets": 2,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						416.0,
						45.0,
						45.0
					]
				}
			},
			{
				"box": {
					"id": "c-v",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						438.0,
						370.0,
						230.0,
						22.0
					],
					"text": "volume (0 to 1), then the speaker",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"linecount": 1,
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"id": "vol",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						438.0,
						394.0,
						60.0,
						22.0
					],
					"parameter_enable": 0,
					"minimum": 0.0,
					"maximum": 1.0,
					"outlettype": [
						"",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "pk",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						438.0,
						422.0,
						70.0,
						22.0
					],
					"text": "pack 0. 80",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "ln",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						438.0,
						450.0,
						44.0,
						22.0
					],
					"text": "line~",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "spec",
					"maxclass": "spectroscope~",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						496.0,
						320.0,
						150.0
					],
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c-s",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						650.0,
						260.0,
						22.0
					],
					"text": "spectrum: pitch up, time across",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"linecount": 1,
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"id": "obj-1",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						0.0,
						-2.0,
						303.0,
						785.0
					]
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"vol",
						0
					],
					"destination": [
						"pk",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pk",
						0
					],
					"destination": [
						"ln",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ln",
						0
					],
					"destination": [
						"mul",
						1
					],
					"midpoints": [
						447.5,
						480.0,
						413.0,
						480.0,
						413.0,
						368.0,
						372.5,
						368.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-4",
						0
					],
					"destination": [
						"mul",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mul",
						0
					],
					"destination": [
						"dac",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mul",
						0
					],
					"destination": [
						"dac",
						1
					],
					"midpoints": [
						347.5,
						406.0,
						373.5,
						406.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-4",
						0
					],
					"destination": [
						"spec",
						0
					],
					"midpoints": [
						347.5,
						362.0,
						325.0,
						362.0,
						325.0,
						486.0,
						347.5,
						486.0
					]
				}
			}
		]
	}
}
