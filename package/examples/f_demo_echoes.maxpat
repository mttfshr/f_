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
					"text": "Per-pixel time delay",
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
						36.0,
						700.0,
						20.0
					],
					"text": "A second picture, the time map, chooses how old a frame each pixel shows."
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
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
						1400.0,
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
						1400.0,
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
					"id": "pix6",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						170.0,
						230.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_echo_scene @adapt 0 @dim 640 640 @type char",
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
					"id": "o7",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						500.0,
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
					"id": "o12",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						105.0,
						140.0,
						140.0,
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
					"id": "fn15",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						290.0,
						390.0,
						190.0,
						262.0
					],
					"name": "f_fn.maxpat",
					"varname": "fn15",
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
					"id": "timemap19",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						720.0,
						88.0,
						118.0,
						214.0
					],
					"name": "f_timemap.maxpat",
					"varname": "timemap19",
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
					"id": "323",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						290.0,
						88.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "323",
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
					"id": "timemap25",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						720.0,
						390.0,
						118.0,
						214.0
					],
					"name": "f_timemap.maxpat",
					"varname": "timemap25",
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
					"id": "lfo",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						62.0,
						75.0,
						74.0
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
					"id": "set0",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "waveform 0, freq_range 0, freq 0.1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "lf0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						102.0,
						62.0,
						120.0,
						20.0
					],
					"text": "A Vsynth LFO"
				}
			},
			{
				"box": {
					"id": "lf1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						102.0,
						80.0,
						120.0,
						20.0
					],
					"text": "moves the shapes."
				}
			},
			{
				"box": {
					"id": "sc",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						105.0,
						112.0,
						130.0,
						22.0
					],
					"text": "scale 0. 1. 0. 16.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "src",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						204.0,
						230.0,
						172.0
					],
					"name": "vs_preview.maxpat",
					"varname": "src",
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
					"id": "ha",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						62.0,
						220.0,
						20.0
					],
					"text": "1. A ramp as the time map",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "set1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "freq 30, angle 0, speed 0., shape 0., bias 50.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "va",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						530.0,
						88.0,
						160.0,
						170.0
					],
					"name": "vs_preview.maxpat",
					"varname": "va",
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
					"id": "outa",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						870.0,
						164.0,
						270.0,
						176.0
					],
					"name": "vs_preview.maxpat",
					"varname": "outa",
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
					"id": "set2",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "depth 110.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "ta0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						238.0,
						230.0,
						20.0
					],
					"text": "Black shows now, white shows"
				}
			},
			{
				"box": {
					"id": "ta1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						256.0,
						230.0,
						20.0
					],
					"text": "110 frames ago, so time runs"
				}
			},
			{
				"box": {
					"id": "ta2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						274.0,
						230.0,
						20.0
					],
					"text": "across the picture."
				}
			},
			{
				"box": {
					"id": "hb",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500.0,
						582.0,
						200.0,
						20.0
					],
					"text": "2. Waves as the time map",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "tb0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500.0,
						602.0,
						200.0,
						20.0
					],
					"text": "f_fn draws spirals, and the"
				}
			},
			{
				"box": {
					"id": "tb1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500.0,
						620.0,
						200.0,
						20.0
					],
					"text": "picture's bright parts kick"
				}
			},
			{
				"box": {
					"id": "tb2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500.0,
						638.0,
						200.0,
						20.0
					],
					"text": "them. The same module"
				}
			},
			{
				"box": {
					"id": "tb3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500.0,
						656.0,
						200.0,
						20.0
					],
					"text": "turns them into delay."
				}
			},
			{
				"box": {
					"id": "set3",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "mode 1, life 2, pattern 0, cores 3, gain 1.5, floor 0.3, look 0, rate 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vb",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						500.0,
						390.0,
						190.0,
						180.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vb",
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
					"id": "outb",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						870.0,
						390.0,
						270.0,
						260.0
					],
					"name": "vs_preview.maxpat",
					"varname": "outb",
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
					"id": "set4",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "depth 110.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "why0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						410.0,
						240.0,
						20.0
					],
					"text": "The two results are the same module"
				}
			},
			{
				"box": {
					"id": "why1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						428.0,
						240.0,
						20.0
					],
					"text": "with the same picture and Depth."
				}
			},
			{
				"box": {
					"id": "why2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						446.0,
						240.0,
						20.0
					],
					"text": "Only the map differs."
				}
			},
			{
				"box": {
					"id": "play0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						478.0,
						240.0,
						20.0
					],
					"text": "Play this: Depth on either f_timemap,"
				}
			},
			{
				"box": {
					"id": "play1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						496.0,
						240.0,
						20.0
					],
					"text": "and Freeze to hold the stored frames."
				}
			},
			{
				"box": {
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						1032.0,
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
						1082.0,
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
						1142.0,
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
						1142.0,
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
						1032.0,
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
						1032.0,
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
						"del",
						0
					],
					"destination": [
						"set0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set0",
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
						"sc",
						0
					],
					"midpoints": [
						85.5,
						100.0,
						98.0,
						100.0,
						98.0,
						108.0,
						114.5,
						108.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sc",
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
						"pix6",
						0
					],
					"midpoints": [
						114.5,
						166.0,
						29.5,
						166.0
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
						"src",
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
						"set1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set1",
						0
					],
					"destination": [
						"323",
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
						"set2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set2",
						0
					],
					"destination": [
						"timemap19",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"323",
						0
					],
					"destination": [
						"va",
						0
					],
					"midpoints": [
						299.5,
						236.0,
						515.0,
						236.0,
						515.0,
						80.0,
						539.5,
						80.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"va",
						0
					],
					"destination": [
						"timemap19",
						1
					],
					"midpoints": [
						539.5,
						272.0,
						856.0,
						272.0,
						856.0,
						80.0,
						828.5,
						80.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"timemap19",
						0
					],
					"destination": [
						"outa",
						0
					],
					"midpoints": [
						729.5,
						348.0,
						862.0,
						348.0,
						862.0,
						156.0,
						879.5,
						156.0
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
						"set3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set3",
						0
					],
					"destination": [
						"fn15",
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
						"set4",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"set4",
						0
					],
					"destination": [
						"timemap25",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"fn15",
						0
					],
					"destination": [
						"vb",
						0
					],
					"midpoints": [
						299.5,
						664.0,
						490.0,
						664.0,
						490.0,
						382.0,
						509.5,
						382.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vb",
						0
					],
					"destination": [
						"timemap25",
						1
					],
					"midpoints": [
						509.5,
						576.0,
						706.0,
						576.0,
						706.0,
						382.0,
						828.5,
						382.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"timemap25",
						0
					],
					"destination": [
						"outb",
						0
					],
					"midpoints": [
						729.5,
						614.0,
						862.0,
						614.0,
						862.0,
						382.0,
						879.5,
						382.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"src",
						0
					],
					"destination": [
						"timemap19",
						0
					],
					"midpoints": [
						29.5,
						386.0,
						268.0,
						386.0,
						268.0,
						316.0,
						700.0,
						316.0,
						700.0,
						80.0,
						729.5,
						80.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"src",
						0
					],
					"destination": [
						"timemap25",
						0
					],
					"midpoints": [
						29.5,
						386.0,
						268.0,
						386.0,
						268.0,
						368.0,
						729.5,
						368.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"src",
						0
					],
					"destination": [
						"fn15",
						1
					],
					"midpoints": [
						29.5,
						386.0,
						268.0,
						386.0,
						268.0,
						374.0,
						470.5,
						374.0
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
