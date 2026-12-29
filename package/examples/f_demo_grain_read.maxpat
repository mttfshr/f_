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
			20.0,
			45.0,
			1110.0,
			720.0
		],
		"gridsize": [
			15.0,
			15.0
		],
		"boxes": [
			{
				"box": {
					"id": "c1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						8.0,
						700.0,
						30.0
					],
					"text": "Edge orientation analysis",
					"fontface": 1,
					"fontsize": 20.0
				}
			},
			{
				"box": {
					"id": "c2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						40.0,
						1060.0,
						20.0
					],
					"text": "Tensormap estimates edge orientation from a picture; Glyph draws one mark per cell."
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						96.0,
						60.0,
						22.0
					],
					"text": "loadbang",
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "del",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						124.0,
						65.0,
						22.0
					],
					"text": "delay 500",
					"outlettype": [
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "c3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						2100.0,
						160.0,
						200.0,
						20.0
					],
					"text": "Opening settings",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						68.0,
						90.0,
						20.0
					],
					"text": "The picture",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "m6",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						110.0,
						68.0,
						60.0,
						22.0
					],
					"text": "shape 0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c7",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						174.0,
						68.0,
						56.0,
						20.0
					],
					"text": "rings"
				}
			},
			{
				"box": {
					"id": "m8",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						240.0,
						68.0,
						60.0,
						22.0
					],
					"text": "shape 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						304.0,
						68.0,
						56.0,
						20.0
					],
					"text": "spokes"
				}
			},
			{
				"box": {
					"id": "rings",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						110.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_rad.maxpat",
					"varname": "rings",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "m10",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "shape 0, freq 450",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c11",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						270.0,
						98.0,
						110.0,
						20.0
					],
					"text": "Grain added",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "mix",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						270.0,
						120.0,
						120.0,
						90.0
					],
					"name": "vs_crssfade.maxpat",
					"varname": "mix",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "m12",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "crossfade 0.025",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "pix13",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						420.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_read_grain @adapt 0 @dim 640 640 @type char",
					"outlettype": [
						"jit_gl_texture",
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
							600.0,
							450.0
						],
						"boxes": [
							{
								"box": {
									"id": "g0",
									"maxclass": "newobj",
									"text": "in 1",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										540.0,
										20.0,
										40.0,
										22.0
									]
								}
							},
							{
								"box": {
									"id": "g1",
									"maxclass": "codebox",
									"code": "v = fract(sin(dot(floor(norm * 160), vec(12.9898, 78.233))) * 43758.5453);\nout1 = vec(v, v, v, 1);",
									"numinlets": 0,
									"numoutlets": 1,
									"outlettype": [
										""
									],
									"patching_rect": [
										20.0,
										20.0,
										500.0,
										300.0
									]
								}
							},
							{
								"box": {
									"id": "g2",
									"maxclass": "newobj",
									"text": "out 1",
									"numinlets": 1,
									"numoutlets": 0,
									"patching_rect": [
										20.0,
										340.0,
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
										"g1",
										0
									],
									"destination": [
										"g2",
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
					"id": "o14",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						392.0,
						50.0,
						22.0
					],
					"text": "r draw",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "tensormap15",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						476.0,
						330.0,
						116.0,
						99.0
					],
					"name": "f_tf_tensormap.maxpat",
					"varname": "tensormap15",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "m16",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "strength 600., radius 8.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "glyph17",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						440.0,
						470.0,
						189.0,
						145.0
					],
					"name": "f_tf_glyph.maxpat",
					"varname": "glyph17",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "m18",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "grid 20., glyph_scale 0.85, thickness 0.25, gate 0.02",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c19",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						440.0,
						70.0,
						400.0,
						20.0
					],
					"text": "Tensormap's Radius sets the averaging area."
				}
			},
			{
				"box": {
					"id": "c20",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						440.0,
						88.0,
						400.0,
						20.0
					],
					"text": "At 0 each pixel is independent; noise dominates."
				}
			},
			{
				"box": {
					"id": "c21",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						440.0,
						106.0,
						400.0,
						20.0
					],
					"text": "Larger values recover the underlying shape."
				}
			},
			{
				"box": {
					"id": "c22",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						440.0,
						150.0,
						330.0,
						20.0
					],
					"text": "Each mark follows the edge. Thinner marks"
				}
			},
			{
				"box": {
					"id": "c23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						440.0,
						168.0,
						330.0,
						20.0
					],
					"text": "mean higher confidence in the orientation."
				}
			},
			{
				"box": {
					"id": "c24",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						440.0,
						186.0,
						330.0,
						20.0
					],
					"text": "A circle means none."
				}
			},
			{
				"box": {
					"id": "c25",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						278.0,
						120.0,
						20.0
					],
					"text": "Input",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview26",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						300.0,
						400.0,
						412.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview26",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "c27",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						710.0,
						278.0,
						160.0,
						20.0
					],
					"text": "Orientation glyphs",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview28",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						690.0,
						300.0,
						400.0,
						412.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview28",
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"outlettype": [
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						1000.0,
						8.0,
						40.0,
						22.0
					],
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rc_msg",
					"maxclass": "message",
					"text": "check",
					"patching_rect": [
						1050.0,
						38.0,
						45.0,
						22.0
					],
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rc_r",
					"maxclass": "newobj",
					"text": "r draw",
					"patching_rect": [
						1110.0,
						8.0,
						45.0,
						22.0
					],
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rc_gate",
					"maxclass": "newobj",
					"text": "gate 1 1",
					"patching_rect": [
						1110.0,
						38.0,
						55.0,
						22.0
					],
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rc_js",
					"maxclass": "newobj",
					"text": "js f_render_check.js",
					"patching_rect": [
						1000.0,
						68.0,
						120.0,
						22.0
					],
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"hidden": 1
				}
			},
			{
				"box": {
					"id": "rc_pc",
					"maxclass": "newobj",
					"text": "pcontrol",
					"patching_rect": [
						1000.0,
						98.0,
						55.0,
						22.0
					],
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"hidden": 1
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
						"del",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"del",
						0
					],
					"destination": [
						"m10",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m10",
						0
					],
					"destination": [
						"rings",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m6",
						0
					],
					"destination": [
						"rings",
						0
					],
					"midpoints": [
						119.5,
						100.0,
						29.5,
						100.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m8",
						0
					],
					"destination": [
						"rings",
						0
					],
					"midpoints": [
						249.5,
						100.0,
						29.5,
						100.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"del",
						0
					],
					"destination": [
						"m12",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m12",
						0
					],
					"destination": [
						"mix",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rings",
						0
					],
					"destination": [
						"mix",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o14",
						0
					],
					"destination": [
						"pix13",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix13",
						0
					],
					"destination": [
						"mix",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"del",
						0
					],
					"destination": [
						"m16",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m16",
						0
					],
					"destination": [
						"tensormap15",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"del",
						0
					],
					"destination": [
						"m18",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m18",
						0
					],
					"destination": [
						"glyph17",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mix",
						0
					],
					"destination": [
						"tensormap15",
						0
					],
					"midpoints": [
						279.5,
						270.0,
						485.5,
						270.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tensormap15",
						0
					],
					"destination": [
						"glyph17",
						0
					],
					"midpoints": [
						485.5,
						450.0,
						449.5,
						450.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mix",
						0
					],
					"destination": [
						"preview26",
						0
					],
					"midpoints": [
						279.5,
						256.0,
						29.5,
						256.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"glyph17",
						0
					],
					"destination": [
						"preview28",
						0
					],
					"midpoints": [
						449.5,
						630.0,
						660.0,
						630.0,
						660.0,
						286.0,
						699.5,
						286.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"del",
						0
					],
					"destination": [
						"rc_t",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_t",
						1
					],
					"destination": [
						"rc_msg",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_msg",
						0
					],
					"destination": [
						"rc_js",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_t",
						0
					],
					"destination": [
						"rc_gate",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_r",
						0
					],
					"destination": [
						"rc_gate",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_gate",
						0
					],
					"destination": [
						"rc_js",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rc_js",
						0
					],
					"destination": [
						"rc_pc",
						0
					],
					"hidden": 1
				}
			}
		]
	}
}
