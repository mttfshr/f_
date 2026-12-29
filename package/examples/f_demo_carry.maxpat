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
					"text": "Advection by feedback",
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
					"text": "Advect displaces its own previous frame, so small offsets accumulate."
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
					"id": "pix5",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						420.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_carry_disc @adapt 0 @dim 640 640 @type char",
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
									"code": "p = norm - vec(0.5, 0.5);\nv = 1 - smoothstep(0.09, 0.1, length(p));\nout1 = vec(0.95 * v, 0.60 * v, 0.22 * v, 1.);",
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
					"id": "o6",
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
					"id": "pix7",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						560.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_carry_white @adapt 0 @dim 640 640 @type char",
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
									"code": "out1 = vec(1., 1., 1., 1.);",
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
					"id": "o8",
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
					"id": "c9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						100.0,
						74.0,
						170.0,
						20.0
					],
					"text": "LFO on Advect's Inject",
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
						72.0,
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
					"id": "m10",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "waveform 4, freq 1., pw 20.",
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
						76.0,
						154.0,
						122.0,
						22.0
					],
					"text": "scale 0. 1. 0. 0.1",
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
						76.0,
						182.0,
						105.0,
						22.0
					],
					"text": "prepend injection",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "advect13",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						20.0,
						268.0,
						153.0,
						165.0
					],
					"name": "f_vf_advect.maxpat",
					"varname": "advect13",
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
					"id": "c14",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						280.0,
						74.0,
						95.0,
						20.0
					],
					"text": "Source",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview15",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						280.0,
						96.0,
						90.0,
						72.0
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
					"id": "m16",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "dt 0.01, decay 0.98, injection 0.",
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
						400.0,
						8.0,
						90.0,
						72.0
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
						412.0,
						84.0,
						84.0,
						20.0
					],
					"text": "Same source"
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
						62.0,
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
					"id": "c19",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						497.0,
						8.0,
						60.0,
						20.0
					],
					"text": "right"
				}
			},
			{
				"box": {
					"id": "m20",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						497.0,
						28.0,
						78.0,
						22.0
					],
					"text": "r 1., g 0.5",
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
						581.0,
						8.0,
						60.0,
						20.0
					],
					"text": "down"
				}
			},
			{
				"box": {
					"id": "m22",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						581.0,
						28.0,
						78.0,
						22.0
					],
					"text": "r 0.5, g 1.",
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
						665.0,
						8.0,
						60.0,
						20.0
					],
					"text": "left"
				}
			},
			{
				"box": {
					"id": "m24",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						665.0,
						28.0,
						78.0,
						22.0
					],
					"text": "r 0., g 0.5",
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
						749.0,
						8.0,
						60.0,
						20.0
					],
					"text": "up"
				}
			},
			{
				"box": {
					"id": "m26",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						749.0,
						28.0,
						78.0,
						22.0
					],
					"text": "r 0.5, g 0.",
					"outlettype": [
						""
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
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "r 1., g 0.5, b 0.",
					"outlettype": [
						""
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
						612.0,
						68.0,
						150.0,
						20.0
					],
					"text": "Vector direction",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview29",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						497.0,
						180.0,
						100.0,
						60.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview29",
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
					"id": "c30",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						612.0,
						196.0,
						230.0,
						20.0
					],
					"text": "A uniform field."
				}
			},
			{
				"box": {
					"id": "warp31",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						400.0,
						268.0,
						116.0,
						70.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp31",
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
					"id": "m32",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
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
					"id": "c33",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						185.0,
						266.0,
						215.0,
						20.0
					],
					"text": "Each frame, Advect offsets its"
				}
			},
			{
				"box": {
					"id": "c34",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						185.0,
						284.0,
						215.0,
						20.0
					],
					"text": "previous output by dt along the"
				}
			},
			{
				"box": {
					"id": "c35",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						185.0,
						302.0,
						215.0,
						20.0
					],
					"text": "field, scales it by Decay and adds"
				}
			},
			{
				"box": {
					"id": "c36",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						185.0,
						320.0,
						215.0,
						20.0
					],
					"text": "input times Inject."
				}
			},
			{
				"box": {
					"id": "c37",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						185.0,
						356.0,
						215.0,
						20.0
					],
					"text": "Lower Decay fades sooner; at 1,"
				}
			},
			{
				"box": {
					"id": "c38",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						185.0,
						374.0,
						215.0,
						20.0
					],
					"text": "never."
				}
			},
			{
				"box": {
					"id": "c39",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						526.0,
						266.0,
						225.0,
						20.0
					],
					"text": "Warp samples the input every frame,"
				}
			},
			{
				"box": {
					"id": "c40",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						526.0,
						284.0,
						225.0,
						20.0
					],
					"text": "so its offset stays constant and"
				}
			},
			{
				"box": {
					"id": "c41",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						526.0,
						302.0,
						225.0,
						20.0
					],
					"text": "opposes the vectors. Advect follows"
				}
			},
			{
				"box": {
					"id": "c42",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						526.0,
						320.0,
						225.0,
						20.0
					],
					"text": "them."
				}
			},
			{
				"box": {
					"id": "c43",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						526.0,
						338.0,
						225.0,
						20.0
					],
					"text": " "
				}
			},
			{
				"box": {
					"id": "pix44",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2700.0,
						700.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_carry_arrow @adapt 0 @dim 640 640 @type char",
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
					"id": "o45",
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
					"id": "seeds46",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 3,
					"patching_rect": [
						760.0,
						255.0,
						235.0,
						191.0
					],
					"name": "f_vf_seeds.maxpat",
					"varname": "seeds46",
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
					"id": "m47",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "density 0.3, jitter 0., size 0.07, strength 0.99, mag_weight 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c48",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						447.0,
						300.0,
						20.0
					],
					"text": "Advect output",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview49",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						468.0,
						330.0,
						244.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview49",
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
					"id": "c50",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						420.0,
						447.0,
						300.0,
						20.0
					],
					"text": "Warp output",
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
						400.0,
						468.0,
						330.0,
						244.0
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
					"id": "c52",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						780.0,
						447.0,
						300.0,
						20.0
					],
					"text": "Field as arrows",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview53",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						760.0,
						468.0,
						330.0,
						244.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview53",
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
						1000.0,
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
						1050.0,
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
						1110.0,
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
						1110.0,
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
						1000.0,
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
						1000.0,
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
						"o6",
						0
					],
					"destination": [
						"pix5",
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
						"pix7",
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
						"o11",
						0
					]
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
						"advect13",
						0
					],
					"midpoints": [
						85.5,
						226.0,
						29.5,
						226.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pix5",
						0
					],
					"destination": [
						"preview15",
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
						"advect13",
						0
					],
					"midpoints": [
						289.5,
						236.0,
						29.5,
						236.0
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
						"advect13",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix5",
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
						"pix7",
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
						"pix7",
						0
					],
					"destination": [
						"mixer",
						1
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
						"mixer",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m22",
						0
					],
					"destination": [
						"mixer",
						0
					],
					"midpoints": [
						590.5,
						56.0,
						506.5,
						56.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m24",
						0
					],
					"destination": [
						"mixer",
						0
					],
					"midpoints": [
						674.5,
						56.0,
						506.5,
						56.0
					]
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
					"midpoints": [
						758.5,
						56.0,
						506.5,
						56.0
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
						"mixer",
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
						"preview29",
						0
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
						"warp31",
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
						"warp31",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"preview29",
						0
					],
					"destination": [
						"advect13",
						1
					],
					"midpoints": [
						506.5,
						255.0,
						163.5,
						255.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview29",
						0
					],
					"destination": [
						"warp31",
						1
					],
					"midpoints": [
						506.5,
						255.0,
						506.5,
						255.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o45",
						0
					],
					"destination": [
						"pix44",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pix44",
						0
					],
					"destination": [
						"seeds46",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"preview29",
						0
					],
					"destination": [
						"seeds46",
						1
					],
					"midpoints": [
						506.5,
						246.0,
						823.5,
						246.0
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
						"m47",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m47",
						0
					],
					"destination": [
						"seeds46",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"advect13",
						0
					],
					"destination": [
						"preview49",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"warp31",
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
						"seeds46",
						0
					],
					"destination": [
						"preview53",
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
