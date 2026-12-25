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
			900.0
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
					"text": "Faraday",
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
						63.0
					],
					"text": "A shaken liquid you play by pitch and loudness: patterns that follow a melody, and a slope field to bend light or pictures",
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
						150.0,
						270.0,
						180.0
					],
					"text": "External Control Messages\n\nhz (Pitch) [82 – 880]\namp (Loudness) [0.0 – 1.0]\nnote [0 – 127]\nsquare [0.0 – 1.0]\nskew [0.0 – 1.0]\nsway [0.0 – 1.0]\nspeed [0.0 – 4.0]\nreset",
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
						345.0,
						270.0,
						400.0
					],
					"text": "Play the keyboard, or send note and amp from your own patch. Higher notes give finer waves. It takes messages and does not listen to audio.\n\nBelow a Loudness of 0.2 the surface goes flat. A sudden rise jolts it, so quick notes show. note 0 is silence until the next pitch.\n\nSquare: stripes at 0, squares at 1. For dots, turn Square down and Skew up. Neat patterns need a low held note and some seconds; while notes move the pattern is disordered.\n\nSway rocks the waves in place; at 1 they turn over. Speed is sways per second.\n\nInlet 1 takes a picture: waves stand where it is bright and the rest stays calm.\n\nOutlet 0: the height, gray. Outlet 1: the slope as a vecfield, for f_caustic or f_vf_warp.",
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
						760.0,
						270.0,
						215.0
					],
					"text": "References\n\nEquation: Swift-Hohenberg type (Wikipedia).\nPattern size against pitch: the capillary wave formula (Wikipedia).\nBechhoefer and Johnson (1996), \"A Simple Model for Faraday Waves\".\nZhang and Vinals (1996), square patterns in Faraday waves: the idea only.\nNoise: David Hoskins, \"Hash without Sine\" (MIT).\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_faraday.md",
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
						1000.0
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
					"id": "d-4",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_faraday.maxpat",
					"numinlets": 2,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						338.0,
						140.0,
						190.0,
						150.0
					],
					"viewvisibility": 1,
					"varname": "f_faraday"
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
						315.0,
						236.0,
						200.0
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
					"id": "d-10",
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
						590.0,
						315.0,
						236.0,
						200.0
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
						570.0,
						296.0,
						126.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "m-0",
					"maxclass": "message",
					"text": "note 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						430.0,
						100.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "m-1",
					"maxclass": "message",
					"text": "amp 0.9",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						485.0,
						100.0,
						55.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "m-2",
					"maxclass": "message",
					"text": "amp 0.5",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						545.0,
						100.0,
						55.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "m-3",
					"maxclass": "message",
					"text": "reset",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						605.0,
						100.0,
						45.0,
						22.0
					]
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
					"id": "c-1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						540.0,
						480.0,
						22.0
					],
					"text": "Wire this into inlet 1 to place the waves with a picture",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
				}
			},
			{
				"box": {
					"id": "k-1",
					"maxclass": "kslider",
					"numinlets": 2,
					"numoutlets": 2,
					"outlettype": [
						"int",
						"int"
					],
					"parameter_enable": 0,
					"offset": 36,
					"range": 48,
					"patching_rect": [
						338.0,
						24.0,
						392.0,
						53.0
					]
				}
			},
			{
				"box": {
					"id": "k-2",
					"maxclass": "newobj",
					"text": "prepend note",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						338.0,
						100.0,
						80.0,
						22.0
					]
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"k-1",
						0
					],
					"destination": [
						"k-2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"k-2",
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
						0
					],
					"destination": [
						"d-5",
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
						"d-10",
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
			}
		],
		"autosave": 0
	}
}