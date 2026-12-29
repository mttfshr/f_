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
					"text": "UV coordinates and polar",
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
						820.0,
						20.0
					],
					"text": "A coordinate transform draws a new picture by changing where each pixel samples the input."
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
						84.0,
						820.0,
						20.0
					],
					"text": "Each output pixel samples one point of the input. The point is two numbers, uv:"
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
						102.0,
						820.0,
						20.0
					],
					"text": "u runs from 0 at the left to 1 at the right, v from 0 at the top to 1 at the bottom."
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
						138.0,
						820.0,
						20.0
					],
					"text": "A transform changes which point that is. The input stays as it is."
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
						174.0,
						820.0,
						20.0
					],
					"text": "In columns 1 to 3 the upper square shows the point as color (red is u, green is v),"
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
						862.0,
						40.0,
						180.0,
						20.0
					],
					"text": "The input: it turns and zooms",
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
						880.0,
						62.0,
						140.0,
						154.0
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
						236.0,
						265.0,
						20.0
					],
					"text": "1. Unchanged",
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
						254.0,
						265.0,
						20.0
					],
					"text": "Each pixel samples its own position,"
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
						272.0,
						265.0,
						20.0
					],
					"text": "so the output equals the input."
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
						298.0,
						265.0,
						204.0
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
						508.0,
						265.0,
						208.0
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
						300.0,
						236.0,
						265.0,
						20.0
					],
					"text": "2. Polar",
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
						300.0,
						254.0,
						265.0,
						20.0
					],
					"text": "u is read as angle, v as radius."
				}
			},
			{
				"box": {
					"id": "c29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						272.0,
						265.0,
						20.0
					],
					"text": "Rings turn level and spokes upright."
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
						300.0,
						298.0,
						265.0,
						204.0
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
						300.0,
						508.0,
						265.0,
						208.0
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
						580.0,
						236.0,
						265.0,
						20.0
					],
					"text": "3. Log-polar",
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
						580.0,
						254.0,
						265.0,
						20.0
					],
					"text": "v steps the radius by equal ratios,"
				}
			},
			{
				"box": {
					"id": "c38",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						580.0,
						272.0,
						265.0,
						20.0
					],
					"text": "so a zoom becomes an even slide."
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
						580.0,
						298.0,
						265.0,
						204.0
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
						580.0,
						508.0,
						265.0,
						208.0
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
						875.0,
						300.0,
						153.0,
						99.0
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
						896.0,
						236.0,
						230.0,
						20.0
					],
					"text": "4. The other way: f_droste",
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
						896.0,
						254.0,
						230.0,
						20.0
					],
					"text": "It wraps the input around the center:"
				}
			},
			{
				"box": {
					"id": "preview48",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						860.0,
						508.0,
						265.0,
						208.0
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
					"id": "ch6_52",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						192.0,
						820.0,
						20.0
					],
					"text": "and the lower square shows the result."
				}
			},
			{
				"box": {
					"id": "ch6_53",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						896.0,
						272.0,
						230.0,
						20.0
					],
					"text": "u to angle, v to log radius, repeated."
				}
			},
			{
				"box": {
					"id": "ch6_54",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						896.0,
						420.0,
						230.0,
						20.0
					],
					"text": "Play this: Twist. At 0 the copies"
				}
			},
			{
				"box": {
					"id": "ch6_55",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						896.0,
						438.0,
						230.0,
						20.0
					],
					"text": "nest in rings; at 1 they join into"
				}
			},
			{
				"box": {
					"id": "ch6_56",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						896.0,
						456.0,
						230.0,
						20.0
					],
					"text": "one spiral."
				}
			},
			{
				"box": {
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						1032.0,
						62.0,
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
						1082.0,
						92.0,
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
						1142.0,
						62.0,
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
						1142.0,
						92.0,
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
						1032.0,
						122.0,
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
						1032.0,
						152.0,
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
						"preview17",
						0
					],
					"destination": [
						"droste",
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
