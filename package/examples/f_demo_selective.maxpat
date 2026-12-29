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
					"text": "Selective color and tone",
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
					"text": "Change one part of a picture at a time: select pixels by brightness, then by hue, then by tone."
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
					"id": "load",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						420.0,
						260.0,
						22.0
					],
					"text": "importmovie f_still_leaves.png",
					"outlettype": [
						""
					]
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
					"id": "mat",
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
					"id": "pic",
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
					"text": "jit.gl.pix vsynth @name selective_pic @adapt 0 @dim 1280 720 @type char"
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
						62.0,
						230.0,
						144.0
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
					"id": "lc",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						262.0,
						68.0,
						170.0,
						20.0
					],
					"text": "Another picture (click)"
				}
			},
			{
				"box": {
					"id": "m_leaves",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						262.0,
						90.0,
						200.0,
						22.0
					],
					"text": "importmovie f_still_leaves.png",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m_fruit",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						262.0,
						118.0,
						200.0,
						22.0
					],
					"text": "importmovie f_still_fruit.png",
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
						490.0,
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
						""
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
					"text": "waveform 0, freq_range 0, freq 0.05",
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
						262.0,
						150.0,
						150.0,
						22.0
					],
					"text": "scale 0. 1. -180. 180.",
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
						262.0,
						178.0,
						110.0,
						22.0
					],
					"text": "prepend hue_shift",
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
						572.0,
						68.0,
						110.0,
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
						572.0,
						86.0,
						110.0,
						20.0
					],
					"text": "turns the picked"
				}
			},
			{
				"box": {
					"id": "lf2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						572.0,
						104.0,
						110.0,
						20.0
					],
					"text": "color."
				}
			},
			{
				"box": {
					"id": "why0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						700.0,
						62.0,
						320.0,
						20.0
					],
					"text": "Each stage changes only the pixels it selects"
				}
			},
			{
				"box": {
					"id": "why1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						700.0,
						80.0,
						320.0,
						20.0
					],
					"text": "and passes the others on, so the three stack."
				}
			},
			{
				"box": {
					"id": "why2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						700.0,
						106.0,
						320.0,
						20.0
					],
					"text": "Play this: the Low and High handles on 1,"
				}
			},
			{
				"box": {
					"id": "why3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						700.0,
						124.0,
						320.0,
						20.0
					],
					"text": "the color strip on 2, Mids on 3."
				}
			},
			{
				"box": {
					"id": "h0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						214.0,
						200.0,
						20.0
					],
					"text": "1. Brightness: f_luma_processor",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "h0b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						232.0,
						200.0,
						20.0
					],
					"text": "The dark ground turns white."
				}
			},
			{
				"box": {
					"id": "h1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						214.0,
						200.0,
						20.0
					],
					"text": "2. Hue: f_hue_processor",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "h1b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						232.0,
						200.0,
						20.0
					],
					"text": "Only the green band turns."
				}
			},
			{
				"box": {
					"id": "h2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						480.0,
						214.0,
						200.0,
						20.0
					],
					"text": "3. Tone: f_tone_curve",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "h2b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						480.0,
						232.0,
						200.0,
						20.0
					],
					"text": "Deepens the midtones."
				}
			},
			{
				"box": {
					"id": "luma",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						266.0,
						150.0,
						120.0
					],
					"name": "f_luma_processor.maxpat",
					"varname": "luma",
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
					"id": "v0",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						472.0,
						190.0,
						150.0
					],
					"name": "vs_preview.maxpat",
					"varname": "v0",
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
					"id": "hue",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						240.0,
						266.0,
						150.0,
						120.0
					],
					"name": "f_hue_processor.maxpat",
					"varname": "hue",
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
					"id": "v1",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						240.0,
						472.0,
						190.0,
						150.0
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
					"id": "tone",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						460.0,
						266.0,
						150.0,
						132.0
					],
					"name": "f_tone_curve.maxpat",
					"varname": "tone",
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
						460.0,
						472.0,
						190.0,
						150.0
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
					"text": "low_mid 0., mid_high 0.17, edge_falloff 0.03, hue_shift 0., lum_shift 0.8, sat_amt -1.",
					"outlettype": [
						""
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
					"text": "shadows 0., midtones -0.2, highlights 0., edge_falloff 0.15",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "hr",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						700.0,
						214.0,
						120.0,
						20.0
					],
					"text": "Result",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "out",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						670.0,
						266.0,
						470.0,
						356.0
					],
					"name": "vs_preview.maxpat",
					"varname": "out",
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
						"lb",
						0
					],
					"destination": [
						"load",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"load",
						0
					],
					"destination": [
						"mat",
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
						"mat",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"mat",
						0
					],
					"destination": [
						"pic",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pic",
						0
					],
					"destination": [
						"src",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m_leaves",
						0
					],
					"destination": [
						"mat",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m_fruit",
						0
					],
					"destination": [
						"mat",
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
						555.5,
						144.0,
						271.5,
						144.0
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
						"hue",
						0
					],
					"midpoints": [
						271.5,
						210.0,
						249.5,
						210.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"luma",
						0
					],
					"destination": [
						"v0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"hue",
						0
					],
					"destination": [
						"v1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tone",
						0
					],
					"destination": [
						"v2",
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
						"luma",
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
						"tone",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"src",
						0
					],
					"destination": [
						"luma",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"luma",
						0
					],
					"destination": [
						"hue",
						0
					],
					"midpoints": [
						29.5,
						452.0,
						218.0,
						452.0,
						218.0,
						258.0,
						249.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"hue",
						0
					],
					"destination": [
						"tone",
						0
					],
					"midpoints": [
						249.5,
						452.0,
						438.0,
						452.0,
						438.0,
						258.0,
						469.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tone",
						0
					],
					"destination": [
						"out",
						0
					],
					"midpoints": [
						469.5,
						452.0,
						650.0,
						452.0,
						650.0,
						258.0,
						679.5,
						258.0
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
