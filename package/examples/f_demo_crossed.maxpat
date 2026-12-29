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
            20.0,
            45.0,
            1160.0,
            720.0
        ],
        "gridsize": [
            15.0,
            15.0
        ],
        "boxes": [
            {
                "box": {
                    "id": "c1",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        20.0,
                        8.0,
                        700.0,
                        30.0
                    ],
                    "text": "Mismatched inlet types",
                    "fontface": 1,
                    "fontsize": 20.0
                }
            },
            {
                "box": {
                    "id": "c2",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        20.0,
                        40.0,
                        900.0,
                        20.0
                    ],
                    "text": "All types share one kind of patch cord, so any output connects to any inlet. No error: the inlet reads the channels its own way."
                }
            },
            {
                "box": {
                    "id": "render",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        185.0,
                        335.0,
                        97.0,
                        147.0
                    ],
                    "name": "vs_render.maxpat",
                    "varname": "render",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "lb",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        2100.0,
                        96.0,
                        60.0,
                        22.0
                    ],
                    "text": "loadbang",
                    "outlettype": [
                        "bang"
                    ]
                }
            },
            {
                "box": {
                    "id": "del",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "patching_rect": [
                        2100.0,
                        124.0,
                        65.0,
                        22.0
                    ],
                    "text": "delay 500",
                    "outlettype": [
                        "bang"
                    ]
                }
            },
            {
                "box": {
                    "id": "c3",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        2100.0,
                        160.0,
                        200.0,
                        20.0
                    ],
                    "text": "Opening settings",
                    "fontface": 1
                }
            },
            {
                "box": {
                    "id": "m4",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "patching_rect": [
                        2100.0,
                        184.0,
                        320.0,
                        22.0
                    ],
                    "text": "enable 1",
                    "outlettype": [
                        ""
                    ]
                }
            },
            {
                "box": {
                    "id": "pix9",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "patching_rect": [
                        2700.0,
                        420.0,
                        220.0,
                        22.0
                    ],
                    "text": "jit.gl.pix vsynth @name demo_intro_bands @adapt 0 @dim 640 640 @type char",
                    "outlettype": [
                        "jit_gl_texture",
                        ""
                    ],
                    "patcher": {
                        "fileversion": 1,
                        "appversion": {
                            "major": 9,
                            "minor": 1,
                            "revision": 4,
                            "architecture": "x64",
                            "modernui": 1
                        },
                        "classnamespace": "jit.gen",
                        "rect": [
                            100.0,
                            100.0,
                            600.0,
                            450.0
                        ],
                        "boxes": [
                            {
                                "box": {
                                    "id": "g0",
                                    "maxclass": "newobj",
                                    "text": "in 1",
                                    "numinlets": 0,
                                    "numoutlets": 1,
                                    "outlettype": [
                                        ""
                                    ],
                                    "patching_rect": [
                                        540.0,
                                        20.0,
                                        40.0,
                                        22.0
                                    ]
                                }
                            },
                            {
                                "box": {
                                    "id": "g1",
                                    "maxclass": "codebox",
                                    "code": "v = step(0.3333, norm.x) * 0.5 + step(0.6667, norm.x) * 0.5;\nout1 = vec(v, v, v, 1);",
                                    "numinlets": 0,
                                    "numoutlets": 1,
                                    "outlettype": [
                                        ""
                                    ],
                                    "patching_rect": [
                                        20.0,
                                        20.0,
                                        500.0,
                                        300.0
                                    ]
                                }
                            },
                            {
                                "box": {
                                    "id": "g2",
                                    "maxclass": "newobj",
                                    "text": "out 1",
                                    "numinlets": 1,
                                    "numoutlets": 0,
                                    "patching_rect": [
                                        20.0,
                                        340.0,
                                        40.0,
                                        22.0
                                    ]
                                }
                            }
                        ],
                        "lines": [
                            {
                                "patchline": {
                                    "source": [
                                        "g1",
                                        0
                                    ],
                                    "destination": [
                                        "g2",
                                        0
                                    ]
                                }
                            }
                        ]
                    }
                }
            },
            {
                "box": {
                    "id": "o10",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        2700.0,
                        392.0,
                        50.0,
                        22.0
                    ],
                    "text": "r draw",
                    "outlettype": [
                        ""
                    ]
                }
            },
            {
                "box": {
                    "id": "pix11",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "patching_rect": [
                        2700.0,
                        560.0,
                        220.0,
                        22.0
                    ],
                    "text": "jit.gl.pix vsynth @name demo_intro_disc @adapt 0 @dim 640 640 @type char",
                    "outlettype": [
                        "jit_gl_texture",
                        ""
                    ],
                    "patcher": {
                        "fileversion": 1,
                        "appversion": {
                            "major": 9,
                            "minor": 1,
                            "revision": 4,
                            "architecture": "x64",
                            "modernui": 1
                        },
                        "classnamespace": "jit.gen",
                        "rect": [
                            100.0,
                            100.0,
                            600.0,
                            450.0
                        ],
                        "boxes": [
                            {
                                "box": {
                                    "id": "g0",
                                    "maxclass": "newobj",
                                    "text": "in 1",
                                    "numinlets": 0,
                                    "numoutlets": 1,
                                    "outlettype": [
                                        ""
                                    ],
                                    "patching_rect": [
                                        540.0,
                                        20.0,
                                        40.0,
                                        22.0
                                    ]
                                }
                            },
                            {
                                "box": {
                                    "id": "g1",
                                    "maxclass": "codebox",
                                    "code": "p = norm - vec(0.5, 0.5);\nv = 1 - smoothstep(0.24, 0.32, length(p));\nout1 = vec(v, v, v, 1);",
                                    "numinlets": 0,
                                    "numoutlets": 1,
                                    "outlettype": [
                                        ""
                                    ],
                                    "patching_rect": [
                                        20.0,
                                        20.0,
                                        500.0,
                                        300.0
                                    ]
                                }
                            },
                            {
                                "box": {
                                    "id": "g2",
                                    "maxclass": "newobj",
                                    "text": "out 1",
                                    "numinlets": 1,
                                    "numoutlets": 0,
                                    "patching_rect": [
                                        20.0,
                                        340.0,
                                        40.0,
                                        22.0
                                    ]
                                }
                            }
                        ],
                        "lines": [
                            {
                                "patchline": {
                                    "source": [
                                        "g1",
                                        0
                                    ],
                                    "destination": [
                                        "g2",
                                        0
                                    ]
                                }
                            }
                        ]
                    }
                }
            },
            {
                "box": {
                    "id": "o12",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        2700.0,
                        532.0,
                        50.0,
                        22.0
                    ],
                    "text": "r draw",
                    "outlettype": [
                        ""
                    ]
                }
            },
            {
                "box": {
                    "id": "pix13",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "patching_rect": [
                        2700.0,
                        700.0,
                        220.0,
                        22.0
                    ],
                    "text": "jit.gl.pix vsynth @name demo_intro_grid2 @adapt 0 @dim 640 640 @type char",
                    "outlettype": [
                        "jit_gl_texture",
                        ""
                    ],
                    "patcher": {
                        "fileversion": 1,
                        "appversion": {
                            "major": 9,
                            "minor": 1,
                            "revision": 4,
                            "architecture": "x64",
                            "modernui": 1
                        },
                        "classnamespace": "jit.gen",
                        "rect": [
                            100.0,
                            100.0,
                            600.0,
                            450.0
                        ],
                        "boxes": [
                            {
                                "box": {
                                    "id": "g0",
                                    "maxclass": "newobj",
                                    "text": "in 1",
                                    "numinlets": 0,
                                    "numoutlets": 1,
                                    "outlettype": [
                                        ""
                                    ],
                                    "patching_rect": [
                                        540.0,
                                        20.0,
                                        40.0,
                                        22.0
                                    ]
                                }
                            },
                            {
                                "box": {
                                    "id": "g1",
                                    "maxclass": "codebox",
                                    "code": "g = abs(fract(norm * 10) - vec(0.5, 0.5));\nline = step(0.44, max(g.x, g.y));\nbase = mix(vec(0.10, 0.20, 0.42, 1.), vec(0.92, 0.55, 0.22, 1.), norm.x);\ncol = mix(base, vec(1., 1., 1., 1.), line);\nout1 = vec(col.x, col.y, col.z, 1.);",
                                    "numinlets": 0,
                                    "numoutlets": 1,
                                    "outlettype": [
                                        ""
                                    ],
                                    "patching_rect": [
                                        20.0,
                                        20.0,
                                        500.0,
                                        300.0
                                    ]
                                }
                            },
                            {
                                "box": {
                                    "id": "g2",
                                    "maxclass": "newobj",
                                    "text": "out 1",
                                    "numinlets": 1,
                                    "numoutlets": 0,
                                    "patching_rect": [
                                        20.0,
                                        340.0,
                                        40.0,
                                        22.0
                                    ]
                                }
                            }
                        ],
                        "lines": [
                            {
                                "patchline": {
                                    "source": [
                                        "g1",
                                        0
                                    ],
                                    "destination": [
                                        "g2",
                                        0
                                    ]
                                }
                            }
                        ]
                    }
                }
            },
            {
                "box": {
                    "id": "o14",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        2700.0,
                        672.0,
                        50.0,
                        22.0
                    ],
                    "text": "r draw",
                    "outlettype": [
                        ""
                    ]
                }
            },
            {
                "box": {
                    "id": "preview15",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        150.0,
                        192.0,
                        115.0,
                        100.0
                    ],
                    "name": "vs_preview.maxpat",
                    "varname": "preview15",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "c16",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        150.0,
                        170.0,
                        115.0,
                        20.0
                    ],
                    "text": "Gray picture"
                }
            },
            {
                "box": {
                    "id": "preview17",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        20.0,
                        192.0,
                        115.0,
                        100.0
                    ],
                    "name": "vs_preview.maxpat",
                    "varname": "preview17",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "c18",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        20.0,
                        170.0,
                        115.0,
                        20.0
                    ],
                    "text": "Grid to push"
                }
            },
            {
                "box": {
                    "id": "warp19",
                    "maxclass": "bpatcher",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "patching_rect": [
                        60.0,
                        380.0,
                        116.0,
                        70.0
                    ],
                    "name": "f_vf_warp.maxpat",
                    "varname": "warp19",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture",
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "m20",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "patching_rect": [
                        2100.0,
                        212.0,
                        320.0,
                        22.0
                    ],
                    "text": "gain 0.2",
                    "outlettype": [
                        ""
                    ]
                }
            },
            {
                "box": {
                    "id": "vortex",
                    "maxclass": "bpatcher",
                    "numinlets": 5,
                    "numoutlets": 1,
                    "patching_rect": [
                        300.0,
                        186.0,
                        210.0,
                        182.0
                    ],
                    "name": "f_vf_vortex.maxpat",
                    "varname": "vortex",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "m21",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "patching_rect": [
                        2100.0,
                        240.0,
                        320.0,
                        22.0
                    ],
                    "text": "cx 0.5, cy 0.5, convergence 0., curl 1., falloff 1.2",
                    "outlettype": [
                        ""
                    ]
                }
            },
            {
                "box": {
                    "id": "halftone22",
                    "maxclass": "bpatcher",
                    "numinlets": 4,
                    "numoutlets": 4,
                    "patching_rect": [
                        300.0,
                        385.0,
                        290.0,
                        197.0
                    ],
                    "name": "f_halftone.maxpat",
                    "varname": "halftone22",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture",
                        "jit_gl_texture",
                        "jit_gl_texture",
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "vortex2",
                    "maxclass": "bpatcher",
                    "numinlets": 5,
                    "numoutlets": 1,
                    "patching_rect": [
                        610.0,
                        186.0,
                        210.0,
                        182.0
                    ],
                    "name": "f_vf_vortex.maxpat",
                    "varname": "vortex2",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "m23",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "patching_rect": [
                        2100.0,
                        268.0,
                        320.0,
                        22.0
                    ],
                    "text": "cx 0.5, cy 0.5, convergence 0., curl 1., falloff 1.2",
                    "outlettype": [
                        ""
                    ]
                }
            },
            {
                "box": {
                    "id": "glyph24",
                    "maxclass": "bpatcher",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "patching_rect": [
                        610.0,
                        385.0,
                        189.0,
                        145.0
                    ],
                    "name": "f_tf_glyph.maxpat",
                    "varname": "glyph24",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "m25",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "patching_rect": [
                        2100.0,
                        296.0,
                        320.0,
                        22.0
                    ],
                    "text": "grid 11., glyph_scale 0.75, thickness 0.2",
                    "outlettype": [
                        ""
                    ]
                }
            },
            {
                "box": {
                    "id": "preview26",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        1030.0,
                        186.0,
                        110.0,
                        96.0
                    ],
                    "name": "vs_preview.maxpat",
                    "varname": "preview26",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "tensormap27",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "patching_rect": [
                        1024.0,
                        300.0,
                        116.0,
                        99.0
                    ],
                    "name": "f_tf_tensormap.maxpat",
                    "varname": "tensormap27",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture",
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "m28",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "patching_rect": [
                        2100.0,
                        324.0,
                        320.0,
                        22.0
                    ],
                    "text": "strength 300., radius 3.",
                    "outlettype": [
                        ""
                    ]
                }
            },
            {
                "box": {
                    "id": "preview29",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        890.0,
                        300.0,
                        110.0,
                        80.0
                    ],
                    "name": "vs_preview.maxpat",
                    "varname": "preview29",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "c30",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        890.0,
                        280.0,
                        110.0,
                        20.0
                    ],
                    "text": "Grid to push"
                }
            },
            {
                "box": {
                    "id": "warp31",
                    "maxclass": "bpatcher",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "patching_rect": [
                        960.0,
                        440.0,
                        116.0,
                        70.0
                    ],
                    "name": "f_vf_warp.maxpat",
                    "varname": "warp31",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture",
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "m32",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "patching_rect": [
                        2100.0,
                        352.0,
                        320.0,
                        22.0
                    ],
                    "text": "gain 0.2",
                    "outlettype": [
                        ""
                    ]
                }
            },
            {
                "box": {
                    "id": "c33",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        20.0,
                        70.0,
                        250.0,
                        20.0
                    ],
                    "text": "Texture into a vecfield inlet",
                    "fontface": 1
                }
            },
            {
                "box": {
                    "id": "c34",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        20.0,
                        92.0,
                        250.0,
                        20.0
                    ],
                    "text": "Read as vectors: red is x,"
                }
            },
            {
                "box": {
                    "id": "c35",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        20.0,
                        110.0,
                        250.0,
                        20.0
                    ],
                    "text": "green is y. A gray picture"
                }
            },
            {
                "box": {
                    "id": "c36",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        20.0,
                        128.0,
                        250.0,
                        20.0
                    ],
                    "text": "pushes only diagonally."
                }
            },
            {
                "box": {
                    "id": "c37",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        20.0,
                        146.0,
                        250.0,
                        20.0
                    ],
                    "text": "Black pushes up and left."
                }
            },
            {
                "box": {
                    "id": "preview38",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        20.0,
                        596.0,
                        250.0,
                        112.0
                    ],
                    "name": "vs_preview.maxpat",
                    "varname": "preview38",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "c39",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        300.0,
                        70.0,
                        250.0,
                        20.0
                    ],
                    "text": "Vecfield into a picture inlet",
                    "fontface": 1
                }
            },
            {
                "box": {
                    "id": "c40",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        300.0,
                        92.0,
                        250.0,
                        20.0
                    ],
                    "text": "Read as a color picture."
                }
            },
            {
                "box": {
                    "id": "c41",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        300.0,
                        110.0,
                        250.0,
                        20.0
                    ],
                    "text": "The colors encode directions,"
                }
            },
            {
                "box": {
                    "id": "c42",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        300.0,
                        128.0,
                        250.0,
                        20.0
                    ],
                    "text": "not an image."
                }
            },
            {
                "box": {
                    "id": "preview43",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        300.0,
                        596.0,
                        250.0,
                        112.0
                    ],
                    "name": "vs_preview.maxpat",
                    "varname": "preview43",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "c44",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        610.0,
                        70.0,
                        250.0,
                        20.0
                    ],
                    "text": "Vecfield into a tensor inlet",
                    "fontface": 1
                }
            },
            {
                "box": {
                    "id": "c45",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        610.0,
                        92.0,
                        250.0,
                        20.0
                    ],
                    "text": "Draws plausible lines that"
                }
            },
            {
                "box": {
                    "id": "c46",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        610.0,
                        110.0,
                        250.0,
                        20.0
                    ],
                    "text": "are not the field's directions."
                }
            },
            {
                "box": {
                    "id": "preview47",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        610.0,
                        596.0,
                        250.0,
                        112.0
                    ],
                    "name": "vs_preview.maxpat",
                    "varname": "preview47",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "c48",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        890.0,
                        70.0,
                        250.0,
                        20.0
                    ],
                    "text": "Tensor into a vecfield inlet",
                    "fontface": 1
                }
            },
            {
                "box": {
                    "id": "c49",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        890.0,
                        92.0,
                        250.0,
                        20.0
                    ],
                    "text": "Pushes the wrong way. In flat"
                }
            },
            {
                "box": {
                    "id": "c50",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        890.0,
                        110.0,
                        250.0,
                        20.0
                    ],
                    "text": "areas outlet 0's red is 0,"
                }
            },
            {
                "box": {
                    "id": "c51",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        890.0,
                        128.0,
                        250.0,
                        20.0
                    ],
                    "text": "which reads as full left."
                }
            },
            {
                "box": {
                    "id": "preview52",
                    "maxclass": "bpatcher",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "patching_rect": [
                        890.0,
                        596.0,
                        250.0,
                        112.0
                    ],
                    "name": "vs_preview.maxpat",
                    "varname": "preview52",
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "offset": [
                        0.0,
                        0.0
                    ],
                    "viewvisibility": 1,
                    "outlettype": [
                        "jit_gl_texture"
                    ]
                }
            },
            {
                "box": {
                    "id": "c53",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        990.0,
                        532.0,
                        165.0,
                        20.0
                    ],
                    "text": "To convert on purpose, use"
                }
            },
            {
                "box": {
                    "id": "c54",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        990.0,
                        550.0,
                        165.0,
                        20.0
                    ],
                    "text": "f_tf_axisflow on outlet 1."
                }
            },
            {
                "box": {
                    "id": "c55",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [
                        970.0,
                        186.0,
                        58.0,
                        20.0
                    ],
                    "text": "Picture"
                }
            }
        ],
        "lines": [
            {
                "patchline": {
                    "source": [
                        "lb",
                        0
                    ],
                    "destination": [
                        "del",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "del",
                        0
                    ],
                    "destination": [
                        "m4",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "m4",
                        0
                    ],
                    "destination": [
                        "render",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "o10",
                        0
                    ],
                    "destination": [
                        "pix9",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "o12",
                        0
                    ],
                    "destination": [
                        "pix11",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "o14",
                        0
                    ],
                    "destination": [
                        "pix13",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "pix9",
                        0
                    ],
                    "destination": [
                        "preview15",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "pix13",
                        0
                    ],
                    "destination": [
                        "preview17",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "preview17",
                        0
                    ],
                    "destination": [
                        "warp19",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "preview15",
                        0
                    ],
                    "destination": [
                        "warp19",
                        1
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "del",
                        0
                    ],
                    "destination": [
                        "m20",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "m20",
                        0
                    ],
                    "destination": [
                        "warp19",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "del",
                        0
                    ],
                    "destination": [
                        "m21",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "m21",
                        0
                    ],
                    "destination": [
                        "vortex",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "vortex",
                        0
                    ],
                    "destination": [
                        "halftone22",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "del",
                        0
                    ],
                    "destination": [
                        "m23",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "m23",
                        0
                    ],
                    "destination": [
                        "vortex2",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "vortex2",
                        0
                    ],
                    "destination": [
                        "glyph24",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "del",
                        0
                    ],
                    "destination": [
                        "m25",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "m25",
                        0
                    ],
                    "destination": [
                        "glyph24",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "pix11",
                        0
                    ],
                    "destination": [
                        "preview26",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "preview26",
                        0
                    ],
                    "destination": [
                        "tensormap27",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "del",
                        0
                    ],
                    "destination": [
                        "m28",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "m28",
                        0
                    ],
                    "destination": [
                        "tensormap27",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "pix13",
                        0
                    ],
                    "destination": [
                        "preview29",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "preview29",
                        0
                    ],
                    "destination": [
                        "warp31",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "tensormap27",
                        0
                    ],
                    "destination": [
                        "warp31",
                        1
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "del",
                        0
                    ],
                    "destination": [
                        "m32",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "m32",
                        0
                    ],
                    "destination": [
                        "warp31",
                        0
                    ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [
                        "warp19",
                        0
                    ],
                    "destination": [
                        "preview38",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "halftone22",
                        0
                    ],
                    "destination": [
                        "preview43",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "glyph24",
                        0
                    ],
                    "destination": [
                        "preview47",
                        0
                    ]
                }
            },
            {
                "patchline": {
                    "source": [
                        "warp31",
                        0
                    ],
                    "destination": [
                        "preview52",
                        0
                    ]
                }
            }
        ]
    }
}
