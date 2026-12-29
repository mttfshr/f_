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
			100.0,
			99.0,
			871.0,
			780.0
		],
		"gridonopen": 2,
		"toolbarvisible": 0,
		"helpsidebarclosed": 1,
		"boxes": [
			{
				"box": {
					"id": "h-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						15.0,
						270.0,
						50.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Medium",
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"text": "Tensor Blend",
					"fontsize": 36.0,
					"varname": "autohelp_top_digest[4]"
				}
			},
			{
				"box": {
					"id": "h-2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						75.0,
						270.0,
						60.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"text": "Combines two line fields before any strokes are drawn: put grain in a picture's empty areas, bend it, or turn its strokes",
					"fontsize": 14.0,
					"varname": "autohelp_top_digest[3]"
				}
			},
			{
				"box": {
					"id": "d-8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						150.0,
						270.0,
						200.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"text": "External Control Messages\n\nin1 [-1 – 1]\nin2 [-1 – 1]\nmaster [0 – 1]\nmode [0 – 3]\n0 = Fill, 1 = Add,\n2 = Direction, 3 = Turn\nlevel [0 / 1]: evens out A and B first\n\nThe In 1 dial is the amount of A, In 2 of B.\nBelow 0, that side's lines turn 90 degrees.\nMaster fades best in Hatch with Floor\nnear 0.5.",
					"fontsize": 12.0
				}
			},
			{
				"box": {
					"id": "r-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						400.0,
						270.0,
						230.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"text": "References\n\nAveraging tensors part by part, and adding\nangles by multiplying doubled angles: from\nmemory, not checked against a source.\n\nThe In 1, In 2 and Master dials follow\nVsynth's vs_blendmode_mixer.\n\nLevel and the four modes as used here were\nworked out here; no source consulted that we\nknow of. No code was taken.\n\nFor a plain fade on one slider,\nuse Vsynth's vs_crssfade.\n\nFull notes:\nhttps://github.com/mttfshr/f_/blob/main/docs/f-reference/f_tf_blend.md",
					"fontsize": 12.0
				}
			},
			{
				"box": {
					"id": "obj-1",
					"maxclass": "panel",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						0.0,
						-2.0,
						303.0,
						782.0
					]
				}
			},
			{
				"box": {
					"id": "d-4",
					"maxclass": "bpatcher",
					"name": "f_tf_blend.maxpat",
					"numinlets": 3,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						338.0,
						290.0,
						188.0,
						106.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"varname": "f_tf_blend"
				}
			},
			{
				"box": {
					"id": "d-5",
					"maxclass": "bpatcher",
					"name": "vs_preview.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						560.0,
						796.0,
						236.0,
						249.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "d-9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						655.0,
						388.0,
						205.0,
						190.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"text": "Fill: B in the gaps, where A is\nweak or has no direction.\n\nAdd: both pull on the lines.\n\nDirection: A's strength, B's lines.\nRaise Floor in Hatch to about\n0.5 to see A's shapes.\n\nTurn: A's lines turned by the\nangle of B's. Horizontal B lines\nturn nothing; try the Angle\ndial in Author.",
					"fontsize": 12.0
				}
			},
			{
				"box": {
					"id": "d-10",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						655.0,
						582.0,
						205.0,
						210.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"text": "Needs a running Vsynth render.\n\nInlet 0: A, the base. A raw tensor,\nhere a picture through\nf_tf_tensormap (Map).\nInlet 1: B, the layer. Here\nf_tf_author (Author).\nInlet 2: optional picture that\nscales the In 2 dial;\nblack = A alone.\nOutlet 0: tensor, for f_tf_hatch\nor f_tf_glyph.\nOutlet 1: packed tensor, for\nf_tf_axisflow. Not a vecfield.",
					"fontsize": 12.0
				}
			},
			{
				"box": {
					"id": "d-12",
					"maxclass": "bpatcher",
					"name": "f_tf_hatch.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						338.0,
						440.0,
						191.5,
						149.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"varname": "f_tf_hatch"
				}
			},
			{
				"box": {
					"id": "d-3",
					"maxclass": "bpatcher",
					"name": "vs_sources_main.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						338.0,
						24.0,
						296.0,
						126.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "d-13",
					"maxclass": "bpatcher",
					"name": "f_tf_tensormap.maxpat",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						338.0,
						172.0,
						116.0,
						99.0
					],
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"offset": [
						0.0,
						0.0
					],
					"viewvisibility": 1,
					"varname": "f_tf_tensormap"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 0,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "d-14",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_tf_author.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture"
					],
					"patching_rect": [
						530.0,
						172.0,
						133.0,
						212.0
					],
					"varname": "f_tf_author",
					"viewvisibility": 1
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"d-3",
						0
					],
					"destination": [
						"d-13",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-13",
						0
					],
					"destination": [
						"d-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-14",
						0
					],
					"destination": [
						"d-4",
						1
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-4",
						0
					],
					"destination": [
						"d-12",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-12",
						0
					],
					"destination": [
						"d-5",
						0
					]
				}
			}
		],
		"parameters": {
			"inherited_shortname": 1
		},
		"autosave": 0
	}
}