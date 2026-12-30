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
			60.0,
			40.0,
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
					"text": "Pendulum field",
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
					"text": "A double pendulum at every pixel, from nearly equal starting angles. The angles delay a picture; restarts every 20 s."
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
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
						2200.0,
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
						2200.0,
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
						614.0,
						290.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_pend_scene @adapt 0 @dim 640 640 @type char",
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
					"id": "o6",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						260.0,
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
					"id": "o7",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						3000.0,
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
					"id": "o8",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						3000.0,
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
					"id": "o9",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"patching_rect": [
						3000.0,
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
					"id": "o10",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						3000.0,
						290.0,
						60.0,
						22.0
					],
					"text": "* 0.04",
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
						3000.0,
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
					"id": "c12",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						640.0,
						72.0,
						190.0,
						20.0
					],
					"text": "A picture to delay",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview13",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						640.0,
						108.0,
						160.0,
						130.0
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
						90.0,
						332.0,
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
						118.0,
						334.0,
						130.0,
						20.0
					],
					"text": "start over every 20 s"
				}
			},
			{
				"box": {
					"id": "m16",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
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
					"id": "field17",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						108.0,
						190.0,
						211.0
					],
					"name": "f_pendulum_field.maxpat",
					"varname": "field17",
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
						2200.0,
						240.0,
						320.0,
						22.0
					],
					"text": "view 0, speed 200., spread 0.6",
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
						2560.0,
						40.0,
						90.0,
						22.0
					],
					"text": "metro 20000",
					"outlettype": [
						""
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
						2700.0,
						40.0,
						80.0,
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
					"id": "c21",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						694.0,
						340.0,
						20.0
					],
					"text": "The arm angle at each pixel",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview22",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						464.0,
						340.0,
						226.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview22",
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
					"id": "field23",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						400.0,
						108.0,
						190.0,
						211.0
					],
					"name": "f_pendulum_field.maxpat",
					"varname": "field23",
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
						2200.0,
						268.0,
						320.0,
						22.0
					],
					"text": "view 2, speed 200., spread 0.6",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o25",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2560.0,
						42.0,
						90.0,
						22.0
					],
					"text": "metro 20000",
					"outlettype": [
						""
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
						2700.0,
						70.0,
						80.0,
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
					"id": "c27",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						694.0,
						340.0,
						20.0
					],
					"text": "How soon each one flips",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview28",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						400.0,
						464.0,
						340.0,
						226.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview28",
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
					"id": "timemap29",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						900.0,
						108.0,
						118.0,
						214.0
					],
					"name": "f_timemap.maxpat",
					"varname": "timemap29",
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
						2200.0,
						296.0,
						320.0,
						22.0
					],
					"text": "depth 90.",
					"outlettype": [
						""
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
						780.0,
						694.0,
						340.0,
						20.0
					],
					"text": "A picture delayed by the angles",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview32",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						780.0,
						464.0,
						340.0,
						226.0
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
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						2560.0,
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
						2610.0,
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
						2670.0,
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
						2670.0,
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
						2560.0,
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
						2560.0,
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
						"o7",
						0
					],
					"destination": [
						"o8",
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
						"field17",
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
						"field17",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"field17",
						0
					],
					"destination": [
						"preview22",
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
						"field23",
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
						"o25",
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
						"field23",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"field23",
						0
					],
					"destination": [
						"preview28",
						0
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
						"timemap29",
						0
					],
					"midpoints": [
						623.5,
						320.0,
						862.0,
						320.0,
						862.0,
						102.0,
						909.5,
						102.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"field17",
						0
					],
					"destination": [
						"timemap29",
						1
					],
					"midpoints": [
						29.5,
						326.0,
						250.0,
						326.0,
						250.0,
						96.0,
						1008.5,
						96.0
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
						"timemap29",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"timemap29",
						0
					],
					"destination": [
						"preview32",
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
