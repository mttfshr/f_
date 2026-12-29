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
					"text": "Recursive and conformal maps",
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
						820.0,
						20.0
					],
					"text": "A recursive map repeats a picture inside itself. A conformal map bends it and keeps its angles."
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
					"id": "c5",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20.0,
						68.0,
						250.0,
						20.0
					],
					"text": "The picture: a Vsynth oscillator",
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
						88.0,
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
					"id": "preview6",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						252.0,
						88.0,
						120.0,
						130.0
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
					"text": "freq 180, angle 30, speed 0.2, shape 1., bias 30.",
					"outlettype": [
						""
					]
				}
			},
			{
				"box": {
					"id": "droste11",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						20.0,
						292.0,
						153.0,
						99.0
					],
					"name": "f_droste.maxpat",
					"varname": "droste11",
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
						1400.0,
						268.0,
						320.0,
						22.0
					],
					"text": "zoom 3., n_arms 2, twist 1.",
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
						44.0,
						230.0,
						240.0,
						20.0
					],
					"text": "1. Recursive: f_droste",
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
						20.0,
						540.0,
						260.0,
						174.0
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
					"id": "poincare20",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						860.0,
						292.0,
						153.0,
						143.0
					],
					"name": "f_poincare.maxpat",
					"varname": "poincare20",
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
					"id": "m21",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
						324.0,
						320.0,
						22.0
					],
					"text": "tile_scale 0.4",
					"outlettype": [
						""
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
						324.0,
						230.0,
						240.0,
						20.0
					],
					"text": "2. Then conformal: f_mobius",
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
						860.0,
						540.0,
						260.0,
						174.0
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
					"id": "mobius29",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						580.0,
						292.0,
						190.0,
						119.0
					],
					"name": "f_mobius.maxpat",
					"varname": "mobius29",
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
					"id": "m30",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						1400.0,
						380.0,
						320.0,
						22.0
					],
					"text": "invert 0.2, zoom 0.5",
					"outlettype": [
						""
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
						604.0,
						230.0,
						240.0,
						20.0
					],
					"text": "3. The other order",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "preview37",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						580.0,
						540.0,
						260.0,
						174.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview37",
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
					"id": "ch6_23",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						94.0,
						500.0,
						20.0
					],
					"text": "Both maps only change where each pixel samples,"
				}
			},
			{
				"box": {
					"id": "ch6_24",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						112.0,
						500.0,
						20.0
					],
					"text": "so one can feed the next, and the order matters."
				}
			},
			{
				"box": {
					"id": "ch6_25",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						148.0,
						500.0,
						20.0
					],
					"text": "Play this: Inv on the Möbius panels (0 is no bend),"
				}
			},
			{
				"box": {
					"id": "ch6_26",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						400.0,
						166.0,
						500.0,
						20.0
					],
					"text": "and Twist on the Droste panels."
				}
			},
			{
				"box": {
					"id": "ch6_27",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						44.0,
						248.0,
						240.0,
						20.0
					],
					"text": "The bars repeat toward the"
				}
			},
			{
				"box": {
					"id": "ch6_28",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						44.0,
						266.0,
						240.0,
						20.0
					],
					"text": "center, in a spiral."
				}
			},
			{
				"box": {
					"id": "ch6_29",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						324.0,
						248.0,
						240.0,
						20.0
					],
					"text": "Bending the result moves the"
				}
			},
			{
				"box": {
					"id": "ch6_30",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						324.0,
						266.0,
						240.0,
						20.0
					],
					"text": "center and adds a second spiral."
				}
			},
			{
				"box": {
					"id": "ch6_31",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						604.0,
						248.0,
						240.0,
						20.0
					],
					"text": "Bend first, then repeat: the"
				}
			},
			{
				"box": {
					"id": "ch6_32",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						604.0,
						266.0,
						240.0,
						20.0
					],
					"text": "spiral stays in the center."
				}
			},
			{
				"box": {
					"id": "ch6_33",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						884.0,
						230.0,
						240.0,
						20.0
					],
					"text": "4. A recursive tiling",
					"fontface": 1
				}
			},
			{
				"box": {
					"id": "ch6_34",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						884.0,
						248.0,
						240.0,
						20.0
					],
					"text": "f_poincare folds each pixel back"
				}
			},
			{
				"box": {
					"id": "ch6_35",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						884.0,
						266.0,
						240.0,
						20.0
					],
					"text": "into one tile, smaller at the rim."
				}
			},
			{
				"box": {
					"id": "mob_after",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						300.0,
						292.0,
						190.0,
						119.0
					],
					"name": "f_mobius.maxpat",
					"varname": "mob_after",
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
					"id": "droste_after",
					"maxclass": "bpatcher",
					"numinlets": 2,
					"numoutlets": 1,
					"patching_rect": [
						580.0,
						428.0,
						153.0,
						99.0
					],
					"name": "f_droste.maxpat",
					"varname": "droste_after",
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
					"id": "preview_after",
					"maxclass": "bpatcher",
					"numinlets": 1,
					"numoutlets": 1,
					"patching_rect": [
						300.0,
						540.0,
						260.0,
						174.0
					],
					"name": "vs_preview.maxpat",
					"varname": "preview_after",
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
						"source",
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
						"droste11",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"droste11",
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
						"poincare20",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"poincare20",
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
						"del",
						0
					],
					"destination": [
						"m30",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m30",
						0
					],
					"destination": [
						"mobius29",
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
						"droste11",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview6",
						0
					],
					"destination": [
						"mobius29",
						0
					],
					"midpoints": [
						261.5,
						224.0,
						589.5,
						224.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"preview6",
						0
					],
					"destination": [
						"poincare20",
						0
					],
					"midpoints": [
						261.5,
						224.0,
						869.5,
						224.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"droste11",
						0
					],
					"destination": [
						"mob_after",
						0
					],
					"midpoints": [
						29.5,
						410.0,
						282.0,
						410.0,
						282.0,
						286.0,
						309.5,
						286.0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mob_after",
						0
					],
					"destination": [
						"preview_after",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mobius29",
						0
					],
					"destination": [
						"droste_after",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"droste_after",
						0
					],
					"destination": [
						"preview37",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m12",
						0
					],
					"destination": [
						"droste_after",
						0
					],
					"hidden": 1
				}
			},
			{
				"patchline": {
					"source": [
						"m30",
						0
					],
					"destination": [
						"mob_after",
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
