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
						600.0,
						30.0
					],
					"text": "Convolution and phase swap",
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
					"text": "Two ways to take a picture apart into frequencies and put it back with another picture's part."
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
					"id": "pix15",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						3200.0,
						500.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_trans_kernel @adapt 0 @dim 640 640 @type char",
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
									"code": "p = norm - vec(0.5, 0.5);\nang = atan2(p.y, p.x);\nrad = length(p);\nrim = 0.06 + 0.045 * cos(ang * 5);\nv = 1 - smoothstep(rim - 0.004, rim, rad);\nout1 = vec(v, v, v, 1);",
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
						3200.0,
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
					"id": "pix19",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						3200.0,
						600.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_trans_grain @adapt 0 @dim 640 640 @type char",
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
									"code": "p = floor(norm * 90);\nv = fract(sin(dot(p, vec(12.9898, 78.233))) * 43758.5453);\ns = 0.5 + 0.5 * sin((norm.x + norm.y) * 140);\nv = mix(v, s, 0.6);\nout1 = vec(v, v, v, 1);",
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
						3200.0,
						572.0,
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
					"id": "convolve22",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						90.0,
						250.0,
						185.0,
						90.0
					],
					"name": "f_convolve.maxpat",
					"varname": "convolve22",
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
					"id": "phasemag26",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						490.0,
						270.0,
						127.0,
						185.0
					],
					"name": "f_phasemag.maxpat",
					"varname": "phasemag26",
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
						2100.0,
						360.0,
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
			},
			{
				"box": {
					"id": "rdraw",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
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
					"id": "stars_load",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						420.0,
						260.0,
						22.0
					],
					"text": "importmovie f_still_stars.png",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "stars_mat",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2100.0,
						448.0,
						170.0,
						22.0
					],
					"text": "jit.matrix 4 char 1280 720",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "stars",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2100.0,
						480.0,
						220.0,
						22.0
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
										20.0,
										20.0,
										40.0,
										22.0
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
										90.0,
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
										"g0",
										0
									],
									"destination": [
										"g2",
										0
									]
								}
							}
						]
					},
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name transplant_stars @adapt 0 @dim 1280 720 @type char"
				}
			},
			{
				"box": {
					"id": "letter_load",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2380.0,
						420.0,
						260.0,
						22.0
					],
					"text": "importmovie f_still_letter.png",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "letter_mat",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2380.0,
						448.0,
						170.0,
						22.0
					],
					"text": "jit.matrix 4 char 1280 720",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "letter",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						2380.0,
						480.0,
						220.0,
						22.0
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
										20.0,
										20.0,
										40.0,
										22.0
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
										90.0,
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
										"g0",
										0
									],
									"destination": [
										"g2",
										0
									]
								}
							}
						]
					},
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"text": "jit.gl.pix vsynth @name transplant_letter @adapt 0 @dim 1280 720 @type char"
				}
			},
			{
				"box": {
					"id": "h1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						62.0,
						260.0,
						20.0
					],
					"text": "1. Convolution: f_convolve",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "v1",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						88.0,
						180.0,
						130.0
					],
					"name": "vs_preview.maxpat",
					"varname": "v1",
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
					"id": "v2",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						210.0,
						88.0,
						130.0,
						130.0
					],
					"name": "vs_preview.maxpat",
					"varname": "v2",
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
					"id": "l1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						44.0,
						220.0,
						70.0,
						20.0
					],
					"text": "picture"
				}
			},
			{
				"box": {
					"id": "l2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						290.0,
						220.0,
						60.0,
						20.0
					],
					"text": "shape"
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
					"text": "gain 4",
					"outlettype": [
						""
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
						20.0,
						390.0,
						340.0,
						280.0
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
					"id": "ta",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						676.0,
						340.0,
						20.0
					],
					"text": "Every bright dot becomes a copy of the shape."
				}
			},
			{
				"box": {
					"id": "h2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						420.0,
						62.0,
						260.0,
						20.0
					],
					"text": "2. Phase swap: f_phasemag",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "v3",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						420.0,
						88.0,
						160.0,
						130.0
					],
					"name": "vs_preview.maxpat",
					"varname": "v3",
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
					"id": "v4",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						590.0,
						88.0,
						160.0,
						130.0
					],
					"name": "vs_preview.maxpat",
					"varname": "v4",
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
					"id": "l3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						444.0,
						220.0,
						60.0,
						20.0
					],
					"text": "grain"
				}
			},
			{
				"box": {
					"id": "l4",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						690.0,
						220.0,
						60.0,
						20.0
					],
					"text": "layout"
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
					"text": "gain 1.5, window 0, out_range 0",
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
						790.0,
						88.0,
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
					"text": "waveform 0, freq_range 0, freq 0.08",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "sc",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						176.0,
						130.0,
						22.0
					],
					"text": "scale 0. 1. 0. 100.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "pre",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						790.0,
						204.0,
						130.0,
						22.0
					],
					"text": "prepend hybrid_pct",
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
						872.0,
						94.0,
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
						872.0,
						112.0,
						120.0,
						20.0
					],
					"text": "fades Hybrid."
				}
			},
			{
				"box": {
					"id": "outb",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						660.0,
						300.0,
						420.0,
						340.0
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
					"id": "tb0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660.0,
						646.0,
						300.0,
						20.0
					],
					"text": "At Hybrid 0, the letter's layout carries"
				}
			},
			{
				"box": {
					"id": "tb1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660.0,
						664.0,
						300.0,
						20.0
					],
					"text": "the grain. At 100 the swap is reversed."
				}
			},
			{
				"box": {
					"id": "play0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						420.0,
						500.0,
						200.0,
						20.0
					],
					"text": "Play this: Gain on f_convolve,"
				}
			},
			{
				"box": {
					"id": "play1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						420.0,
						518.0,
						200.0,
						20.0
					],
					"text": "Range on f_phasemag."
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
			},
			{
				"patchline": {
					"source": [
						"lb",
						0
					],
					"destination": [
						"stars_load",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"stars_load",
						0
					],
					"destination": [
						"stars_mat",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rdraw",
						0
					],
					"destination": [
						"stars_mat",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"stars_mat",
						0
					],
					"destination": [
						"stars",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lb",
						0
					],
					"destination": [
						"letter_load",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"letter_load",
						0
					],
					"destination": [
						"letter_mat",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rdraw",
						0
					],
					"destination": [
						"letter_mat",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"letter_mat",
						0
					],
					"destination": [
						"letter",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"stars",
						0
					],
					"destination": [
						"v1",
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
						"v2",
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
						"convolve22",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"v1",
						0
					],
					"destination": [
						"convolve22",
						0
					],
					"midpoints": [
						29.5,
						240.0,
						99.5,
						240.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"v2",
						0
					],
					"destination": [
						"convolve22",
						1
					],
					"midpoints": [
						219.5,
						240.0,
						265.5,
						240.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"convolve22",
						0
					],
					"destination": [
						"outa",
						0
					],
					"midpoints": [
						99.5,
						368.0,
						29.5,
						368.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pix19",
						0
					],
					"destination": [
						"v3",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"letter",
						0
					],
					"destination": [
						"v4",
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
						"phasemag26",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"v3",
						0
					],
					"destination": [
						"phasemag26",
						0
					],
					"midpoints": [
						429.5,
						246.0,
						499.5,
						246.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"v4",
						0
					],
					"destination": [
						"phasemag26",
						1
					],
					"midpoints": [
						599.5,
						246.0,
						607.5,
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
						855.5,
						170.0,
						799.5,
						170.0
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
						"pre",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pre",
						0
					],
					"destination": [
						"phasemag26",
						0
					],
					"midpoints": [
						799.5,
						258.0,
						499.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"phasemag26",
						0
					],
					"destination": [
						"outb",
						0
					],
					"midpoints": [
						499.5,
						472.0,
						640.0,
						472.0,
						640.0,
						290.0,
						669.5,
						290.0
					]
				}
			}
		]
	}
}
