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
			1160.0,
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
					"text": "Fields from pictures",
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
					"text": "Two modules that turn a picture's brightness into a vecfield."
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
						72.0,
						285.0,
						20.0
					],
					"text": "One soft glow and one disc with a flat top."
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
						285.0,
						20.0
					],
					"text": "The fields are remade every frame, so they"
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
						108.0,
						285.0,
						20.0
					],
					"text": "follow the shapes when you move them."
				}
			},
			{
				"box": {
					"id": "c8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						332.0,
						72.0,
						200.0,
						20.0
					],
					"text": "Shapes' position",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "pos",
					"maxclass": "slider",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						332.0,
						94.0,
						200.0,
						20.0
					],
					"orientation": 1,
					"floatoutput": 1,
					"size": 1.0,
					"parameter_enable": 0,
					"outlettype": [
						""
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
						212.0,
						320.0,
						22.0
					],
					"text": "0.35",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o10",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						332.0,
						122.0,
						110.0,
						22.0
					],
					"text": "prepend param sx",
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
						332.0,
						152.0,
						480.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_fields_shapes @adapt 0 @dim 640 640 @type char",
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
									"code": "Param sx(0.5);\ng = clamp(1 - length(norm - vec(sx, 0.3)) / 0.27, 0, 1);\ng = g * g * (3 - 2 * g);\nc = 1 - smoothstep(0.1, 0.2, length(norm - vec(1 - sx, 0.7)));\nv = max(g, c);\nout1 = vec(v, v, v, 1.);",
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
						3600.0,
						124.0,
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
					"id": "preview13",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						332.0,
						182.0,
						90.0,
						76.0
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
						429.0,
						210.0,
						90.0,
						20.0
					],
					"text": "The picture"
				}
			},
			{
				"box": {
					"id": "pix15",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						560.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_fields_grid @adapt 0 @dim 640 640 @type char",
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
									"code": "g = abs(fract(norm * 10 + 0.5) - vec(0.5, 0.5));\nline = step(0.44, max(g.x, g.y));\nbase = mix(vec(0.10, 0.20, 0.42, 1.), vec(0.92, 0.55, 0.22, 1.), norm.x);\ncol = mix(base, vec(1., 1., 1., 1.), line);\nout1 = vec(col.x, col.y, col.z, 1.);",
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
					"id": "pix17",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						700.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_fields_arrow @adapt 0 @dim 640 640 @type char",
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
					"id": "o18",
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
					"id": "fieldmap19",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						117.0,
						280.0,
						122.5,
						145.0
					],
					"name": "f_vf_fieldmap.maxpat",
					"varname": "fieldmap19",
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
						240.0,
						320.0,
						22.0
					],
					"text": "gain 6., scale 0.01",
					"outlettype": [
						""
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
						300.0,
						290.0,
						260.0,
						20.0
					],
					"text": "Fieldmap: slope",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c22",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						314.0,
						285.0,
						20.0
					],
					"text": "Arrows point uphill, toward brighter."
				}
			},
			{
				"box": {
					"id": "c23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						332.0,
						285.0,
						20.0
					],
					"text": "Flat areas have no slope, so the disc"
				}
			},
			{
				"box": {
					"id": "c24",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						350.0,
						285.0,
						20.0
					],
					"text": "only gets arrows around its rim."
				}
			},
			{
				"box": {
					"id": "c26",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						386.0,
						285.0,
						20.0
					],
					"text": "Scale is the distance it measures over."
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
						362.0,
						85.0,
						78.0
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
					"id": "warp28",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						466.0,
						116.0,
						70.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp28",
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
					"id": "m29",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "gain 0.02",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "seeds30",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 3,
					"patching_rect": [
						300.0,
						466.0,
						235.0,
						191.0
					],
					"name": "f_vf_seeds.maxpat",
					"varname": "seeds30",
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
					"id": "m31",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "density 0.6, jitter 0., size 0.003, strength 0.99, mag_weight 0.03",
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
						40.0,
						664.0,
						200.0,
						20.0
					],
					"text": "Warp output",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview33",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						686.0,
						260.0,
						236.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview33",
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
					"id": "c34",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						320.0,
						664.0,
						200.0,
						20.0
					],
					"text": "The field, as arrows",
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
						300.0,
						686.0,
						260.0,
						236.0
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
					"id": "repulse36",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						697.0,
						280.0,
						118.0,
						165.0
					],
					"name": "f_vf_repulse.maxpat",
					"varname": "repulse36",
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
					"id": "m37",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "gain 4., reach 0.1, threshold 0.3",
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
						880.0,
						290.0,
						260.0,
						20.0
					],
					"text": "Repulse: away from bright",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c39",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						314.0,
						285.0,
						20.0
					],
					"text": "Arrows point away from anything"
				}
			},
			{
				"box": {
					"id": "c40",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						332.0,
						285.0,
						20.0
					],
					"text": "brighter than Threshold, and carry on"
				}
			},
			{
				"box": {
					"id": "c41",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						350.0,
						285.0,
						20.0
					],
					"text": "past the shape's edge."
				}
			},
			{
				"box": {
					"id": "c43",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						386.0,
						285.0,
						20.0
					],
					"text": "Reach is how far out they go."
				}
			},
			{
				"box": {
					"id": "preview44",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						600.0,
						362.0,
						85.0,
						78.0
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
					"id": "warp45",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						600.0,
						466.0,
						116.0,
						70.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp45",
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
					"id": "m46",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						352.0,
						320.0,
						22.0
					],
					"text": "gain 0.025",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "seeds47",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 3,
					"patching_rect": [
						880.0,
						466.0,
						235.0,
						191.0
					],
					"name": "f_vf_seeds.maxpat",
					"varname": "seeds47",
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
					"id": "m48",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						380.0,
						320.0,
						22.0
					],
					"text": "density 0.6, jitter 0., size 0.003, strength 0.99, mag_weight 0.03",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c49",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						620.0,
						664.0,
						200.0,
						20.0
					],
					"text": "Warp output",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview50",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						600.0,
						686.0,
						260.0,
						236.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview50",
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
					"id": "c51",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900.0,
						664.0,
						200.0,
						20.0
					],
					"text": "The field, as arrows",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview52",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						880.0,
						686.0,
						260.0,
						236.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview52",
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
						"pos",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pos",
						0
					],
					"destination": [
						"o10",
						0
					]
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
						"o10",
						0
					],
					"destination": [
						"pix11",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pix11",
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
						"o18",
						0
					],
					"destination": [
						"pix17",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"preview13",
						0
					],
					"destination": [
						"fieldmap19",
						0
					],
					"midpoints": [
						341.5,
						268.0,
						126.5,
						268.0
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
						"fieldmap19",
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
						"preview27",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"preview27",
						0
					],
					"destination": [
						"warp28",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"fieldmap19",
						0
					],
					"destination": [
						"warp28",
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
						"warp28",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix17",
						0
					],
					"destination": [
						"seeds30",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"fieldmap19",
						0
					],
					"destination": [
						"seeds30",
						1
					],
					"midpoints": [
						126.5,
						455.0,
						363.5,
						455.0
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
						"seeds30",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"warp28",
						0
					],
					"destination": [
						"preview33",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"seeds30",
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
						"preview13",
						0
					],
					"destination": [
						"repulse36",
						0
					],
					"midpoints": [
						341.5,
						268.0,
						706.5,
						268.0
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
						"repulse36",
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
						"preview44",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"preview44",
						0
					],
					"destination": [
						"warp45",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"repulse36",
						0
					],
					"destination": [
						"warp45",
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
						"m46",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m46",
						0
					],
					"destination": [
						"warp45",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix17",
						0
					],
					"destination": [
						"seeds47",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"repulse36",
						0
					],
					"destination": [
						"seeds47",
						1
					],
					"midpoints": [
						706.5,
						455.0,
						943.5,
						455.0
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
						"m48",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m48",
						0
					],
					"destination": [
						"seeds47",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"warp45",
						0
					],
					"destination": [
						"preview50",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"seeds47",
						0
					],
					"destination": [
						"preview52",
						0
					]
				}
			}
		]
	}
}
