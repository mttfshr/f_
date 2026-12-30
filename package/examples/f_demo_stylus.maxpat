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
					"text": "Image as waveform",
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
					"text": "A circle through a picture is one cycle of sound. Repeats around the circle set which harmonics you hear."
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
					"id": "c37",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						890.0,
						92.0,
						180.0,
						20.0
					],
					"text": "1. press the speaker below",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c38",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						890.0,
						156.0,
						180.0,
						20.0
					],
					"text": "2. Volume (0 to 1)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "dac",
					"maxclass": "ezdac~",
					"numinlets": 2,
					"numoutlets": 0,
					"patching_rect": [
						890.0,
						360.0,
						45.0,
						45.0
					]
				}
			},
			{
				"box": {
					"id": "vol",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						890.0,
						180.0,
						70.0,
						24.0
					],
					"minimum": 0.0,
					"maximum": 1.0,
					"parameter_enable": 0,
					"outlettype": [
						"",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "o39",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						890.0,
						214.0,
						70.0,
						22.0
					],
					"text": "pack 0. 80",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o40",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						890.0,
						244.0,
						40.0,
						22.0
					],
					"text": "line~",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "o41",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						890.0,
						320.0,
						40.0,
						22.0
					],
					"text": "*~",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c43",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						890.0,
						634.0,
						250.0,
						20.0
					],
					"text": "spectrum: pitch up, time across",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "spec",
					"maxclass": "spectroscope~",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						890.0,
						450.0,
						250.0,
						180.0
					],
					"sono": 1,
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
			},
			{
				"box": {
					"id": "h1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						66.0,
						200.0,
						20.0
					],
					"text": "1. Picture: vs_wfg_3",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "osc",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						150.0,
						178.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "osc",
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
					"text": "freq 120, angle 30, speed 0.02, shape 0.5, bias 50.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "f1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						92.0,
						54.0,
						22.0
					],
					"text": "freq 30",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "f2",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						80.0,
						92.0,
						54.0,
						22.0
					],
					"text": "freq 80",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "f3",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						140.0,
						92.0,
						60.0,
						22.0
					],
					"text": "freq 200",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vosc",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						300.0,
						200.0,
						130.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vosc",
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
					"id": "h2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						66.0,
						200.0,
						20.0
					],
					"text": "2. Repeat it: f_ngon",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "ngon",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						260.0,
						150.0,
						149.0,
						86.0
					],
					"name": "f_ngon.maxpat",
					"varname": "ngon",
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
					"text": "n_mirrors 3",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "n2",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						260.0,
						92.0,
						76.0,
						22.0
					],
					"text": "n_mirrors 3",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "n6",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						342.0,
						92.0,
						76.0,
						22.0
					],
					"text": "n_mirrors 6",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "by1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						280.0,
						248.0,
						62.0,
						22.0
					],
					"text": "bypass 1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "by0",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						348.0,
						248.0,
						62.0,
						22.0
					],
					"text": "bypass 0",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vngon",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						260.0,
						300.0,
						200.0,
						200.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vngon",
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
					"id": "h3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						500.0,
						66.0,
						200.0,
						20.0
					],
					"text": "3. Play it: f_stylus",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "sty",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						500.0,
						150.0,
						196.0,
						168.0
					],
					"name": "f_stylus.maxpat",
					"varname": "sty",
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
					"text": "radius 0.25, center_x 0.5, center_y 0.5, width 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "p1",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						500.0,
						92.0,
						56.0,
						22.0
					],
					"text": "note 31",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "p2",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						562.0,
						92.0,
						56.0,
						22.0
					],
					"text": "note 43",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c0",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						624.0,
						92.0,
						80.0,
						22.0
					],
					"text": "center_x 0.5",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c6",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						710.0,
						92.0,
						80.0,
						22.0
					],
					"text": "center_x 0.6",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vsty",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						500.0,
						350.0,
						350.0,
						350.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vsty",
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
					"id": "h4",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						890.0,
						66.0,
						200.0,
						20.0
					],
					"text": "4. Listen",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "t1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						540.0,
						220.0,
						20.0
					],
					"text": "Freq: more stripes, a"
				}
			},
			{
				"box": {
					"id": "t1b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						558.0,
						220.0,
						20.0
					],
					"text": "brighter tone."
				}
			},
			{
				"box": {
					"id": "t2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						540.0,
						220.0,
						20.0
					],
					"text": "n_mirrors 6: the circle"
				}
			},
			{
				"box": {
					"id": "t2b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						558.0,
						220.0,
						20.0
					],
					"text": "repeats 6 times, so only"
				}
			},
			{
				"box": {
					"id": "t2c",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						576.0,
						220.0,
						20.0
					],
					"text": "every 6th harmonic"
				}
			},
			{
				"box": {
					"id": "t2d",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						594.0,
						220.0,
						20.0
					],
					"text": "sounds. bypass 1"
				}
			},
			{
				"box": {
					"id": "t2e",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						612.0,
						220.0,
						20.0
					],
					"text": "compares."
				}
			},
			{
				"box": {
					"id": "t3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						890.0,
						660.0,
						220.0,
						20.0
					],
					"text": "center_x 0.6 moves the circle"
				}
			},
			{
				"box": {
					"id": "t3b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						890.0,
						676.0,
						220.0,
						20.0
					],
					"text": "off the fold's center: the"
				}
			},
			{
				"box": {
					"id": "t3c",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						890.0,
						692.0,
						220.0,
						20.0
					],
					"text": "other harmonics come back."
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
						"osc",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"f1",
						0
					],
					"destination": [
						"osc",
						0
					],
					"midpoints": [
						29.5,
						134.0,
						29.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"f2",
						0
					],
					"destination": [
						"osc",
						0
					],
					"midpoints": [
						89.5,
						134.0,
						29.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"f3",
						0
					],
					"destination": [
						"osc",
						0
					],
					"midpoints": [
						149.5,
						134.0,
						29.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"osc",
						0
					],
					"destination": [
						"vosc",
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
						"ngon",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"n2",
						0
					],
					"destination": [
						"ngon",
						0
					],
					"midpoints": [
						269.5,
						134.0,
						269.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"n6",
						0
					],
					"destination": [
						"ngon",
						0
					],
					"midpoints": [
						351.5,
						134.0,
						269.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"by1",
						0
					],
					"destination": [
						"ngon",
						0
					],
					"midpoints": [
						289.5,
						280.0,
						424.0,
						280.0,
						424.0,
						142.0,
						269.5,
						142.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"by0",
						0
					],
					"destination": [
						"ngon",
						0
					],
					"midpoints": [
						357.5,
						280.0,
						424.0,
						280.0,
						424.0,
						142.0,
						269.5,
						142.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ngon",
						0
					],
					"destination": [
						"vngon",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vosc",
						0
					],
					"destination": [
						"ngon",
						0
					],
					"midpoints": [
						29.5,
						444.0,
						240.0,
						444.0,
						240.0,
						142.0,
						269.5,
						142.0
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
						"sty",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"p1",
						0
					],
					"destination": [
						"sty",
						0
					],
					"midpoints": [
						509.5,
						134.0,
						509.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p2",
						0
					],
					"destination": [
						"sty",
						0
					],
					"midpoints": [
						571.5,
						134.0,
						509.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c0",
						0
					],
					"destination": [
						"sty",
						0
					],
					"midpoints": [
						633.5,
						134.0,
						509.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c6",
						0
					],
					"destination": [
						"sty",
						0
					],
					"midpoints": [
						719.5,
						134.0,
						509.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sty",
						0
					],
					"destination": [
						"vsty",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vngon",
						0
					],
					"destination": [
						"sty",
						0
					],
					"midpoints": [
						269.5,
						510.0,
						480.0,
						510.0,
						480.0,
						142.0,
						509.5,
						142.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vol",
						0
					],
					"destination": [
						"o39",
						0
					]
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
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o40",
						0
					],
					"destination": [
						"o41",
						1
					],
					"midpoints": [
						899.5,
						290.0,
						920.5,
						290.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sty",
						1
					],
					"destination": [
						"o41",
						0
					],
					"midpoints": [
						598.0,
						330.0,
						874.0,
						330.0,
						874.0,
						310.0,
						899.5,
						310.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o41",
						0
					],
					"destination": [
						"dac",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o41",
						0
					],
					"destination": [
						"dac",
						1
					],
					"midpoints": [
						899.5,
						351.0,
						925.5,
						351.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"sty",
						1
					],
					"destination": [
						"spec",
						0
					],
					"midpoints": [
						598.0,
						330.0,
						874.0,
						330.0,
						874.0,
						442.0,
						899.5,
						442.0
					]
				}
			}
		]
	}
}
