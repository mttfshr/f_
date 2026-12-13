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
					"text": "Timemap",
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
						62.0
					],
					"text": "Every pixel picks its own moment: a second texture decides how far back in time each part of the picture is. For slit scans and time displacement.",
					"fontsize": 14.0,
					"varname": "autohelp_top_digest[3]",
					"linecount": 3,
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
						155.0,
						270.0,
						125.0
					],
					"text": "External Control Messages\n\ndepth [0 \u2013 120]\noffset [0 \u2013 120]\ninterp [0 Step / 1 Blend]\nfreeze [0 / 1]\nreset",
					"linecount": 7,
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
						320.0,
						270.0,
						255.0
					],
					"text": "References\n\nFrame ring after Cycling '74's jit.fx.tp.delay and tp.warp.\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_timemap.md\n\nSlit scan and time displacement -- established\ntechniques, no single source.\n\nThe stored-frame ring follows Cycling '74's\njit.fx.tp.delay, the map copy\njit.fx.tp.warp; the read shader is original.\nSee docs/f-reference/f_timemap.md.",
					"fontsize": 12.0,
					"linecount": 18,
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
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "d-3",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_sources_main.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						338.0,
						23.75,
						296.4,
						125.5
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "d-4",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_timemap.maxpat",
					"numinlets": 2,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						338.0,
						200.0,
						150.0,
						120.0
					],
					"viewvisibility": 1,
					"varname": "f_timemap"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "d-5",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_preview.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						338.0,
						345.0,
						236.0,
						249.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "d-9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						590.0,
						330.0,
						240.0,
						240.0
					],
					"text": "Inlet 0: any picture or video. Outlet 0\ngoes on down the chain like any texture.\n\nInlet 1: the time map. Black shows now,\nwhite shows Depth frames ago. Here a\nramp makes a slit scan; try noise,\nshapes or another video.\n\nFreeze, then sweep Offset to move\nthrough the stored frames.\n\nDelay is counted in frames, so it\nfollows the source's frame rate.",
					"fontsize": 12.0,
					"linecount": 14,
					"bubble": 1
				}
			},
			{
				"box": {
					"id": "d-20",
					"maxclass": "newobj",
					"text": "r draw",
					"patching_rect": [
						520.0,
						168.0,
						45.0,
						22.0
					],
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "d-21",
					"maxclass": "newobj",
					"text": "jit.gl.pix vsynth @adapt 0 @dim 640 640",
					"patching_rect": [
						520.0,
						205.0,
						235.0,
						22.0
					],
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patcher": {
						"fileversion": 1,
						"appversion": {
							"major": 9,
							"minor": 1,
							"revision": 4,
							"architecture": "x64",
							"modernui": 1
						},
						"classnamespace": "jit.gen",
						"rect": [
							100.0,
							100.0,
							620.0,
							540.0
						],
						"boxes": [
							{
								"box": {
									"id": "in-1",
									"maxclass": "newobj",
									"text": "in 1",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22.0,
										20.0,
										34.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "codebox",
									"maxclass": "codebox",
									"code": "// left-to-right ramp; in1 only paces the render\nout1 = vec(norm.x, norm.x, norm.x, 1) + in1 * 0;\n",
									"fontface": 0,
									"fontname": "<Monospaced>",
									"fontsize": 12.0,
									"numinlets": 1,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										22.0,
										60.0,
										560.0,
										400.0
									]
								}
							},
							{
								"box": {
									"id": "out-1",
									"maxclass": "newobj",
									"text": "out 1",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										22.0,
										480.0,
										40.0,
										22.0
									]
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"in-1",
										0
									],
									"destination": [
										"codebox",
										0
									]
								}
							},
							{
								"patchline": {
									"source": [
										"codebox",
										0
									],
									"destination": [
										"out-1",
										0
									]
								}
							}
						]
					}
				}
			},
			{
				"box": {
					"id": "d-22",
					"maxclass": "comment",
					"text": "ramp (the time map)",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"patching_rect": [
						520.0,
						232.0,
						160.0,
						21.0
					],
					"numinlets": 1,
					"numoutlets": 0
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"destination": [
						"d-4",
						0
					],
					"source": [
						"d-3",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"d-5",
						0
					],
					"source": [
						"d-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-20",
						0
					],
					"destination": [
						"d-21",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-21",
						0
					],
					"destination": [
						"d-4",
						1
					]
				}
			}
		],
		"parameters": {
			"d-4::obj-20": [
				"depth",
				"depth",
				0
			],
			"d-4::obj-23": [
				"offset",
				"offset",
				0
			],
			"d-4::obj-26": [
				"interp",
				"interp",
				0
			],
			"d-4::obj-29": [
				"freeze",
				"freeze",
				0
			],
			"parameterbanks": {
				"0": {
					"index": 0,
					"name": "",
					"parameters": [
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-"
					],
					"buttons": [
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-",
						"-"
					]
				}
			},
			"inherited_shortname": 1
		},
		"autosave": 0
	}
}