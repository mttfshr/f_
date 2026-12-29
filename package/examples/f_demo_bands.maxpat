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
					"text": "Frequency-band processing",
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
					"text": "Split a picture by size of detail, process the broad shapes, then lay the fine detail back on top."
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
					"text": "jit.gl.pix vsynth @name bands_pic @adapt 0 @dim 1280 720 @type char"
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
						220.0,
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
					"id": "m_tiles_square",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						262.0,
						118.0,
						220.0,
						22.0
					],
					"text": "importmovie f_still_tiles_square.png",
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
						500.0,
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
						140.0,
						22.0
					],
					"text": "scale 0. 1. 10. 70.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "split",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						262.0,
						178.0,
						225.0,
						22.0
					],
					"text": "crossover_low $1, crossover_high $1",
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
						582.0,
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
						582.0,
						86.0,
						110.0,
						20.0
					],
					"text": "moves the split"
				}
			},
			{
				"box": {
					"id": "lf2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						582.0,
						104.0,
						110.0,
						20.0
					],
					"text": "point."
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
					"text": "Low X and High X are set to one value, so there"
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
					"text": "are two bands, and added together they are the picture."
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
					"text": "Play this: Pitch on the halftone, Master on the blend."
				}
			},
			{
				"box": {
					"id": "h1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						214.0,
						230.0,
						20.0
					],
					"text": "1. Split: f_crossover",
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
						48.0,
						232.0,
						230.0,
						20.0
					],
					"text": "Low band above, high below."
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
						214.0,
						230.0,
						20.0
					],
					"text": "2. Screen the low band: f_halftone",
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
						420.0,
						232.0,
						230.0,
						20.0
					],
					"text": "Only the broad shapes get dots."
				}
			},
			{
				"box": {
					"id": "h3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						728.0,
						214.0,
						170.0,
						20.0
					],
					"text": "3. Add detail: f_blend",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "h3b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						728.0,
						232.0,
						170.0,
						20.0
					],
					"text": "High band, Linear Light."
				}
			},
			{
				"box": {
					"id": "hr",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						920.0,
						214.0,
						230.0,
						20.0
					],
					"text": "Result",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "xo",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 4,
					"patching_rect": [
						20.0,
						266.0,
						164.0,
						247.0
					],
					"name": "f_crossover.maxpat",
					"varname": "xo",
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
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "vlo",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						220.0,
						266.0,
						170.0,
						150.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vlo",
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
					"id": "vhi",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						220.0,
						450.0,
						170.0,
						140.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vhi",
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
					"id": "ht",
					"maxclass": "bpatcher",
					"numinlets": 4,
					"numoutlets": 4,
					"patching_rect": [
						400.0,
						266.0,
						290.0,
						197.0
					],
					"name": "f_halftone.maxpat",
					"varname": "ht",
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
						"jit_gl_texture"
					]
				}
			},
			{
				"box": {
					"id": "vht",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						400.0,
						480.0,
						200.0,
						145.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vht",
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
					"id": "bl",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						710.0,
						266.0,
						155.0,
						246.0
					],
					"name": "f_blend.maxpat",
					"varname": "bl",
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
					"id": "out",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						895.0,
						266.0,
						245.0,
						250.0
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
					"text": "norm_on 1",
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
					"text": "screen 5, levels 3, plate_mode 0, pitch 0.016",
					"outlettype": [
						""
					]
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
					"text": "mode 15",
					"outlettype": [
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
						"m_tiles_square",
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
						565.5,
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
						"split",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"split",
						0
					],
					"destination": [
						"xo",
						0
					],
					"midpoints": [
						271.5,
						210.0,
						29.5,
						210.0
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
						"xo",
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
						"ht",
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
						"bl",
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
						"xo",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"xo",
						1
					],
					"destination": [
						"vlo",
						0
					],
					"midpoints": [
						77.8,
						536.0,
						202.0,
						536.0,
						202.0,
						258.0,
						229.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"xo",
						3
					],
					"destination": [
						"vhi",
						0
					],
					"midpoints": [
						174.5,
						524.0,
						194.0,
						524.0,
						194.0,
						438.0,
						229.5,
						438.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vlo",
						0
					],
					"destination": [
						"ht",
						0
					],
					"midpoints": [
						229.5,
						428.0,
						395.0,
						428.0,
						395.0,
						258.0,
						409.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ht",
						0
					],
					"destination": [
						"vht",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vht",
						0
					],
					"destination": [
						"bl",
						0
					],
					"midpoints": [
						409.5,
						640.0,
						700.0,
						640.0,
						700.0,
						258.0,
						719.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vhi",
						0
					],
					"destination": [
						"bl",
						1
					],
					"midpoints": [
						229.5,
						656.0,
						878.0,
						656.0,
						878.0,
						258.0,
						855.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"bl",
						0
					],
					"destination": [
						"out",
						0
					],
					"midpoints": [
						719.5,
						545.0,
						886.0,
						545.0,
						886.0,
						258.0,
						904.5,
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
