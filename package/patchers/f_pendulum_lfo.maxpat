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
						336
					],
					"presentation": 1,
					"presentation_rect": [
						0,
						0,
						200,
						336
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
						70,
						21
					],
					"text": "Pendulum",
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
					"id": "l_source",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						40,
						40,
						16
					],
					"text": "Source",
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
					"id": "c_source",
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
						70,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						60,
						22,
						70,
						15
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Angle 1",
								"Angle 2",
								"Speed 1",
								"Speed 2"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "source",
							"parameter_mmax": 3.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "source",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "source",
					"hint": "Which of the four values the gray texture (outlet 1) carries: Angle 1, Angle 2, Speed 1 or Speed 2. The color texture (outlet 0) and the list (outlet 2) always carry all four"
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
					"id": "c_speed",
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
						210,
						27,
						43
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								100.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "speed",
							"parameter_mmax": 200.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "speed",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"varname": "speed",
					"hint": "Pendulum steps per second (fixed step of 0.02 time units): 0 holds the pendulum, 100 is two time units a second"
				}
			},
			{
				"box": {
					"id": "l_speed",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						100,
						40,
						16
					],
					"text": "Speed",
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
						194.0,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "c_energy",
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
						210,
						27,
						43
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								0.8
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "energy",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "energy",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"varname": "energy",
					"hint": "Where it starts: 0 hangs at rest and stays still, 1 is balanced on top. From about 0.4 up it can flip over and never settles. Changing it restarts and puts both arms at the same angle"
				}
			},
			{
				"box": {
					"id": "l_energy",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660,
						100,
						40,
						16
					],
					"text": "Energy",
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
						194.0,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "c_depth",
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
						210,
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
							"parameter_longname": "depth",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "depth",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"varname": "depth",
					"hint": "How much of the 0 to 1 range the four outputs use: 0 holds each at Offset"
				}
			},
			{
				"box": {
					"id": "l_depth",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						720,
						100,
						40,
						16
					],
					"text": "Depth",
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
						194.0,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "c_offset",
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
						210,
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
							"parameter_longname": "offset",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 3,
							"parameter_shortname": "offset",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"showname": 0,
					"varname": "offset",
					"hint": "The center of that range: 0.5 is the middle"
				}
			},
			{
				"box": {
					"id": "l_offset",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						780,
						100,
						40,
						16
					],
					"text": "Offset",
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
						194.0,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "l_theta1",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						600,
						190,
						40,
						16
					],
					"text": "Theta 1",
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
						6,
						256,
						44,
						14
					],
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "c_theta1",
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
						6,
						270,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								126.86989764584402
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "theta1",
							"parameter_mmax": 180.0,
							"parameter_mmin": -180.0,
							"parameter_modmode": 0,
							"parameter_shortname": "theta1",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "theta1",
					"hint": "Start angle of the upper arm in degrees from hanging straight down. Changing it restarts and updates Energy"
				}
			},
			{
				"box": {
					"id": "l_theta2",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						660,
						190,
						40,
						16
					],
					"text": "Theta 2",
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
						54,
						256,
						44,
						14
					],
					"textjustification": 1
				}
			},
			{
				"box": {
					"id": "c_theta2",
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
						54,
						270,
						44,
						15.0
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_initial": [
								126.86989764584402
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "theta2",
							"parameter_mmax": 180.0,
							"parameter_mmin": -180.0,
							"parameter_modmode": 0,
							"parameter_shortname": "theta2",
							"parameter_type": 0,
							"parameter_unitstyle": 1
						}
					},
					"varname": "theta2",
					"hint": "Start angle of the lower arm in degrees from hanging straight down. Changing it restarts and updates Energy"
				}
			},
			{
				"box": {
					"id": "l_map",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						720,
						190,
						50,
						16
					],
					"text": "Angle map",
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
						40,
						56,
						16
					]
				}
			},
			{
				"box": {
					"id": "c_map",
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
						720,
						210,
						60,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						60,
						41,
						70,
						15
					],
					"saved_attribute_attributes": {
						"valueof": {
							"parameter_enum": [
								"Sin",
								"Wrapped"
							],
							"parameter_initial": [
								0.0
							],
							"parameter_initial_enable": 1,
							"parameter_linknames": 1,
							"parameter_longname": "map",
							"parameter_mmax": 1.0,
							"parameter_mmin": 0.0,
							"parameter_modmode": 0,
							"parameter_shortname": "map",
							"parameter_type": 2,
							"parameter_unitstyle": 0
						}
					},
					"varname": "map",
					"hint": "Angle outputs: Sin is 0.5 + 0.5 sin(angle), smooth through a full turn; Wrapped is the angle as a fraction of a turn, which jumps from 1 back to 0 at the boundary"
				}
			},
			{
				"box": {
					"id": "l_bipolar",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						800,
						190,
						40,
						16
					],
					"text": "Output",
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
						59,
						44,
						16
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
						800,
						210,
						40,
						20
					],
					"presentation": 1,
					"presentation_rect": [
						60.0,
						60.0,
						40,
						16.0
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
					"varname": "bipolar",
					"hint": "Uni: the outputs run 0 to 1. Bi: they run -1 to 1, for modulation inlets that expect it",
					"activebgcolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"activetextcolor": [
						0.8,
						0.8,
						0.8,
						1.0
					],
					"activebgoncolor": [
						0.2,
						0.2,
						0.2,
						1.0
					],
					"activetextoncolor": [
						0.8,
						0.8,
						0.8,
						1.0
					]
				}
			},
			{
				"box": {
					"id": "disp",
					"maxclass": "jsui",
					"filename": "f_pendulum_lfo_display.js",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						900,
						20,
						110,
						118
					],
					"presentation": 1,
					"presentation_rect": [
						6,
						80,
						188,
						110
					],
					"hint": "the pendulum, and the four sources over the last few seconds"
				}
			},
			{
				"box": {
					"id": "l_restart",
					"maxclass": "comment",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						860,
						250,
						50,
						16
					],
					"text": "Restart",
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
						289,
						50,
						16.0
					]
				}
			},
			{
				"box": {
					"id": "restart",
					"maxclass": "button",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						860,
						270,
						24,
						24
					],
					"presentation": 1,
					"presentation_rect": [
						16.0,
						305.0,
						24.0,
						24.0
					],
					"hint": "Back to the start angles, with both speeds at 0",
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
					"id": "pt_speed",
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
						150,
						22
					],
					"text": "pattr f_pendulum_lfo_speed"
				}
			},
			{
				"box": {
					"id": "p_speed",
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
					"text": "prepend speed"
				}
			},
			{
				"box": {
					"id": "s_speed",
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
					"id": "pt_energy",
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
						150,
						22
					],
					"text": "pattr f_pendulum_lfo_energy"
				}
			},
			{
				"box": {
					"id": "p_energy",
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
					"text": "prepend energy"
				}
			},
			{
				"box": {
					"id": "s_energy",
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
					"id": "pt_theta1",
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
						150,
						22
					],
					"text": "pattr f_pendulum_lfo_theta1"
				}
			},
			{
				"box": {
					"id": "p_theta1",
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
					"text": "prepend theta1"
				}
			},
			{
				"box": {
					"id": "s_theta1",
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
					"id": "pt_theta2",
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
						150,
						22
					],
					"text": "pattr f_pendulum_lfo_theta2"
				}
			},
			{
				"box": {
					"id": "p_theta2",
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
					"text": "prepend theta2"
				}
			},
			{
				"box": {
					"id": "s_theta2",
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
					"id": "pt_source",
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
						150,
						22
					],
					"text": "pattr f_pendulum_lfo_source"
				}
			},
			{
				"box": {
					"id": "p_source",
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
					"text": "prepend source"
				}
			},
			{
				"box": {
					"id": "s_source",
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
					"id": "pt_map",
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
						150,
						22
					],
					"text": "pattr f_pendulum_lfo_map"
				}
			},
			{
				"box": {
					"id": "p_map",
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
					"text": "prepend map"
				}
			},
			{
				"box": {
					"id": "s_map",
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
						210,
						520,
						150,
						22
					],
					"text": "pattr f_pendulum_lfo_depth"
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
						210,
						550,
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
						400,
						520,
						150,
						22
					],
					"text": "pattr f_pendulum_lfo_offset"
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
						400,
						550,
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
						150,
						22
					],
					"text": "pattr f_pendulum_lfo_bipolar"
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
					"id": "p_bypass",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						420,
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
						420,
						60,
						22
					],
					"text": "autopattr",
					"varname": "f_pendulum_lfo_autopattr"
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
					"comment": "control messages"
				}
			},
			{
				"box": {
					"id": "js",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 5,
					"outlettype": [
						"",
						"",
						"",
						"",
						""
					],
					"patching_rect": [
						20,
						70,
						150,
						22
					],
					"text": "js f_pendulum_lfo.js",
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
					"id": "ld",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						"bang"
					],
					"patching_rect": [
						270,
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
						340,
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
						410,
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
					"id": "cellp",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						20,
						130,
						160,
						22
					],
					"text": "prepend setcell 0 0 val"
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
					"id": "tr",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"bang",
						""
					],
					"patching_rect": [
						200,
						130,
						50,
						22
					],
					"text": "t b l"
				}
			},
			{
				"box": {
					"id": "trg",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"bang",
						"float"
					],
					"patching_rect": [
						260,
						130,
						50,
						22
					],
					"text": "t b f"
				}
			},
			{
				"box": {
					"id": "setg",
					"maxclass": "message",
					"numinlets": 2,
					"numoutlets": 1,
					"outlettype": [
						""
					],
					"patching_rect": [
						260,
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
					"id": "mxg",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_matrix",
						""
					],
					"patching_rect": [
						260,
						195,
						150,
						22
					],
					"text": "jit.matrix 4 float32 1 1"
				}
			},
			{
				"box": {
					"id": "texg",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"jit_gl_texture",
						""
					],
					"patching_rect": [
						260,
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
					"comment": "texture (1x1 float32: angle 1, angle 2, speed 1, speed 2 in R G B A)"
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
					"comment": "gray texture (1x1 float32): the source menu's value in R G B, alpha 1"
				}
			},
			{
				"box": {
					"id": "out2",
					"maxclass": "outlet",
					"numinlets": 1,
					"numoutlets": 0,
					"patching_rect": [
						180,
						270,
						30,
						30
					],
					"comment": "list: angle 1, angle 2, speed 1, speed 2"
				}
			},
			{
				"box": {
					"id": "rt",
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
						300,
						70,
						170,
						22
					],
					"text": "route theta1 theta2 energy"
				}
			}
		],
		"lines": [
			{
				"patchline": {
					"source": [
						"c_speed",
						0
					],
					"destination": [
						"pt_speed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_speed",
						0
					],
					"destination": [
						"p_speed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_speed",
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
						"pt_speed",
						0
					],
					"destination": [
						"s_speed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_speed",
						0
					],
					"destination": [
						"c_speed",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_energy",
						0
					],
					"destination": [
						"pt_energy",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_energy",
						0
					],
					"destination": [
						"p_energy",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_energy",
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
						"pt_energy",
						0
					],
					"destination": [
						"s_energy",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_energy",
						0
					],
					"destination": [
						"c_energy",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_theta1",
						0
					],
					"destination": [
						"pt_theta1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_theta1",
						0
					],
					"destination": [
						"p_theta1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_theta1",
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
						"pt_theta1",
						0
					],
					"destination": [
						"s_theta1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_theta1",
						0
					],
					"destination": [
						"c_theta1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_theta2",
						0
					],
					"destination": [
						"pt_theta2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_theta2",
						0
					],
					"destination": [
						"p_theta2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_theta2",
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
						"pt_theta2",
						0
					],
					"destination": [
						"s_theta2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_theta2",
						0
					],
					"destination": [
						"c_theta2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_source",
						0
					],
					"destination": [
						"pt_source",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_source",
						0
					],
					"destination": [
						"p_source",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_source",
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
						"pt_source",
						0
					],
					"destination": [
						"s_source",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_source",
						0
					],
					"destination": [
						"c_source",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"c_map",
						0
					],
					"destination": [
						"pt_map",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"pt_map",
						0
					],
					"destination": [
						"p_map",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"p_map",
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
						"pt_map",
						0
					],
					"destination": [
						"s_map",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"s_map",
						0
					],
					"destination": [
						"c_map",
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
						1
					],
					"destination": [
						"cellp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"cellp",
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
						"js",
						4
					],
					"destination": [
						"trg",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"trg",
						1
					],
					"destination": [
						"setg",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"setg",
						0
					],
					"destination": [
						"mxg",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"trg",
						0
					],
					"destination": [
						"mxg",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"mxg",
						0
					],
					"destination": [
						"texg",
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
						"texg",
						0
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
						"tr",
						1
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
						"rt",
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
						"disp",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt",
						0
					],
					"destination": [
						"c_theta1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt",
						1
					],
					"destination": [
						"c_theta2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"rt",
						2
					],
					"destination": [
						"c_energy",
						0
					]
				}
			}
		],
		"autosave": 0
	}
}