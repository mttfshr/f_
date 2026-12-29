{
    "patcher": {
        "fileversion": 1,
        "appversion": {
            "major": 9,
            "minor": 2,
            "revision": 0,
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
                    "fontsize": 36.0,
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
                    "saved_attribute_attributes": {
                        "textcolor": {
                            "expression": "themecolor.live_control_fg"
                        }
                    },
                    "text": "Pendulum LFO",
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
                    "fontsize": 14.0,
                    "id": "h-2",
                    "linecount": 3,
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        15.0,
                        75.0,
                        270.0,
                        57.0
                    ],
                    "saved_attribute_attributes": {
                        "textcolor": {
                            "expression": "themecolor.live_control_fg"
                        }
                    },
                    "text": "A control source from a double pendulum: reproducible, never settles; textures and a list of its values",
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
                    "linecount": 12,
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        15.0,
                        150.0,
                        201.0,
                        179.0
                    ],
                    "saved_attribute_attributes": {
                        "textcolor": {
                            "expression": "themecolor.live_control_fg"
                        }
                    },
                    "text": "External Control Messages\n\nspeed [0 – 200] steps per second\nenergy [0.0 – 1.0]\ntheta1, theta2 [-180 – 180] degrees\nsource [0 – 3]\nmap [0 / 1]\ndepth, offset [0.0 – 1.0]\nbipolar [0 / 1]\nrestart\nenable [0 / 1]\nbypass [0 / 1]"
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
                    "linecount": 36,
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        15.0,
                        360.0,
                        271.0,
                        525.0
                    ],
                    "saved_attribute_attributes": {
                        "textcolor": {
                            "expression": "themecolor.live_control_fg"
                        }
                    },
                    "text": "What it is for\n\nA modulation source you can repeat. Wobble and Drunk on an LFO wander differently every time; a pendulum started from the same angles gives the same motion, and it does not settle into a cycle once Energy is above about 0.4. Outlet 2 sends all four values as one list, angle 1, angle 2, speed 1, speed 2; put an unpack on it and patch each number into any control. Outlet 1 is a gray texture of one value, the one Source picks (Angle 1, Angle 2, Speed 1 or Speed 2), for a modulation inlet.\n\nOutlet 0 carries the same four at once as a color texture: red is angle 1, green angle 2, blue speed 1, alpha speed 2. Send it to a modulation inlet and read different channels in different places. Alpha holds a value, not opacity.\n\nEnergy sets where it starts (0 hangs at rest and stays; 1 is balanced on top). Higher Energy tumbles sooner. Theta 1 and Theta 2 set the two start angles by hand, and Energy follows them. Restart returns to the start.\n\nTwin recipe: add a second Pendulum LFO and give its Theta 1 a value 0.000001 degrees different. They move together for several seconds, then part ways. A difference of the two shows where chaos begins.\n\nThe same start and the same number of steps give the same values, but a stall in the draw rate, or another machine's math library, changes the count or the last digits, so a long run will not match exactly."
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
                    "fontsize": 12.0,
                    "id": "r-1",
                    "linecount": 12,
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        15.0,
                        900.0,
                        270.0,
                        179.0
                    ],
                    "saved_attribute_attributes": {
                        "textcolor": {
                            "expression": "themecolor.live_control_fg"
                        }
                    },
                    "text": "References\n\nEquations: a double pendulum with equal masses and lengths, derived in development and shared with f_pendulum_field. Classical RK4 at a fixed step of 0.02.\nWindow, bypass and message style after f_lfo.\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_pendulum_lfo.md\n\nNo outside code was used."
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
                    "bubble": 1,
                    "fontface": 0,
                    "fontname": "Ableton Sans Light",
                    "id": "d-c1",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        338.0,
                        410.0,
                        380.0,
                        25.0
                    ],
                    "saved_attribute_attributes": {
                        "textcolor": {
                            "expression": "themecolor.live_control_fg"
                        }
                    },
                    "text": "list out (outlet 2): angle 1, angle 2, speed 1, speed 2; unpack it"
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
                        200,
                        316
                    ],
                    "varname": "f_pendulum_lfo",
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
                    "bubble": 1,
                    "fontface": 0,
                    "fontname": "Ableton Sans Light",
                    "id": "d-c2",
                    "linecount": 2,
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        338.0,
                        439.0,
                        380.0,
                        39.0
                    ],
                    "saved_attribute_attributes": {
                        "textcolor": {
                            "expression": "themecolor.live_control_fg"
                        }
                    },
                    "text": "color texture (outlet 0): 1x1 float32, R G B A = angle 1, angle 2, speed 1, speed 2. Outlet 1 is a gray texture of the Source value"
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
                    "bubble": 1,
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
                        25.0
                    ],
                    "saved_attribute_attributes": {
                        "textcolor": {
                            "expression": "themecolor.live_control_fg"
                        }
                    },
                    "text": "metro that sends draw, the module's tick: switch on"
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
                    "fontname": "Ableton Sans Light",
                    "fontsize": 13.0,
                    "id": "d-me",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [
                        "bang"
                    ],
                    "patching_rect": [
                        370.0,
                        42.0,
                        70.0,
                        24.0
                    ],
                    "text": "qmetro 33"
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Light",
                    "fontsize": 13.0,
                    "id": "d-s",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        448.0,
                        42.0,
                        52.0,
                        24.0
                    ],
                    "text": "s draw"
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
                        537.0,
                        236.0,
                        249.0
                    ],
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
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
                        482.0,
                        120.0,
                        23.0
                    ],
                    "text": "unpack 0. 0. 0. 0."
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Light",
                    "fontsize": 13.0,
                    "format": 6,
                    "id": "d-n0",
                    "maxclass": "flonum",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "bang"
                    ],
                    "parameter_enable": 0,
                    "patching_rect": [
                        338.0,
                        509.0,
                        60.0,
                        24.0
                    ]
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Light",
                    "fontsize": 13.0,
                    "format": 6,
                    "id": "d-n1",
                    "maxclass": "flonum",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "bang"
                    ],
                    "parameter_enable": 0,
                    "patching_rect": [
                        404.0,
                        509.0,
                        60.0,
                        24.0
                    ]
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Light",
                    "fontsize": 13.0,
                    "format": 6,
                    "id": "d-n2",
                    "maxclass": "flonum",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "bang"
                    ],
                    "parameter_enable": 0,
                    "patching_rect": [
                        470.0,
                        482.0,
                        60.0,
                        24.0
                    ]
                }
            },
            {
                "box": {
                    "fontname": "Ableton Sans Light",
                    "fontsize": 13.0,
                    "format": 6,
                    "id": "d-n3",
                    "maxclass": "flonum",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [
                        "",
                        "bang"
                    ],
                    "parameter_enable": 0,
                    "patching_rect": [
                        536.0,
                        270.0,
                        60.0,
                        24.0
                    ]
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
            },
            {
                "patchline": {
                    "destination": [
                        "d-u",
                        0
                    ],
                    "source": [
                        "d-4",
                        2
                    ]
                }
            },
            {
                "patchline": {
                    "destination": [
                        "d-s",
                        0
                    ],
                    "source": [
                        "d-me",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "destination": [
                        "d-me",
                        0
                    ],
                    "source": [
                        "d-t",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "destination": [
                        "d-n0",
                        0
                    ],
                    "source": [
                        "d-u",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "destination": [
                        "d-n1",
                        0
                    ],
                    "source": [
                        "d-u",
                        1
                    ]
                }
            },
            {
                "patchline": {
                    "destination": [
                        "d-n2",
                        0
                    ],
                    "source": [
                        "d-u",
                        2
                    ]
                }
            },
            {
                "patchline": {
                    "destination": [
                        "d-n3",
                        0
                    ],
                    "source": [
                        "d-u",
                        3
                    ]
                }
            }
        ],
        "parameters": {
            "d-4::c_bipolar": [
                "bipolar",
                "bipolar",
                0
            ],
            "d-4::c_depth": [
                "depth",
                "depth",
                0
            ],
            "d-4::c_energy": [
                "energy",
                "energy",
                0
            ],
            "d-4::c_map": [
                "map",
                "map",
                0
            ],
            "d-4::c_offset": [
                "offset",
                "offset",
                0
            ],
            "d-4::c_source": [
                "source",
                "source",
                0
            ],
            "d-4::c_speed": [
                "speed",
                "speed",
                0
            ],
            "d-4::c_theta1": [
                "theta1",
                "theta1",
                0
            ],
            "d-4::c_theta2": [
                "theta2",
                "theta2",
                0
            ],
            "parameterbanks": {
                "0": {
                    "index": 0,
                    "name": "",
                    "parameters": [
                        "-",
                        "-",
                        "-",
                        "-",
                        "-",
                        "-",
                        "-",
                        "-"
                    ],
                    "buttons": [
                        "-",
                        "-",
                        "-",
                        "-",
                        "-",
                        "-",
                        "-",
                        "-"
                    ]
                }
            },
            "inherited_shortname": 1
        },
        "autosave": 0
    }
}