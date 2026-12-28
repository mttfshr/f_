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
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Medium",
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
					"text": "Stylus",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"fontsize": 36.0,
					"varname": "autohelp_top_digest[4]"
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "h-2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						75.0,
						270.0,
						56.0
					],
					"text": "Play a moving picture as a note: hear the shapes and motion you are looking at",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"fontsize": 14.0,
					"varname": "autohelp_top_digest[3]"
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "d-8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						146.0,
						270.0,
						180.0
					],
					"text": "External Control Messages\n\npitch [24 \u2013 96]\nnote [24 \u2013 96]\nhz [continuous]\nradius [0.02 \u2013 0.5]\ncenter_x [0.0 \u2013 1.0]\ncenter_y [0.0 \u2013 1.0]\nwidth [0.0 \u2013 1.0]\nglide [0 \u2013 2000]\nlevel [0.0 \u2013 1.0]",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "i-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						340.0,
						270.0,
						160.0
					],
					"text": "Inlets and outlets\n\nIn 0: the picture, and messages.\nOut 0: the picture with the circles.\nOut 1, 2: left and right audio.\nThe brightness round the circle is the wave. Move the circle to change the tone; use two copies for a chord.",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "r-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						522.0,
						270.0,
						205.0
					],
					"text": "References\n\nOctave wave tables: a standard method, written\nfrom memory, compared with Redmon, earlevel.com,\n\"A wavetable oscillator\".\nSee also Vsynth vector_tex2audio.\nNo code taken.\n\nhttps://github.com/mttfshr/f_/blob/main/docs/f-reference/f_stylus.md",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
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
						787.0
					]
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "d-3",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_sources_main.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						338.0,
						23.75,
						296.4,
						125.5
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "d-4",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_stylus.maxpat",
					"numinlets": 1,
					"numoutlets": 3,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture",
						"signal",
						"signal"
					],
					"patching_rect": [
						338.0,
						200.0,
						196.0,
						168.0
					],
					"viewvisibility": 1,
					"varname": "f_stylus"
				}
			},
			{
				"box": {
					"bgmode": 1,
					"border": 1,
					"clickthrough": 0,
					"enablehscroll": 0,
					"enablevscroll": 0,
					"id": "d-5",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "vs_preview.maxpat",
					"numinlets": 1,
					"numoutlets": 1,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture"
					],
					"patching_rect": [
						338.0,
						390.0,
						236.0,
						249.0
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
						352.0,
						156.0,
						160.0,
						26.0
					],
					"text": "any moving picture",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"fontface": 0,
					"bubble": 1,
					"bubbleside": 1
				}
			},
			{
				"box": {
					"id": "m-0",
					"maxclass": "message",
					"text": "note 43",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						548.0,
						200.0,
						78.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "m-1",
					"maxclass": "message",
					"text": "note 55",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						548.0,
						228.0,
						78.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "m-2",
					"maxclass": "message",
					"text": "radius 0.1",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						548.0,
						256.0,
						78.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "m-3",
					"maxclass": "message",
					"text": "radius 0.35",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						548.0,
						284.0,
						78.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "d-10",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						636.0,
						240.0,
						200.0,
						40.0
					],
					"text": "notes, and the size of the circle",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"fontface": 0,
					"bubble": 1,
					"bubbleside": 0
				}
			},
			{
				"box": {
					"id": "v-0",
					"maxclass": "newobj",
					"text": "*~ 0.5",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"signal"
					],
					"patching_rect": [
						600.0,
						400.0,
						48.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "v-1",
					"maxclass": "newobj",
					"text": "*~ 0.5",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						"signal"
					],
					"patching_rect": [
						660.0,
						400.0,
						48.0,
						22.0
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
						600.0,
						440.0,
						45.0,
						45.0
					]
				}
			},
			{
				"box": {
					"id": "d-11",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						650.0,
						448.0,
						160.0,
						26.0
					],
					"text": "click to turn audio on",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"fontface": 0,
					"bubble": 1,
					"bubbleside": 0
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"destination": [
						"d-4",
						0
					],
					"source": [
						"d-3",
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
						"d-4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m-0",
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
						"m-1",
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
						"m-2",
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
						"m-3",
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
						"d-4",
						1
					],
					"destination": [
						"v-0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"v-0",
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
						"d-4",
						2
					],
					"destination": [
						"v-1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"v-1",
						0
					],
					"destination": [
						"dac",
						1
					]
				}
			}
		],
		"autosave": 0
	}
}