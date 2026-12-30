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
			780.0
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
					"text": "Matrix",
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
					"text": "A patch bay for modulation: drag a cell to say which of two sources moves which control",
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
						95.0
					],
					"text": "External Control Messages\n\n(inlet 0)\nparams <name> <name> ...  [up to 16]\nbypass [0 / 1]",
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
					"id": "i-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						254.0,
						270.0,
						129.0
					],
					"text": "In 0: messages. In 1, 2: source textures A\nand B.\nOut 0: assignments. Outs 1, 2: the\nsources.\nOne source per param; amount -1 to 1.\nThe consumer must take these messages:\nmost f_ modules do not yet.",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"linecount": 7,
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
						397.0,
						270.0,
						106.0
					],
					"text": "References\n\nDesigned in development. A router, not a\nmixer.\nFull notes:\ndocs/f-reference/f_util_matrix_2.md",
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
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						338.0,
						220.0,
						230.0,
						120.0
					],
					"name": "f_util_matrix_2.maxpat",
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
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						2.0,
						60.0,
						22.0
					],
					"text": "loadbang",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "par",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						30.0,
						70.0,
						36.0
					],
					"text": "params density angle",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "src1",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						420.0,
						56.0,
						190.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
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
					"id": "pv1",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						420.0,
						400.0,
						190.0,
						140.0
					],
					"name": "vs_preview.maxpat",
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
					"id": "src2",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						620.0,
						56.0,
						190.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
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
					"id": "pv2",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						620.0,
						400.0,
						190.0,
						140.0
					],
					"name": "vs_preview.maxpat",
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
					"id": "c-a",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						420.0,
						32.0,
						190.0,
						22.0
					],
					"text": "source A (column A)",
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
					"id": "c-b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						620.0,
						32.0,
						190.0,
						22.0
					],
					"text": "source B (column B)",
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
					"id": "c-o",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						420.0,
						548.0,
						400.0,
						22.0
					],
					"text": "outs 1 and 2: the sources, passed through",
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
					"id": "rt",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						338.0,
						590.0,
						130.0,
						22.0
					],
					"text": "route density angle",
					"outlettype": [
						"",
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "ps0",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						626.0,
						70.0,
						22.0
					],
					"text": "prepend set",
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
						656.0,
						110.0,
						22.0
					],
					"text": "",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c-density",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						684.0,
						150.0,
						22.0
					],
					"text": "density: source, amount",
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
					"id": "ps1",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						500.0,
						626.0,
						70.0,
						22.0
					],
					"text": "prepend set",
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
						500.0,
						656.0,
						110.0,
						22.0
					],
					"text": "",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c-angle",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500.0,
						684.0,
						150.0,
						22.0
					],
					"text": "angle: source, amount",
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
					"id": "c-u",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						716.0,
						480.0,
						58.0
					],
					"text": "Drag a cell up or down. Column C has no source\nhere: leave it. Out 0 sends <param> <source> <amount>;\nroute it by name to whatever should use it.",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"linecount": 3,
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
						765.0
					]
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"lb",
						0
					],
					"destination": [
						"par",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"par",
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
						"src1",
						0
					],
					"destination": [
						"d-4",
						1
					],
					"midpoints": [
						429.5,
						200.0,
						453.0,
						200.0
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
						"pv1",
						0
					],
					"midpoints": [
						453.0,
						370.0,
						429.5,
						370.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"src2",
						0
					],
					"destination": [
						"d-4",
						2
					],
					"midpoints": [
						629.5,
						200.0,
						558.5,
						200.0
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
						"pv2",
						0
					],
					"midpoints": [
						558.5,
						360.0,
						629.5,
						360.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt",
						0
					],
					"destination": [
						"ps0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ps0",
						0
					],
					"destination": [
						"m0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt",
						1
					],
					"destination": [
						"ps1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ps1",
						0
					],
					"destination": [
						"m1",
						0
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
						"rt",
						0
					]
				}
			}
		]
	}
}
