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
			1030.0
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
					"text": "Stamp and swirl",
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
					"text": "Watch: moving dots stamp ink and stir a fluid; three fixed whirls drag streaks and echoes from them."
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
						200.0,
						20.0
					],
					"text": "The stamp",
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
					"text": "jit.gl.pix vsynth @name demo_stamp_dots @adapt 0 @dim 640 640 @type char",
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
					"text": "* 0.05",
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
					"id": "preview13",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						260.0,
						96.0,
						156.0,
						174.0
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
					"id": "stamp14",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						360.0,
						190.0,
						331.0
					],
					"name": "f_vf_stamp.maxpat",
					"varname": "stamp14",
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
					"text": "threshold 0.1, amount 1., force 2., release 40., impulse 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "t16",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						880.0,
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
					"id": "c17",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						908.0,
						102.0,
						130.0,
						20.0
					],
					"text": "stamp in bursts"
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
					"id": "o19",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2460.0,
						1000.0,
						90.0,
						22.0
					],
					"text": "metro 900",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o20",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"patching_rect": [
						2560.0,
						1000.0,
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
					"id": "o21",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 5,
					"patching_rect": [
						2650.0,
						1000.0,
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
					"id": "m22",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2800.0,
						1000.0,
						160.0,
						22.0
					],
					"text": "stamp 1",
					"outlettype": [
						""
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
						2970.0,
						1000.0,
						160.0,
						22.0
					],
					"text": "stamp 1",
					"outlettype": [
						""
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
						3140.0,
						1000.0,
						160.0,
						22.0
					],
					"text": "stamp 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m25",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						3310.0,
						1000.0,
						160.0,
						22.0
					],
					"text": "stamp 0",
					"outlettype": [
						""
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
						20.0,
						336.0,
						340.0,
						20.0
					],
					"text": "Ink left by the stamp (release)",
					"fontface": 1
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
						695.0,
						340.0,
						265.0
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
					"id": "fluid28",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						360.0,
						153.0,
						145.0
					],
					"name": "f_vf_fluid.maxpat",
					"varname": "fluid28",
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
					"text": "force 0.1, drag 0.3, viscosity 0.02, gain 3.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vorticity30",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						580.0,
						360.0,
						127.0,
						119.0
					],
					"name": "f_vf_vorticity.maxpat",
					"varname": "vorticity30",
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
					"text": "confinement 0.5",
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
						380.0,
						336.0,
						340.0,
						20.0
					],
					"text": "The fluid it stirs, swirls sharpened",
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
						380.0,
						600.0,
						340.0,
						300.0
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
					"id": "multi34",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						360.0,
						285.0,
						247.0
					],
					"name": "f_vf_vortex_multi.maxpat",
					"varname": "multi34",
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
					"id": "m35",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "s1_conv 0.5, s1_curl 1., s2_conv 0.5, s2_curl -1., s3_conv 0.5, s3_curl 1., falloff 3.",
					"outlettype": [
						""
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
						340.0,
						20.0
					],
					"text": "Three whirls",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview37",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						660.0,
						340.0,
						245.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview37",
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
					"id": "resonate38",
					"maxclass": "bpatcher",
					"numinlets": 4,
					"numoutlets": 2,
					"patching_rect": [
						1100.0,
						360.0,
						190.0,
						294.0
					],
					"name": "f_vf_resonate.maxpat",
					"varname": "resonate38",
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
					"id": "m39",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						352.0,
						320.0,
						22.0
					],
					"text": "kernel 1, walk 1, radius 0.3, taps 64, echoes 8, spacing 8, echo_decay 0.8, direction 1, gain 1.5",
					"outlettype": [
						""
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
						336.0,
						340.0,
						20.0
					],
					"text": "Echoes of the dots along the whirls",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview41",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1100.0,
						658.0,
						340.0,
						265.0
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
					"id": "c42",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						450.0,
						72.0,
						340.0,
						20.0
					],
					"text": "Streaks along the same whirls",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "streak43",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						450.0,
						96.0,
						153.0,
						145.0
					],
					"name": "f_vf_streak.maxpat",
					"varname": "streak43",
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
						380.0,
						320.0,
						22.0
					],
					"text": "mix_pct 100., gain 1.4, length 0.5, falloff 0.6, color_shift 3.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview45",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						660.0,
						96.0,
						180.0,
						200.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview45",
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
						"stamp14",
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
						"stamp14",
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
						"t16",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t16",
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
						"stamp14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o21",
						1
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
						"stamp14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o21",
						2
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
						"stamp14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o21",
						3
					],
					"destination": [
						"m25",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m25",
						0
					],
					"destination": [
						"stamp14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"stamp14",
						0
					],
					"destination": [
						"preview27",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"stamp14",
						1
					],
					"destination": [
						"fluid28",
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
						"fluid28",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"fluid28",
						0
					],
					"destination": [
						"vorticity30",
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
						"vorticity30",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vorticity30",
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
						"del",
						0
					],
					"destination": [
						"m35",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m35",
						0
					],
					"destination": [
						"multi34",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"multi34",
						0
					],
					"destination": [
						"preview37",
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
						"resonate38",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"multi34",
						0
					],
					"destination": [
						"resonate38",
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
						"m39",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m39",
						0
					],
					"destination": [
						"resonate38",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"resonate38",
						0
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
						"pix6",
						0
					],
					"destination": [
						"streak43",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"multi34",
						0
					],
					"destination": [
						"streak43",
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
						"streak43",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"streak43",
						0
					],
					"destination": [
						"preview45",
						0
					]
				}
			}
		]
	}
}
