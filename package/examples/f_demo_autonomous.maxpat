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
					"text": "Autonomous patches",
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
					"text": "A chain from chapters 1 to 4, played by two of this chapter's sources. Nothing needs touching."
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
					"id": "firefly",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 11,
					"patching_rect": [
						20.0,
						96.0,
						200.0,
						256.0
					],
					"name": "f_firefly.maxpat",
					"varname": "firefly",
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
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture",
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "lfo",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						20.0,
						368.0,
						200.0,
						336.0
					],
					"name": "f_pendulum_lfo.maxpat",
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
						"jit_gl_texture",
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "o5",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						250.0,
						92.0,
						86.0,
						22.0
					],
					"text": "speedlim 8000",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o6",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						344.0,
						92.0,
						86.0,
						22.0
					],
					"text": "speedlim 2000",
					"outlettype": [
						""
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
						256.0,
						120.0,
						44.0,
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
					"id": "m8",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						350.0,
						120.0,
						40.0,
						22.0
					],
					"text": "drop",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o9",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 4,
					"patching_rect": [
						470.0,
						66.0,
						190.0,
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
					"id": "o10",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						470.0,
						94.0,
						130.0,
						22.0
					],
					"text": "scale 0. 1. -0.8 0.8",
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
						470.0,
						120.0,
						130.0,
						22.0
					],
					"text": "prepend curl",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o12",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						660.0,
						94.0,
						130.0,
						22.0
					],
					"text": "scale 0. 1. -0.5 0.5",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o13",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						660.0,
						120.0,
						130.0,
						22.0
					],
					"text": "prepend angle_offset",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "gs",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						250.0,
						160.0,
						153.0,
						230.0
					],
					"name": "f_gs.maxpat",
					"varname": "gs",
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
					"text": "regime 1, scale 3, rate 2.",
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
						430.0,
						160.0,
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
					"id": "m15",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "cx 0.5, cy 0.5, convergence 0.15, curl 0.4, falloff 1.2",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "advect",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						450.0,
						400.0,
						153.0,
						165.0
					],
					"name": "f_vf_advect.maxpat",
					"varname": "advect",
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
					"id": "m16",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "dt 0.006, decay 0.96, injection 0.06",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "tensor",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						700.0,
						170.0,
						116.0,
						99.0
					],
					"name": "f_tf_tensormap.maxpat",
					"varname": "tensor",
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
						296.0,
						320.0,
						22.0
					],
					"text": "strength 100., radius 6.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "hatch",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						660.0,
						310.0,
						190.0,
						168.0
					],
					"name": "f_tf_hatch.maxpat",
					"varname": "hatch",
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
						324.0,
						320.0,
						22.0
					],
					"text": "reach 0.9, grain 0.6, density 0.7, contrast 0.85",
					"outlettype": [
						""
					]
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
						500.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_ch5_colors @adapt 0 @dim 640 640 @type char",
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
									"code": "v = norm.y + 0.25 * sin(norm.x * 9);\ncol = mix(vec(0.10, 0.55, 0.95, 1.), vec(0.95, 0.25, 0.45, 1.), smoothstep(0.15, 0.55, v));\ncol = mix(col, vec(1.0, 0.82, 0.20, 1.), smoothstep(0.55, 0.95, v));\nout1 = vec(col.x, col.y, col.z, 1.);",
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
					"id": "preview21",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						320.0,
						420.0,
						100.0,
						96.0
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
					"id": "tint",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						270.0,
						556.0,
						115.0,
						94.0
					],
					"name": "vs_blendmode_mixer.maxpat",
					"varname": "tint",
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
						352.0,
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
					"id": "paint",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						690.0,
						530.0,
						115.0,
						94.0
					],
					"name": "vs_blendmode_mixer.maxpat",
					"varname": "paint",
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
						380.0,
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
					"id": "c24",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						394.0,
						110.0,
						20.0
					],
					"text": "Ch. 4: growth",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c25",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						450.0,
						348.0,
						130.0,
						20.0
					],
					"text": "Ch. 1: a vecfield",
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
						450.0,
						596.0,
						150.0,
						20.0
					],
					"text": "Ch. 2: carries it",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c27",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						682.0,
						482.0,
						130.0,
						20.0
					],
					"text": "Ch. 3: strokes",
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
						450.0,
						620.0,
						170.0,
						20.0
					],
					"text": "The clocks restart the"
				}
			},
			{
				"box": {
					"id": "c29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						450.0,
						638.0,
						170.0,
						20.0
					],
					"text": "pattern. The pendulum"
				}
			},
			{
				"box": {
					"id": "c30",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						450.0,
						656.0,
						170.0,
						20.0
					],
					"text": "turns the swirl and tilts"
				}
			},
			{
				"box": {
					"id": "c31",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						450.0,
						674.0,
						170.0,
						20.0
					],
					"text": "the strokes."
				}
			},
			{
				"box": {
					"id": "c32",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						870.0,
						694.0,
						200.0,
						20.0
					],
					"text": "Output",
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
						866.0,
						232.0,
						234.0,
						458.0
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
						"firefly",
						1
					],
					"destination": [
						"o5",
						0
					],
					"midpoints": [
						47.6,
						357.0,
						228.0,
						357.0,
						228.0,
						74.0,
						259.5,
						74.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"firefly",
						2
					],
					"destination": [
						"o6",
						0
					],
					"midpoints": [
						65.7,
						363.0,
						236.0,
						363.0,
						236.0,
						80.0,
						353.5,
						80.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o5",
						0
					],
					"destination": [
						"m7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o6",
						0
					],
					"destination": [
						"m8",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"lfo",
						2
					],
					"destination": [
						"o9",
						0
					],
					"midpoints": [
						210.5,
						712.0,
						244.0,
						712.0,
						244.0,
						62.0,
						479.5,
						62.0
					]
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
					]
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
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o9",
						1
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
						"o13",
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
						"gs",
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
						"advect",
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
						"tensor",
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
						"hatch",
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
						"gs",
						0
					],
					"midpoints": [
						265.5,
						150.0,
						259.5,
						150.0,
						259.5,
						150.0,
						259.5,
						150.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m8",
						0
					],
					"destination": [
						"gs",
						0
					],
					"midpoints": [
						359.5,
						150.0,
						259.5,
						150.0,
						259.5,
						150.0,
						259.5,
						150.0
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
						"vortex",
						0
					],
					"midpoints": [
						479.5,
						150.0,
						439.5,
						150.0,
						439.5,
						150.0,
						439.5,
						150.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o13",
						0
					],
					"destination": [
						"hatch",
						0
					]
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
						"tint",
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
						"paint",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"gs",
						0
					],
					"destination": [
						"tint",
						0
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
						"tint",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tint",
						0
					],
					"destination": [
						"advect",
						0
					],
					"midpoints": [
						279.5,
						664.0,
						432.0,
						664.0,
						432.0,
						388.0,
						459.5,
						388.0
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
						"advect",
						1
					],
					"midpoints": [
						439.5,
						372.0,
						593.5,
						372.0,
						593.5,
						372.0,
						593.5,
						372.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"advect",
						0
					],
					"destination": [
						"tensor",
						0
					],
					"midpoints": [
						459.5,
						586.0,
						648.0,
						586.0,
						648.0,
						154.0,
						709.5,
						154.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"advect",
						0
					],
					"destination": [
						"paint",
						1
					],
					"midpoints": [
						459.5,
						586.0,
						648.0,
						586.0,
						648.0,
						510.0,
						795.5,
						510.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tensor",
						0
					],
					"destination": [
						"hatch",
						0
					],
					"midpoints": [
						709.5,
						290.0,
						669.5,
						290.0,
						669.5,
						290.0,
						669.5,
						290.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"hatch",
						0
					],
					"destination": [
						"paint",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"paint",
						0
					],
					"destination": [
						"preview33",
						0
					],
					"midpoints": [
						699.5,
						640.0,
						852.0,
						640.0,
						852.0,
						218.0,
						875.5,
						218.0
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
