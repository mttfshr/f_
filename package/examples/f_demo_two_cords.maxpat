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
			1130.0,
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
					"text": "Displacement and vecfields",
					"fontface": 1,
					"fontsize": 20.0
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
						40.0,
						275.0,
						20.0
					],
					"text": "Displacement takes separate x and y maps, so"
				}
			},
			{
				"box": {
					"id": "c6",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						58.0,
						275.0,
						20.0
					],
					"text": "any two can be paired. A vecfield holds"
				}
			},
			{
				"box": {
					"id": "c7",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						76.0,
						275.0,
						20.0
					],
					"text": "both, e.g. a vortex."
				}
			},
			{
				"box": {
					"id": "c8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						94.0,
						275.0,
						20.0
					],
					"text": " "
				}
			},
			{
				"box": {
					"id": "pix9",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						560.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_cords_grid @adapt 0 @dim 640 640 @type char",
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
									"code": "g = abs(fract(norm * 10) - vec(0.5, 0.5));\nline = step(0.44, max(g.x, g.y));\nbase = mix(vec(0.10, 0.20, 0.42, 1.), vec(0.92, 0.55, 0.22, 1.), norm.x);\ncol = mix(base, vec(1., 1., 1., 1.), line);\nout1 = vec(col.x, col.y, col.z, 1.);",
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
					"id": "o10",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						532.0,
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
					"id": "c11",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						138.0,
						160.0,
						140.0,
						20.0
					],
					"text": "Source picture",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview12",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						136.0,
						110.0,
						90.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview12",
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
					"id": "c13",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						6.0,
						220.0,
						20.0
					],
					"text": "X displacement map",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "sideways",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						300.0,
						26.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "sideways",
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
					"id": "m14",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "freq 120, speed 0.05, shape 0.75, bias 50., angle 90",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview15",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						300.0,
						166.0,
						110.0,
						70.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview15",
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
					"id": "c16",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						530.0,
						6.0,
						220.0,
						20.0
					],
					"text": "Y displacement map",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "updown",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						530.0,
						26.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "updown",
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
					"id": "m17",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "freq 120, speed 0.05, shape 0.75, bias 50., angle 0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview18",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						530.0,
						166.0,
						110.0,
						70.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview18",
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
					"id": "displacement",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						276.0,
						163.0,
						119.0
					],
					"name": "vs_displacement.maxpat",
					"varname": "displacement",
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
					"id": "m19",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "kmode 1, mmode 1, xm 0.06, ym 0.06",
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
						193.0,
						278.0,
						178.0,
						20.0
					],
					"text": "Bipolar mode: mid gray is"
				}
			},
			{
				"box": {
					"id": "c21",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						193.0,
						296.0,
						178.0,
						20.0
					],
					"text": "zero offset."
				}
			},
			{
				"box": {
					"id": "c22",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						193.0,
						320.0,
						178.0,
						20.0
					],
					"text": "XM, YM match Warp's Gain."
				}
			},
			{
				"box": {
					"id": "c23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						193.0,
						344.0,
						178.0,
						20.0
					],
					"text": "Edges: this one wraps, Warp"
				}
			},
			{
				"box": {
					"id": "c24",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						193.0,
						362.0,
						178.0,
						20.0
					],
					"text": "clamps and stretches."
				}
			},
			{
				"box": {
					"id": "preview25",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						400.0,
						306.0,
						90.0,
						80.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview25",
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
					"id": "mixer",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 1,
					"patching_rect": [
						497.0,
						276.0,
						102.0,
						111.0
					],
					"name": "vs_rgb_mixer.maxpat",
					"varname": "mixer",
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
					"id": "m26",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "r 1., g 1., b 0.",
					"outlettype": [
						""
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
						607.0,
						278.0,
						120.0,
						20.0
					],
					"text": "Red is x, green is"
				}
			},
			{
				"box": {
					"id": "c28",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						607.0,
						296.0,
						120.0,
						20.0
					],
					"text": "y."
				}
			},
			{
				"box": {
					"id": "warp29",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						400.0,
						400.0,
						116.0,
						70.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp29",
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
					"id": "m30",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "gain 0.06",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview31",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						540.0,
						400.0,
						110.0,
						70.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview31",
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
					"id": "preview32",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						760.0,
						306.0,
						90.0,
						80.0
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
			},
			{
				"box": {
					"id": "vortex",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 1,
					"patching_rect": [
						857.0,
						200.0,
						210.0,
						182.0
					],
					"name": "f_vf_vortex.maxpat",
					"varname": "vortex",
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
					"id": "m33",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						352.0,
						320.0,
						22.0
					],
					"text": "cx 0.5, cy 0.5, convergence 0., curl 0.5, falloff 1.2, curl_amt 0.5",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "lfo",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						1048.0,
						112.0,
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
					"id": "m34",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						380.0,
						320.0,
						22.0
					],
					"text": "waveform 0, freq_range 0, freq 0.05",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c35",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						888.0,
						130.0,
						150.0,
						20.0
					],
					"text": "An LFO on Curl modulates"
				}
			},
			{
				"box": {
					"id": "c36",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						888.0,
						148.0,
						150.0,
						20.0
					],
					"text": "both axes."
				}
			},
			{
				"box": {
					"id": "warp37",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						760.0,
						400.0,
						116.0,
						70.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp37",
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
					"id": "m38",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						408.0,
						320.0,
						22.0
					],
					"text": "gain 0.25",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview39",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						900.0,
						400.0,
						110.0,
						70.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview39",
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
					"id": "c40",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						481.0,
						310.0,
						20.0
					],
					"text": "1. Displacement: one map per axis",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview41",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						502.0,
						340.0,
						210.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview41",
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
					"id": "c42",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						420.0,
						481.0,
						310.0,
						20.0
					],
					"text": "2. The same maps as a vecfield",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview43",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						400.0,
						502.0,
						340.0,
						210.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview43",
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
					"id": "c44",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						780.0,
						481.0,
						310.0,
						20.0
					],
					"text": "3. A vortex vecfield",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview45",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						760.0,
						502.0,
						340.0,
						210.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview45",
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
						780.0,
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
						830.0,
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
						890.0,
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
						890.0,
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
						780.0,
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
						780.0,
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
						"o10",
						0
					],
					"destination": [
						"pix9",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix9",
						0
					],
					"destination": [
						"preview12",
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
						"m14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m14",
						0
					],
					"destination": [
						"sideways",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"sideways",
						0
					],
					"destination": [
						"preview15",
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
						"updown",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"updown",
						0
					],
					"destination": [
						"preview18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview12",
						0
					],
					"destination": [
						"displacement",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview15",
						0
					],
					"destination": [
						"displacement",
						1
					],
					"midpoints": [
						309.5,
						246.0,
						65.5,
						246.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview18",
						0
					],
					"destination": [
						"displacement",
						2
					],
					"midpoints": [
						539.5,
						256.0,
						101.5,
						256.0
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
						"m19",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m19",
						0
					],
					"destination": [
						"displacement",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix9",
						0
					],
					"destination": [
						"preview25",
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
						"m26",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m26",
						0
					],
					"destination": [
						"mixer",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"preview15",
						0
					],
					"destination": [
						"mixer",
						0
					],
					"midpoints": [
						309.5,
						266.0,
						506.5,
						266.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview18",
						0
					],
					"destination": [
						"mixer",
						1
					],
					"midpoints": [
						539.5,
						256.0,
						548.0,
						256.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview25",
						0
					],
					"destination": [
						"warp29",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mixer",
						0
					],
					"destination": [
						"warp29",
						1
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
						"m30",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m30",
						0
					],
					"destination": [
						"warp29",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mixer",
						0
					],
					"destination": [
						"preview31",
						0
					],
					"midpoints": [
						506.5,
						393.0,
						549.5,
						393.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pix9",
						0
					],
					"destination": [
						"preview32",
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
						"m33",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m33",
						0
					],
					"destination": [
						"vortex",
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
						"m34",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m34",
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
						0
					],
					"destination": [
						"vortex",
						4
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview32",
						0
					],
					"destination": [
						"warp37",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vortex",
						0
					],
					"destination": [
						"warp37",
						1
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
						"m38",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m38",
						0
					],
					"destination": [
						"warp37",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vortex",
						0
					],
					"destination": [
						"preview39",
						0
					],
					"midpoints": [
						866.5,
						391.0,
						909.5,
						391.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"displacement",
						0
					],
					"destination": [
						"preview41",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"warp29",
						0
					],
					"destination": [
						"preview43",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"warp37",
						0
					],
					"destination": [
						"preview45",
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
