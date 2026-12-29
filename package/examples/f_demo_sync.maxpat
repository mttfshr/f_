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
					"text": "Losing sync",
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
					"text": "Watch: each row of the picture slides like a slipping video signal, pulled by the bars at the right edge and knocked every few seconds."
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
					"text": "A picture",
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
					"text": "jit.gl.pix vsynth @name demo_sync_scene @adapt 0 @dim 640 640 @type char",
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
									"code": "Param drift_t(0);\np = norm - vec(0.5, 0.5);\nbg = mix(vec(0.08, 0.10, 0.28, 1.), vec(0.95, 0.80, 0.55, 1.), norm.y);\nc1 = vec(0.5 + 0.22 * cos(drift_t), 0.42 + 0.18 * sin(drift_t * 1.3));\nc2 = vec(0.5 + 0.25 * cos(drift_t * 0.7 + 2.5), 0.55 + 0.22 * sin(drift_t * 0.9 + 1.));\nc3 = vec(0.5 + 0.2 * cos(drift_t * 1.1 + 4.), 0.5 + 0.25 * sin(drift_t * 0.6 + 3.));\nd1 = length(norm - c1);\nd2 = length(norm - c2);\nd3 = length(norm - c3);\nball = clamp(1.25 - d1 / 0.2, 0, 1);\ncol = mix(bg, vec(0.9, 0.16, 0.12, 1.) * (0.55 + 0.75 * ball), 1 - smoothstep(0.195, 0.2, d1));\nring = 0.5 + 0.5 * sin(d2 * 120);\ncol = mix(col, mix(vec(0.02, 0.35, 0.45, 1.), vec(0.3, 0.9, 0.75, 1.), step(0.5, ring)), 1 - smoothstep(0.165, 0.17, d2));\ncol = mix(col, vec(0.98, 0.83, 0.1, 1.) * (1.2 - d3 * 3), 1 - smoothstep(0.125, 0.13, d3));\ncol = col * (0.25 + 0.75 * step(0.3, fract(norm.x * 8)));\nb = step(0.55, fract(norm.y * 2.5 - drift_t * 0.8));\ncol = mix(col, vec(b, b, b, 1.), step(0.875, norm.x));\nout1 = vec(col.x, col.y, col.z, 1.);",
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
					"id": "t14",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						450.0,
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
					"id": "c15",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						478.0,
						102.0,
						130.0,
						20.0
					],
					"text": "knock every 4 s"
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
						212.0,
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
					"id": "slip17",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						360.0,
						190.0,
						145.0
					],
					"name": "f_slip.maxpat",
					"varname": "slip17",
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
						240.0,
						320.0,
						22.0
					],
					"text": "grip 0.35, damping 0.2, pull 0.9, detune 0.55",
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
					"text": "metro 4000",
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
					"id": "o21",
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
					"text": "hit 1.6 1",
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
					"text": "hit 1.6 -1",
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
						20.0,
						336.0,
						520.0,
						20.0
					],
					"text": "The picture slips (grip, detune)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview25",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						600.0,
						520.0,
						305.0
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
					"id": "c26",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						580.0,
						336.0,
						340.0,
						20.0
					],
					"text": "How far each row has moved (gray: not at all)",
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
						580.0,
						600.0,
						340.0,
						305.0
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
					"id": "profile28",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						940.0,
						360.0,
						200.0,
						120.0
					],
					"name": "f_util_profile.maxpat",
					"varname": "profile28",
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
					"id": "c29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						940.0,
						500.0,
						400.0,
						20.0
					],
					"text": "The picture boiled down to one row of brightness",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "pw",
					"maxclass": "jit.pwindow",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						940.0,
						524.0,
						400.0,
						90.0
					],
					"outlettype": [
						"",
						""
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
						"t14",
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
						"slip17",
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
						"slip17",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t14",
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
						"slip17",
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
						"slip17",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"slip17",
						0
					],
					"destination": [
						"preview25",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"slip17",
						1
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
						"pix6",
						0
					],
					"destination": [
						"profile28",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"profile28",
						0
					],
					"destination": [
						"pw",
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
