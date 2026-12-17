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
                    "text": "Bitfield",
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
                        56.0
                    ],
                    "text": "Draws small integer formulas as moving bit patterns, tiles and rings -- pick one or type your own",
                    "fontsize": 14.0,
                    "varname": "autohelp_top_digest[3]",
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
                        145.0,
                        270.0,
                        210.0
                    ],
                    "text": "External Control Messages\n\nformula [0 \u2013 5]\nnum [0 \u2013 32]\ncells [1 \u2013 512]\nspeed [0 \u2013 600]\nmask [0 \u2013 255]\nmodulus [0 \u2013 256]\nthreshold [0 \u2013 255]\nbit [0 \u2013 8]\ncolor [0 / 1]\noffset [0 \u2013 1024]",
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
                    "id": "d-10",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        15.0,
                        375.0,
                        270.0,
                        190.0
                    ],
                    "text": "Using it\n\nFormula menu: a built-in formula and its\nstarting numbers (0 XOR, 1 AND, 2 OR,\n3 Blocks, 4 Two counters, 5 Base digits).\nExamples menu: a ready-made formula, shown\nin the text box so you can edit it.\nText box: type a formula, press return.\nMod, Thresh, Bit: 0 is off.\nInlet: a texture adds time, cell by cell.\nOffset is the steps that white adds.\nA preset stores the typed text.",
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
                        585.0,
                        270.0,
                        180.0
                    ],
                    "text": "References\n\nThe idea: bytebeat -- short integer formulas\nof a counter (Ville-Matias Heikkila, \"viznut\",\nand others). The formulas and examples here are\nour own or plain operators.\nXOR squares over a counter are an old display\nhack, \"munching squares\".\nMore: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_bitfield.md",
                    "fontsize": 12.0,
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
                    "id": "d-11",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        338.0,
                        505.0,
                        420.0,
                        260.0
                    ],
                    "text": "Writing a formula -- the low 8 bits are the brightness\n\nx y   the cell (z: both, interleaved)   f   time steps\nt     y * cells + x, moving a row per step\n+ - * / %   << >>   == != < >   & ^ |   ~   ( )\n\nx ^ y               nested squares\nx * y    x*x + y*y  hyperbolas, circles\n% n                 repeat every n (tiles, bands)\n>> n                coarser\n+ f at the end      brightness cycles\n( x + f ) ^ y       the shape itself moves\n\nx % 40 * x % 40 is ((x % 40) * x) % 40: bracket it.\nA 0-or-1 result needs * 255.\nEach new formula hitches about a quarter second.",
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
                        545.0,
                        50.0,
                        230.0,
                        80.0
                    ],
                    "text": "Patch a texture into the inlet (a ramp, f_lfo, an image) to shift time across the picture, and try ( x + f ) ^ y.",
                    "fontsize": 12.0,
                    "bubble": 1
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
                    "id": "d-12",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        590.0,
                        320.0,
                        240.0,
                        66.0
                    ],
                    "text": "The outlet is an ordinary texture: try it as the source for f_halftone, f_droste or f_vf_warp.",
                    "fontsize": 12.0,
                    "bubble": 1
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
                        787.0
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
                    "name": "f_bitfield.maxpat",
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
                        24.0,
                        190.0,
                        190.0
                    ],
                    "viewvisibility": 1,
                    "varname": "f_bitfield"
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
                        234.0,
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