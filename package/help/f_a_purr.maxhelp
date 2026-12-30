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
			900.0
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
					"text": "Purr",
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
					"text": "A synthesized cat purr that breathes, with its breath phase for other modules to follow",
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
						265.0
					],
					"text": "External Control Messages\n\n(send these to inlet 1)\nrate_hz [1 \u2013 200]\nrate_jit, amp_jit [0 \u2013 0.2]\njit_tau [0 \u2013 10] s\ndecay_ms [0.2 \u2013 200]\ndecay_jit [0 \u2013 0.9]\ntilt [0.02 \u2013 1]\nres_hz [20 \u2013 400]\nres_q [0.5 \u2013 0.999]\nbreath_hz [0.05 \u2013 2]\nbreath_skew [-1 \u2013 1]\nbreath_depth [0 \u2013 1]\nbypass [0 / 1]",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"linecount": 15,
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
						424.0,
						270.0,
						95.0
					],
					"text": "Inlet 0 (optional): a breath phase, 0 to\n1; turn Src up to follow it. Inlet 1:\nmessages.\nOut 0: the purr. Out 1: the breath phase\nin use.",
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
						533.0,
						270.0,
						90.0
					],
					"text": "References\n\nOur own synthesis. Idea of clustered\nbreath runs: Purrli, purrli.com.\nFull notes: docs/f-reference/f_a_purr.md",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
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
					"id": "d-4",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						338.0,
						24.0,
						327.0,
						458.0
					],
					"name": "f_a_purr.maxpat",
					"bgmode": 0,
					"border": 0,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"",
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
						510.0,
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
						550.0,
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
						504.0,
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
						528.0,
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
						556.0,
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
						584.0,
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
						630.0,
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
						784.0,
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
					"id": "sn",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						700.0,
						510.0,
						90.0,
						22.0
					],
					"text": "snapshot~ 100",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "nb",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						700.0,
						538.0,
						60.0,
						22.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "c-b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						700.0,
						566.0,
						165.0,
						40.0
					],
					"text": "breath phase (out 1):\n0 to 0.5 in, 0.5 to 1 out",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"linecount": 2,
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
						885.0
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
						614.0,
						413.0,
						614.0,
						413.0,
						502.0,
						372.5,
						502.0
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
						540.0,
						373.5,
						540.0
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
						496.0,
						325.0,
						496.0,
						325.0,
						620.0,
						347.5,
						620.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-4",
						1
					],
					"destination": [
						"sn",
						0
					],
					"midpoints": [
						655.5,
						490.0,
						709.5,
						490.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sn",
						0
					],
					"destination": [
						"nb",
						0
					]
				}
			}
		]
	}
}
