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
					"text": "What is UV space?",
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
					"text": "How each pixel of a new picture decides what to show, and how changing that decision bends the picture."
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
						250.0,
						100.0,
						660.0,
						48.0
					],
					"text": "A patch like this does not push pixels around. It draws a new picture every frame, and every pixel of the new picture has to work out what color to be.",
					"linecount": 3
				}
			},
			{
				"box": {
					"id": "c6",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						250.0,
						154.0,
						660.0,
						48.0
					],
					"text": "It does that by looking at one spot in the incoming picture and copying the color it finds. The spot is named by two numbers, called uv. u says how far across to look, from 0 at the left edge to 1 at the right. v says how far down, from 0 at the top to 1 at the bottom.",
					"linecount": 3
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
						208.0,
						660.0,
						48.0
					],
					"text": "If every pixel looks at its own position, you get the picture back unchanged. If each one looks somewhere else, following a rule, the picture seems to bend, fold or spin, although the incoming picture is the same. A warp is such a rule.",
					"linecount": 3
				}
			},
			{
				"box": {
					"id": "c8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						250.0,
						262.0,
						660.0,
						48.0
					],
					"text": "Each column below is one rule. The upper square shows, as color, where each pixel looks (more red = farther across, more green = farther down). The lower square shows what it finds there.",
					"linecount": 3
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
						1300.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_wheel @adapt 0 @dim 640 640 @type char",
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
									"code": "Param drift_t(0);\np = norm - vec(0.5, 0.5);\nr = length(p) + 0.0001;\na = atan2(p.y, p.x + 0.00001) / 6.2831853;\nring = step(0.5, fract((log(r) - drift_t * 0.15) * 1.6));\nspoke = step(0.5, fract((a + drift_t * 0.012) * 8));\nodd = abs(ring - spoke);\nwarm = vec(0.95, 0.45 + 0.3 * sin(a * 6.2831853), 0.2, 1.);\ncool = vec(0.08, 0.16, 0.34, 1.);\ncol = mix(cool, warm, odd);\ndot = 1 - smoothstep(0.055, 0.06, length(norm - vec(0.74, 0.3)));\ncol = mix(col, vec(1., 1., 1., 1.), dot);\nout1 = vec(col.x, col.y, col.z, 1.);",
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
					"id": "o11",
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
					"id": "o12",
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
					"id": "o13",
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
					"id": "o14",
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
					"id": "o15",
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
					"id": "c16",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						100.0,
						260.0,
						20.0
					],
					"text": "The picture: it turns and zooms",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview17",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						124.0,
						200.0,
						196.0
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
						20.0,
						336.0,
						350.0,
						20.0
					],
					"text": "1. Straight: look where you are",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c19",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						356.0,
						350.0,
						20.0
					],
					"text": "Every pixel looks at its own place,"
				}
			},
			{
				"box": {
					"id": "c20",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						374.0,
						350.0,
						20.0
					],
					"text": "so you see the picture as it is."
				}
			},
			{
				"box": {
					"id": "pix21",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						1400.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_map_plain @adapt 0 @dim 640 640 @type char",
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
									"code": "src = norm;\nout1 = vec(src.x, src.y, 0, 1);",
									"numinlets": 1,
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
							},
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g1",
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
					"id": "o22",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						1372.0,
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
					"id": "preview23",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						400.0,
						340.0,
						190.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview23",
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
					"id": "pix24",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						1600.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_view_plain @adapt 0 @dim 640 640 @type char",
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
									"code": "src = norm;\nout1 = sample(in1, src);",
									"numinlets": 1,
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
							},
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g1",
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
					"id": "o25",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						1572.0,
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
					"id": "preview26",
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
						380.0,
						336.0,
						350.0,
						20.0
					],
					"text": "2. Polar: across is angle, down is distance",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c28",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						356.0,
						350.0,
						20.0
					],
					"text": "Circles become flat lines and spokes"
				}
			},
			{
				"box": {
					"id": "c29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						374.0,
						350.0,
						20.0
					],
					"text": "become upright ones. Turning slides sideways."
				}
			},
			{
				"box": {
					"id": "pix30",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						1460.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_map_polar @adapt 0 @dim 640 640 @type char",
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
									"code": "a = norm.x * 6.2831853; r = norm.y * 0.5;\nsrc = vec(0.5, 0.5) + vec(cos(a), sin(a)) * r;\nout1 = vec(src.x, src.y, 0, 1);",
									"numinlets": 1,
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
							},
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g1",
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
					"id": "o31",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						1432.0,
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
					"id": "preview32",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						400.0,
						340.0,
						190.0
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
					"id": "pix33",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						1660.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_view_polar @adapt 0 @dim 640 640 @type char",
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
									"code": "a = norm.x * 6.2831853; r = norm.y * 0.5;\nsrc = vec(0.5, 0.5) + vec(cos(a), sin(a)) * r;\nout1 = sample(in1, src);",
									"numinlets": 1,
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
							},
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g1",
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
					"id": "o34",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						1632.0,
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
						336.0,
						350.0,
						20.0
					],
					"text": "3. Log-polar: distance by ratio",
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
						356.0,
						350.0,
						20.0
					],
					"text": "Now zooming slides too, and at an even"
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
						374.0,
						350.0,
						20.0
					],
					"text": "speed. Rings evenly spaced by ratio."
				}
			},
			{
				"box": {
					"id": "pix39",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						1520.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_map_logpolar @adapt 0 @dim 640 640 @type char",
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
									"code": "a = norm.x * 6.2831853; r = 0.5 * exp((norm.y - 1) * 3.2);\nsrc = vec(0.5, 0.5) + vec(cos(a), sin(a)) * r;\nout1 = vec(src.x, src.y, 0, 1);",
									"numinlets": 1,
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
							},
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g1",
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
					"id": "o40",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						1492.0,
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
					"id": "preview41",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						400.0,
						340.0,
						190.0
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
					"id": "pix42",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						1720.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_intro_view_logpolar @adapt 0 @dim 640 640 @type char",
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
									"code": "a = norm.x * 6.2831853; r = 0.5 * exp((norm.y - 1) * 3.2);\nsrc = vec(0.5, 0.5) + vec(cos(a), sin(a)) * r;\nout1 = sample(in1, src);",
									"numinlets": 1,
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
							},
							{
								"patchline": {
									"source": [
										"g0",
										0
									],
									"destination": [
										"g1",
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
					"id": "o43",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2700.0,
						1692.0,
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
					"id": "preview44",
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
					"id": "droste",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						400.0,
						150.0,
						102.0
					],
					"name": "f_droste.maxpat",
					"varname": "droste",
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
					"id": "m45",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "zoom 3., n_arms 1., twist 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c46",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						336.0,
						350.0,
						20.0
					],
					"text": "4. A module that works there",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c47",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						356.0,
						350.0,
						20.0
					],
					"text": "f_droste: the picture repeats inside itself."
				}
			},
			{
				"box": {
					"id": "preview48",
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
						"preview17",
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
						"pix21",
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
						"pix21",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix21",
						0
					],
					"destination": [
						"preview23",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o25",
						0
					],
					"destination": [
						"pix24",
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
						"pix24",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix24",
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
						"o31",
						0
					],
					"destination": [
						"pix30",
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
						"pix30",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix30",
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
						"o34",
						0
					],
					"destination": [
						"pix33",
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
						"pix33",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix33",
						0
					],
					"destination": [
						"preview35",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o40",
						0
					],
					"destination": [
						"pix39",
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
						"pix39",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix39",
						0
					],
					"destination": [
						"preview41",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o43",
						0
					],
					"destination": [
						"pix42",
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
						"pix42",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix42",
						0
					],
					"destination": [
						"preview44",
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
						"droste",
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
						"m45",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m45",
						0
					],
					"destination": [
						"droste",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"droste",
						0
					],
					"destination": [
						"preview48",
						0
					]
				}
			}
		]
	}
}
