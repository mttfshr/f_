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
			1140.0,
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
					"text": "Phase separation in flow",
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
					"text": "Cahn-Hilliard keeps two fluids apart while two vortices stir them."
				}
			},
			{
				"box": {
					"id": "lb",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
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
						2200.0,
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
						2200.0,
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
						20.0,
						70.0,
						200.0,
						20.0
					],
					"text": "Two stirrers",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "vortex6",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						96.0,
						210.0,
						182.0
					],
					"name": "f_vf_vortex.maxpat",
					"varname": "vortex6",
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
					"id": "m7",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						212.0,
						320.0,
						22.0
					],
					"text": "convergence 0., curl 1., falloff 2.5, cx 0.3, cy 0.4",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "vortex8",
					"maxclass": "bpatcher",
					"numinlets": 5,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						286.0,
						210.0,
						182.0
					],
					"name": "f_vf_vortex.maxpat",
					"varname": "vortex8",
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
						2200.0,
						240.0,
						320.0,
						22.0
					],
					"text": "convergence 0., curl -1., falloff 2.5, cx 0.7, cy 0.6",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "fluid10",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						260.0,
						96.0,
						153.0,
						145.0
					],
					"name": "f_vf_fluid.maxpat",
					"varname": "fluid10",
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
					"id": "m11",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						268.0,
						320.0,
						22.0
					],
					"text": "force 0.05, viscosity 0.02, drag 0.6, gain 3., drift 0.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "fluid12",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						260.0,
						286.0,
						153.0,
						145.0
					],
					"name": "f_vf_fluid.maxpat",
					"varname": "fluid12",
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
					"id": "m13",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						296.0,
						320.0,
						22.0
					],
					"text": "force 0.05, viscosity 0.5, drag 0.6, gain 3., drift 0.",
					"outlettype": [
						""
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
						260.0,
						70.0,
						200.0,
						20.0
					],
					"text": "Thin (left), thick (right)",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "ch",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						470.0,
						250.0,
						190.0,
						191.0
					],
					"name": "f_vf_ch.maxpat",
					"varname": "ch",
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
					"id": "315",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						470.0,
						90.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "315",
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
					"id": "m16",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						324.0,
						320.0,
						22.0
					],
					"text": "freq 300, angle 45, speed 0.3, shape 1., bias 25.",
					"outlettype": [
						""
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
						2200.0,
						352.0,
						320.0,
						22.0
					],
					"text": "dt 0.04, iface 2.5, coarsen 0.45, inject 0.3, thresh 0.6, pull 0.45",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "c18",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						440.0,
						694.0,
						220.0,
						20.0
					],
					"text": "Where each fluid is",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview19",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						440.0,
						464.0,
						220.0,
						226.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview19",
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
					"id": "320",
					"maxclass": "bpatcher",
					"numinlets": 3,
					"numoutlets": 2,
					"patching_rect": [
						730.0,
						90.0,
						220.0,
						132.0
					],
					"name": "vs_wfg_3.maxpat",
					"varname": "320",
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
					"id": "m21",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						380.0,
						320.0,
						22.0
					],
					"text": "freq 420, angle 0, speed 0.05, shape 1., bias 20.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "advect22",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 3,
					"patching_rect": [
						730.0,
						250.0,
						153.0,
						165.0
					],
					"name": "f_vf_advect.maxpat",
					"varname": "advect22",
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
					"id": "m23",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						2200.0,
						408.0,
						320.0,
						22.0
					],
					"text": "dt 0.04, decay 0.98, injection 0.05",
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
						920.0,
						694.0,
						200.0,
						20.0
					],
					"text": "Bars carried by both",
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
						920.0,
						464.0,
						200.0,
						226.0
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
					"id": "c26",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						680.0,
						694.0,
						220.0,
						20.0
					],
					"text": "The combined flow",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview27",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						680.0,
						464.0,
						220.0,
						226.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview27",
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
						2560.0,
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
						2610.0,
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
						2670.0,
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
						2670.0,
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
						2560.0,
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
						2560.0,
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
					"id": "s_src",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						470.0,
						70.0,
						220.0,
						20.0
					],
					"text": "Source for phase B"
				}
			},
			{
				"box": {
					"id": "s_bars",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						730.0,
						70.0,
						220.0,
						20.0
					],
					"text": "Picture to advect"
				}
			},
			{
				"box": {
					"id": "e0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						490.0,
						370.0,
						20.0
					],
					"text": "Each Fluid holds one velocity field: A thin, B thick."
				}
			},
			{
				"box": {
					"id": "e1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						508.0,
						370.0,
						20.0
					],
					"text": "Cahn-Hilliard keeps a phase value at every pixel that"
				}
			},
			{
				"box": {
					"id": "e2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						526.0,
						370.0,
						20.0
					],
					"text": "picks which of the two flows applies there."
				}
			},
			{
				"box": {
					"id": "e4",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						556.0,
						370.0,
						20.0
					],
					"text": "The phase is carried by the flow it picks. Its edge is"
				}
			},
			{
				"box": {
					"id": "e5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						574.0,
						370.0,
						20.0
					],
					"text": "re-sharpened every frame, so regions bead and merge"
				}
			},
			{
				"box": {
					"id": "e6",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						592.0,
						370.0,
						20.0
					],
					"text": "instead of blurring into an average."
				}
			},
			{
				"box": {
					"id": "e8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						622.0,
						370.0,
						20.0
					],
					"text": "Bright parts of the source add phase B."
				}
			},
			{
				"box": {
					"id": "e9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						48.0,
						640.0,
						370.0,
						20.0
					],
					"text": "Advect carries the bars by the combined flow."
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
						"vortex6",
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
						"vortex8",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vortex6",
						0
					],
					"destination": [
						"fluid10",
						0
					],
					"midpoints": [
						29.5,
						282.0,
						232.0,
						282.0,
						232.0,
						90.0,
						269.5,
						90.0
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
						"m11",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m11",
						0
					],
					"destination": [
						"fluid10",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"vortex8",
						0
					],
					"destination": [
						"fluid12",
						0
					],
					"midpoints": [
						29.5,
						470.0,
						240.0,
						470.0,
						240.0,
						278.0,
						269.5,
						278.0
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
						"m13",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m13",
						0
					],
					"destination": [
						"fluid12",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"fluid10",
						0
					],
					"destination": [
						"ch",
						1
					],
					"midpoints": [
						269.5,
						252.0,
						434.0,
						252.0,
						434.0,
						230.0,
						565.0,
						230.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"fluid12",
						0
					],
					"destination": [
						"ch",
						2
					],
					"midpoints": [
						269.5,
						438.0,
						446.0,
						438.0,
						446.0,
						238.0,
						650.5,
						238.0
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
						"315",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"315",
						0
					],
					"destination": [
						"ch",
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
						"ch",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"ch",
						0
					],
					"destination": [
						"preview19",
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
						"m21",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m21",
						0
					],
					"destination": [
						"320",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"320",
						0
					],
					"destination": [
						"advect22",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"ch",
						1
					],
					"destination": [
						"advect22",
						1
					],
					"midpoints": [
						650.5,
						450.0,
						700.0,
						450.0,
						700.0,
						238.0,
						873.5,
						238.0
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
						"advect22",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"advect22",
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
						"ch",
						1
					],
					"destination": [
						"preview27",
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
