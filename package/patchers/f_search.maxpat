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
            467.0,
            158.0,
            700.0,
            500.0
        ],
        "openinpresentation": 1,
        "boxes": [
            {
                "box": {
                    "background": 1,
                    "bgcolor": [
                        0.0,
                        0.0,
                        0.0,
                        1.0
                    ],
                    "border": 2,
                    "bordercolor": [
                        0.0,
                        0.03529411765,
                        0.2274509804,
                        1.0
                    ],
                    "id": "obj-1",
                    "maxclass": "panel",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        0.0,
                        0.0,
                        160.0,
                        340.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        0.0,
                        0.0,
                        200.0,
                        254.0
                    ],
                    "rounded": 6
                }
            },
            {
                "box": {
                    "fontface": 2,
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.5,
                    "id": "obj-2",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        3.0,
                        4.0,
                        40.0,
                        21.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        3.0,
                        4.0,
                        22.0,
                        21.0
                    ],
                    "text": "f_",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ]
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.04,
                        0.05,
                        0.12,
                        1.0
                    ],
                    "border": 1.0,
                    "bordercolor": [
                        0.35,
                        0.75,
                        0.95,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 11.0,
                    "id": "obj-3",
                    "keymode": 1,
                    "lines": 1,
                    "maxclass": "textedit",
                    "numinlets": 1,
                    "numoutlets": 4,
                    "outlettype": [
                        "",
                        "int",
                        "",
                        ""
                    ],
                    "outputmode": 0,
                    "patching_rect": [
                        300.0,
                        20.0,
                        150.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        26.0,
                        4.0,
                        168.0,
                        20.0
                    ],
                    "rounded": 4.0,
                    "tabmode": 0,
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "f_search_text"
                }
            },
            {
                "box": {
                    "id": "obj-4",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        "bang"
                    ],
                    "patching_rect": [
                        300.0,
                        60.0,
                        30.0,
                        22.0
                    ],
                    "text": "t b"
                }
            },
            {
                "box": {
                    "id": "obj-5",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        340.0,
                        100.0,
                        90.0,
                        22.0
                    ],
                    "text": "prepend search"
                }
            },
            {
                "box": {
                    "id": "obj-6",
                    "maxclass": "newobj",
                    "numinlets": 3,
                    "numoutlets": 3,
                    "outlettype": [
                        "bang",
                        "bang",
                        ""
                    ],
                    "patching_rect": [
                        440.0,
                        60.0,
                        60.0,
                        22.0
                    ],
                    "text": "sel 13 3"
                }
            },
            {
                "box": {
                    "id": "obj-7",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        520.0,
                        100.0,
                        100.0,
                        22.0
                    ],
                    "text": "prepend pickname"
                }
            },
            {
                "box": {
                    "id": "obj-8",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [
                        ""
                    ],
                    "patching_rect": [
                        300.0,
                        200.0,
                        100.0,
                        22.0
                    ],
                    "saved_object_attributes": {
                        "filename": "f_addmod.js",
                        "parameter_enable": 0
                    },
                    "text": "js f_addmod.js"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.08,
                        0.28,
                        0.48,
                        1.0
                    ],
                    "bgoncolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "bgovercolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.35,
                        0.75,
                        0.95,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
                    "hidden": 1,
                    "id": "obj-9",
                    "maxclass": "textbutton",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        "int"
                    ],
                    "patching_rect": [
                        10.0,
                        300.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        4.0,
                        30.0,
                        192.0,
                        20.0
                    ],
                    "rounded": 4,
                    "text": "",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "textovercolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "row0"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.04,
                        0.12,
                        0.22,
                        1.0
                    ],
                    "bgoncolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "bgovercolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.2,
                        0.3,
                        0.45,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
                    "hidden": 1,
                    "id": "obj-10",
                    "maxclass": "textbutton",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        "int"
                    ],
                    "patching_rect": [
                        140.0,
                        300.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        4.0,
                        52.0,
                        192.0,
                        20.0
                    ],
                    "rounded": 4,
                    "text": "",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "textovercolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "row1"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.04,
                        0.12,
                        0.22,
                        1.0
                    ],
                    "bgoncolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "bgovercolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.2,
                        0.3,
                        0.45,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
                    "hidden": 1,
                    "id": "obj-11",
                    "maxclass": "textbutton",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        "int"
                    ],
                    "patching_rect": [
                        10.0,
                        330.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        4.0,
                        74.0,
                        192.0,
                        20.0
                    ],
                    "rounded": 4,
                    "text": "",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "textovercolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "row2"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.04,
                        0.12,
                        0.22,
                        1.0
                    ],
                    "bgoncolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "bgovercolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.2,
                        0.3,
                        0.45,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
                    "hidden": 1,
                    "id": "obj-12",
                    "maxclass": "textbutton",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        "int"
                    ],
                    "patching_rect": [
                        140.0,
                        330.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        4.0,
                        96.0,
                        192.0,
                        20.0
                    ],
                    "rounded": 4,
                    "text": "",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "textovercolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "row3"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.04,
                        0.12,
                        0.22,
                        1.0
                    ],
                    "bgoncolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "bgovercolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.2,
                        0.3,
                        0.45,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
                    "hidden": 1,
                    "id": "obj-13",
                    "maxclass": "textbutton",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        "int"
                    ],
                    "patching_rect": [
                        10.0,
                        360.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        4.0,
                        118.0,
                        192.0,
                        20.0
                    ],
                    "rounded": 4,
                    "text": "",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "textovercolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "row4"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.04,
                        0.12,
                        0.22,
                        1.0
                    ],
                    "bgoncolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "bgovercolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.2,
                        0.3,
                        0.45,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
                    "hidden": 1,
                    "id": "obj-14",
                    "maxclass": "textbutton",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        "int"
                    ],
                    "patching_rect": [
                        140.0,
                        360.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        4.0,
                        140.0,
                        192.0,
                        20.0
                    ],
                    "rounded": 4,
                    "text": "",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "textovercolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "row5"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.04,
                        0.12,
                        0.22,
                        1.0
                    ],
                    "bgoncolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "bgovercolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.2,
                        0.3,
                        0.45,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
                    "hidden": 1,
                    "id": "obj-15",
                    "maxclass": "textbutton",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        "int"
                    ],
                    "patching_rect": [
                        10.0,
                        390.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        4.0,
                        162.0,
                        192.0,
                        20.0
                    ],
                    "rounded": 4,
                    "text": "",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "textovercolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "row6"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.04,
                        0.12,
                        0.22,
                        1.0
                    ],
                    "bgoncolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "bgovercolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.2,
                        0.3,
                        0.45,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
                    "hidden": 1,
                    "id": "obj-16",
                    "maxclass": "textbutton",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        "int"
                    ],
                    "patching_rect": [
                        140.0,
                        390.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        4.0,
                        184.0,
                        192.0,
                        20.0
                    ],
                    "rounded": 4,
                    "text": "",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "textovercolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "row7"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.04,
                        0.12,
                        0.22,
                        1.0
                    ],
                    "bgoncolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "bgovercolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.2,
                        0.3,
                        0.45,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
                    "hidden": 1,
                    "id": "obj-17",
                    "maxclass": "textbutton",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        "int"
                    ],
                    "patching_rect": [
                        10.0,
                        420.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        4.0,
                        206.0,
                        192.0,
                        20.0
                    ],
                    "rounded": 4,
                    "text": "",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "textovercolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "row8"
                }
            },
            {
                "box": {
                    "bgcolor": [
                        0.04,
                        0.12,
                        0.22,
                        1.0
                    ],
                    "bgoncolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "bgovercolor": [
                        0.12,
                        0.38,
                        0.62,
                        1.0
                    ],
                    "border": 1,
                    "bordercolor": [
                        0.2,
                        0.3,
                        0.45,
                        1.0
                    ],
                    "fontname": "Ableton Sans Light",
                    "fontsize": 12.0,
                    "hidden": 1,
                    "id": "obj-18",
                    "maxclass": "textbutton",
                    "mode": 0,
                    "numinlets": 1,
                    "numoutlets": 3,
                    "outlettype": [
                        "",
                        "",
                        "int"
                    ],
                    "patching_rect": [
                        140.0,
                        420.0,
                        120.0,
                        20.0
                    ],
                    "presentation": 1,
                    "presentation_rect": [
                        4.0,
                        228.0,
                        192.0,
                        20.0
                    ],
                    "rounded": 4,
                    "text": "",
                    "textcolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "textjustification": 0,
                    "textovercolor": [
                        1.0,
                        1.0,
                        1.0,
                        1.0
                    ],
                    "varname": "row9"
                }
            }
        ],
        "lines": [
            {
                "patchline": {
                    "source": [
                        "obj-3",
                        3
                    ],
                    "destination": [
                        "obj-4",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-4",
                        0
                    ],
                    "destination": [
                        "obj-3",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-3",
                        0
                    ],
                    "destination": [
                        "obj-5",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-5",
                        0
                    ],
                    "destination": [
                        "obj-8",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-3",
                        1
                    ],
                    "destination": [
                        "obj-6",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-6",
                        0
                    ],
                    "destination": [
                        "obj-8",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-6",
                        1
                    ],
                    "destination": [
                        "obj-8",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-7",
                        0
                    ],
                    "destination": [
                        "obj-8",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-8",
                        0
                    ],
                    "destination": [
                        "obj-3",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-9",
                        1
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-10",
                        1
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-11",
                        1
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-12",
                        1
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-13",
                        1
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-14",
                        1
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-15",
                        1
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-16",
                        1
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-17",
                        1
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "obj-18",
                        1
                    ],
                    "destination": [
                        "obj-7",
                        0
                    ]
                }
            }
        ],
        "autosave": 0
    }
}