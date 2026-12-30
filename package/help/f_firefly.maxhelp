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
                        15,
                        15,
                        270,
                        50
                    ],
                    "text": "Firefly",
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
                        15,
                        75,
                        270,
                        40
                    ],
                    "text": "Triggers in shifting groups: clocks that nudge each other, for rhythm in anything that takes a bang",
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
                        15,
                        135,
                        270,
                        185
                    ],
                    "text": "External Control Messages\n\nclocks [8 / 12 / 16]\nrate [0.05 – 4.0]\ncoupling [0.0 – 0.38]\nbalance [0.0 – 1.25]\nspread [0.0 – 1.0]\nscatter\nnudge [0.0 – 0.5]\nbypass [0 / 1]",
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
                        15,
                        330,
                        270,
                        330
                    ],
                    "text": "What it is for\n\nRhythm that is neither a metronome nor random. Patch the bangs into an envelope, a sample and hold, a stamp or a strike.\n\nTry Balance 0: all the clocks fall into step. Back to 1 and the groups break apart.\n\nSend nudge on a beat and the groups lean toward it; scatter throws them off.\n\nClocks 9 to 16 are heard on the last outlet, which sends the number of every clock that fires. The texture holds how full each clock is (red) and its flash (green).",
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
                        15,
                        672,
                        270,
                        150
                    ],
                    "text": "References\n\nMirollo, Strogatz (1990)\n\"Synchronization of Pulse-Coupled\nBiological Oscillators\"\nPull for neighbors, push for the rest: ours.\n\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_firefly.md",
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
                        0,
                        -2,
                        303,
                        840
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
                    "id": "d-c0",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        338,
                        12,
                        400,
                        22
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
                    "id": "d-4",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 11,
                    "patching_rect": [
                        338,
                        90,
                        200,
                        256
                    ],
                    "outlettype": [
                        "jit_gl_texture",
                        "bang",
                        "bang",
                        "bang",
                        "bang",
                        "bang",
                        "bang",
                        "bang",
                        "bang",
                        "int",
                        "int"
                    ],
                    "name": "f_firefly.maxpat",
                    "varname": "f_firefly",
                    "bgmode": 0,
                    "border": 0,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "id": "b0",
                    "maxclass": "button",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        338,
                        350,
                        30,
                        30
                    ],
                    "outlettype": [
                        "bang"
                    ],
                    "parameter_enable": 0
                }
            },
            {
                "box": {
                    "id": "b1",
                    "maxclass": "button",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        374,
                        350,
                        30,
                        30
                    ],
                    "outlettype": [
                        "bang"
                    ],
                    "parameter_enable": 0
                }
            },
            {
                "box": {
                    "id": "b2",
                    "maxclass": "button",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        410,
                        350,
                        30,
                        30
                    ],
                    "outlettype": [
                        "bang"
                    ],
                    "parameter_enable": 0
                }
            },
            {
                "box": {
                    "id": "b3",
                    "maxclass": "button",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        446,
                        350,
                        30,
                        30
                    ],
                    "outlettype": [
                        "bang"
                    ],
                    "parameter_enable": 0
                }
            },
            {
                "box": {
                    "id": "b4",
                    "maxclass": "button",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        482,
                        350,
                        30,
                        30
                    ],
                    "outlettype": [
                        "bang"
                    ],
                    "parameter_enable": 0
                }
            },
            {
                "box": {
                    "id": "b5",
                    "maxclass": "button",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        518,
                        350,
                        30,
                        30
                    ],
                    "outlettype": [
                        "bang"
                    ],
                    "parameter_enable": 0
                }
            },
            {
                "box": {
                    "id": "b6",
                    "maxclass": "button",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        554,
                        232,
                        30,
                        30
                    ],
                    "outlettype": [
                        "bang"
                    ],
                    "parameter_enable": 0
                }
            },
            {
                "box": {
                    "id": "b7",
                    "maxclass": "button",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        590,
                        232,
                        30,
                        30
                    ],
                    "outlettype": [
                        "bang"
                    ],
                    "parameter_enable": 0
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
                        338,
                        384,
                        300,
                        22
                    ],
                    "text": "outlets 1 to 8: a bang for each clock",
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
                    "id": "n-n",
                    "maxclass": "number",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "patching_rect": [
                        338,
                        410,
                        56,
                        22
                    ],
                    "outlettype": [
                        "",
                        ""
                    ],
                    "parameter_enable": 0
                }
            },
            {
                "box": {
                    "id": "n-w",
                    "maxclass": "number",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "patching_rect": [
                        520,
                        410,
                        56,
                        22
                    ],
                    "outlettype": [
                        "",
                        ""
                    ],
                    "parameter_enable": 0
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
                    "id": "c-n",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        398,
                        410,
                        115,
                        22
                    ],
                    "text": "9: how many fired",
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
                    "id": "c-w",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        580,
                        304,
                        110,
                        22
                    ],
                    "text": "10: which clock",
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
                    "id": "c-t",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        338,
                        436,
                        300,
                        22
                    ],
                    "text": "outlet 0: the texture, one texel per clock",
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
                        338,
                        462,
                        236,
                        249
                    ],
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "id": "d-use",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        338.0,
                        722.0,
                        400.0,
                        44.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 13.0,
                    "fontface": 0,
                    "linecount": 2,
                    "text": "Its texture can go straight into f_wave_field:\neach flash pushes the water."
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
                        9
                    ],
                    "destination": [
                        "n-n",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "d-4",
                        10
                    ],
                    "destination": [
                        "n-w",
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
                        "b0",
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
                        "b1",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "d-4",
                        3
                    ],
                    "destination": [
                        "b2",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "d-4",
                        4
                    ],
                    "destination": [
                        "b3",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "d-4",
                        5
                    ],
                    "destination": [
                        "b4",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "d-4",
                        6
                    ],
                    "destination": [
                        "b5",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "d-4",
                        7
                    ],
                    "destination": [
                        "b6",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "d-4",
                        8
                    ],
                    "destination": [
                        "b7",
                        0
                    ]
                }
            }
        ],
        "autosave": 0
    }
}
