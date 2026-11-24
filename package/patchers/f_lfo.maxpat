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
			100.0,
			1100.0,
			560.0
		],
		"openinpresentation": 1,
		"boxes": [
			{
				"box": {
					"id": "bg",
					"maxclass": "panel",
					"angle": 270.0,
					"background": 1,
					"bgcolor": [
						0.0,
						0.0,
						0.0,
						1.0
					],
					"border": 1,
					"bordercolor": [
						0.0,
						0.03529411765,
						0.2274509804,
						1.0
					],
					"mode": 0,
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						20,
						330,
						224
					],
					"presentation": 1,
					"presentation_rect": [
						0,
						0,
						330,
						224
					],
					"proportion": 0.5
				}
			},
			{
				"box": {
					"id": "obj-19f",
					"maxclass": "panel",
					"background": 0,
					"bgcolor": [
						0.28,
						0.28,
						0.28,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Takes: no vecfield or tensor",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						255.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						5.0,
						5.0,
						5.0
					],
					"rounded": 6
				}
			},
			{
				"box": {
					"id": "obj-19g",
					"maxclass": "panel",
					"background": 0,
					"bgcolor": [
						0.28,
						0.28,
						0.28,
						1.0
					],
					"border": 0,
					"mode": 0,
					"hint": "Outputs: no vecfield or tensor",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						262.0,
						5.0,
						5.0
					],
					"presentation": 1,
					"presentation_rect": [
						4.0,
						12.0,
						5.0,
						5.0
					],
					"rounded": 6
				}
			},
			{
				"box": {
					"id": "title",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						20,
						60,
						21
					],
					"text": "LFO",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"presentation": 1,
					"presentation_rect": [
						10.5,
						0.0,
						50.0,
						21.0
					]
				}
			},
			{
				"box": {
					"id": "c_waveform",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						600,
						60,
						90,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						60,
						2,
						90,
						15
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Sine",
								"Triangle",
								"Sawtooth",
								"Ramp",
								"Pulse",
								"S&H",
								"Skewed tri",
								"Stepped"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "waveform",
							"parameter_mmax": 7.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "waveform",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "waveform"
				}
			},
			{
				"box": {
					"id": "c_bypass",
					"maxclass": "jsui",
					"filename": "bypass_toggle.js",
					"hint": "Bypass",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"presentation": 1,
					"patching_rect": [
						308.0,
						5.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						308.0,
						5.0,
						18.0,
						12.0
					],
					"valuepopuplabel": 1,
					"varname": "bypass"
				}
			},
			{
				"box": {
					"id": "disp",
					"maxclass": "jsui",
					"filename": "f_lfo_display.js",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900,
						20,
						164,
						62
					],
					"presentation": 1,
					"presentation_rect": [
						162,
						22,
						164,
						62
					],
					"hint": "one cycle of the output, and where it is now"
				}
			},
			{
				"box": {
					"id": "c_freq",
					"maxclass": "live.dial",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						600,
						120,
						50,
						60
					],
					"presentation": 1,
					"presentation_rect": [
						8,
						24,
						46,
						58
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "freq",
							"parameter_mmax": 10.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "freq",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 1,
					"varname": "freq"
				}
			},
			{
				"box": {
					"id": "c_depth",
					"maxclass": "live.dial",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						660,
						120,
						50,
						60
					],
					"presentation": 1,
					"presentation_rect": [
						58,
						24,
						46,
						58
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "depth",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "depth",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 1,
					"varname": "depth"
				}
			},
			{
				"box": {
					"id": "c_offset",
					"maxclass": "live.dial",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						720,
						120,
						50,
						60
					],
					"presentation": 1,
					"presentation_rect": [
						108,
						24,
						46,
						58
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "offset",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "offset",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 1,
					"varname": "offset"
				}
			},
			{
				"box": {
					"id": "l_phase",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						190,
						40,
						16
					],
					"text": "phase",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						8,
						88,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "l_pw",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660,
						190,
						40,
						16
					],
					"text": "pw/skew",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						58,
						88,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "l_steps",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						720,
						190,
						40,
						16
					],
					"text": "steps",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						108,
						88,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "c_phase",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						600,
						210,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						8,
						102,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "phase",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "phase",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "phase"
				}
			},
			{
				"box": {
					"id": "c_pw",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						660,
						210,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						58,
						102,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								50.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "pw",
							"parameter_mmax": 100.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "pw",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "pw"
				}
			},
			{
				"box": {
					"id": "c_steps",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						720,
						210,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						108,
						102,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								8.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "steps",
							"parameter_mmax": 64.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 0,
							"parameter_shortname": "steps",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "steps"
				}
			},
			{
				"box": {
					"id": "l_cycles",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						780,
						190,
						40,
						16
					],
					"text": "cycles",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						158,
						88,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "c_cycles",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						780,
						210,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						158,
						102,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "cycles",
							"parameter_mmax": 64.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 0,
							"parameter_shortname": "cycles",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "cycles"
				}
			},
			{
				"box": {
					"id": "l_bipolar",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900,
						190,
						40,
						16
					],
					"text": "output",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						268,
						88,
						40,
						14
					]
				}
			},
			{
				"box": {
					"id": "c_bipolar",
					"maxclass": "live.text",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"parameter_enable": 1,
					"patching_rect": [
						900,
						210,
						40,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						268,
						102,
						40,
						16
					],
					"text": "Uni",
					"texton": "Bi",
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Uni",
								"Bi"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "bipolar",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "bipolar",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "bipolar"
				}
			},
			{
				"box": {
					"id": "l_curve",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						250,
						40,
						16
					],
					"text": "curve",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						8,
						120,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "l_rise",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660,
						250,
						40,
						16
					],
					"text": "rise ms",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						58,
						120,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "l_fall",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						720,
						250,
						40,
						16
					],
					"text": "fall ms",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						108,
						120,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "c_curve",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						600,
						270,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						8,
						134,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "curve",
							"parameter_mmax": 1.0,
							"parameter_mmin": -1.0,
							"parameter_modmode": 0,
							"parameter_shortname": "curve",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "curve"
				}
			},
			{
				"box": {
					"id": "c_rise",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						660,
						270,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						58,
						134,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "rise",
							"parameter_mmax": 5000.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "rise",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "rise"
				}
			},
			{
				"box": {
					"id": "c_fall",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						720,
						270,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						108,
						134,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "fall",
							"parameter_mmax": 5000.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "fall",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "fall"
				}
			},
			{
				"box": {
					"id": "l_freq_range",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						840,
						190,
						56,
						16
					],
					"text": "freq range",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						206,
						88,
						56,
						14
					]
				}
			},
			{
				"box": {
					"id": "c_freq_range",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						840,
						210,
						60,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						206,
						102,
						56,
						15
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"0-1 Hz",
								"0-10 Hz"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "freq_range",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "freq_range",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "freq_range"
				}
			},
			{
				"box": {
					"id": "l_rate_mode",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						310,
						40,
						16
					],
					"text": "rate",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						8,
						152,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "l_note",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660,
						310,
						40,
						16
					],
					"text": "note",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						58,
						152,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "l_bpm",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						720,
						310,
						40,
						16
					],
					"text": "bpm",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						136,
						152,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "c_rate_mode",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						600,
						330,
						50,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						8,
						166,
						44,
						16
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Hz",
								"Note"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "rate_mode",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "rate_mode",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "rate_mode"
				}
			},
			{
				"box": {
					"id": "c_note",
					"maxclass": "live.menu",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						660,
						330,
						70,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						58,
						166,
						74,
						16
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"1/32",
								"1/32 dot",
								"1/32 trip",
								"1/16",
								"1/16 dot",
								"1/16 trip",
								"1/8",
								"1/8 dot",
								"1/8 trip",
								"1/4",
								"1/4 dot",
								"1/4 trip",
								"1/2",
								"1/2 dot",
								"1/2 trip",
								"1 bar",
								"1 bar dot",
								"1 bar trip",
								"2 bars",
								"2 bars dot",
								"2 bars trip",
								"4 bars",
								"4 bars dot",
								"4 bars trip",
								"8 bars",
								"8 bars dot",
								"8 bars trip"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "note",
							"parameter_mmax": 26.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "note",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "note"
				}
			},
			{
				"box": {
					"id": "c_bpm",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						740,
						330,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						136,
						166,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								120.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "bpm",
							"parameter_mmax": 999.0,
							"parameter_mmin": 1.0,
							"parameter_modmode": 0,
							"parameter_shortname": "bpm",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "bpm"
				}
			},
			{
				"box": {
					"id": "l_jitter",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						360,
						40,
						16
					],
					"text": "jitter",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						8,
						186,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "l_seed",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660,
						360,
						40,
						16
					],
					"text": "seed",
					"fontname": "Ableton Sans Light",
					"fontsize": 8.0,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						58,
						186,
						44,
						14
					]
				}
			},
			{
				"box": {
					"id": "c_jitter",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						600,
						380,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						8,
						200,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "jitter",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "jitter",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "jitter"
				}
			},
			{
				"box": {
					"id": "c_seed",
					"maxclass": "live.numbox",
					"fontname": "Ableton Sans Light",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"float"
					],
					"parameter_enable": 1,
					"patching_rect": [
						660,
						380,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						58,
						200,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "seed",
							"parameter_mmax": 999999.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "seed",
							"parameter_type": 1,
							"parameter_unitstyle": 0
						}
					},
					"varname": "seed"
				}
			},
			{
				"box": {
					"id": "restart",
					"maxclass": "textbutton",
					"text": "restart",
					"mode": 0,
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						"int"
					],
					"patching_rect": [
						720,
						380,
						50,
						22
					],
					"presentation": 1,
					"presentation_rect": [
						108,
						200,
						48,
						16
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0,
					"hint": "restart the cycle at the phase setting"
				}
			},
			{
				"box": {
					"id": "pt_waveform",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						20,
						430,
						110,
						22
					],
					"text": "pattr f_lfo_waveform"
				}
			},
			{
				"box": {
					"id": "p_waveform",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						460,
						90,
						22
					],
					"text": "prepend waveform"
				}
			},
			{
				"box": {
					"id": "s_waveform",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						120,
						460,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_freq",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						210,
						430,
						110,
						22
					],
					"text": "pattr f_lfo_freq"
				}
			},
			{
				"box": {
					"id": "p_freq",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						210,
						460,
						90,
						22
					],
					"text": "prepend freq"
				}
			},
			{
				"box": {
					"id": "s_freq",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						310,
						460,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_depth",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						400,
						430,
						110,
						22
					],
					"text": "pattr f_lfo_depth"
				}
			},
			{
				"box": {
					"id": "p_depth",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						400,
						460,
						90,
						22
					],
					"text": "prepend depth"
				}
			},
			{
				"box": {
					"id": "s_depth",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						500,
						460,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_offset",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						590,
						430,
						110,
						22
					],
					"text": "pattr f_lfo_offset"
				}
			},
			{
				"box": {
					"id": "p_offset",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						590,
						460,
						90,
						22
					],
					"text": "prepend offset"
				}
			},
			{
				"box": {
					"id": "s_offset",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						690,
						460,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_phase",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						780,
						430,
						110,
						22
					],
					"text": "pattr f_lfo_phase"
				}
			},
			{
				"box": {
					"id": "p_phase",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						780,
						460,
						90,
						22
					],
					"text": "prepend phase"
				}
			},
			{
				"box": {
					"id": "s_phase",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						880,
						460,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_pw",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						20,
						520,
						110,
						22
					],
					"text": "pattr f_lfo_pw"
				}
			},
			{
				"box": {
					"id": "p_pw",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						550,
						90,
						22
					],
					"text": "prepend pw"
				}
			},
			{
				"box": {
					"id": "s_pw",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						120,
						550,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_steps",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						210,
						520,
						110,
						22
					],
					"text": "pattr f_lfo_steps"
				}
			},
			{
				"box": {
					"id": "p_steps",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						210,
						550,
						90,
						22
					],
					"text": "prepend steps"
				}
			},
			{
				"box": {
					"id": "s_steps",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						310,
						550,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_freq_range",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						400,
						520,
						110,
						22
					],
					"text": "pattr f_lfo_freq_range"
				}
			},
			{
				"box": {
					"id": "p_freq_range",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						400,
						550,
						90,
						22
					],
					"text": "prepend freq_range"
				}
			},
			{
				"box": {
					"id": "s_freq_range",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						500,
						550,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_bipolar",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						590,
						520,
						110,
						22
					],
					"text": "pattr f_lfo_bipolar"
				}
			},
			{
				"box": {
					"id": "p_bipolar",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						590,
						550,
						90,
						22
					],
					"text": "prepend bipolar"
				}
			},
			{
				"box": {
					"id": "s_bipolar",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						690,
						550,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_bypass",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						780,
						520,
						110,
						22
					],
					"text": "pattr f_lfo_bypass"
				}
			},
			{
				"box": {
					"id": "p_bypass",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						780,
						550,
						90,
						22
					],
					"text": "prepend bypass"
				}
			},
			{
				"box": {
					"id": "s_bypass",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						880,
						550,
						90,
						22
					],
					"text": "prepend setvalueof"
				}
			},
			{
				"box": {
					"id": "pt_curve",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						20,
						610,
						110,
						22
					],
					"text": "pattr f_lfo_curve"
				}
			},
			{
				"box": {
					"id": "p_curve",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						640,
						90,
						22
					],
					"text": "prepend curve"
				}
			},
			{
				"box": {
					"id": "s_curve",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						120,
						640,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_rise",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						210,
						610,
						110,
						22
					],
					"text": "pattr f_lfo_rise"
				}
			},
			{
				"box": {
					"id": "p_rise",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						210,
						640,
						90,
						22
					],
					"text": "prepend rise"
				}
			},
			{
				"box": {
					"id": "s_rise",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						310,
						640,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_fall",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						400,
						610,
						110,
						22
					],
					"text": "pattr f_lfo_fall"
				}
			},
			{
				"box": {
					"id": "p_fall",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						400,
						640,
						90,
						22
					],
					"text": "prepend fall"
				}
			},
			{
				"box": {
					"id": "s_fall",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						500,
						640,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_rate_mode",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						590,
						610,
						110,
						22
					],
					"text": "pattr f_lfo_rate_mode"
				}
			},
			{
				"box": {
					"id": "p_rate_mode",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						590,
						640,
						90,
						22
					],
					"text": "prepend rate_mode"
				}
			},
			{
				"box": {
					"id": "s_rate_mode",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						690,
						640,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_note",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						780,
						610,
						110,
						22
					],
					"text": "pattr f_lfo_note"
				}
			},
			{
				"box": {
					"id": "p_note",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						780,
						640,
						90,
						22
					],
					"text": "prepend note"
				}
			},
			{
				"box": {
					"id": "s_note",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						880,
						640,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_bpm",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						20,
						700,
						110,
						22
					],
					"text": "pattr f_lfo_bpm"
				}
			},
			{
				"box": {
					"id": "p_bpm",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						730,
						90,
						22
					],
					"text": "prepend bpm"
				}
			},
			{
				"box": {
					"id": "s_bpm",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						120,
						730,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_jitter",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						210,
						700,
						110,
						22
					],
					"text": "pattr f_lfo_jitter"
				}
			},
			{
				"box": {
					"id": "p_jitter",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						210,
						730,
						90,
						22
					],
					"text": "prepend jitter"
				}
			},
			{
				"box": {
					"id": "s_jitter",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						310,
						730,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_seed",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						400,
						700,
						110,
						22
					],
					"text": "pattr f_lfo_seed"
				}
			},
			{
				"box": {
					"id": "p_seed",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						400,
						730,
						90,
						22
					],
					"text": "prepend seed"
				}
			},
			{
				"box": {
					"id": "s_seed",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						500,
						730,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_cycles",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"",
						"",
						""
					],
					"patching_rect": [
						590,
						700,
						110,
						22
					],
					"text": "pattr f_lfo_cycles"
				}
			},
			{
				"box": {
					"id": "p_cycles",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						590,
						730,
						90,
						22
					],
					"text": "prepend cycles"
				}
			},
			{
				"box": {
					"id": "s_cycles",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						690,
						730,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "in0",
					"maxclass": "inlet",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						20,
						30,
						30
					],
					"comment": "vs_lfo messages and the rest"
				}
			},
			{
				"box": {
					"id": "js",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						""
					],
					"patching_rect": [
						20,
						70,
						120,
						22
					],
					"text": "js f_lfo.js",
					"varname": "eng"
				}
			},
			{
				"box": {
					"id": "draw",
					"maxclass": "newobj",
					"numinlets": 0,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						200,
						20,
						60,
						22
					],
					"text": "r draw"
				}
			},
			{
				"box": {
					"id": "tick",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						200,
						50,
						40,
						22
					],
					"text": "tick",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "ld",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						200,
						90,
						60,
						22
					],
					"text": "loadbang"
				}
			},
			{
				"box": {
					"id": "dly",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						270,
						90,
						60,
						22
					],
					"text": "delay 300"
				}
			},
			{
				"box": {
					"id": "refm",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						270,
						120,
						60,
						22
					],
					"text": "refresh",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "d_pw",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						340,
						90,
						36,
						22
					],
					"text": "50",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "d_steps",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						380,
						90,
						36,
						22
					],
					"text": "8",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "d_bpm",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						420,
						90,
						36,
						22
					],
					"text": "120",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "d_seed",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						460,
						90,
						36,
						22
					],
					"text": "1",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "d_note",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						500,
						90,
						36,
						22
					],
					"text": "9",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "d_cycles",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						540,
						90,
						36,
						22
					],
					"text": "1",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "restm",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						400,
						60,
						22
					],
					"text": "restart",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "tr",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"bang",
						"float",
						"float"
					],
					"patching_rect": [
						20,
						130,
						60,
						22
					],
					"text": "t b f f"
				}
			},
			{
				"box": {
					"id": "setc",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						60,
						160,
						170,
						22
					],
					"text": "setcell 0 0 val 1. $1 $1 $1",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "mx",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_matrix",
						""
					],
					"patching_rect": [
						20,
						195,
						150,
						22
					],
					"text": "jit.matrix 4 float32 1 1"
				}
			},
			{
				"box": {
					"id": "tex",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"patching_rect": [
						20,
						230,
						330,
						22
					],
					"text": "jit.gl.texture vsynth @type float32 @adapt 1 @filter nearest"
				}
			},
			{
				"box": {
					"id": "out0",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						20,
						270,
						30,
						30
					],
					"comment": "texture (1x1 float32)"
				}
			},
			{
				"box": {
					"id": "out1",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						100,
						270,
						30,
						30
					],
					"comment": "float"
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"c_waveform",
						0
					],
					"destination": [
						"pt_waveform",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_waveform",
						0
					],
					"destination": [
						"p_waveform",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_waveform",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_waveform",
						0
					],
					"destination": [
						"s_waveform",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_waveform",
						0
					],
					"destination": [
						"c_waveform",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_freq",
						0
					],
					"destination": [
						"pt_freq",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_freq",
						0
					],
					"destination": [
						"p_freq",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_freq",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_freq",
						0
					],
					"destination": [
						"s_freq",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_freq",
						0
					],
					"destination": [
						"c_freq",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_depth",
						0
					],
					"destination": [
						"pt_depth",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_depth",
						0
					],
					"destination": [
						"p_depth",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_depth",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_depth",
						0
					],
					"destination": [
						"s_depth",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_depth",
						0
					],
					"destination": [
						"c_depth",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_offset",
						0
					],
					"destination": [
						"pt_offset",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_offset",
						0
					],
					"destination": [
						"p_offset",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_offset",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_offset",
						0
					],
					"destination": [
						"s_offset",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_offset",
						0
					],
					"destination": [
						"c_offset",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_phase",
						0
					],
					"destination": [
						"pt_phase",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_phase",
						0
					],
					"destination": [
						"p_phase",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_phase",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_phase",
						0
					],
					"destination": [
						"s_phase",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_phase",
						0
					],
					"destination": [
						"c_phase",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_pw",
						0
					],
					"destination": [
						"pt_pw",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_pw",
						0
					],
					"destination": [
						"p_pw",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_pw",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_pw",
						0
					],
					"destination": [
						"s_pw",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_pw",
						0
					],
					"destination": [
						"c_pw",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_steps",
						0
					],
					"destination": [
						"pt_steps",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_steps",
						0
					],
					"destination": [
						"p_steps",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_steps",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_steps",
						0
					],
					"destination": [
						"s_steps",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_steps",
						0
					],
					"destination": [
						"c_steps",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_freq_range",
						0
					],
					"destination": [
						"pt_freq_range",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_freq_range",
						0
					],
					"destination": [
						"p_freq_range",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_freq_range",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_freq_range",
						0
					],
					"destination": [
						"s_freq_range",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_freq_range",
						0
					],
					"destination": [
						"c_freq_range",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_bipolar",
						0
					],
					"destination": [
						"pt_bipolar",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_bipolar",
						0
					],
					"destination": [
						"p_bipolar",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_bipolar",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_bipolar",
						0
					],
					"destination": [
						"s_bipolar",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_bipolar",
						0
					],
					"destination": [
						"c_bipolar",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_bypass",
						0
					],
					"destination": [
						"pt_bypass",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_bypass",
						0
					],
					"destination": [
						"p_bypass",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_bypass",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_bypass",
						0
					],
					"destination": [
						"s_bypass",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_bypass",
						0
					],
					"destination": [
						"c_bypass",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_curve",
						0
					],
					"destination": [
						"pt_curve",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_curve",
						0
					],
					"destination": [
						"p_curve",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_curve",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_curve",
						0
					],
					"destination": [
						"s_curve",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_curve",
						0
					],
					"destination": [
						"c_curve",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_rise",
						0
					],
					"destination": [
						"pt_rise",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_rise",
						0
					],
					"destination": [
						"p_rise",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_rise",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_rise",
						0
					],
					"destination": [
						"s_rise",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_rise",
						0
					],
					"destination": [
						"c_rise",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_fall",
						0
					],
					"destination": [
						"pt_fall",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_fall",
						0
					],
					"destination": [
						"p_fall",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_fall",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_fall",
						0
					],
					"destination": [
						"s_fall",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_fall",
						0
					],
					"destination": [
						"c_fall",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_rate_mode",
						0
					],
					"destination": [
						"pt_rate_mode",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_rate_mode",
						0
					],
					"destination": [
						"p_rate_mode",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_rate_mode",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_rate_mode",
						0
					],
					"destination": [
						"s_rate_mode",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_rate_mode",
						0
					],
					"destination": [
						"c_rate_mode",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_note",
						0
					],
					"destination": [
						"pt_note",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_note",
						0
					],
					"destination": [
						"p_note",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_note",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_note",
						0
					],
					"destination": [
						"s_note",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_note",
						0
					],
					"destination": [
						"c_note",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_bpm",
						0
					],
					"destination": [
						"pt_bpm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_bpm",
						0
					],
					"destination": [
						"p_bpm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_bpm",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_bpm",
						0
					],
					"destination": [
						"s_bpm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_bpm",
						0
					],
					"destination": [
						"c_bpm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_jitter",
						0
					],
					"destination": [
						"pt_jitter",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_jitter",
						0
					],
					"destination": [
						"p_jitter",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_jitter",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_jitter",
						0
					],
					"destination": [
						"s_jitter",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_jitter",
						0
					],
					"destination": [
						"c_jitter",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_seed",
						0
					],
					"destination": [
						"pt_seed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_seed",
						0
					],
					"destination": [
						"p_seed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_seed",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_seed",
						0
					],
					"destination": [
						"s_seed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_seed",
						0
					],
					"destination": [
						"c_seed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_cycles",
						0
					],
					"destination": [
						"pt_cycles",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_cycles",
						0
					],
					"destination": [
						"p_cycles",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_cycles",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_cycles",
						0
					],
					"destination": [
						"s_cycles",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_cycles",
						0
					],
					"destination": [
						"c_cycles",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"in0",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						1
					],
					"destination": [
						"disp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"draw",
						0
					],
					"destination": [
						"tick",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tick",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ld",
						0
					],
					"destination": [
						"dly",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dly",
						0
					],
					"destination": [
						"tick",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"dly",
						0
					],
					"destination": [
						"refm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"refm",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ld",
						0
					],
					"destination": [
						"d_pw",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d_pw",
						0
					],
					"destination": [
						"c_pw",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ld",
						0
					],
					"destination": [
						"d_steps",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d_steps",
						0
					],
					"destination": [
						"c_steps",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ld",
						0
					],
					"destination": [
						"d_bpm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d_bpm",
						0
					],
					"destination": [
						"c_bpm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ld",
						0
					],
					"destination": [
						"d_seed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d_seed",
						0
					],
					"destination": [
						"c_seed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ld",
						0
					],
					"destination": [
						"d_note",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d_note",
						0
					],
					"destination": [
						"c_note",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"ld",
						0
					],
					"destination": [
						"d_cycles",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d_cycles",
						0
					],
					"destination": [
						"c_cycles",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"restart",
						0
					],
					"destination": [
						"restm",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"restm",
						0
					],
					"destination": [
						"js",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						0
					],
					"destination": [
						"tr",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tr",
						1
					],
					"destination": [
						"setc",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"setc",
						0
					],
					"destination": [
						"mx",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tr",
						0
					],
					"destination": [
						"mx",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mx",
						0
					],
					"destination": [
						"tex",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tex",
						0
					],
					"destination": [
						"out0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"tr",
						2
					],
					"destination": [
						"out1",
						0
					]
				}
			}
		],
		"autosave": 0
	}
}