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
			1460.0,
			1020.0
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
					"text": "Cut, route and combine",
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
					"text": "Watch: four pictures pass through a switchboard that swaps two of them, then get cut into wedges or blended."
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
						72.0,
						200.0,
						20.0
					],
					"text": "Four pictures",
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
						3200.0,
						500.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_route_scene @adapt 0 @dim 640 640 @type char",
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
						3200.0,
						472.0,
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
					"id": "o9",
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
					"id": "o10",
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
					"id": "o11",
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
					"id": "o12",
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
					"id": "313",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						2460.0,
						496.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "313",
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
					"text": "freq 420, angle 0, speed 0.05, shape 1., bias 20.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "pix15",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						3200.0,
						600.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_route_dots @adapt 0 @dim 640 640 @type char",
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
									"code": "Param drift_t(0);\nv = 0;\nc1 = vec(0.5 + 0.28 * cos(drift_t), 0.5 + 0.28 * sin(drift_t));\nc2 = vec(0.5 + 0.2 * cos(2.1 - drift_t * 1.4), 0.5 + 0.2 * sin(2.1 - drift_t * 1.4));\nc3 = vec(0.5 + 0.1 * cos(drift_t * 2.3), 0.5 + 0.33 * sin(drift_t * 0.8));\nv = v + 1 - smoothstep(0.07, 0.075, length(norm - c1));\nv = v + 1 - smoothstep(0.055, 0.06, length(norm - c2));\nv = v + 1 - smoothstep(0.04, 0.045, length(norm - c3));\nv = clamp(v, 0, 1);\nout1 = vec(v, v, v, 1);",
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
					"id": "o16",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						3200.0,
						572.0,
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
					"id": "o17",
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
					"id": "o18",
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
					"id": "o19",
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
					"id": "o20",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2900.0,
						290.0,
						60.0,
						22.0
					],
					"text": "* 0.04",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o21",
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
					"id": "pix22",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						3200.0,
						700.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_route_rings @adapt 0 @dim 640 640 @type char",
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
									"code": "v = step(0.5, fract(length(norm - vec(0.5, 0.5)) * 9));\nout1 = vec(v * 0.95, v * 0.55, 0.15 + 0.4 * (1 - v), 1);",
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
					"id": "o23",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						3200.0,
						672.0,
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
					"id": "preview24",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						140.0,
						120.0,
						140.0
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
					"id": "preview25",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						150.0,
						140.0,
						120.0,
						140.0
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
					"id": "preview26",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						280.0,
						140.0,
						120.0,
						140.0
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
					"id": "preview27",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						410.0,
						140.0,
						120.0,
						140.0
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
						20.0,
						336.0,
						340.0,
						20.0
					],
					"text": "The switchboard (click a square)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "texrouter29",
					"maxclass": "bpatcher",
					"numinlets": 4,
					"numoutlets": 4,
					"patching_rect": [
						20.0,
						360.0,
						213.0,
						130.0
					],
					"name": "f_texrouter.maxpat",
					"varname": "texrouter29",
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
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "t30",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						660.0,
						100.0,
						24.0,
						24.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"int"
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
						688.0,
						102.0,
						130.0,
						20.0
					],
					"text": "swap every 4 s"
				}
			},
			{
				"box": {
					"id": "m32",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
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
					"id": "o33",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						1000.0,
						90.0,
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
					"id": "o34",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"patching_rect": [
						2560.0,
						1000.0,
						80.0,
						22.0
					],
					"text": "counter 0 1",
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
					"id": "o35",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						2650.0,
						1000.0,
						120.0,
						22.0
					],
					"text": "select 0 1",
					"outlettype": [
						"",
						"",
						""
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
						2800.0,
						1000.0,
						160.0,
						22.0
					],
					"text": "0 0, 1 1, 4 1, 5 0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m37",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2970.0,
						1000.0,
						160.0,
						22.0
					],
					"text": "0 1, 1 0, 4 0, 5 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c38",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						500.0,
						340.0,
						20.0
					],
					"text": "Its four outputs",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview39",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						524.0,
						155.0,
						155.0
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
					"id": "preview40",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						185.0,
						524.0,
						155.0,
						155.0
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
					"id": "preview41",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						689.0,
						155.0,
						155.0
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
					"id": "preview42",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						185.0,
						689.0,
						155.0,
						155.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview42",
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
					"id": "splitscreen43",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 2,
					"patching_rect": [
						380.0,
						360.0,
						190.0,
						270.0
					],
					"name": "f_splitscreen.maxpat",
					"varname": "splitscreen43",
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
					"id": "m44",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "split_mode 1, angle1 0., angle2 180., feather_px 2., gap_px 6.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "lfo45",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2460.0,
						192.0,
						200,
						300
					],
					"name": "f_lfo.maxpat",
					"varname": "lfo45",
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
					"id": "o46",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2810.0,
						192.0,
						60.0,
						22.0
					],
					"text": "gate 1 0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o47",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						2810.0,
						220.0,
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
					"id": "o48",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2810.0,
						248.0,
						130.0,
						22.0
					],
					"text": "prepend angle1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m49",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "waveform 0, freq 0.08, curve 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c50",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						336.0,
						340.0,
						20.0
					],
					"text": "Cut into wedges (mode: play this)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview51",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						681.0,
						340.0,
						255.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview51",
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
					"id": "blend52",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						360.0,
						155.0,
						246.0
					],
					"name": "f_blend.maxpat",
					"varname": "blend52",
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
					"id": "m53",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "mode 11",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o54",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						1040.0,
						90.0,
						22.0
					],
					"text": "metro 6000",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o55",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"patching_rect": [
						2560.0,
						1040.0,
						80.0,
						22.0
					],
					"text": "counter 0 3",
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
					"id": "o56",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 5,
					"patching_rect": [
						2650.0,
						1040.0,
						120.0,
						22.0
					],
					"text": "select 0 1 2 3",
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
					"id": "m57",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2800.0,
						1040.0,
						160.0,
						22.0
					],
					"text": "mode 13",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m58",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2970.0,
						1040.0,
						160.0,
						22.0
					],
					"text": "mode 17",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m59",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						3140.0,
						1040.0,
						160.0,
						22.0
					],
					"text": "mode 6",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m60",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						3310.0,
						1040.0,
						160.0,
						22.0
					],
					"text": "mode 11",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c61",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						336.0,
						340.0,
						20.0
					],
					"text": "Two of them blended (mode)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview62",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						650.0,
						340.0,
						255.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview62",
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
					"id": "c63",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						336.0,
						340.0,
						20.0
					],
					"text": "Which input each wedge takes",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview64",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						650.0,
						340.0,
						255.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview64",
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
						"313",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o16",
						0
					],
					"destination": [
						"pix15",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o17",
						0
					],
					"destination": [
						"o18",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o18",
						0
					],
					"destination": [
						"o19",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o19",
						0
					],
					"destination": [
						"o20",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o20",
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
						"o21",
						0
					],
					"destination": [
						"pix15",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o23",
						0
					],
					"destination": [
						"pix22",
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
						"preview24",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"313",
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
						"pix15",
						0
					],
					"destination": [
						"preview26",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix22",
						0
					],
					"destination": [
						"preview27",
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
						"texrouter29",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"313",
						0
					],
					"destination": [
						"texrouter29",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix15",
						0
					],
					"destination": [
						"texrouter29",
						2
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix22",
						0
					],
					"destination": [
						"texrouter29",
						3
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
						"m32",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m32",
						0
					],
					"destination": [
						"t30",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t30",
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
						"o34",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o34",
						0
					],
					"destination": [
						"o35",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o35",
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
						"texrouter29",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o35",
						1
					],
					"destination": [
						"m37",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m37",
						0
					],
					"destination": [
						"texrouter29",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						0
					],
					"destination": [
						"preview39",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						1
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
						"texrouter29",
						2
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
						"texrouter29",
						3
					],
					"destination": [
						"preview42",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						0
					],
					"destination": [
						"splitscreen43",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						1
					],
					"destination": [
						"splitscreen43",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						2
					],
					"destination": [
						"splitscreen43",
						2
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						3
					],
					"destination": [
						"splitscreen43",
						3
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
						"m44",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m44",
						0
					],
					"destination": [
						"splitscreen43",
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
						"m49",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m49",
						0
					],
					"destination": [
						"lfo45",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t30",
						0
					],
					"destination": [
						"o46",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lfo45",
						1
					],
					"destination": [
						"o46",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o46",
						0
					],
					"destination": [
						"o47",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o47",
						0
					],
					"destination": [
						"o48",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o48",
						0
					],
					"destination": [
						"splitscreen43",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"splitscreen43",
						0
					],
					"destination": [
						"preview51",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						0
					],
					"destination": [
						"blend52",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"texrouter29",
						1
					],
					"destination": [
						"blend52",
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
						"m53",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m53",
						0
					],
					"destination": [
						"blend52",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t30",
						0
					],
					"destination": [
						"o54",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o54",
						0
					],
					"destination": [
						"o55",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o55",
						0
					],
					"destination": [
						"o56",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o56",
						0
					],
					"destination": [
						"m57",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m57",
						0
					],
					"destination": [
						"blend52",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o56",
						1
					],
					"destination": [
						"m58",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m58",
						0
					],
					"destination": [
						"blend52",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o56",
						2
					],
					"destination": [
						"m59",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m59",
						0
					],
					"destination": [
						"blend52",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o56",
						3
					],
					"destination": [
						"m60",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m60",
						0
					],
					"destination": [
						"blend52",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"blend52",
						0
					],
					"destination": [
						"preview62",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"splitscreen43",
						1
					],
					"destination": [
						"preview64",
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
