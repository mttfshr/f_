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
			760.0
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
					"text": "Hear it",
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
					"text": "Turn the sound on yourself: press the speaker, then raise Volume. It starts silent."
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
					"id": "dac",
					"maxclass": "ezdac~",
					"numinlets": 2,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						80.0,
						45.0,
						45.0
					]
				}
			},
			{
				"box": {
					"id": "c5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						72.0,
						92.0,
						180.0,
						20.0
					],
					"text": "1. press the speaker",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "c6",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260.0,
						92.0,
						140.0,
						20.0
					],
					"text": "2. Volume (0 to 1)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "vol",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						400.0,
						90.0,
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
					"id": "o7",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						400.0,
						80.0,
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
					"id": "o8",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						2100.0,
						430.0,
						50.0,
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
					"id": "o9",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						460.0,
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
					"id": "c10",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						150.0,
						340.0,
						20.0
					],
					"text": "A cat's purr (rate, breath: play these)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "purr11",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						174.0,
						327.0,
						330.0
					],
					"name": "f_a_purr.maxpat",
					"varname": "purr11",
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
					"id": "c12",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						380.0,
						150.0,
						340.0,
						20.0
					],
					"text": "A test sound whose colors never line up",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "ripple13",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						174.0,
						265.0,
						226.0
					],
					"name": "f_a_ripple.maxpat",
					"varname": "ripple13",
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
					"id": "c14",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740.0,
						150.0,
						340.0,
						20.0
					],
					"text": "The same scrambling, done to the purr (mix)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "decorrelate15",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						174.0,
						265.0,
						214.0
					],
					"name": "f_a_decorrelate.maxpat",
					"varname": "decorrelate15",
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
					"id": "on1",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						508.0,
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
					"id": "c16",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						508.0,
						300.0,
						20.0
					],
					"text": "hear the purr"
				}
			},
			{
				"box": {
					"id": "o17",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2160.0,
						500.0,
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
					"id": "o18",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2160.0,
						530.0,
						40.0,
						22.0
					],
					"text": "sig~",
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
					"id": "on2",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						474.0,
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
					"id": "c20",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						408.0,
						476.0,
						300.0,
						20.0
					],
					"text": "hear the test sound"
				}
			},
			{
				"box": {
					"id": "o21",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2220.0,
						500.0,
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
					"id": "o22",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2220.0,
						530.0,
						40.0,
						22.0
					],
					"text": "sig~",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "on3",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						474.0,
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
					"id": "c23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						768.0,
						476.0,
						300.0,
						20.0
					],
					"text": "hear the scrambled purr"
				}
			},
			{
				"box": {
					"id": "o24",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2280.0,
						500.0,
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
					"id": "o25",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2280.0,
						530.0,
						40.0,
						22.0
					],
					"text": "sig~",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "spec0",
					"maxclass": "spectroscope~",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						536.0,
						340.0,
						200.0
					],
					"sono": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "spec1",
					"maxclass": "spectroscope~",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						380.0,
						510.0,
						340.0,
						200.0
					],
					"sono": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "spec2",
					"maxclass": "spectroscope~",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						740.0,
						510.0,
						340.0,
						200.0
					],
					"sono": 1,
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "audio26",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						1100.0,
						174.0,
						200.0,
						216.0
					],
					"name": "f_chladni_audio.maxpat",
					"varname": "audio26",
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
					"id": "c27",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						150.0,
						340.0,
						20.0
					],
					"text": "Eight-band meter, fed by the purr",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "o28",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 9,
					"patching_rect": [
						2100.0,
						600.0,
						400.0,
						22.0
					],
					"text": "route m0amp m1amp m2amp m3amp m4amp m5amp m6amp m7amp",
					"outlettype": [
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "o29",
					"maxclass": "newobj",
					"numinlets": 8,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						630.0,
						250.0,
						22.0
					],
					"text": "pak 0. 0. 0. 0. 0. 0. 0. 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "bands",
					"maxclass": "multislider",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						1100.0,
						510.0,
						320.0,
						200.0
					],
					"size": 8,
					"setminmax": [
						0.0,
						1.0
					],
					"setstyle": 1,
					"parameter_enable": 0,
					"outlettype": [
						"",
						""
					]
				}
			},
			{
				"box": {
					"id": "c30",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						1100.0,
						486.0,
						340.0,
						20.0
					],
					"text": "its eight levels, low to high",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						1340.0,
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
						1390.0,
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
						1450.0,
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
						1450.0,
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
						1340.0,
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
						1340.0,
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
						"vol",
						0
					],
					"destination": [
						"o7",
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
						1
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
						"dac",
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
						"dac",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"purr11",
						0
					],
					"destination": [
						"decorrelate15",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"on1",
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
						"o17",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"purr11",
						0
					],
					"destination": [
						"o17",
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
						"o9",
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
						"on1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"on2",
						0
					],
					"destination": [
						"o22",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o22",
						0
					],
					"destination": [
						"o21",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"ripple13",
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
						"o9",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"on3",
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
						"o24",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"decorrelate15",
						0
					],
					"destination": [
						"o24",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o24",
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
						"purr11",
						0
					],
					"destination": [
						"spec0",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"ripple13",
						0
					],
					"destination": [
						"spec1",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"decorrelate15",
						0
					],
					"destination": [
						"spec2",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"purr11",
						0
					],
					"destination": [
						"audio26",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"audio26",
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
						"o29",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o28",
						1
					],
					"destination": [
						"o29",
						1
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o28",
						2
					],
					"destination": [
						"o29",
						2
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o28",
						3
					],
					"destination": [
						"o29",
						3
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o28",
						4
					],
					"destination": [
						"o29",
						4
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o28",
						5
					],
					"destination": [
						"o29",
						5
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o28",
						6
					],
					"destination": [
						"o29",
						6
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o28",
						7
					],
					"destination": [
						"o29",
						7
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"o29",
						0
					],
					"destination": [
						"bands",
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
			}
		]
	}
}
