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
					"text": "Excitable",
					"fontsize": 36.0,
					"varname": "autohelp_top_digest[4]",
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
					"text": "A medium that rests until kicked: motion in a picture launches waves that collide and curl into spirals",
					"fontsize": 14.0,
					"varname": "autohelp_top_digest[3]",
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
					"id": "d-8",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						145.0,
						270.0,
						265.0
					],
					"text": "External Control Messages\n\nmode [0 \u2013 2]\nlife [0 \u2013 3]\nlook [0 \u2013 1]\npattern [0 \u2013 2]\nexcitability [0 \u2013 1]\nrecovery [0.01 \u2013 0.1]\ncurl [0 \u2013 1]\nrate [0 \u2013 1]\ngain [0 \u2013 10]\nfloor [0 \u2013 0.5]\nnoise [0 \u2013 0.05]\nhue [0 \u2013 360]\ncores [1 \u2013 6]\nreset",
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
					"id": "d-10",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						15.0,
						425.0,
						270.0,
						175.0
					],
					"text": "Using it\n\nStimulus (mode): change, brightness, or\n  brightness crossing Floor, kicks it.\nLife: spirals, rest, or random kicks.\nExcite and Recover: how easily it fires,\n  how long the tails are.\nCurl: how tight on screen; restarts.\nPattern and Cores: what a reset starts from.\nReset: a new start.",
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
						610.0,
						270.0,
						150.0
					],
					"text": "References\n\nFitzHugh-Nagumo excitable medium\n(FitzHugh 1961, Nagumo 1962): classical,\nfrom model memory. The stepper layout\nfollows f_gs and f_rivalry (our own code).\nMore: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_excitable.md",
					"fontsize": 12.0,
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
					"id": "d-11",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						676.0,
						420.0,
						100.0
					],
					"text": "Inlets\n\n0  messages and the draw bang\n1  stimulus picture (optional)\nUnpatched, Auto life makes spirals. Patch a\nmovie or camera: what moves kicks it.",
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
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						0.0
					],
					"fontface": 0,
					"fontname": "Ableton Sans Light",
					"id": "d-12",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						24.0,
						230.0,
						80.0
					],
					"text": "out0 is the wave picture, out1 the recovery\nvariable (gray). Let out1 drive a mask,\nwarp or blend while out0 is the picture.",
					"fontsize": 12.0,
					"bubble": 1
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
					"id": "d-4",
					"lockeddragscroll": 0,
					"lockedsize": 0,
					"maxclass": "bpatcher",
					"name": "f_excitable.maxpat",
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
						338.0,
						130.0,
						190.0,
						252.0
					],
					"viewvisibility": 1,
					"varname": "f_excitable"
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
						412.0,
						236.0,
						249.0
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
					"id": "d-13",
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
						412.0,
						236.0,
						249.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "d-15",
					"maxclass": "message",
					"text": "reset",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						338.0,
						104.0,
						50.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "d-16",
					"maxclass": "message",
					"text": "look 0",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						398.0,
						104.0,
						90.0,
						22.0
					]
				}
			}
		],
		"lines": [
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
						"d-13",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-15",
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
						"d-16",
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