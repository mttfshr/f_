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
			60.0,
			40.0,
			1140.0,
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
					"text": "Custom brush strokes",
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
					"text": "Hatch draws the same tensor field twice: plain, and stamped with a brush picture."
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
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
						2200.0,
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
						2200.0,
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
						72.0,
						200.0,
						20.0
					],
					"text": "The picture",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "pix6",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						140.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_brush_scene @adapt 0 @dim 640 640 @type char",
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
					"id": "o7",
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
					"id": "o8",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						3000.0,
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
					"id": "o9",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						3000.0,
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
					"id": "o10",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"patching_rect": [
						3000.0,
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
					"id": "o11",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						3000.0,
						290.0,
						60.0,
						22.0
					],
					"text": "* 0.03",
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
						3000.0,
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
					"id": "preview13",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						260.0,
						96.0,
						120.0,
						100.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview13",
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
					"id": "c14",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						474.0,
						72.0,
						170.0,
						20.0
					],
					"text": "Which way its edges run",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "tensormap15",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						450.0,
						96.0,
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
						2200.0,
						212.0,
						320.0,
						22.0
					],
					"text": "strength 100., radius 8.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c17",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660.0,
						72.0,
						150.0,
						20.0
					],
					"text": "The brush",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "brush18",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						660.0,
						96.0,
						150,
						86
					],
					"name": "f_brush.maxpat",
					"varname": "brush18",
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
						2200.0,
						240.0,
						320.0,
						22.0
					],
					"text": "brush 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview20",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						660.0,
						262.0,
						120.0,
						130.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview20",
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
					"id": "c21",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						694.0,
						340.0,
						20.0
					],
					"text": "Plain strokes",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "hatch22",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						250.0,
						190.0,
						168.0
					],
					"name": "f_tf_hatch.maxpat",
					"varname": "hatch22",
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
					"id": "m23",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						268.0,
						320.0,
						22.0
					],
					"text": "reach 0.7, grain 0.75, density 0.65, contrast 0.85",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview24",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						464.0,
						340.0,
						226.0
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
					"id": "c25",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						694.0,
						340.0,
						20.0
					],
					"text": "The same strokes, brushed",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "hatch26",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						450.0,
						250.0,
						190.0,
						168.0
					],
					"name": "f_tf_hatch.maxpat",
					"varname": "hatch26",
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
					"id": "m27",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						296.0,
						320.0,
						22.0
					],
					"text": "reach 0.7, grain 0.75, density 0.65, contrast 0.85",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview28",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						400.0,
						464.0,
						340.0,
						226.0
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
					"id": "c29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						850.0,
						72.0,
						130.0,
						20.0
					],
					"text": "Choose a brush",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "m30",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						850.0,
						96.0,
						70.0,
						22.0
					],
					"text": "brush 0",
					"outlettype": [
						""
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
						928.0,
						97.0,
						66.0,
						20.0
					],
					"text": "dot"
				}
			},
			{
				"box": {
					"id": "m32",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						850.0,
						124.0,
						70.0,
						22.0
					],
					"text": "brush 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c33",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						928.0,
						125.0,
						66.0,
						20.0
					],
					"text": "ring"
				}
			},
			{
				"box": {
					"id": "m34",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						850.0,
						152.0,
						70.0,
						22.0
					],
					"text": "brush 2",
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
						928.0,
						153.0,
						66.0,
						20.0
					],
					"text": "square"
				}
			},
			{
				"box": {
					"id": "m36",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						850.0,
						180.0,
						70.0,
						22.0
					],
					"text": "brush 3",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c37",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						928.0,
						181.0,
						66.0,
						20.0
					],
					"text": "diamond"
				}
			},
			{
				"box": {
					"id": "m38",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						850.0,
						208.0,
						70.0,
						22.0
					],
					"text": "brush 4",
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
						928.0,
						209.0,
						66.0,
						20.0
					],
					"text": "cross"
				}
			},
			{
				"box": {
					"id": "m40",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						850.0,
						236.0,
						70.0,
						22.0
					],
					"text": "brush 5",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c41",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						928.0,
						237.0,
						66.0,
						20.0
					],
					"text": "triangle"
				}
			},
			{
				"box": {
					"id": "m42",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						850.0,
						264.0,
						70.0,
						22.0
					],
					"text": "brush 6",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c43",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						928.0,
						265.0,
						66.0,
						20.0
					],
					"text": "bristles"
				}
			},
			{
				"box": {
					"id": "m44",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						850.0,
						292.0,
						70.0,
						22.0
					],
					"text": "brush 7",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c45",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						928.0,
						293.0,
						66.0,
						20.0
					],
					"text": "chalk"
				}
			},
			{
				"box": {
					"id": "c46",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						850.0,
						322.0,
						220.0,
						20.0
					],
					"text": "or drop your own picture on Brush"
				}
			},
			{
				"box": {
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						2600.0,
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
						2650.0,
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
						1910.0,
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
						1910.0,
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
						2600.0,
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
						2600.0,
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
			},
			{
				"box": {
					"id": "e0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						770.0,
						490.0,
						340.0,
						20.0
					],
					"text": "Hatch draws marks along the edge direction."
				}
			},
			{
				"box": {
					"id": "e1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						770.0,
						508.0,
						340.0,
						20.0
					],
					"text": "With nothing on inlet 1 it draws its own stroke."
				}
			},
			{
				"box": {
					"id": "e3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						770.0,
						536.0,
						340.0,
						20.0
					],
					"text": "A picture on inlet 1 is used as the stroke:"
				}
			},
			{
				"box": {
					"id": "e4",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						770.0,
						554.0,
						340.0,
						20.0
					],
					"text": "here one from Brush, or any picture you drop"
				}
			},
			{
				"box": {
					"id": "e5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						770.0,
						572.0,
						340.0,
						20.0
					],
					"text": "on it."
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
						"o7",
						0
					],
					"destination": [
						"pix6",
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
						"o9",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o9",
						0
					],
					"destination": [
						"o10",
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
						"o11",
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
						"o12",
						0
					],
					"destination": [
						"pix6",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix6",
						0
					],
					"destination": [
						"preview13",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pix6",
						0
					],
					"destination": [
						"tensormap15",
						0
					],
					"midpoints": [
						29.5,
						206.0,
						430.0,
						206.0,
						430.0,
						88.0,
						459.5,
						88.0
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
						"brush18",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"brush18",
						0
					],
					"destination": [
						"preview20",
						0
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
						"hatch22",
						0
					],
					"midpoints": [
						459.5,
						216.0,
						29.5,
						216.0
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
						"m23",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m23",
						0
					],
					"destination": [
						"hatch22",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"hatch22",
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
						"tensormap15",
						0
					],
					"destination": [
						"hatch26",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview20",
						0
					],
					"destination": [
						"hatch26",
						1
					],
					"midpoints": [
						669.5,
						398.0,
						650.0,
						398.0,
						650.0,
						238.0,
						630.5,
						238.0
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
						"m27",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m27",
						0
					],
					"destination": [
						"hatch26",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"hatch26",
						0
					],
					"destination": [
						"preview28",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m30",
						0
					],
					"destination": [
						"brush18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m32",
						0
					],
					"destination": [
						"brush18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m34",
						0
					],
					"destination": [
						"brush18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m36",
						0
					],
					"destination": [
						"brush18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m38",
						0
					],
					"destination": [
						"brush18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m40",
						0
					],
					"destination": [
						"brush18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m42",
						0
					],
					"destination": [
						"brush18",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m44",
						0
					],
					"destination": [
						"brush18",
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
