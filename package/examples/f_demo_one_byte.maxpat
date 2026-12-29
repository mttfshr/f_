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
			1100.0,
			930.0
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
					"text": "One byte, one world",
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
					"text": "Watch: a single number from 0 to 255 sets each rule. It changes every few seconds."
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
					"id": "t5",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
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
					"id": "c6",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						68.0,
						102.0,
						130.0,
						20.0
					],
					"text": "change the number every 5 s"
				}
			},
			{
				"box": {
					"id": "m7",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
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
					"id": "rulerow8",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						360.0,
						122.5,
						185.0
					],
					"name": "f_rulerow.maxpat",
					"varname": "rulerow8",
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
					"id": "m9",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
						240.0,
						320.0,
						22.0
					],
					"text": "speed 60., cells 256., seed 0, rule 30",
					"outlettype": [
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
						1760.0,
						40.0,
						90.0,
						22.0
					],
					"text": "metro 5000",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o11",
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
					"id": "o12",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						1850.0,
						68.0,
						190.0,
						22.0
					],
					"text": "zl lookup 30 90 110 150 45 73",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "o13",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2050.0,
						68.0,
						90.0,
						22.0
					],
					"text": "prepend rule",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o14",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1760.0,
						30.0,
						90.0,
						22.0
					],
					"text": "metro 5000",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o15",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1700.0,
						30.0,
						70.0,
						22.0
					],
					"text": "delay 200",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m16",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1780.0,
						30.0,
						50.0,
						22.0
					],
					"text": "spark",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o17",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						1700.0,
						0.0,
						60.0,
						22.0
					],
					"text": "loadbang",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o18",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1770.0,
						0.0,
						70.0,
						22.0
					],
					"text": "delay 2500",
					"outlettype": [
						""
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
						1400.0,
						268.0,
						320.0,
						22.0
					],
					"text": "rule 30",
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
						1400.0,
						296.0,
						320.0,
						22.0
					],
					"text": "spark",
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
						336.0,
						340.0,
						20.0
					],
					"text": "Each row from the one above",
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
						572.0,
						340.0,
						330.0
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
					"id": "substitution23",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						360.0,
						191.5,
						136.0
					],
					"name": "f_substitution.maxpat",
					"varname": "substitution23",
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
					"id": "m24",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
						324.0,
						320.0,
						22.0
					],
					"text": "levels 6., cells 64., rule 150",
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
						1760.0,
						42.0,
						90.0,
						22.0
					],
					"text": "metro 5000",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o26",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"patching_rect": [
						1760.0,
						98.0,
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
					"id": "o27",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						1850.0,
						98.0,
						190.0,
						22.0
					],
					"text": "zl lookup 150 6 105 22 232 57",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "o28",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2050.0,
						98.0,
						90.0,
						22.0
					],
					"text": "prepend rule",
					"outlettype": [
						""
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
						380.0,
						336.0,
						340.0,
						20.0
					],
					"text": "Each square splits in four",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview30",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						572.0,
						340.0,
						330.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview30",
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
					"id": "bitfield31",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						360.0,
						190.0,
						209.0
					],
					"name": "f_bitfield.maxpat",
					"varname": "bitfield31",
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
					"id": "m32",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
						352.0,
						320.0,
						22.0
					],
					"text": "formula 0, cells 256., speed 40., mask 255., color 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "o33",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1760.0,
						44.0,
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
					"id": "o34",
					"maxclass": "newobj",
					"numinlets": 5,
					"numoutlets": 4,
					"patching_rect": [
						1760.0,
						128.0,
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
					"id": "o35",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						1850.0,
						128.0,
						190.0,
						22.0
					],
					"text": "zl lookup 0 1 2 5 3 4",
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "o36",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2050.0,
						128.0,
						90.0,
						22.0
					],
					"text": "prepend formula",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c37",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						336.0,
						340.0,
						20.0
					],
					"text": "Arithmetic on each pixel's address",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview38",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						572.0,
						340.0,
						330.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview38",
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
						"del",
						0
					],
					"destination": [
						"m7",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m7",
						0
					],
					"destination": [
						"t5",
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
						"m9",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m9",
						0
					],
					"destination": [
						"rulerow8",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t5",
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
						"o13",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o13",
						0
					],
					"destination": [
						"rulerow8",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t5",
						0
					],
					"destination": [
						"o14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o14",
						0
					],
					"destination": [
						"o15",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o15",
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
						"rulerow8",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o17",
						0
					],
					"destination": [
						"o18",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o18",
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
						"rulerow8",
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
						"rulerow8",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"rulerow8",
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
						"substitution23",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t5",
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
						"o26",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o26",
						0
					],
					"destination": [
						"o27",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o27",
						0
					],
					"destination": [
						"o28",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o28",
						0
					],
					"destination": [
						"substitution23",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"substitution23",
						0
					],
					"destination": [
						"preview30",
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
						"m32",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m32",
						0
					],
					"destination": [
						"bitfield31",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"t5",
						0
					],
					"destination": [
						"o33",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o33",
						0
					],
					"destination": [
						"o34",
						0
					],
					"hidden": 1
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
						"o36",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o36",
						0
					],
					"destination": [
						"bitfield31",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"bitfield31",
						0
					],
					"destination": [
						"preview38",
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
