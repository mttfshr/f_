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
					"text": "Chladni figures",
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
					"text": "One note number is played as a tone and picks a plate's figure; sand then collects on the figure's still lines."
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
					"id": "chladni",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 3,
					"patching_rect": [
						320.0,
						150.0,
						153.0,
						191.0
					],
					"name": "f_chladni.maxpat",
					"varname": "chladni",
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
					"id": "t6",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						90.0,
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
					"id": "o9",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1760.0,
						40.0,
						90.0,
						22.0
					],
					"text": "metro 6000",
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
						1760.0,
						68.0,
						80.0,
						22.0
					],
					"text": "counter 0 5",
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
					"numoutlets": 2,
					"patching_rect": [
						1760.0,
						96.0,
						190.0,
						22.0
					],
					"text": "zl lookup 40 52 63 47 70 57",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "314",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						2400.0,
						96.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "314",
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
					"id": "particles17",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						700.0,
						120.0,
						153.0,
						257.0
					],
					"name": "f_particles.maxpat",
					"varname": "particles17",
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
						150.0,
						20.0
					],
					"text": "1. One note",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "st",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						92.0,
						150.0,
						20.0
					],
					"text": "a new note every 6 s"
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
					"text": "1",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "n40",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						122.0,
						34.0,
						22.0
					],
					"text": "40",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "n52",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						58.0,
						122.0,
						34.0,
						22.0
					],
					"text": "52",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "n63",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						96.0,
						122.0,
						34.0,
						22.0
					],
					"text": "63",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "n47",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						134.0,
						122.0,
						34.0,
						22.0
					],
					"text": "47",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "n70",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						172.0,
						122.0,
						34.0,
						22.0
					],
					"text": "70",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "n57",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						210.0,
						122.0,
						34.0,
						22.0
					],
					"text": "57",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "num",
					"maxclass": "number",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						170.0,
						56.0,
						22.0
					],
					"parameter_enable": 0,
					"outlettype": [
						"",
						"bang"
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
					"text": "40",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "mtof",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						230.0,
						40.0,
						22.0
					],
					"text": "mtof",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "cyc",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						262.0,
						50.0,
						22.0
					],
					"text": "cycle~",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "amp",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						340.0,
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
					"id": "dac",
					"maxclass": "ezdac~",
					"numinlets": 2,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						380.0,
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
						100.0,
						240.0,
						70.0,
						24.0
					],
					"parameter_enable": 0,
					"minimum": 0.0,
					"maximum": 1.0,
					"format": 6,
					"outlettype": [
						"",
						"bang"
					]
				}
			},
			{
				"box": {
					"id": "pk",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						100.0,
						272.0,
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
					"id": "ln",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						100.0,
						304.0,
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
					"id": "v2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						100.0,
						218.0,
						130.0,
						20.0
					],
					"text": "2. Volume (0 to 1)"
				}
			},
			{
				"box": {
					"id": "v1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						72.0,
						394.0,
						140.0,
						20.0
					],
					"text": "1. press the speaker"
				}
			},
			{
				"box": {
					"id": "pn",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						180.0,
						170.0,
						90.0,
						22.0
					],
					"text": "prepend note",
					"outlettype": [
						""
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
						320.0,
						66.0,
						220.0,
						20.0
					],
					"text": "2. The plate: f_chladni",
					"fontface": 1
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
					"text": "linesharpness 8.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vfig",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						320.0,
						390.0,
						300.0,
						300.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vfig",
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
						700.0,
						66.0,
						220.0,
						20.0
					],
					"text": "3. Sand: f_particles",
					"fontface": 1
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
					"text": "push_mode 1, speed_pct 0.4, size 1, respawn_pct 0.3, gain 2.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vsand",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						700.0,
						390.0,
						300.0,
						300.0
					],
					"name": "vs_preview.maxpat",
					"varname": "vsand",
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
					"id": "t1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						130.0,
						220.0,
						20.0
					],
					"text": "Higher notes pick finer"
				}
			},
			{
				"box": {
					"id": "t1b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						148.0,
						220.0,
						20.0
					],
					"text": "figures."
				}
			},
			{
				"box": {
					"id": "t2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						180.0,
						220.0,
						20.0
					],
					"text": "The plate does not listen:"
				}
			},
			{
				"box": {
					"id": "t2b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						198.0,
						220.0,
						20.0
					],
					"text": "the number picks the figure,"
				}
			},
			{
				"box": {
					"id": "t2c",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						216.0,
						220.0,
						20.0
					],
					"text": "the same number as the tone."
				}
			},
			{
				"box": {
					"id": "t3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						250.0,
						220.0,
						20.0
					],
					"text": "Out 2 is how hard the plate"
				}
			},
			{
				"box": {
					"id": "t3b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						268.0,
						220.0,
						20.0
					],
					"text": "moves. It pushes the sand"
				}
			},
			{
				"box": {
					"id": "t3c",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						286.0,
						220.0,
						20.0
					],
					"text": "off the moving parts."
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
						"314",
						0
					],
					"destination": [
						"chladni",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t6",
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
						"t6",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"n40",
						0
					],
					"destination": [
						"num",
						0
					],
					"midpoints": [
						29.5,
						154.0,
						29.5,
						154.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"n52",
						0
					],
					"destination": [
						"num",
						0
					],
					"midpoints": [
						67.5,
						154.0,
						29.5,
						154.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"n63",
						0
					],
					"destination": [
						"num",
						0
					],
					"midpoints": [
						105.5,
						154.0,
						29.5,
						154.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"n47",
						0
					],
					"destination": [
						"num",
						0
					],
					"midpoints": [
						143.5,
						154.0,
						29.5,
						154.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"n70",
						0
					],
					"destination": [
						"num",
						0
					],
					"midpoints": [
						181.5,
						154.0,
						29.5,
						154.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"n57",
						0
					],
					"destination": [
						"num",
						0
					],
					"midpoints": [
						219.5,
						154.0,
						29.5,
						154.0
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
						"num",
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
						"num",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"num",
						0
					],
					"destination": [
						"mtof",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mtof",
						0
					],
					"destination": [
						"cyc",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"cyc",
						0
					],
					"destination": [
						"amp",
						0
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
						"pk",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pk",
						0
					],
					"destination": [
						"ln",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"amp",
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
						"ln",
						0
					],
					"destination": [
						"amp",
						1
					],
					"midpoints": [
						109.5,
						332.0,
						50.5,
						332.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"amp",
						0
					],
					"destination": [
						"dac",
						1
					],
					"midpoints": [
						29.5,
						372.0,
						55.5,
						372.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"num",
						0
					],
					"destination": [
						"pn",
						0
					],
					"midpoints": [
						29.5,
						200.0,
						160.0,
						200.0,
						160.0,
						162.0,
						189.5,
						162.0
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
						"chladni",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"pn",
						0
					],
					"destination": [
						"chladni",
						0
					],
					"midpoints": [
						189.5,
						204.0,
						300.0,
						204.0,
						300.0,
						136.0,
						329.5,
						136.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"chladni",
						0
					],
					"destination": [
						"vfig",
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
						"particles17",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"chladni",
						2
					],
					"destination": [
						"particles17",
						1
					],
					"midpoints": [
						463.5,
						358.0,
						650.0,
						358.0,
						650.0,
						104.0,
						843.5,
						104.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"particles17",
						0
					],
					"destination": [
						"vsand",
						0
					]
				}
			}
		]
	}
}
