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
					"text": "Chaotic circuits as audio",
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
					"text": "A simulated circuit makes a sound and draws it. A slow signal and a picture both change how it behaves."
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
					"id": "36",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						480.0,
						90.0,
						178.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "36",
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
					"id": "attractor9",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						320.0,
						300.0,
						156.0,
						182.0
					],
					"name": "f_attractor.maxpat",
					"varname": "attractor9",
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
					"id": "c36",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						860.0,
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
					"id": "c37",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						860.0,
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
						860.0,
						440.0,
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
						860.0,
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
					"id": "o38",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						860.0,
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
					"id": "o39",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 2,
					"patching_rect": [
						860.0,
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
					"id": "o40",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						860.0,
						400.0,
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
					"id": "o41",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						930.0,
						400.0,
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
					"id": "c42",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						860.0,
						694.0,
						280.0,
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
						860.0,
						520.0,
						280.0,
						170.0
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
					"id": "h2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						66.0,
						220.0,
						20.0
					],
					"text": "2. The circuit: f_attractor",
					"fontface": 1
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
					"text": "circuit 0, chaos 0.3, push 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m14",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						92.0,
						60.0,
						22.0
					],
					"text": "circuit 0",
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
						84.0,
						92.0,
						60.0,
						22.0
					],
					"text": "circuit 1",
					"outlettype": [
						""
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
						148.0,
						92.0,
						60.0,
						22.0
					],
					"text": "circuit 2",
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
						212.0,
						92.0,
						60.0,
						22.0
					],
					"text": "note 45",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m22",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						276.0,
						92.0,
						60.0,
						22.0
					],
					"text": "note 57",
					"outlettype": [
						""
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
						340.0,
						92.0,
						60.0,
						22.0
					],
					"text": "push 0.8",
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
						404.0,
						92.0,
						60.0,
						22.0
					],
					"text": "push 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "h1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						480.0,
						66.0,
						200.0,
						20.0
					],
					"text": "1. A picture: vs_wfg_3",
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
					"text": "freq 90, angle 0, speed 0.05, shape 0.9, bias 50.",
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
						670.0,
						90.0,
						150.0,
						132.0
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
					"id": "sweep",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						190.0,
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
					"text": "1",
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
						60.0,
						180.0,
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
					"text": "waveform 0, freq_range 0, freq 0.03",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "gt",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						40.0,
						280.0,
						60.0,
						22.0
					],
					"text": "gate 1 1",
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
						40.0,
						312.0,
						90.0,
						22.0
					],
					"text": "prepend chaos",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "sw",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						140.0,
						210.0,
						100.0,
						20.0
					],
					"text": "sweep Chaos"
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
						500.0,
						210.0,
						210.0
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
						860.0,
						66.0,
						200.0,
						20.0
					],
					"text": "3. Listen",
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
						560.0,
						310.0,
						240.0,
						20.0
					],
					"text": "push 0.8: the bars under the"
				}
			},
			{
				"box": {
					"id": "t1b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						560.0,
						328.0,
						240.0,
						20.0
					],
					"text": "drawing point nudge the"
				}
			},
			{
				"box": {
					"id": "t1c",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						560.0,
						346.0,
						240.0,
						20.0
					],
					"text": "circuit, so you hear them."
				}
			},
			{
				"box": {
					"id": "t2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						380.0,
						230.0,
						20.0
					],
					"text": "Chaos goes from a steady"
				}
			},
			{
				"box": {
					"id": "t2b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						398.0,
						230.0,
						20.0
					],
					"text": "loop, through a doubled one,"
				}
			},
			{
				"box": {
					"id": "t2c",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						416.0,
						230.0,
						20.0
					],
					"text": "to chaos. A vs_lfo sweeps it;"
				}
			},
			{
				"box": {
					"id": "t2d",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						434.0,
						230.0,
						20.0
					],
					"text": "untick to set it by hand."
				}
			},
			{
				"box": {
					"id": "t3",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						470.0,
						230.0,
						20.0
					],
					"text": "circuit: 0 Chua, 1 Duffing,"
				}
			},
			{
				"box": {
					"id": "t3b",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						488.0,
						230.0,
						20.0
					],
					"text": "2 Lorenz."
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
						"attractor9",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m14",
						0
					],
					"destination": [
						"attractor9",
						0
					],
					"midpoints": [
						29.5,
						134.0,
						329.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m16",
						0
					],
					"destination": [
						"attractor9",
						0
					],
					"midpoints": [
						93.5,
						134.0,
						329.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m18",
						0
					],
					"destination": [
						"attractor9",
						0
					],
					"midpoints": [
						157.5,
						134.0,
						329.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m20",
						0
					],
					"destination": [
						"attractor9",
						0
					],
					"midpoints": [
						221.5,
						134.0,
						329.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m22",
						0
					],
					"destination": [
						"attractor9",
						0
					],
					"midpoints": [
						285.5,
						134.0,
						329.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m24",
						0
					],
					"destination": [
						"attractor9",
						0
					],
					"midpoints": [
						349.5,
						134.0,
						329.5,
						134.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m26",
						0
					],
					"destination": [
						"attractor9",
						0
					],
					"midpoints": [
						413.5,
						134.0,
						329.5,
						134.0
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
						"36",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"36",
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
						"vosc",
						0
					],
					"destination": [
						"attractor9",
						1
					],
					"midpoints": [
						679.5,
						270.0,
						466.5,
						270.0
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
						"sweep",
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
						"lfo",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"sweep",
						0
					],
					"destination": [
						"gt",
						0
					],
					"midpoints": [
						29.5,
						270.0,
						49.5,
						270.0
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
						"gt",
						1
					],
					"midpoints": [
						125.5,
						262.0,
						90.5,
						262.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"gt",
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
						"attractor9",
						0
					],
					"midpoints": [
						49.5,
						346.0,
						300.0,
						346.0,
						300.0,
						286.0,
						329.5,
						286.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"attractor9",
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
						"vol",
						0
					],
					"destination": [
						"o38",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"o38",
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
						1
					],
					"midpoints": [
						869.5,
						290.0,
						890.5,
						290.0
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
						"o41",
						1
					],
					"midpoints": [
						869.5,
						290.0,
						960.5,
						290.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"attractor9",
						1
					],
					"destination": [
						"o40",
						0
					],
					"midpoints": [
						398.0,
						494.0,
						840.0,
						494.0,
						840.0,
						374.0,
						869.5,
						374.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"attractor9",
						2
					],
					"destination": [
						"o41",
						0
					],
					"midpoints": [
						466.5,
						488.0,
						832.0,
						488.0,
						832.0,
						366.0,
						939.5,
						366.0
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
						939.5,
						432.0,
						895.5,
						432.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"attractor9",
						1
					],
					"destination": [
						"spec",
						0
					],
					"midpoints": [
						398.0,
						494.0,
						840.0,
						494.0,
						840.0,
						508.0,
						869.5,
						508.0
					]
				}
			}
		]
	}
}
