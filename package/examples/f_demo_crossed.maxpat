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
			990.0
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
					"text": "Crossed wires",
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
					"text": "All three travel down the same kind of patch cord, so Max lets you plug any of them into any inlet. Nothing errors. Each inlet just reads the channels its own way."
				}
			},
			{
				"box": {
					"id": "render",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						960.0,
						96.0,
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
						70.0,
						900.0,
						20.0
					],
					"text": "Texture:  red, green, blue are a color. A module usually reads the brightness."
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
						90.0,
						900.0,
						20.0
					],
					"text": "Vecfield:  red = how far right, green = how far down. 0.5 is zero, black is a full push up and left. Blue is not used."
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
						110.0,
						900.0,
						20.0
					],
					"text": "Tensor, outlet 0:  red = across-strength, green = tilt (0.5 is none), blue = up-and-down strength. All zero where the picture is flat."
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
						130.0,
						900.0,
						20.0
					],
					"text": "Tensor, outlet 1:  red, green = the line's angle, doubled. Blue = how strong, alpha = how sure."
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
						420.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_bands @adapt 0 @dim 640 640 @type char",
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
									"code": "v = step(0.3333, norm.x) * 0.5 + step(0.6667, norm.x) * 0.5;\nout1 = vec(v, v, v, 1);",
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
					"id": "pix11",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						560.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_disc @adapt 0 @dim 640 640 @type char",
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
									"code": "p = norm - vec(0.5, 0.5);\nv = 1 - smoothstep(0.24, 0.32, length(p));\nout1 = vec(v, v, v, 1);",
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
					"id": "o12",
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
					"id": "pix13",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						700.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_grid2 @adapt 0 @dim 640 640 @type char",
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
					"id": "o14",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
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
					"id": "vortex",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						850.0,
						196.0,
						198.0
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
					"id": "m15",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "cx 0.5, cy 0.5, convergence 0., curl 1., falloff 1.2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "warp16",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						360.0,
						78.0,
						90.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp16",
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
					"text": "gain 0.2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "halftone18",
					"maxclass": "bpatcher",
					"numinlets": 4,
					"numoutlets": 4,
					"patching_rect": [
						380.0,
						360.0,
						290.0,
						177.0
					],
					"name": "f_halftone.maxpat",
					"varname": "halftone18",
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
					"id": "glyph19",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						360.0,
						190.0,
						148.0
					],
					"name": "f_tf_glyph.maxpat",
					"varname": "glyph19",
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
					"id": "m20",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "grid 11., glyph_scale 0.75, thickness 0.2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "tensormap21",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						1100.0,
						154.0,
						97.0
					],
					"name": "f_tf_tensormap.maxpat",
					"varname": "tensormap21",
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
						296.0,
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
					"id": "warp23",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						1100.0,
						360.0,
						78.0,
						90.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp23",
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
					"text": "gain 0.2",
					"outlettype": [
						""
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
						20.0,
						230.0,
						340.0,
						20.0
					],
					"text": "Texture into a vecfield inlet",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c26",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						254.0,
						340.0,
						20.0
					],
					"text": "It is read as arrows: red is sideways,"
				}
			},
			{
				"box": {
					"id": "c27",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						272.0,
						340.0,
						20.0
					],
					"text": "green is up and down. A gray picture"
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
						290.0,
						340.0,
						20.0
					],
					"text": "can only push diagonally. Black is a full"
				}
			},
			{
				"box": {
					"id": "c29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						308.0,
						340.0,
						20.0
					],
					"text": "push up and left; mid gray does nothing."
				}
			},
			{
				"box": {
					"id": "preview30",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						600.0,
						340.0,
						300.0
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
						380.0,
						230.0,
						340.0,
						20.0
					],
					"text": "Vecfield into a picture inlet",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c32",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						254.0,
						340.0,
						20.0
					],
					"text": "It is taken as a color picture."
				}
			},
			{
				"box": {
					"id": "c33",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						272.0,
						340.0,
						20.0
					],
					"text": "It works, but the colors are directions,"
				}
			},
			{
				"box": {
					"id": "c34",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						290.0,
						340.0,
						20.0
					],
					"text": "not anything you chose."
				}
			},
			{
				"box": {
					"id": "preview35",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						600.0,
						340.0,
						300.0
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
					"id": "c36",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						230.0,
						340.0,
						20.0
					],
					"text": "Vecfield into a tensor inlet",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c37",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						254.0,
						340.0,
						20.0
					],
					"text": "It draws lines that look sensible"
				}
			},
			{
				"box": {
					"id": "c38",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						272.0,
						340.0,
						20.0
					],
					"text": "and are not the field's directions."
				}
			},
			{
				"box": {
					"id": "preview39",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						600.0,
						340.0,
						300.0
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
						1100.0,
						230.0,
						340.0,
						20.0
					],
					"text": "Tensor into a vecfield inlet",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c41",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						254.0,
						340.0,
						20.0
					],
					"text": "It pushes the wrong way. Where the"
				}
			},
			{
				"box": {
					"id": "c42",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						272.0,
						340.0,
						20.0
					],
					"text": "picture is flat, outlet 0 is all zeros,"
				}
			},
			{
				"box": {
					"id": "c43",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						290.0,
						340.0,
						20.0
					],
					"text": "which reads as a full push left."
				}
			},
			{
				"box": {
					"id": "preview44",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						600.0,
						340.0,
						300.0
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
						20.0,
						930.0,
						700.0,
						20.0
					],
					"text": "To turn a tensor into a vecfield on purpose, use f_tf_axisflow on outlet 1."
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
						"o12",
						0
					],
					"destination": [
						"pix11",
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
						"pix13",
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
						"vortex",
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
						"warp16",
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
						"warp16",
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
						"warp16",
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
						"halftone18",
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
						"glyph19",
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
						"glyph19",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix11",
						0
					],
					"destination": [
						"tensormap21",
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
						"tensormap21",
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
						"warp23",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"tensormap21",
						0
					],
					"destination": [
						"warp23",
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
						"warp23",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"warp16",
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
						"halftone18",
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
						"glyph19",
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
						"warp23",
						0
					],
					"destination": [
						"preview44",
						0
					]
				}
			}
		]
	}
}
