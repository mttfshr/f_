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
						156
					],
					"presentation": 1,
					"presentation_rect": [
						0,
						0,
						330,
						156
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
					"maxclass": "umenu",
					"numinlets": 1,
					"numoutlets": 3,
					"outlettype": [
						"int",
						"",
						""
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0,
					"varname": "waveform",
					"items": [
						"Sine",
						",",
						"Triangle",
						",",
						"Sawtooth",
						",",
						"Ramp",
						",",
						"Pulse",
						",",
						"S&H",
						",",
						"Skewed tri",
						",",
						"Stepped"
					],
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
						17
					]
				}
			},
			{
				"box": {
					"id": "l_enable",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						90,
						20,
						16
					],
					"text": "on",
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
						292,
						3,
						16,
						14
					]
				}
			},
			{
				"box": {
					"id": "c_enable",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						630,
						90,
						20,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						308,
						3,
						15,
						15
					],
					"varname": "enable"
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
					"text": "pw %",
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
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"minimum": 0.0,
					"maximum": 1.0,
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
						16
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0,
					"varname": "phase"
				}
			},
			{
				"box": {
					"id": "c_pw",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"minimum": 0.0,
					"maximum": 100.0,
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
						16
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0,
					"varname": "pw"
				}
			},
			{
				"box": {
					"id": "c_steps",
					"maxclass": "number",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"minimum": 1,
					"maximum": 64,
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
						16
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0,
					"varname": "steps"
				}
			},
			{
				"box": {
					"id": "l_freq_range",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						780,
						190,
						30,
						16
					],
					"text": "x10",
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
						166,
						88,
						26,
						14
					]
				}
			},
			{
				"box": {
					"id": "c_freq_range",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						780,
						210,
						20,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						168,
						102,
						15,
						15
					],
					"varname": "freq_range"
				}
			},
			{
				"box": {
					"id": "l_bipolar",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						820,
						190,
						40,
						16
					],
					"text": "bipolar",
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
						196,
						88,
						40,
						14
					]
				}
			},
			{
				"box": {
					"id": "c_bipolar",
					"maxclass": "toggle",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"int"
					],
					"patching_rect": [
						820,
						210,
						20,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						204,
						102,
						15,
						15
					],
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
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"minimum": -1.0,
					"maximum": 1.0,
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
						16
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0,
					"varname": "curve"
				}
			},
			{
				"box": {
					"id": "c_rise",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"minimum": 0.0,
					"maximum": 5000.0,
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
						16
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0,
					"varname": "rise"
				}
			},
			{
				"box": {
					"id": "c_fall",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"minimum": 0.0,
					"maximum": 5000.0,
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
						16
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0,
					"varname": "fall"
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
						330,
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
						360,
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
						360,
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
						330,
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
						360,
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
						360,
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
						330,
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
						360,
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
						360,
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
						330,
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
						360,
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
						360,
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
						330,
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
						360,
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
						360,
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
						420,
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
						450,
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
						450,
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
						420,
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
						450,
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
						450,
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
						420,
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
						450,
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
						450,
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
						420,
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
						450,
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
						450,
						70,
						22
					],
					"text": "prepend set"
				}
			},
			{
				"box": {
					"id": "pt_enable",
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
						420,
						110,
						22
					],
					"text": "pattr f_lfo_enable"
				}
			},
			{
				"box": {
					"id": "p_enable",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						780,
						450,
						90,
						22
					],
					"text": "prepend enable"
				}
			},
			{
				"box": {
					"id": "s_enable",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						880,
						450,
						70,
						22
					],
					"text": "prepend set"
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
						510,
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
						540,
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
						540,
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
						510,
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
						540,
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
						540,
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
						510,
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
						540,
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
						540,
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
						30,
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
						30,
						22
					],
					"text": "8",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "d_enable",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						420,
						90,
						30,
						22
					],
					"text": "1",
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
					"text": "setcell 0 0 val $1 $1 $1 1.",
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
						"c_enable",
						0
					],
					"destination": [
						"pt_enable",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_enable",
						0
					],
					"destination": [
						"p_enable",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_enable",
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
						"pt_enable",
						0
					],
					"destination": [
						"s_enable",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_enable",
						0
					],
					"destination": [
						"c_enable",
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
						"d_enable",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d_enable",
						0
					],
					"destination": [
						"c_enable",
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