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
			1500.0,
			930.0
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
					"text": "One pendulum, many knobs",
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
					"text": "Watch: one swinging double pendulum turns several controls at once, never quite repeating."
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
						450.0,
						72.0,
						340.0,
						20.0
					],
					"text": "The pendulum (play this)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "lfo6",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						450.0,
						96.0,
						200,
						336
					],
					"name": "f_pendulum_lfo.maxpat",
					"varname": "lfo6",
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
					"id": "m7",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "energy 0.85",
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
					"numoutlets": 4,
					"patching_rect": [
						2460.0,
						120.0,
						130.0,
						22.0
					],
					"text": "unpack 0. 0. 0. 0.",
					"outlettype": [
						"",
						"",
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "quasi9",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						20.0,
						360.0,
						153.0,
						191.0
					],
					"name": "f_quasi.maxpat",
					"varname": "quasi9",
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
					"id": "m10",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "density 3., bands 3., waves 5.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o11",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						150.0,
						160.0,
						22.0
					],
					"text": "scale 0. 1. 0.0 180.0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o12",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2640.0,
						150.0,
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
					"id": "o13",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						180.0,
						160.0,
						22.0
					],
					"text": "scale 0. 1. 1.2 3.0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o14",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2640.0,
						180.0,
						90.0,
						22.0
					],
					"text": "prepend density",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c15",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						336.0,
						340.0,
						20.0
					],
					"text": "Turns and zooms a lattice",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview16",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						572.0,
						340.0,
						330.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview16",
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
					"id": "317",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						2500.0,
						300.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "317",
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
					"id": "m18",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "freq 420, angle 0, speed 0.05, shape 1., bias 20.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "warp19",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						380.0,
						436.0,
						116.0,
						70.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp19",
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
					"id": "m20",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "gain 0.1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o21",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						210.0,
						160.0,
						22.0
					],
					"text": "scale 0. 1. 0.08 0.35",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o22",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2640.0,
						210.0,
						90.0,
						22.0
					],
					"text": "prepend gain",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						510.0,
						340.0,
						20.0
					],
					"text": "Pushes and pulls bars",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview24",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						572.0,
						340.0,
						330.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview24",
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
					"id": "processor25",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						360.0,
						150.0,
						120.0
					],
					"name": "f_hue_processor.maxpat",
					"varname": "processor25",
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
					"id": "pix27",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						140.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_mod_scene @adapt 0 @dim 640 640 @type char",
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
									"code": "Param drift_t(0);\np = norm - vec(0.5, 0.5);\nbg = mix(vec(0.08, 0.10, 0.28, 1.), vec(0.95, 0.80, 0.55, 1.), norm.y);\nc1 = vec(0.5 + 0.22 * cos(drift_t), 0.42 + 0.18 * sin(drift_t * 1.3));\nc2 = vec(0.5 + 0.25 * cos(drift_t * 0.7 + 2.5), 0.55 + 0.22 * sin(drift_t * 0.9 + 1.));\nc3 = vec(0.5 + 0.2 * cos(drift_t * 1.1 + 4.), 0.5 + 0.25 * sin(drift_t * 0.6 + 3.));\nd1 = length(norm - c1);\nd2 = length(norm - c2);\nd3 = length(norm - c3);\nball = clamp(1.25 - d1 / 0.2, 0, 1);\ncol = mix(bg, vec(0.9, 0.16, 0.12, 1.) * (0.55 + 0.75 * ball), 1 - smoothstep(0.195, 0.2, d1));\nring = 0.5 + 0.5 * sin(d2 * 120);\ncol = mix(col, mix(vec(0.02, 0.35, 0.45, 1.), vec(0.3, 0.9, 0.75, 1.), step(0.5, ring)), 1 - smoothstep(0.165, 0.17, d2));\ncol = mix(col, vec(0.98, 0.83, 0.1, 1.) * (1.2 - d3 * 3), 1 - smoothstep(0.125, 0.13, d3));\nout1 = vec(col.x, col.y, col.z, 1.);",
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
					"id": "o28",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						112.0,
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
					"id": "o29",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2900.0,
						200.0,
						70.0,
						22.0
					],
					"text": "loadmess 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o30",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2900.0,
						230.0,
						70.0,
						22.0
					],
					"text": "metro 33",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o31",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"patching_rect": [
						2900.0,
						260.0,
						70.0,
						22.0
					],
					"text": "counter",
					"outlettype": [
						"",
						"",
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "o32",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2900.0,
						290.0,
						60.0,
						22.0
					],
					"text": "* 0.02",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o33",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2900.0,
						320.0,
						70.0,
						22.0
					],
					"text": "prepend param drift_t",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c34",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						72.0,
						200.0,
						20.0
					],
					"text": "A picture",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview35",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						260.0,
						96.0,
						156.0,
						174.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview35",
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
					"id": "m36",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "hue_center 180., hue_lower 180., hue_upper 180.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o37",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						240.0,
						160.0,
						22.0
					],
					"text": "scale 0. 1. -180.0 180.0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o38",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2640.0,
						240.0,
						90.0,
						22.0
					],
					"text": "prepend hue_shift",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c39",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						336.0,
						340.0,
						20.0
					],
					"text": "Turns the colors of a picture",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview40",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						572.0,
						340.0,
						330.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview40",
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
					"id": "mxh",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						72.0,
						400.0,
						20.0
					],
					"text": "Patch bay: drag a cell (A = first arm, B = second)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "matrix",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 3,
					"patching_rect": [
						1100.0,
						96.0,
						230.0,
						150.0
					],
					"name": "f_util_matrix_2.maxpat",
					"varname": "matrix",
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
					"id": "mxp",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						500.0,
						320.0,
						22.0
					],
					"text": "params gain hue_shift angle density",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxr",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 5,
					"patching_rect": [
						2100.0,
						900.0,
						220.0,
						22.0
					],
					"text": "route angle density gain hue_shift",
					"outlettype": [
						"",
						"",
						"",
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "mxu0",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2100.0,
						930.0,
						80.0,
						22.0
					],
					"text": "unpack 0 0.",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "mxa0",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						960.0,
						40.0,
						22.0
					],
					"text": "+ 2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxc0",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						988.0,
						70.0,
						22.0
					],
					"text": "minimum 3",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxs0",
					"maxclass": "newobj",
					"numinlets": 4,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						1016.0,
						70.0,
						22.0
					],
					"text": "switch 3 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxv0",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2160.0,
						960.0,
						50.0,
						22.0
					],
					"text": "abs 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxm0",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						1044.0,
						40.0,
						22.0
					],
					"text": "* 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxu1",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2220.0,
						930.0,
						80.0,
						22.0
					],
					"text": "unpack 0 0.",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "mxa1",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2220.0,
						960.0,
						40.0,
						22.0
					],
					"text": "+ 2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxc1",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2220.0,
						988.0,
						70.0,
						22.0
					],
					"text": "minimum 3",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxs1",
					"maxclass": "newobj",
					"numinlets": 4,
					"numoutlets": 1,
					"patching_rect": [
						2220.0,
						1016.0,
						70.0,
						22.0
					],
					"text": "switch 3 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxv1",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2280.0,
						960.0,
						50.0,
						22.0
					],
					"text": "abs 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxm1",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2220.0,
						1044.0,
						40.0,
						22.0
					],
					"text": "* 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxu2",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2340.0,
						930.0,
						80.0,
						22.0
					],
					"text": "unpack 0 0.",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "mxa2",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2340.0,
						960.0,
						40.0,
						22.0
					],
					"text": "+ 2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxc2",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2340.0,
						988.0,
						70.0,
						22.0
					],
					"text": "minimum 3",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxs2",
					"maxclass": "newobj",
					"numinlets": 4,
					"numoutlets": 1,
					"patching_rect": [
						2340.0,
						1016.0,
						70.0,
						22.0
					],
					"text": "switch 3 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxv2",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2400.0,
						960.0,
						50.0,
						22.0
					],
					"text": "abs 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxm2",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2340.0,
						1044.0,
						40.0,
						22.0
					],
					"text": "* 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxu3",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2460.0,
						930.0,
						80.0,
						22.0
					],
					"text": "unpack 0 0.",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "mxa3",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						960.0,
						40.0,
						22.0
					],
					"text": "+ 2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxc3",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						988.0,
						70.0,
						22.0
					],
					"text": "minimum 3",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxs3",
					"maxclass": "newobj",
					"numinlets": 4,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						1016.0,
						70.0,
						22.0
					],
					"text": "switch 3 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxv3",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2520.0,
						960.0,
						50.0,
						22.0
					],
					"text": "abs 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mxm3",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						1044.0,
						40.0,
						22.0
					],
					"text": "* 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vyh",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						336.0,
						400.0,
						20.0
					],
					"text": "Vary: new band count every 4 s (amt: play this)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "vary",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 8,
					"patching_rect": [
						1100.0,
						360.0,
						372.0,
						488.0
					],
					"name": "f_util_vary.maxpat",
					"varname": "vary",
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
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "vyb",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						528.0,
						320.0,
						22.0
					],
					"text": "bands 3.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vyr",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						556.0,
						320.0,
						22.0
					],
					"text": "row 1 bands 1 6 40 100 0 0 0 u bi",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vyl",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						600.0,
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
					"id": "vym",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						630.0,
						70.0,
						22.0
					],
					"text": "metro 4000",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vyg",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						660.0,
						50.0,
						22.0
					],
					"text": "roll",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vyd",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2180.0,
						600.0,
						70.0,
						22.0
					],
					"text": "delay 2000",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vy1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2180.0,
						630.0,
						30.0,
						22.0
					],
					"text": "1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						960.0,
						96.0,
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
						1010.0,
						126.0,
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
						1070.0,
						96.0,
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
						1070.0,
						126.0,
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
						960.0,
						156.0,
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
						960.0,
						186.0,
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
						"m7",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m7",
						0
					],
					"destination": [
						"lfo6",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lfo6",
						2
					],
					"destination": [
						"o8",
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
						"quasi9",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o11",
						0
					],
					"destination": [
						"o12",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o13",
						0
					],
					"destination": [
						"o14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"quasi9",
						0
					],
					"destination": [
						"preview16",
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
						"317",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"quasi9",
						1
					],
					"destination": [
						"warp19",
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
						"m20",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m20",
						0
					],
					"destination": [
						"warp19",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o21",
						0
					],
					"destination": [
						"o22",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o22",
						0
					],
					"destination": [
						"warp19",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"warp19",
						0
					],
					"destination": [
						"preview24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o28",
						0
					],
					"destination": [
						"pix27",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o29",
						0
					],
					"destination": [
						"o30",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o30",
						0
					],
					"destination": [
						"o31",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o31",
						0
					],
					"destination": [
						"o32",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o32",
						0
					],
					"destination": [
						"o33",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o33",
						0
					],
					"destination": [
						"pix27",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix27",
						0
					],
					"destination": [
						"preview35",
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
						"m36",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m36",
						0
					],
					"destination": [
						"processor25",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o37",
						0
					],
					"destination": [
						"o38",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o38",
						0
					],
					"destination": [
						"processor25",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"processor25",
						0
					],
					"destination": [
						"preview40",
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
						"mxp",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxp",
						0
					],
					"destination": [
						"matrix",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"317",
						0
					],
					"destination": [
						"matrix",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix27",
						0
					],
					"destination": [
						"matrix",
						2
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"matrix",
						1
					],
					"destination": [
						"warp19",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"matrix",
						2
					],
					"destination": [
						"processor25",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"matrix",
						0
					],
					"destination": [
						"mxr",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxr",
						0
					],
					"destination": [
						"mxu0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxu0",
						1
					],
					"destination": [
						"mxv0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxv0",
						0
					],
					"destination": [
						"mxm0",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxu0",
						0
					],
					"destination": [
						"mxa0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxa0",
						0
					],
					"destination": [
						"mxc0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxc0",
						0
					],
					"destination": [
						"mxs0",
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
						"mxs0",
						1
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
						"mxs0",
						2
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o8",
						1
					],
					"destination": [
						"mxs0",
						3
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxs0",
						0
					],
					"destination": [
						"mxm0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxm0",
						0
					],
					"destination": [
						"o11",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxr",
						1
					],
					"destination": [
						"mxu1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxu1",
						1
					],
					"destination": [
						"mxv1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxv1",
						0
					],
					"destination": [
						"mxm1",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxu1",
						0
					],
					"destination": [
						"mxa1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxa1",
						0
					],
					"destination": [
						"mxc1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxc1",
						0
					],
					"destination": [
						"mxs1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o8",
						1
					],
					"destination": [
						"mxs1",
						1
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
						"mxs1",
						2
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o8",
						1
					],
					"destination": [
						"mxs1",
						3
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxs1",
						0
					],
					"destination": [
						"mxm1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxm1",
						0
					],
					"destination": [
						"o13",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxr",
						2
					],
					"destination": [
						"mxu2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxu2",
						1
					],
					"destination": [
						"mxv2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxv2",
						0
					],
					"destination": [
						"mxm2",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxu2",
						0
					],
					"destination": [
						"mxa2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxa2",
						0
					],
					"destination": [
						"mxc2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxc2",
						0
					],
					"destination": [
						"mxs2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o8",
						2
					],
					"destination": [
						"mxs2",
						1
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
						"mxs2",
						2
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o8",
						1
					],
					"destination": [
						"mxs2",
						3
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxs2",
						0
					],
					"destination": [
						"mxm2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxm2",
						0
					],
					"destination": [
						"o21",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxr",
						3
					],
					"destination": [
						"mxu3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxu3",
						1
					],
					"destination": [
						"mxv3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxv3",
						0
					],
					"destination": [
						"mxm3",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxu3",
						0
					],
					"destination": [
						"mxa3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxa3",
						0
					],
					"destination": [
						"mxc3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxc3",
						0
					],
					"destination": [
						"mxs3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o8",
						3
					],
					"destination": [
						"mxs3",
						1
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
						"mxs3",
						2
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o8",
						1
					],
					"destination": [
						"mxs3",
						3
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxs3",
						0
					],
					"destination": [
						"mxm3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mxm3",
						0
					],
					"destination": [
						"o37",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o12",
						0
					],
					"destination": [
						"vary",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o14",
						0
					],
					"destination": [
						"vary",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vary",
						0
					],
					"destination": [
						"quasi9",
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
						"vyb",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vyb",
						0
					],
					"destination": [
						"vary",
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
						"vyr",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vyr",
						0
					],
					"destination": [
						"vary",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vyl",
						0
					],
					"destination": [
						"vyd",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vyd",
						0
					],
					"destination": [
						"vy1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vy1",
						0
					],
					"destination": [
						"vym",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vym",
						0
					],
					"destination": [
						"vyg",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vyg",
						0
					],
					"destination": [
						"vary",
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
