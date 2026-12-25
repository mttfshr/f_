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
					"fontface": 0,
					"fontname": "Ableton Sans Medium",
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
					},
					"text": "Sirds",
					"fontsize": 36.0,
					"varname": "autohelp_top_digest[4]"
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
						40.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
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
					},
					"text": "Single-image random-dot stereogram from a depth texture -- autostereogram depth mapping",
					"fontsize": 14.0,
					"linecount": 2,
					"varname": "autohelp_top_digest[3]"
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
						150.0,
						270.0,
						68.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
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
					},
					"text": "External Control Messages\n\ndepth_factor [-0.3 – 0.3]",
					"fontsize": 12.0,
					"linecount": 3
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
						238.0,
						270.0,
						195.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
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
					},
					"text": "References\n\nFormulas: Policarpo, GPU Gems ch. 41.\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_sirds.md\n\nSee docs/f-reference/f_sirds.md. Depth-map\nto autostereogram displacement follows the\nclassic SIRDS technique (Thimbleby et al.);\ndivergence from the GPU Gems convention is\nrecorded in the doc's Open Questions.",
					"fontsize": 12.0,
					"linecount": 16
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
					"id": "d-4",
					"maxclass": "bpatcher",
					"name": "f_sirds.maxpat",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						338.0,
						250.0,
						207.5,
						140.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"varname": "f_sirds"
				}
			},
			{
				"box": {
					"id": "d-5",
					"maxclass": "bpatcher",
					"name": "vs_preview.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						338.0,
						405.0,
						236.0,
						249.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "d-9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						590.0,
						250.0,
						230.0,
						100.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bubble": 1,
					"text": "Noise into in0, a luma depth map into in1. Raise depth, then look past the screen to fuse the strips. The preview is too small for that: view it large with vs_output.",
					"fontsize": 12.0,
					"linecount": 5
				}
			},
			{
				"box": {
					"id": "g-draw",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"patching_rect": [
						338.0,
						24.0,
						50.0,
						22.0
					],
					"outlettype": [
						""
					],
					"text": "r draw"
				}
			},
			{
				"box": {
					"id": "g-tbb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						338.0,
						50.0,
						45.0,
						22.0
					],
					"outlettype": [
						"",
						""
					],
					"text": "t b b"
				}
			},
			{
				"box": {
					"id": "g-count",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"patching_rect": [
						398.0,
						76.0,
						90.0,
						22.0
					],
					"outlettype": [
						"",
						"",
						"",
						""
					],
					"text": "counter 0 999"
				}
			},
			{
				"box": {
					"id": "g-seed",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						398.0,
						102.0,
						85.0,
						22.0
					],
					"outlettype": [
						""
					],
					"text": "prepend seed"
				}
			},
			{
				"box": {
					"id": "pat",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						338.0,
						134.0,
						235.0,
						22.0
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
							560.0,
							320.0
						],
						"boxes": [
							{
								"box": {
									"id": "c",
									"maxclass": "codebox",
									"numinlets": 0,
									"numoutlets": 1,
									"patching_rect": [
										20.0,
										20.0,
										500.0,
										180.0
									],
									"code": "Param seed(0.0);\nblk = floor(norm * dim / vec(78.0, 6.0));\nh = fract(sin(dot(blk + vec(seed * 0.37, seed * 0.11), vec(12.9898, 78.233))) * 43758.5453);\nv = step(0.5, h);\nout1 = vec(v, v, v, 1.0);\n",
									"outlettype": [
										""
									]
								}
							},
							{
								"box": {
									"id": "o",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										220.0,
										40.0,
										22.0
									],
									"text": "out 1"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"c",
										0
									],
									"destination": [
										"o",
										0
									]
								}
							}
						]
					},
					"outlettype": [
						"",
						""
					],
					"text": "jit.gl.pix vsynth @adapt 0 @dim 640 640"
				}
			},
			{
				"box": {
					"id": "dep",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						583.0,
						134.0,
						235.0,
						22.0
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
							560.0,
							320.0
						],
						"boxes": [
							{
								"box": {
									"id": "c",
									"maxclass": "codebox",
									"numinlets": 0,
									"numoutlets": 1,
									"patching_rect": [
										20.0,
										20.0,
										500.0,
										180.0
									],
									"code": "r = length((norm - vec(0.5, 0.5)) * vec(dim.x / dim.y, 1.0));\nv = step(r, 0.25);\nout1 = vec(v, v, v, 1.0);\n",
									"outlettype": [
										""
									]
								}
							},
							{
								"box": {
									"id": "o",
									"maxclass": "newobj",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										220.0,
										40.0,
										22.0
									],
									"text": "out 1"
								}
							}
						],
						"lines": [
							{
								"patchline": {
									"source": [
										"c",
										0
									],
									"destination": [
										"o",
										0
									]
								}
							}
						]
					},
					"outlettype": [
						"",
						""
					],
					"text": "jit.gl.pix vsynth @adapt 0 @dim 640 640"
				}
			},
			{
				"box": {
					"id": "c-pat",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						162.0,
						230.0,
						20.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"linecount": 1,
					"text": "pattern: moving noise"
				}
			},
			{
				"box": {
					"id": "c-dep",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						583.0,
						162.0,
						200.0,
						20.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"linecount": 1,
					"text": "depth: a disc"
				}
			},
			{
				"box": {
					"id": "h-load",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						590.0,
						190.0,
						60.0,
						22.0
					],
					"outlettype": [
						""
					],
					"text": "loadbang"
				}
			},
			{
				"box": {
					"id": "h-del",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						590.0,
						216.0,
						70.0,
						22.0
					],
					"outlettype": [
						""
					],
					"text": "delay 500"
				}
			},
			{
				"box": {
					"id": "h-df",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						665.0,
						216.0,
						115.0,
						22.0
					],
					"outlettype": [
						""
					],
					"text": "depth_factor 0.15"
				}
			},
			{
				"box": {
					"id": "h-out",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						670.0,
						157.0,
						22.0
					],
					"name": "vs_output.maxpat"
				}
			},
			{
				"box": {
					"id": "g-dim",
					"maxclass": "newobj",
					"text": "r dim",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						528.0,
						108.0,
						40.0,
						22.0
					]
				}
			}
		],
		"lines": [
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
						"g-draw",
						0
					],
					"destination": [
						"g-tbb",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"g-draw",
						0
					],
					"destination": [
						"dep",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"g-tbb",
						0
					],
					"destination": [
						"pat",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"g-count",
						0
					],
					"destination": [
						"g-seed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"g-seed",
						0
					],
					"destination": [
						"pat",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"g-tbb",
						1
					],
					"destination": [
						"g-count",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pat",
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
						"dep",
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
						"h-load",
						0
					],
					"destination": [
						"h-del",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"h-del",
						0
					],
					"destination": [
						"h-df",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"h-df",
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
						"d-4",
						0
					],
					"destination": [
						"h-out",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"g-dim",
						0
					],
					"destination": [
						"pat",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"g-dim",
						0
					],
					"destination": [
						"dep",
						0
					]
				}
			}
		],
		"parameters": {
			"inherited_shortname": 1
		},
		"autosave": 0
	}
}
