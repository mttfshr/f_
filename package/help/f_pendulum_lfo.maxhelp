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
					"text": "Pendulum LFO",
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
					"text": "A control source from a double pendulum: reproducible, never settles; textures and a list of its values",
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
						190.0
					],
					"text": "External Control Messages\n\nspeed [0 – 200] steps per second\nenergy [0.0 – 1.0]\ntheta1, theta2 [-180 – 180] degrees\nsource [0 – 3]\nmap [0 / 1]\ndepth, offset [0.0 – 1.0]\nbipolar [0 / 1]\nrestart\nenable [0 / 1]\nbypass [0 / 1]",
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
						360.0,
						270.0,
						520.0
					],
					"text": "What it is for\n\nA modulation source you can repeat. Wobble and Drunk on an LFO wander differently every time; a pendulum started from the same angles gives the same motion, and it does not settle into a cycle once Energy is above about 0.4. Outlet 2 sends all four values as one list, angle 1, angle 2, speed 1, speed 2; put an unpack on it and patch each number into any control. Outlet 1 is a gray texture of one value, the one Source picks (Angle 1, Angle 2, Speed 1 or Speed 2), for a modulation inlet.\n\nOutlet 0 carries the same four at once as a color texture: red is angle 1, green angle 2, blue speed 1, alpha speed 2. Send it to a modulation inlet and read different channels in different places. Alpha holds a value, not opacity.\n\nEnergy sets where it starts (0 hangs at rest and stays; 1 is balanced on top). Higher Energy tumbles sooner. Theta 1 and Theta 2 set the two start angles by hand, and Energy follows them. Restart returns to the start.\n\nTwin recipe: add a second Pendulum LFO and give its Theta 1 a value 0.000001 degrees different. They move together for several seconds, then part ways. A difference of the two shows where chaos begins.\n\nThe same start and the same number of steps give the same values, but a stall in the draw rate, or another machine's math library, changes the count or the last digits, so a long run will not match exactly.",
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
						900.0,
						270.0,
						130.0
					],
					"text": "References\n\nEquations: a double pendulum with equal masses and lengths, derived in development and shared with f_pendulum_field. Classical RK4 at a fixed step of 0.02.\nWindow, bypass and message style after f_lfo.\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_pendulum_lfo.md\n\nNo outside code was used.",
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
						1050.0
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
						338.0,
						298.0,
						380.0,
						22.0
					],
					"text": "list out (outlet 2): angle 1, angle 2, speed 1, speed 2; unpack it",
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
					"name": "f_pendulum_lfo.maxpat",
					"numinlets": 1,
					"numoutlets": 3,
					"offset": [
						0.0,
						0.0
					],
					"outlettype": [
						"jit_gl_texture",
						"jit_gl_texture",
						""
					],
					"patching_rect": [
						338.0,
						90.0,
						330.0,
						146.0
					],
					"viewvisibility": 1,
					"varname": "f_pendulum_lfo"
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
						322.0,
						380.0,
						40.0
					],
					"text": "color texture (outlet 0): 1x1 float32, R G B A = angle 1, angle 2, speed 1, speed 2. Outlet 1 is a gray texture of the Source value",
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
					"text": "metro that sends draw, the module's tick: switch on",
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
						370.0,
						236.0,
						249.0
					],
					"viewvisibility": 1
				}
			},
			{
				"box": {
					"id": "d-u",
					"maxclass": "newobj",
					"numinlets": 1,
					"numoutlets": 4,
					"outlettype": [
						"float",
						"float",
						"float",
						"float"
					],
					"patching_rect": [
						338.0,
						244.0,
						120.0,
						22.0
					],
					"text": "unpack 0. 0. 0. 0.",
					"fontname": "Ableton Sans Light",
					"fontsize": 12.0
				}
			},
			{
				"box": {
					"id": "d-n0",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"patching_rect": [
						338.0,
						270.0,
						60.0,
						22.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "d-n1",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"patching_rect": [
						404.0,
						270.0,
						60.0,
						22.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "d-n2",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"patching_rect": [
						470.0,
						270.0,
						60.0,
						22.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			},
			{
				"box": {
					"id": "d-n3",
					"maxclass": "flonum",
					"numinlets": 1,
					"numoutlets": 2,
					"outlettype": [
						"",
						"bang"
					],
					"patching_rect": [
						536.0,
						270.0,
						60.0,
						22.0
					],
					"fontname": "Ableton Sans Light",
					"fontsize": 13.0
				}
			}
		],
		"lines": [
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
			},
			{
				"patchline": {
					"source": [
						"d-4",
						2
					],
					"destination": [
						"d-u",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-u",
						0
					],
					"destination": [
						"d-n0",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-u",
						1
					],
					"destination": [
						"d-n1",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-u",
						2
					],
					"destination": [
						"d-n2",
						0
					]
				}
			},
			{
				"patchline": {
					"source": [
						"d-u",
						3
					],
					"destination": [
						"d-n3",
						0
					]
				}
			}
		],
		"autosave": 0
	}
}