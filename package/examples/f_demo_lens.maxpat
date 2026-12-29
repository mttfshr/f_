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
					"text": "Lens and dome projection",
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
						820.0,
						20.0
					],
					"text": "Fold a picture in mirrors, bend it through a lens, then wrap it onto a sphere for a round screen."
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
						160.0,
						68.0,
						220.0,
						20.0
					],
					"text": "The picture (click for another)",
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
						2100.0,
						480.0,
						220.0,
						22.0
					],
					"text": "jit.gl.pix vsynth @name demo_lens_scene @adapt 0 @dim 640 640 @type char",
					"outlettype": [
						"jit_gl_texture",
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
						2100.0,
						420.0,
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
					"id": "preview13",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						62.0,
						130.0,
						144.0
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
					"id": "grader14",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						266.0,
						152.0,
						179.0
					],
					"name": "f_channel_grader.maxpat",
					"varname": "grader14",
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
						212.0,
						320.0,
						22.0
					],
					"text": "r_gain 0.3, b_lift 0.25, g_gamma -0.3",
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
						48.0,
						214.0,
						160.0,
						20.0
					],
					"text": "1. f_channel_grader",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview17",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						504.0,
						180.0,
						210.0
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
					"id": "ngon18",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						220.0,
						266.0,
						149.0,
						86.0
					],
					"name": "f_ngon.maxpat",
					"varname": "ngon18",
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
					"id": "m19",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "n_mirrors 6., scale 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c20",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						248.0,
						214.0,
						160.0,
						20.0
					],
					"text": "2. Fold: f_ngon",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview21",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						210.0,
						504.0,
						180.0,
						210.0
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
					"id": "lens22",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 1,
					"patching_rect": [
						420.0,
						266.0,
						231.0,
						182.0
					],
					"name": "f_lens.maxpat",
					"varname": "lens22",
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
					"id": "m23",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "aberration 0.5, distortion -0.6, halation 0.4",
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
						448.0,
						214.0,
						220.0,
						20.0
					],
					"text": "3. Bend: f_lens",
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
						420.0,
						504.0,
						210.0,
						210.0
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
					"id": "stereo26",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						890.0,
						266.0,
						159.5,
						230.0
					],
					"name": "f_stereo.maxpat",
					"varname": "stereo26",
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
					"id": "c27",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						918.0,
						214.0,
						220.0,
						20.0
					],
					"text": "5. Project: f_stereo",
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
						890.0,
						504.0,
						250.0,
						210.0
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
					"id": "o34",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						220.0,
						160.0,
						130.0,
						22.0
					],
					"text": "scale 0. 1. 0. 6.28",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o35",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						220.0,
						188.0,
						110.0,
						22.0
					],
					"text": "prepend rotation",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o39",
					"maxclass": "newobj",
					"numinlets": 6,
					"numoutlets": 1,
					"patching_rect": [
						890.0,
						160.0,
						140.0,
						22.0
					],
					"text": "scale 0. 1. 0.35 0.65",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o40",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						890.0,
						188.0,
						90.0,
						22.0
					],
					"text": "prepend lon",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "s1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						160.0,
						90.0,
						200.0,
						22.0
					],
					"text": "importmovie f_still_leaves_square.png"
				}
			},
			{
				"box": {
					"id": "s2",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_matrix",
						""
					],
					"patching_rect": [
						2100.0,
						450.0,
						170.0,
						22.0
					],
					"text": "jit.matrix 4 char 720 720"
				}
			},
			{
				"box": {
					"id": "s3",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						160.0,
						118.0,
						200.0,
						22.0
					],
					"text": "importmovie f_still_tiles_square.png"
				}
			},
			{
				"box": {
					"id": "lfo",
					"maxclass": "bpatcher",
					"name": "vs_lfo.maxpat",
					"varname": "lfo",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"patching_rect": [
						430.0,
						62.0,
						75.0,
						73.5
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "m_lfo",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "waveform 0, freq_range 0, freq 0.03"
				}
			},
			{
				"box": {
					"id": "ch6_35",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						512.0,
						68.0,
						120.0,
						20.0
					],
					"text": "A Vsynth LFO"
				}
			},
			{
				"box": {
					"id": "ch6_36",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						512.0,
						86.0,
						120.0,
						20.0
					],
					"text": "turns the mirrors"
				}
			},
			{
				"box": {
					"id": "ch6_37",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						512.0,
						104.0,
						120.0,
						20.0
					],
					"text": "and the globe."
				}
			},
			{
				"box": {
					"id": "ch6_38",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660.0,
						68.0,
						340.0,
						20.0
					],
					"text": "Mirrors, lenses and spheres all move where"
				}
			},
			{
				"box": {
					"id": "ch6_39",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660.0,
						86.0,
						340.0,
						20.0
					],
					"text": "each pixel samples. Projection goes last, since"
				}
			},
			{
				"box": {
					"id": "ch6_40",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660.0,
						104.0,
						340.0,
						20.0
					],
					"text": "its result is shaped for the screen."
				}
			},
			{
				"box": {
					"id": "ch6_41",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660.0,
						130.0,
						340.0,
						20.0
					],
					"text": "Play this: N Mirrors, Distort and Lat."
				}
			},
			{
				"box": {
					"id": "ch6_42",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						232.0,
						160.0,
						20.0
					],
					"text": "Changes color only."
				}
			},
			{
				"box": {
					"id": "ch6_43",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						248.0,
						232.0,
						160.0,
						20.0
					],
					"text": "Mirrors repeat one wedge."
				}
			},
			{
				"box": {
					"id": "ch6_44",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						448.0,
						232.0,
						220.0,
						20.0
					],
					"text": "Moves samples in or out by radius."
				}
			},
			{
				"box": {
					"id": "ch6_45",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						918.0,
						232.0,
						220.0,
						20.0
					],
					"text": "Wraps it on a globe."
				}
			},
			{
				"box": {
					"id": "flip",
					"maxclass": "bpatcher",
					"name": "vs_flip&swap.maxpat",
					"varname": "flip",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						680.0,
						296.0,
						112.0,
						48.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "polar",
					"maxclass": "bpatcher",
					"name": "vs_poltocar.maxpat",
					"varname": "polar",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						680.0,
						266.0,
						64.0,
						17.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "m_flip",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						2100.0,
						380.0,
						320.0,
						22.0
					],
					"text": "invy 1"
				}
			},
			{
				"box": {
					"id": "preview_polar",
					"maxclass": "bpatcher",
					"name": "vs_preview.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						680.0,
						504.0,
						180.0,
						210.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "c_orient",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						708.0,
						214.0,
						170.0,
						20.0
					],
					"text": "4. Face it: polar, flip",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c_orient2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						708.0,
						232.0,
						170.0,
						20.0
					],
					"text": "Center goes to the front."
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
						"pix6",
						0
					],
					"destination": [
						"preview13",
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
						"grader14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"grader14",
						0
					],
					"destination": [
						"preview17",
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
						"m19",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m19",
						0
					],
					"destination": [
						"ngon18",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"ngon18",
						0
					],
					"destination": [
						"preview21",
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
						"lens22",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"lens22",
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
						"stereo26",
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
						"o34",
						0
					],
					"destination": [
						"o35",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o35",
						0
					],
					"destination": [
						"ngon18",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o39",
						0
					],
					"destination": [
						"o40",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o40",
						0
					],
					"destination": [
						"stereo26",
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
						"s1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"s1",
						0
					],
					"destination": [
						"s2",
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
						"s2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"s2",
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
						"preview13",
						0
					],
					"destination": [
						"grader14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s3",
						0
					],
					"destination": [
						"s2",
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
						"m_lfo",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m_lfo",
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
						"del",
						0
					],
					"destination": [
						"m_flip",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m_flip",
						0
					],
					"destination": [
						"flip",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"grader14",
						0
					],
					"destination": [
						"ngon18",
						0
					],
					"midpoints": [
						29.5,
						452.0,
						198.0,
						452.0,
						198.0,
						258.0,
						229.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ngon18",
						0
					],
					"destination": [
						"lens22",
						0
					],
					"midpoints": [
						229.5,
						362.0,
						398.0,
						362.0,
						398.0,
						258.0,
						429.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"lens22",
						0
					],
					"destination": [
						"polar",
						0
					],
					"midpoints": [
						429.5,
						458.0,
						664.0,
						458.0,
						664.0,
						258.0,
						689.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"polar",
						0
					],
					"destination": [
						"flip",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"flip",
						0
					],
					"destination": [
						"preview_polar",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"flip",
						0
					],
					"destination": [
						"stereo26",
						0
					],
					"midpoints": [
						689.5,
						368.0,
						872.0,
						368.0,
						872.0,
						258.0,
						899.5,
						258.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"lfo",
						1
					],
					"destination": [
						"o34",
						0
					],
					"midpoints": [
						495.5,
						148.0,
						229.5,
						148.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"lfo",
						1
					],
					"destination": [
						"o39",
						0
					],
					"midpoints": [
						495.5,
						148.0,
						899.5,
						148.0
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
