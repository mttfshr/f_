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
						200,
						256
					],
					"presentation": 1,
					"presentation_rect": [
						0,
						0,
						200,
						256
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
					"text": "Firefly",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0,
					"presentation": 1,
					"presentation_rect": [
						10.5,
						0.0,
						70.0,
						21.0
					]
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
						178.0,
						5.0,
						18.0,
						12.0
					],
					"presentation_rect": [
						178.0,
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
					"filename": "f_firefly_display.js",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900,
						20,
						84,
						84
					],
					"presentation": 1,
					"presentation_rect": [
						50,
						40,
						100,
						100
					],
					"hint": "the clocks: neighbors in the ring pull each other"
				}
			},
			{
				"box": {
					"id": "c_rate",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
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
						14.5,
						160,
						27,
						43
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "rate",
							"parameter_mmax": 4.0,
							"parameter_mmin": 0.05,
							"parameter_modmode": 3,
							"parameter_shortname": "rate",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"varname": "rate",
					"hint": "average speed of a clock, Hz"
				}
			},
			{
				"box": {
					"id": "l_rate",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						100,
						50,
						16
					],
					"text": "Rate",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"textjustification": 1,
					"presentation": 1,
					"presentation_rect": [
						3.0,
						144.0,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "c_coupling",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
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
						62.5,
						160,
						27,
						43
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.3
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "coupling",
							"parameter_mmax": 0.38,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "coupling",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"varname": "coupling",
					"hint": "how hard a firing pulls its two neighbors"
				}
			},
			{
				"box": {
					"id": "l_coupling",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660,
						100,
						50,
						16
					],
					"text": "Coupling",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"textjustification": 1,
					"presentation": 1,
					"presentation_rect": [
						51.0,
						144.0,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "c_balance",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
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
						110.5,
						160,
						27,
						43
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								1.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "balance",
							"parameter_mmax": 1.25,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "balance",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"varname": "balance",
					"hint": "how hard a firing pushes the other five, as a share of the pull; 0 lets them lock"
				}
			},
			{
				"box": {
					"id": "l_balance",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						720,
						100,
						50,
						16
					],
					"text": "Balance",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"textjustification": 1,
					"presentation": 1,
					"presentation_rect": [
						99.0,
						144.0,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "c_spread",
					"maxclass": "live.dial",
					"activedialcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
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
						120,
						50,
						60
					],
					"presentation": 1,
					"presentation_rect": [
						158.5,
						160,
						27,
						43
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.5
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "spread",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "spread",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"varname": "spread",
					"hint": "how different the clocks' speeds are"
				}
			},
			{
				"box": {
					"id": "l_spread",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						780,
						100,
						50,
						16
					],
					"text": "Spread",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"textjustification": 1,
					"presentation": 1,
					"presentation_rect": [
						147.0,
						144.0,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "l_scatter",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						680,
						190,
						50,
						16
					],
					"text": "Scatter",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"textjustification": 1,
					"presentation": 1,
					"presentation_rect": [
						3,
						208.0,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "b_scatter",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						680,
						210,
						24,
						24
					],
					"presentation": 1,
					"presentation_rect": [
						16.0,
						224.0,
						24.0,
						24.0
					],
					"hint": "throw every clock to a random place in its cycle",
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"outlinecolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"blinkcolor": [
						0.95,
						0.65,
						0.3,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "m_scatter",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						680,
						240,
						50,
						22
					],
					"text": "scatter",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "l_nudge",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						740,
						190,
						50,
						16
					],
					"text": "Nudge",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"textjustification": 1,
					"presentation": 1,
					"presentation_rect": [
						51,
						208.0,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "b_nudge",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						740,
						210,
						24,
						24
					],
					"presentation": 1,
					"presentation_rect": [
						64.0,
						224.0,
						24.0,
						24.0
					],
					"hint": "pull every clock closer to firing; use on a beat",
					"bgcolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"outlinecolor": [
						0.55,
						0.55,
						0.55,
						1.0
					],
					"blinkcolor": [
						0.95,
						0.65,
						0.3,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "m_nudge",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						740,
						240,
						50,
						22
					],
					"text": "nudge",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.0
				}
			},
			{
				"box": {
					"id": "c_clockmenu",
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
						820,
						210,
						60,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						50,
						22,
						46,
						15
					],
					"hint": "how many clocks",
					"varname": "clockmenu",
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"8",
								"12",
								"16"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "clockmenu",
							"parameter_mmax": 2.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "clockmenu",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					}
				}
			},
			{
				"box": {
					"id": "l_clocks",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						760,
						190,
						40,
						16
					],
					"text": "Clocks",
					"fontname": "Ableton Sans Light",
					"fontsize": 9.5,
					"textcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"presentation": 1,
					"presentation_rect": [
						4,
						21,
						44,
						16
					]
				}
			},
			{
				"box": {
					"id": "pt_rate",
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
					"text": "pattr f_firefly_rate"
				}
			},
			{
				"box": {
					"id": "p_rate",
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
					"text": "prepend rate"
				}
			},
			{
				"box": {
					"id": "s_rate",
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
					"id": "pt_coupling",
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
					"text": "pattr f_firefly_coupling"
				}
			},
			{
				"box": {
					"id": "p_coupling",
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
					"text": "prepend coupling"
				}
			},
			{
				"box": {
					"id": "s_coupling",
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
					"id": "pt_balance",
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
					"text": "pattr f_firefly_balance"
				}
			},
			{
				"box": {
					"id": "p_balance",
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
					"text": "prepend balance"
				}
			},
			{
				"box": {
					"id": "s_balance",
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
					"id": "pt_spread",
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
					"text": "pattr f_firefly_spread"
				}
			},
			{
				"box": {
					"id": "p_spread",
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
					"text": "prepend spread"
				}
			},
			{
				"box": {
					"id": "s_spread",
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
					"id": "pt_clockmenu",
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
					"text": "pattr f_firefly_clockmenu"
				}
			},
			{
				"box": {
					"id": "p_clockmenu",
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
					"text": "prepend clockmenu"
				}
			},
			{
				"box": {
					"id": "s_clockmenu",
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
					"id": "p_bypass",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						500,
						90,
						22
					],
					"text": "prepend bypass"
				}
			},
			{
				"box": {
					"id": "autop",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 4,
					"outlettype": [
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						140,
						500,
						60,
						22
					],
					"text": "autopattr",
					"varname": "f_firefly_autopattr"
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
					"comment": "messages: clocks rate spread coupling balance scatter nudge bypass"
				}
			},
			{
				"box": {
					"id": "js",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 12,
					"outlettype": [
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						20,
						70,
						615,
						22
					],
					"text": "js f_firefly.js",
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
						270,
						20,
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
						340,
						20,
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
						410,
						20,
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
						480,
						20,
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
						120,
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
						160,
						30,
						30
					],
					"comment": "texture, one texel per clock, float32: red how full, green flash"
				}
			},
			{
				"box": {
					"id": "out1",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						95,
						160,
						30,
						30
					],
					"comment": "bang: clock 1"
				}
			},
			{
				"box": {
					"id": "out2",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						150,
						160,
						30,
						30
					],
					"comment": "bang: clock 2"
				}
			},
			{
				"box": {
					"id": "out3",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						205,
						160,
						30,
						30
					],
					"comment": "bang: clock 3"
				}
			},
			{
				"box": {
					"id": "out4",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						260,
						160,
						30,
						30
					],
					"comment": "bang: clock 4"
				}
			},
			{
				"box": {
					"id": "out5",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						315,
						160,
						30,
						30
					],
					"comment": "bang: clock 5"
				}
			},
			{
				"box": {
					"id": "out6",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						370,
						160,
						30,
						30
					],
					"comment": "bang: clock 6"
				}
			},
			{
				"box": {
					"id": "out7",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						425,
						160,
						30,
						30
					],
					"comment": "bang: clock 7"
				}
			},
			{
				"box": {
					"id": "out8",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						480,
						160,
						30,
						30
					],
					"comment": "bang: clock 8"
				}
			},
			{
				"box": {
					"id": "out9",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						535,
						160,
						30,
						30
					],
					"comment": "int: how many clocks fired on this frame"
				}
			},
			{
				"box": {
					"id": "out10",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						590,
						160,
						30,
						30
					],
					"comment": "int: the number of each clock that fired"
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"b_scatter",
						0
					],
					"destination": [
						"m_scatter",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m_scatter",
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
						"b_nudge",
						0
					],
					"destination": [
						"m_nudge",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"m_nudge",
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
						"c_rate",
						0
					],
					"destination": [
						"pt_rate",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_rate",
						0
					],
					"destination": [
						"p_rate",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_rate",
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
						"pt_rate",
						0
					],
					"destination": [
						"s_rate",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_rate",
						0
					],
					"destination": [
						"c_rate",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_coupling",
						0
					],
					"destination": [
						"pt_coupling",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_coupling",
						0
					],
					"destination": [
						"p_coupling",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_coupling",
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
						"pt_coupling",
						0
					],
					"destination": [
						"s_coupling",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_coupling",
						0
					],
					"destination": [
						"c_coupling",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_balance",
						0
					],
					"destination": [
						"pt_balance",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_balance",
						0
					],
					"destination": [
						"p_balance",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_balance",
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
						"pt_balance",
						0
					],
					"destination": [
						"s_balance",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_balance",
						0
					],
					"destination": [
						"c_balance",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_spread",
						0
					],
					"destination": [
						"pt_spread",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_spread",
						0
					],
					"destination": [
						"p_spread",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_spread",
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
						"pt_spread",
						0
					],
					"destination": [
						"s_spread",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_spread",
						0
					],
					"destination": [
						"c_spread",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_clockmenu",
						0
					],
					"destination": [
						"pt_clockmenu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_clockmenu",
						0
					],
					"destination": [
						"p_clockmenu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_clockmenu",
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
						"pt_clockmenu",
						0
					],
					"destination": [
						"s_clockmenu",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_clockmenu",
						0
					],
					"destination": [
						"c_clockmenu",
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
						11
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
						"js",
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
						"js",
						1
					],
					"destination": [
						"out1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						2
					],
					"destination": [
						"out2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						3
					],
					"destination": [
						"out3",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						4
					],
					"destination": [
						"out4",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						5
					],
					"destination": [
						"out5",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						6
					],
					"destination": [
						"out6",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						7
					],
					"destination": [
						"out7",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						8
					],
					"destination": [
						"out8",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						9
					],
					"destination": [
						"out9",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"js",
						10
					],
					"destination": [
						"out10",
						0
					]
				}
			}
		],
		"autosave": 0
	}
}