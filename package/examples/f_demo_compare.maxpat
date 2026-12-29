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
					"text": "Arrows disagree, lines agree",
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
					"text": "Two ways to record which way an edge runs: an arrow at each pixel, or a line with no head."
				}
			},
			{
				"box": {
					"id": "render",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1000.0,
						8.0,
						97.0,
						147.0
					],
					"name": "vs_render.maxpat",
					"varname": "render",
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
					"id": "m4",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						184.0,
						320.0,
						22.0
					],
					"text": "enable 1",
					"outlettype": [
						""
					]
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
						80.0,
						20.0
					],
					"text": "Bar angle",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "lfo",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						90.0,
						75.0,
						73.5
					],
					"name": "vs_lfo.maxpat",
					"varname": "lfo",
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
					"id": "m6",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "waveform 0, freq_range 0, freq 0.03",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o7",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						6.0,
						172.0,
						110.0,
						22.0
					],
					"text": "scale 0. 1. -25. 25.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o8",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						6.0,
						198.0,
						90.0,
						22.0
					],
					"text": "prepend angle",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "bar",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						120.0,
						90.0,
						190.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "bar",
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
					"id": "m9",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "freq 60, angle 0, speed 0., shape 0.75, bias 50.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "fieldmap10",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						585.0,
						262.0,
						122.5,
						145.0
					],
					"name": "f_vf_fieldmap.maxpat",
					"varname": "fieldmap10",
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
					"id": "m11",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "gain 6., scale 0.02",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "seeds12",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 3,
					"patching_rect": [
						340.0,
						262.0,
						235.0,
						191.0
					],
					"name": "f_vf_seeds.maxpat",
					"varname": "seeds12",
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
						"jit_gl_texture",
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "m13",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "density 0.3, jitter 0., size 0.07, strength 1., mag_weight 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "tensormap14",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						950.0,
						262.0,
						116.0,
						99.0
					],
					"name": "f_tf_tensormap.maxpat",
					"varname": "tensormap14",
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
					"id": "m15",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "strength 300., radius 3.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "glyph16",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						745.0,
						262.0,
						189.0,
						145.0
					],
					"name": "f_tf_glyph.maxpat",
					"varname": "glyph16",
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
					"id": "m17",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						352.0,
						320.0,
						22.0
					],
					"text": "grid 12., glyph_scale 0.8, thickness 0.2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "pix18",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						420.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_arrow2 @adapt 0 @dim 640 640 @type char",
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
									"code": "p = norm - vec(0.5, 0.5);\nshaft = step(abs(p.y), 0.07) * step(-0.42, p.x) * step(p.x, 0.08);\ntip = step(0.08, p.x) * step(p.x, 0.45) * step(abs(p.y), (0.45 - p.x) * 0.75);\nv = clamp(shaft + tip, 0, 1);\nout1 = vec(v, v, v, 1);",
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
					"id": "o19",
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
					"id": "c20",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						140.0,
						300.0,
						190.0,
						20.0
					],
					"text": "A soft bright bar. It gets brighter"
				}
			},
			{
				"box": {
					"id": "c21",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						140.0,
						318.0,
						190.0,
						20.0
					],
					"text": "toward the middle from both sides."
				}
			},
			{
				"box": {
					"id": "c22",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						340.0,
						68.0,
						345.0,
						20.0
					],
					"text": "Fieldmap makes a vecfield. Its arrows point toward brighter,"
				}
			},
			{
				"box": {
					"id": "c23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						340.0,
						86.0,
						345.0,
						20.0
					],
					"text": "so the two sides of the bar get opposite arrows."
				}
			},
			{
				"box": {
					"id": "c24",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						745.0,
						68.0,
						245.0,
						20.0
					],
					"text": "Tensormap makes a tensor field."
				}
			},
			{
				"box": {
					"id": "c25",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						745.0,
						86.0,
						245.0,
						20.0
					],
					"text": "Both sides of the bar get the same line."
				}
			},
			{
				"box": {
					"id": "c26",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						745.0,
						104.0,
						245.0,
						20.0
					],
					"text": "Flat places get no mark."
				}
			},
			{
				"box": {
					"id": "preview27",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						468.0,
						300.0,
						244.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview27",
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
					"id": "c28",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						447.0,
						250.0,
						20.0
					],
					"text": "Texture: how bright",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						360.0,
						447.0,
						250.0,
						20.0
					],
					"text": "Vecfield: which way",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview30",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						340.0,
						468.0,
						340.0,
						244.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview30",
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
					"id": "c31",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						765.0,
						447.0,
						250.0,
						20.0
					],
					"text": "Tensor: along which line",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview32",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						745.0,
						468.0,
						340.0,
						244.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview32",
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
						"m4",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m4",
						0
					],
					"destination": [
						"render",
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
						"m6",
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
						"lfo",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lfo",
						1
					],
					"destination": [
						"o7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o7",
						0
					],
					"destination": [
						"o8",
						0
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
						"m9",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m9",
						0
					],
					"destination": [
						"bar",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o8",
						0
					],
					"destination": [
						"bar",
						0
					],
					"midpoints": [
						15.5,
						224.0,
						115.0,
						224.0,
						115.0,
						80.0,
						129.5,
						80.0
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
						"m11",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m11",
						0
					],
					"destination": [
						"fieldmap10",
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
						"m13",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m13",
						0
					],
					"destination": [
						"seeds12",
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
						"m15",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m15",
						0
					],
					"destination": [
						"tensormap14",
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
						"m17",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m17",
						0
					],
					"destination": [
						"glyph16",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"bar",
						0
					],
					"destination": [
						"fieldmap10",
						0
					],
					"midpoints": [
						129.5,
						246.0,
						594.5,
						246.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"bar",
						0
					],
					"destination": [
						"tensormap14",
						0
					],
					"midpoints": [
						129.5,
						232.0,
						959.5,
						232.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o19",
						0
					],
					"destination": [
						"pix18",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix18",
						0
					],
					"destination": [
						"seeds12",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"fieldmap10",
						0
					],
					"destination": [
						"seeds12",
						1
					],
					"midpoints": [
						594.5,
						422.0,
						580.0,
						422.0,
						580.0,
						250.0,
						403.5,
						250.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tensormap14",
						0
					],
					"destination": [
						"glyph16",
						0
					],
					"midpoints": [
						959.5,
						422.0,
						942.0,
						422.0,
						942.0,
						250.0,
						754.5,
						250.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"bar",
						0
					],
					"destination": [
						"preview27",
						0
					],
					"midpoints": [
						129.5,
						438.0,
						29.5,
						438.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"seeds12",
						0
					],
					"destination": [
						"preview30",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"glyph16",
						0
					],
					"destination": [
						"preview32",
						0
					]
				}
			}
		]
	}
}
