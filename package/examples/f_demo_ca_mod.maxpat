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
			1120.0,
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
					"text": "Automata as modulation",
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
						900.0,
						20.0
					],
					"text": "A rule-based system makes a texture that keeps changing. Here its history modulates two other patches of signal flow."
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
						200.0,
						20.0
					],
					"text": "Seed: a Vsynth oscillator",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "seed",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						96.0,
						178.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "seed",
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
					"text": "freq 100, angle 0, speed 0.08, shape 0., bias 15.",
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
						250.0,
						68.0,
						200.0,
						20.0
					],
					"text": "f_: cellular automaton",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "rulerow",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						250.0,
						96.0,
						122.5,
						185.0
					],
					"name": "f_rulerow.maxpat",
					"varname": "rulerow",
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
					"id": "m8",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "seed 2, rule 18, cells 56, speed 12",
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
						500.0,
						68.0,
						180.0,
						20.0
					],
					"text": "A picture to displace",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "pix10",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						1300.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_ca_mod_scene @adapt 0 @dim 640 640 @type char",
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
					"id": "o11",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						1272.0,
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
					"id": "o12",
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
					"id": "o13",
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
					"id": "o14",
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
					"id": "o15",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2900.0,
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
					"id": "o16",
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
					"id": "preview17",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						500.0,
						96.0,
						150.0,
						130.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview17",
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
					"id": "c18",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						810.0,
						68.0,
						180.0,
						20.0
					],
					"text": "A second picture",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "pix19",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						1500.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_ca_mod_stripes @adapt 0 @dim 640 640 @type char",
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
									"code": "v = step(0.5, fract((norm.x + norm.y) * 7));\ncol = mix(vec(0.03, 0.10, 0.09, 1.), vec(0.75, 0.95, 0.30, 1.), v);\nout1 = vec(col.x, col.y, col.z, 1.);",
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
					"id": "o20",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						1472.0,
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
					"id": "preview21",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						810.0,
						96.0,
						150.0,
						130.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview21",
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
					"id": "displace",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 2,
					"patching_rect": [
						480.0,
						290.0,
						162.0,
						119.0
					],
					"name": "vs_displacement.maxpat",
					"varname": "displace",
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
					"id": "m22",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "xm 0.08, kmode 2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "multiply",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						700.0,
						290.0,
						115.0,
						94.0
					],
					"name": "vs_blendmode_mixer.maxpat",
					"varname": "multiply",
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
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "blend_mode 3, in1 1., in2 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "key",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						920.0,
						290.0,
						139.0,
						71.0
					],
					"name": "vs_luma_key.maxpat",
					"varname": "key",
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
					"id": "m24",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "threshold 0.02, smooth 0.01",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "t25",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						46.0,
						428.0,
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
					"id": "c26",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						74.0,
						430.0,
						130.0,
						20.0
					],
					"text": "spark every 3.5 s"
				}
			},
			{
				"box": {
					"id": "m27",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						352.0,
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
					"id": "o28",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						40.0,
						90.0,
						22.0
					],
					"text": "metro 3500",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m29",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2600.0,
						40.0,
						50.0,
						22.0
					],
					"text": "spark",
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
						2600.0,
						100.0,
						70.0,
						22.0
					],
					"text": "delay 1500",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m31",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2600.0,
						130.0,
						50.0,
						22.0
					],
					"text": "reset",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c32",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.0,
						262.0,
						205.0,
						20.0
					],
					"text": "Each row of cells is made"
				}
			},
			{
				"box": {
					"id": "c33",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.0,
						280.0,
						205.0,
						20.0
					],
					"text": "from the row above by one rule."
				}
			},
			{
				"box": {
					"id": "c34",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.0,
						298.0,
						205.0,
						20.0
					],
					"text": "A spark flips cells where the"
				}
			},
			{
				"box": {
					"id": "c35",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.0,
						316.0,
						205.0,
						20.0
					],
					"text": "oscillator is bright, and the"
				}
			},
			{
				"box": {
					"id": "c36",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.0,
						334.0,
						205.0,
						20.0
					],
					"text": "rule spreads the change."
				}
			},
			{
				"box": {
					"id": "c37",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.0,
						352.0,
						205.0,
						20.0
					],
					"text": "The history is a texture, so"
				}
			},
			{
				"box": {
					"id": "c38",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.0,
						370.0,
						205.0,
						20.0
					],
					"text": "Vsynth modules take it. Here it"
				}
			},
			{
				"box": {
					"id": "c39",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.0,
						388.0,
						205.0,
						20.0
					],
					"text": "shifts one picture, and picks"
				}
			},
			{
				"box": {
					"id": "c40",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						46.0,
						406.0,
						205.0,
						20.0
					],
					"text": "which of two pictures shows."
				}
			},
			{
				"box": {
					"id": "c41",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						694.0,
						230.0,
						20.0
					],
					"text": "Seed",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview42",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						464.0,
						260.0,
						226.0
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
					"id": "c43",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						694.0,
						230.0,
						20.0
					],
					"text": "History",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview44",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						290.0,
						464.0,
						260.0,
						226.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview44",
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
					"id": "c45",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						560.0,
						694.0,
						230.0,
						20.0
					],
					"text": "Displaced by the history",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview46",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						560.0,
						464.0,
						260.0,
						226.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview46",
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
					"id": "c47",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						830.0,
						694.0,
						230.0,
						20.0
					],
					"text": "Masked by the history",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview48",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						830.0,
						464.0,
						260.0,
						226.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview48",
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
						1010.0,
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
						1060.0,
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
						1120.0,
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
						1120.0,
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
						1010.0,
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
						1010.0,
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
						"seed",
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
						"m8",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m8",
						0
					],
					"destination": [
						"rulerow",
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
						"pix10",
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
						"o13",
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
						"o14",
						0
					],
					"destination": [
						"o15",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o15",
						0
					],
					"destination": [
						"o16",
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
						"pix10",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix10",
						0
					],
					"destination": [
						"preview17",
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
						"pix19",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix19",
						0
					],
					"destination": [
						"preview21",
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
						"m22",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m22",
						0
					],
					"destination": [
						"displace",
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
						"multiply",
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
						"m24",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m24",
						0
					],
					"destination": [
						"key",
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
						"t25",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t25",
						0
					],
					"destination": [
						"o28",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o28",
						0
					],
					"destination": [
						"m29",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m29",
						0
					],
					"destination": [
						"rulerow",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lb",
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
						"m31",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m31",
						0
					],
					"destination": [
						"rulerow",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"seed",
						0
					],
					"destination": [
						"rulerow",
						0
					],
					"midpoints": [
						29.5,
						236.0,
						230.0,
						236.0,
						230.0,
						86.0,
						259.5,
						86.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rulerow",
						0
					],
					"destination": [
						"displace",
						1
					],
					"midpoints": [
						259.5,
						256.0,
						525.25,
						256.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rulerow",
						0
					],
					"destination": [
						"multiply",
						1
					],
					"midpoints": [
						259.5,
						256.0,
						805.5,
						256.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview17",
						0
					],
					"destination": [
						"displace",
						0
					],
					"midpoints": [
						509.5,
						246.0,
						489.5,
						246.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview17",
						0
					],
					"destination": [
						"multiply",
						0
					],
					"midpoints": [
						509.5,
						236.0,
						709.5,
						236.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview21",
						0
					],
					"destination": [
						"key",
						1
					],
					"midpoints": [
						819.5,
						246.0,
						1049.5,
						246.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"multiply",
						0
					],
					"destination": [
						"key",
						0
					],
					"midpoints": [
						709.5,
						410.0,
						880.0,
						410.0,
						880.0,
						270.0,
						929.5,
						270.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"seed",
						0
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
						"rulerow",
						0
					],
					"destination": [
						"preview44",
						0
					],
					"midpoints": [
						259.5,
						436.0,
						299.5,
						436.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"displace",
						0
					],
					"destination": [
						"preview46",
						0
					],
					"midpoints": [
						489.5,
						436.0,
						569.5,
						436.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"key",
						0
					],
					"destination": [
						"preview48",
						0
					],
					"midpoints": [
						929.5,
						436.0,
						839.5,
						436.0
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
