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
			771.0,
			880.0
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
					"text": "LFO",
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
						40.0
					],
					"text": "A CPU LFO that streams a float to drive any parameter, and the same value as a 1x1 texture for modulation inlets",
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
						330.0
					],
					"text": "External Control Messages\n\n(from vs_lfo; waveform indices differ)\nenable [0 / 1]\nbypass [0 / 1]\nwaveform [0 – 4]\nfreq [Hz]\nfreq_range [0 / 1]\npw [0 – 100] percent (skew)\n\nand\nsteps [0 – 64]\ncycles [1 – 64]\ndepth, offset [0.0 – 1.0]\nphase [0.0 – 1.0]\nbipolar [0 / 1]\ncurve [-1.0 – 1.0]\nshape [-1.0 – 1.0]\nripple [0.0 – 1.0]\nripple_rate [0.05 – 20.0] Hz\nrestart",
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
						500.0,
						270.0,
						330.0
					],
					"text": "What it is for\n\nPatch the float outlet into any control (a dial, a message to another module). To replace vs_lfo, rename the object: enable, waveform, freq, pw and freq_range mean the same. The texture outlet goes to a modulation inlet as before.\n\nTurn bipolar on only for consumers that expect -1 to 1.\n\nRipple and freq are two clocks. Ripple Hz runs on its own and adds to the shape; it is not tied to the period that freq sets. If the ratio is a whole number (4 Hz ripple on a 1 Hz LFO) every cycle gets the same ripple and it looks reseeded; use a ratio with a fraction (3.7) and the ripple drifts. The display draws the ripple for the next period from the marker.",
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
						840.0,
						270.0,
						146.0
					],
					"text": "References\n\nInterface and shapes after Vsynth's vs_lfo (Kevin Kripper).\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_lfo.md\n\nDesigned in development; no outside code. Sine, Triangle and Pulse start from vs_lfo's own shapes as a behavioral reference. Steps, shape, ripple, cycles, Wobble and Drunk are original.",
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
						996.0
					]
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
					"id": "d-c1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						406.0,
						262.0,
						355.0,
						22.0
					],
					"text": "float out (outlet 1): drives other controls",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"bubble": 1,
					"bubbleside": 1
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
					"name": "f_lfo.maxpat",
					"numinlets": 1,
					"numoutlets": 2,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"patching_rect": [
						338.0,
						90.0,
						330.0,
						156.0
					],
					"viewvisibility": 1,
					"varname": "f_lfo"
				}
			},
			{
				"box": {
					"id": "d-n",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"patching_rect": [
						338.0,
						262.0,
						60.0,
						22.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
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
					"id": "d-c2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						296.0,
						380.0,
						40.0
					],
					"text": "texture out (outlet 0): 1x1 float32, into a modulation inlet like vs_lfo's",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"bubble": 1,
					"bubbleside": 1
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
					"id": "d-c0",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						338.0,
						12.0,
						380.0,
						22.0
					],
					"text": "metro that sends draw, the LFO's tick: switch on",
					"saved_attribute_attributes": {
						"textcolor": {
							"expression": "themecolor.live_control_fg"
						}
					},
					"bubble": 1,
					"bubbleside": 1
				}
			},
			{
				"box": {
					"id": "d-t",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"parameter_enable": 0,
					"patching_rect": [
						338.0,
						42.0,
						22.0,
						22.0
					]
				}
			},
			{
				"box": {
					"id": "d-me",
					"maxclass": "newobj",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						370.0,
						42.0,
						70.0,
						22.0
					],
					"text": "qmetro 33",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "d-s",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 0,
					"outlettype": [],
					"patching_rect": [
						448.0,
						42.0,
						52.0,
						22.0
					],
					"text": "s draw",
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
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
						340.0,
						236.0,
						249.0
					],
					"viewvisibility": 1
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"d-4",
						1
					],
					"destination": [
						"d-n",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-t",
						0
					],
					"destination": [
						"d-me",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-me",
						0
					],
					"destination": [
						"d-s",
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
			}
		],
		"autosave": 0
	}
}