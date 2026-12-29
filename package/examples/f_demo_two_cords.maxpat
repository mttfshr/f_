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
			940.0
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
					"text": "Two ways to push a picture",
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
					"text": "Displacement takes a separate picture for each direction, so you can pair any two. A vecfield holds both directions together, for shapes like a swirl."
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
					"id": "pix5",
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
					"id": "o6",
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
					"id": "c7",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						72.0,
						135.0,
						20.0
					],
					"text": "The picture to push",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview8",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						96.0,
						110.0,
						110.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview8",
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
					"id": "c9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						160.0,
						72.0,
						220.0,
						20.0
					],
					"text": "Sideways push",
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
						160.0,
						96.0,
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
					"text": "freq 120, speed 0.05, shape 0.75, bias 50., angle 90",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview11",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						160.0,
						236.0,
						110.0,
						70.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview11",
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
					"id": "c12",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						72.0,
						220.0,
						20.0
					],
					"text": "Up and down push",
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
						400.0,
						96.0,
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
					"id": "m13",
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
					"id": "preview14",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						400.0,
						236.0,
						110.0,
						70.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview14",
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
						354.0,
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
					"id": "m15",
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
					"id": "c16",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						193.0,
						356.0,
						178.0,
						20.0
					],
					"text": "On Bipolar, so mid gray"
				}
			},
			{
				"box": {
					"id": "c17",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						193.0,
						374.0,
						178.0,
						20.0
					],
					"text": "means no push."
				}
			},
			{
				"box": {
					"id": "c18",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						193.0,
						402.0,
						178.0,
						20.0
					],
					"text": "XM and YM match Warp's Gain."
				}
			},
			{
				"box": {
					"id": "c19",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						193.0,
						430.0,
						178.0,
						20.0
					],
					"text": "At the edges this one wraps"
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
						448.0,
						178.0,
						20.0
					],
					"text": "and Warp stretches."
				}
			},
			{
				"box": {
					"id": "preview21",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						400.0,
						354.0,
						90.0,
						80.0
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
					"id": "mixer",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 1,
					"patching_rect": [
						497.0,
						354.0,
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
					"text": "r 1., g 1., b 0.",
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
						607.0,
						356.0,
						120.0,
						20.0
					],
					"text": "Red is x,"
				}
			},
			{
				"box": {
					"id": "c24",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						607.0,
						374.0,
						120.0,
						20.0
					],
					"text": "green is y."
				}
			},
			{
				"box": {
					"id": "warp25",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						400.0,
						490.0,
						116.0,
						70.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp25",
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
					"id": "m26",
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
					"id": "preview27",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						540.0,
						490.0,
						110.0,
						90.0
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
						760.0,
						300.0,
						256.0,
						20.0
					],
					"text": "An LFO on Curl swings both directions at once."
				}
			},
			{
				"box": {
					"id": "preview29",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						760.0,
						354.0,
						90.0,
						80.0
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
					"id": "vortex",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 1,
					"patching_rect": [
						857.0,
						354.0,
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
					"id": "m30",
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
						1020.0,
						266.0,
						75.0,
						72.0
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
					"id": "m31",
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
					"id": "warp32",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						760.0,
						552.0,
						116.0,
						70.0
					],
					"name": "f_vf_warp.maxpat",
					"varname": "warp32",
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
					"id": "m33",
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
					"id": "preview34",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						900.0,
						552.0,
						110.0,
						70.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview34",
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
					"id": "c35",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						628.0,
						310.0,
						20.0
					],
					"text": "1. Displacement: a picture per direction",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview36",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						650.0,
						340.0,
						272.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview36",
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
					"id": "c37",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						420.0,
						628.0,
						310.0,
						20.0
					],
					"text": "2. The same two pictures as a vecfield",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview38",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						400.0,
						650.0,
						340.0,
						272.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview38",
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
					"id": "c39",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						780.0,
						628.0,
						310.0,
						20.0
					],
					"text": "3. A vecfield drawn as a swirl",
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
						760.0,
						650.0,
						340.0,
						272.0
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
						"pix5",
						0
					],
					"destination": [
						"preview8",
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
						"preview11",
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
						"m13",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m13",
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
						"preview14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview8",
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
						"preview11",
						0
					],
					"destination": [
						"displacement",
						1
					],
					"midpoints": [
						169.5,
						318.0,
						65.5,
						318.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview14",
						0
					],
					"destination": [
						"displacement",
						2
					],
					"midpoints": [
						409.5,
						330.0,
						101.5,
						330.0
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
						"displacement",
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
						"mixer",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"preview11",
						0
					],
					"destination": [
						"mixer",
						0
					],
					"midpoints": [
						169.5,
						342.0,
						506.5,
						342.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview14",
						0
					],
					"destination": [
						"mixer",
						1
					],
					"midpoints": [
						409.5,
						330.0,
						548.0,
						330.0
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
						"warp25",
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
						"warp25",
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
						"warp25",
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
						"preview27",
						0
					],
					"midpoints": [
						506.5,
						478.0,
						549.5,
						478.0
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
						"preview29",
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
					],
					"midpoints": [
						1029.5,
						346.0,
						1057.5,
						346.0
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
						"warp32",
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
						"warp32",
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
						"warp32",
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
						"preview34",
						0
					],
					"midpoints": [
						866.5,
						544.0,
						909.5,
						544.0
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
						"preview36",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"warp25",
						0
					],
					"destination": [
						"preview38",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"warp32",
						0
					],
					"destination": [
						"preview40",
						0
					]
				}
			}
		]
	}
}
