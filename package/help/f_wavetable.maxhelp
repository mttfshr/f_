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
					"text": "Wavetable",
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
						40.0
					],
					"text": "Waveform from a texture table; in Accumulate each pixel's phase remembers the FM texture",
					"fontsize": 14.0,
					"varname": "autohelp_top_digest[3]",
					"linecount": 3,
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
						150.0,
						270.0,
						408.0
					],
					"text": "External Control Messages\n\nwt_mode [0 / 1]\ntbl_pol [0 / 1]\nfreq [0.0 – 40.0]\nrotation [0.0 – 360.0]\nposition [0.0 – 1.0]\nblend [0.0 – 1.0]\nharmonics [1 – 64]\nfm [0.0 – 5.0]\npm [0.0 – 5.0]\npwm [-1.0 – 1.0]\nphase [0.0 – 1.0]\nspeed [-10.0 – 10.0]\ntable_w [1 – 4096]\ntable_h [1 – 4096]\nsync_lock [0 – 3]\nsync_invert [0 / 1]\ntime [0 – 10]\nphase_mode [0 / 1]\nrate [-0.1 – 0.1]\nrate_gain [-0.1 – 0.1]\nleak [0.0 – 1.0]\nreset [bang / 1 / 0]",
					"linecount": 19,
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
						574.0,
						270.0,
						265.0
					],
					"text": "References\n\nStructure follows Vsynth's vs_wfg_3 (Kevin Kripper).\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_wavetable.md\n\nWavetable synthesis: a standard technique.\nWrapped linear interpolation of a table,\nand a harmonic sum for Additive mode.\n\nStripes, FM, PM, time and sync follow the\nVsynth WFG vs_wfg_3 (Kevin Kripper, 2020).\n\nThe pulse-width phase warp and the\nadditive normalization are derived in\ndevelopment -- not from an external source.",
					"fontsize": 12.0,
					"linecount": 22,
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					}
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
						849.0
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
					"name": "f_wavetable.maxpat",
					"numinlets": 6,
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
						24.0,
						227.0,
						297.0
					],
					"viewvisibility": 1,
					"varname": "f_wavetable"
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
						400.0,
						236.0,
						249.0
					],
					"viewvisibility": 1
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
					"id": "d-9",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						38.0,
						260.0,
						270.0
					],
					"text": "Use it when a stripe's shape should come from a picture, not a formula: patch f_util_profile (a row of a striped image) into inlet 1 and scan frames with Pos. Nothing patched: a built-in table (sine, triangle, saw, pulse). Tables must be float32; set Tbl W and Tbl H to the table's size. Inlets 2 to 6: table B, position, FM, PM, PWM (a vs_wfg_3 into FM works). Outlet 2 is 1 minus outlet 1. Accumulate (the Phase button): every pixel keeps its own phase. The FM inlet is its rate in cycles per frame (R.gain scales it, Rate adds a base), Leak pulls it back to the Phase number, Reset restarts it. Try a moving texture or video on FM; Rot, Freq, Speed and the FM dial are Stateless only.",
					"fontsize": 12.0,
					"linecount": 10,
					"bubble": 1
				}
			},
			{
				"box": {
					"id": "d-use",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600.0,
						322.0,
						260.0,
						62.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0,
					"fontface": 0,
					"linecount": 2,
					"text": "f_wave_field's height into PM bends\nthe stripes with ripples."
				}
			}
		],
		"lines": [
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
			}
		],
		"autosave": 0
	}
}
