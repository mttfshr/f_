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
		"rect": [
			100.0,
			99.0,
			871.0,
			780.0
		],
		"gridonopen": 2,
		"toolbarvisible": 0,
		"helpsidebarclosed": 1,
		"boxes": [
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Medium",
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
					"text": "Attractor",
					"fontsize": 36.0,
					"varname": "autohelp_top_digest[4]",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "h-2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						75.0,
						270.0,
						40.0
					],
					"text": "A chaotic circuit you hear and see at once: a tone, its doubling, then chaos",
					"fontsize": 14.0,
					"varname": "autohelp_top_digest[3]",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "d-8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						130.0,
						270.0,
						236.0
					],
					"text": "External Control Messages\n\ncircuit [0 – 2]\nchaos [0 – 1]\nhz [40 – 1000]\nnote [MIDI number]\nbright [0 – 1]\nfade [0.25 – 4]\nsize [0.2 – 2]\npush [0 – 1]\nlevel [0 – 1]\ngray [0 / 1]\nbypass [0 / 1]",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "d-10",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						385.0,
						270.0,
						160.0
					],
					"text": "Using it\n\nTurn audio on, then raise the volume by the\nspeaker. Sweep Chaos slowly from 0: the loop\nfolds in two as the tone doubles.\nHold a note and change Circuit.\nPush lets the picture at inlet 1 nudge the\ncircuit. Level starts low.",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "r-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						570.0,
						270.0,
						150.0
					],
					"text": "References\n\nChua circuit after C. Rizzuti, DAFx25 paper 46\n(CC BY 4.0). Duffing and Lorenz equations:\ntextbook, read on Wikipedia.\nMore: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_attractor.md",
					"fontsize": 12.0,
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
						787.0
					]
				}
			},
			{
				"box": {
					"id": "d-3",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						510.0,
						24.0,
						296.0,
						126.0
					],
					"name": "vs_sources_main.maxpat",
					"viewvisibility": 1,
					"bgmode": 1,
					"border": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "d-4",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						338.0,
						200.0,
						156.0,
						168.0
					],
					"name": "f_attractor.maxpat",
					"varname": "f_attractor",
					"viewvisibility": 1,
					"bgmode": 1,
					"border": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture",
						"signal",
						"signal"
					]
				}
			},
			{
				"box": {
					"id": "d-5",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						390.0,
						236.0,
						249.0
					],
					"name": "vs_preview.maxpat",
					"viewvisibility": 1,
					"bgmode": 1,
					"border": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m0",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						24.0,
						140.0,
						22.0
					],
					"text": "note 57",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						50.0,
						140.0,
						22.0
					],
					"text": "note 69",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m2",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						76.0,
						140.0,
						22.0
					],
					"text": "circuit 2, chaos 0.9",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m3",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						102.0,
						140.0,
						22.0
					],
					"text": "chaos 0.15",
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
						510.0,
						200.0,
						45.0,
						45.0
					]
				}
			},
			{
				"box": {
					"id": "vc",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						560.0,
						180.0,
						120.0,
						20.0
					],
					"text": "audio on, volume",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "vol",
					"maxclass": "slider",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						560.0,
						206.0,
						200.0,
						20.0
					],
					"orientation": 1,
					"size": 128.0,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "ex",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						560.0,
						234.0,
						160.0,
						22.0
					],
					"text": "expr ($f1/127.)*($f1/127.)",
					"outlettype": [
						""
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
						560.0,
						262.0,
						70.0,
						22.0
					],
					"text": "pack 0. 30",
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
						640.0,
						262.0,
						40.0,
						22.0
					],
					"text": "line~",
					"outlettype": [
						"signal",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "ml",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						510.0,
						300.0,
						40.0,
						22.0
					],
					"text": "*~",
					"outlettype": [
						"signal"
					]
				}
			},
			{
				"box": {
					"id": "mr",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						560.0,
						300.0,
						40.0,
						22.0
					],
					"text": "*~",
					"outlettype": [
						"signal"
					]
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"m0",
						0
					],
					"destination": [
						"d-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m1",
						0
					],
					"destination": [
						"d-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m2",
						0
					],
					"destination": [
						"d-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m3",
						0
					],
					"destination": [
						"d-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vol",
						0
					],
					"destination": [
						"ex",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ex",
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
						"d-4",
						1
					],
					"destination": [
						"ml",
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
						"ml",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ml",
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
						"d-4",
						2
					],
					"destination": [
						"mr",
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
						"mr",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mr",
						0
					],
					"destination": [
						"dac",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-3",
						0
					],
					"destination": [
						"d-4",
						1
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
						"d-5",
						0
					]
				}
			}
		],
		"autosave": 0
	}
}