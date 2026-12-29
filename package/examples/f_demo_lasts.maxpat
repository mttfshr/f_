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
					"text": "Persistent flow with Fluid",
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
					"text": "Fluid retains velocity after the forcing stops."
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
					"id": "source",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						20.0,
						72.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "source",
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
					"id": "m5",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						212.0,
						320.0,
						22.0
					],
					"text": "freq 420, angle 0, speed 0., shape 1., bias 18.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "preview6",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						212.0,
						110.0,
						80.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview6",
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
					"id": "vortex7",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 1,
					"patching_rect": [
						300.0,
						100.0,
						210.0,
						182.0
					],
					"name": "f_vf_vortex.maxpat",
					"varname": "vortex7",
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
					"id": "c8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						351.0,
						34.0,
						136.0,
						20.0
					],
					"text": "LFO on Vortex's curl",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "lfo",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 2,
					"patching_rect": [
						491.0,
						8.0,
						75.0,
						73.5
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
					"id": "m9",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						240.0,
						320.0,
						22.0
					],
					"text": "waveform 4, freq 0.12, pw 20.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "m10",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						268.0,
						320.0,
						22.0
					],
					"text": "convergence 0., curl 0.5, curl_amt 0.5, falloff 3.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "fluid11",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						620.0,
						100.0,
						153.0,
						145.0
					],
					"name": "f_vf_fluid.maxpat",
					"varname": "fluid11",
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
					"id": "m12",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						296.0,
						320.0,
						22.0
					],
					"text": "force 0.03, drag 0.3, viscosity 0.05, gain 1., drift 1.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "advect13",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						20.0,
						318.0,
						153.0,
						165.0
					],
					"name": "f_vf_advect.maxpat",
					"varname": "advect13",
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
					"id": "advect14",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						880.0,
						318.0,
						153.0,
						165.0
					],
					"name": "f_vf_advect.maxpat",
					"varname": "advect14",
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
					"id": "c15",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						880.0,
						190.0,
						110.0,
						20.0
					],
					"text": "The same bars",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview16",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						880.0,
						212.0,
						110.0,
						80.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview16",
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
					"id": "m17",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2100.0,
						324.0,
						320.0,
						22.0
					],
					"text": "dt 0.01, decay 0.97, injection 0.03",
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
						2100.0,
						352.0,
						320.0,
						22.0
					],
					"text": "dt 0.01, decay 0.97, injection 0.03",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c19",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						320.0,
						317.0,
						230.0,
						20.0
					],
					"text": "Vortex field",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview20",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						300.0,
						338.0,
						240.0,
						170.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview20",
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
					"id": "c21",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						640.0,
						317.0,
						230.0,
						20.0
					],
					"text": "Fluid output",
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
						620.0,
						338.0,
						240.0,
						170.0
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
					"id": "c23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						40.0,
						491.0,
						230.0,
						20.0
					],
					"text": "Bars advected by the vortex",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview24",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						512.0,
						260.0,
						200.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview24",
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
					"id": "c25",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900.0,
						491.0,
						230.0,
						20.0
					],
					"text": "Bars advected by Fluid",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview26",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						880.0,
						512.0,
						260.0,
						200.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview26",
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
						300.0,
						520.0,
						290.0,
						20.0
					],
					"text": "An LFO pulse gates the vortex."
				}
			},
			{
				"box": {
					"id": "c28",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						556.0,
						290.0,
						20.0
					],
					"text": "Left: Advect takes the vortex field directly."
				}
			},
			{
				"box": {
					"id": "c29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						574.0,
						290.0,
						20.0
					],
					"text": "When it is zero, motion stops and the bars"
				}
			},
			{
				"box": {
					"id": "c30",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						300.0,
						592.0,
						290.0,
						20.0
					],
					"text": "return."
				}
			},
			{
				"box": {
					"id": "c31",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						520.0,
						275.0,
						20.0
					],
					"text": "Right: Fluid takes the vortex as a force and"
				}
			},
			{
				"box": {
					"id": "c32",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						538.0,
						275.0,
						20.0
					],
					"text": "accumulates it into its velocity field,"
				}
			},
			{
				"box": {
					"id": "c33",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						556.0,
						275.0,
						20.0
					],
					"text": "which keeps moving after the force stops."
				}
			},
			{
				"box": {
					"id": "c34",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						574.0,
						275.0,
						20.0
					],
					"text": " "
				}
			},
			{
				"box": {
					"id": "c35",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						610.0,
						275.0,
						20.0
					],
					"text": "Force scales the input. Drag damps velocity;"
				}
			},
			{
				"box": {
					"id": "c36",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						628.0,
						275.0,
						20.0
					],
					"text": "at 0 it lasts much longer."
				}
			},
			{
				"box": {
					"id": "rc_t",
					"maxclass": "newobj",
					"text": "t 0 b",
					"patching_rect": [
						1000.0,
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
						1050.0,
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
						1110.0,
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
						1110.0,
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
						1000.0,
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
						1000.0,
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
						"del",
						0
					],
					"destination": [
						"m5",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m5",
						0
					],
					"destination": [
						"source",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"source",
						0
					],
					"destination": [
						"preview6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"lfo",
						0
					],
					"destination": [
						"vortex7",
						4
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
						"m10",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m10",
						0
					],
					"destination": [
						"vortex7",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vortex7",
						0
					],
					"destination": [
						"fluid11",
						0
					],
					"midpoints": [
						309.5,
						294.0,
						596.0,
						294.0,
						596.0,
						88.0,
						629.5,
						88.0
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
						"m12",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m12",
						0
					],
					"destination": [
						"fluid11",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"preview6",
						0
					],
					"destination": [
						"advect13",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"vortex7",
						0
					],
					"destination": [
						"advect13",
						1
					],
					"midpoints": [
						309.5,
						304.0,
						163.5,
						304.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"source",
						0
					],
					"destination": [
						"preview16",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"preview16",
						0
					],
					"destination": [
						"advect14",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"fluid11",
						0
					],
					"destination": [
						"advect14",
						1
					],
					"midpoints": [
						629.5,
						304.0,
						1023.5,
						304.0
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
						"m17",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m17",
						0
					],
					"destination": [
						"advect13",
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
						"m18",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m18",
						0
					],
					"destination": [
						"advect14",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vortex7",
						0
					],
					"destination": [
						"preview20",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"fluid11",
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
						"advect13",
						0
					],
					"destination": [
						"preview24",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"advect14",
						0
					],
					"destination": [
						"preview26",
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
