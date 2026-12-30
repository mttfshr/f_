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
					"text": "Author",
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
					"text": "Puts lines where you want them, for Hatch and Glyph to draw, with no picture or camera needed",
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
						210.0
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
					"text": "External Control Messages\n\ntype1, type2, type3, type4 [0 – 4]\n0 = Off, 1 = Loop, 2 = Delta,\n3 = Whorl, 4 = Cross\nx1, x2, x3, x4 [-0.5 – 1.5]\ny1, y2, y3, y4 [-0.5 – 1.5]\nangle [0 – 180]\nstretch [0 – 1]\ncore [0 – 0.3]\n\nPositions run 0 to 1 from the top left.",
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
						385.0,
						270.0,
						290.0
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
					"text": "References\n\nLines as an angle plus half the bearing to\neach loop, minus half to each delta:\nSherlock and Monro (1993), \"A Model for\nInterpreting Fingerprint Topology\", as later\npapers quote it; the paper was not opened.\nhttps://doi.org/10.1016/0031-3203(93)90006-I\n\nWhole turns (Whorl, Cross) and the names\nloop, delta and whorl: from memory.\n\nThe complex-number form, soft spot, encoding\nand pad were worked out here; no source\nconsulted that we know of. No code was taken.\n\nFull notes:\nhttps://github.com/mttfshr/f_/blob/main/docs/f-reference/f_tf_author.md",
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
					"name": "f_tf_author.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						428.0,
						24.0,
						190.0,
						218.0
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
					"varname": "f_tf_author"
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
						428.0,
						425.0,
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
						622.0,
						24.0,
						270.0,
						110.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bubble": 1,
					"text": "Drag a point on the pad; hold Shift for fine moves.\nLoop and Delta: only line fields have these.\nWhorl: a star at Angle 0, a spiral in between, rings at 90. Other points turn it too.\nCross: four sets of lines meet.",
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
						622.0,
						146.0,
						270.0,
						82.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"bubble": 1,
					"text": "Needs a running Vsynth render.\nIn 1: optional mask, bright = full strength.\nOut 0: tensor, for Hatch or Glyph.\nOut 1: packed tensor, for Axis Flow. Not a vecfield.",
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
						428.0,
						256.0,
						190.0,
						168.0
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
					"id": "d-use",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						622.0,
						238.0,
						240.0,
						80.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"linecount": 3,
					"text": "Turn Angle from 0 to 180 and the\npicture comes back: a line has\nno head."
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"destination": [
						"d-12",
						0
					],
					"source": [
						"d-4",
						0
					]
				}
			},
			{
				"patchline": {
					"destination": [
						"d-5",
						0
					],
					"source": [
						"d-12",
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
