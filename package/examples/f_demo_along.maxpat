{
    "patcher": {
        "fileversion": 1,
        "appversion": {
            "major": 9,
            "minor": 2,
            "revision": 2,
            "architecture": "x64",
            "modernui": 1
        },
        "classnamespace": "box",
        "rect": [ 134.0, 167.0, 889.0, 571.0 ],
        "boxes": [
            {
                "box": {
                    "fontface": 1,
                    "fontsize": 20.0,
                    "id": "c1",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 20.0, 8.0, 700.0, 29.0 ],
                    "text": "Advection along orientations"
                }
            },
            {
                "box": {
                    "id": "c2",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 20.0, 40.0, 1060.0, 20.0 ],
                    "text": "Advect needs vectors, but orientations are unsigned. Axisflow chooses a sign for each."
                }
            },
            {
                "box": {
                    "id": "lb",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [ "bang" ],
                    "patching_rect": [ 1428.0, 68.0, 60.0, 22.0 ],
                    "text": "loadbang"
                }
            },
            {
                "box": {
                    "id": "del",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "bang" ],
                    "patching_rect": [ 1428.0, 96.0, 65.0, 22.0 ],
                    "text": "delay 500"
                }
            },
            {
                "box": {
                    "fontface": 1,
                    "id": "c3",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 1428.0, 132.0, 200.0, 20.0 ],
                    "text": "Opening settings"
                }
            },
            {
                "box": {
                    "fontface": 1,
                    "id": "c5",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 20.0, 68.0, 120.0, 20.0 ],
                    "text": "Bends the bars"
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "bend",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_wfg_3.maxpat",
                    "numinlets": 3,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 20.0, 90.0, 190.0, 132.0 ],
                    "varname": "bend",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "id": "m6",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1428.0, 184.0, 320.0, 22.0 ],
                    "text": "freq 160, angle 90, speed 0.01, shape 0.75, bias 50."
                }
            },
            {
                "box": {
                    "fontface": 1,
                    "id": "c7",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 362.0, 68.0, 60.0, 20.0 ],
                    "text": "Bars"
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "bars",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_wfg_3.maxpat",
                    "numinlets": 3,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 250.0, 90.0, 190.0, 132.0 ],
                    "varname": "bars",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "id": "m8",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1428.0, 212.0, 323.0, 22.0 ],
                    "text": "freq 120, angle 30, speed 0., shape 0.75, bias 50., pm 0.12"
                }
            },
            {
                "box": {
                    "id": "c9",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 156.0, 268.0, 160.0, 20.0 ],
                    "text": "Dots over faint bars"
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "mix",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_crssfade.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "" ],
                    "patching_rect": [ 20.0, 262.0, 120.0, 90.0 ],
                    "varname": "mix",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "id": "m10",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1428.0, 240.0, 320.0, 22.0 ],
                    "text": "crossfade 0.8"
                }
            },
            {
                "box": {
                    "id": "pix11",
                    "linecount": 3,
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [ "jit_gl_texture", "" ],
                    "patcher": {
                        "fileversion": 1,
                        "appversion": {
                            "major": 9,
                            "minor": 2,
                            "revision": 2,
                            "architecture": "x64",
                            "modernui": 1
                        },
                        "classnamespace": "jit.gen",
                        "rect": [ 100.0, 100.0, 600.0, 450.0 ],
                        "boxes": [
                            {
                                "box": {
                                    "id": "g0",
                                    "maxclass": "newobj",
                                    "numinlets": 0,
                                    "numoutlets": 1,
                                    "outlettype": [ "" ],
                                    "patching_rect": [ 540.0, 20.0, 40.0, 22.0 ],
                                    "text": "in 1"
                                }
                            },
                            {
                                "box": {
                                    "code": "Param drift_t(0);\ng = norm * 13;\nid = floor(g);\nh = fract(sin(dot(id, vec(12.9898, 78.233))) * 43758.5453);\noff = (vec(h, fract(h * 91.7)) - vec(0.5, 0.5)) * 0.5;\non = step(fract(drift_t * 0.45 + h * 7.13), 0.22);\nv = (1 - smoothstep(0.13, 0.18, length(fract(g) - vec(0.5, 0.5) - off))) * on;\nout1 = vec(v, v, v, 1);",
                                    "fontface": 0,
                                    "fontname": "<Monospaced>",
                                    "fontsize": 12.0,
                                    "id": "g1",
                                    "maxclass": "codebox",
                                    "numinlets": 1,
                                    "numoutlets": 1,
                                    "outlettype": [ "" ],
                                    "patching_rect": [ 20.0, 20.0, 500.0, 300.0 ]
                                }
                            },
                            {
                                "box": {
                                    "id": "g2",
                                    "maxclass": "newobj",
                                    "numinlets": 1,
                                    "numoutlets": 0,
                                    "patching_rect": [ 20.0, 340.0, 40.0, 22.0 ],
                                    "text": "out 1"
                                }
                            }
                        ],
                        "lines": [
                            {
                                "patchline": {
                                    "destination": [ "g2", 0 ],
                                    "source": [ "g1", 0 ]
                                }
                            }
                        ]
                    },
                    "patching_rect": [ 1797.3333333333333, 372.0, 220.0, 49.0 ],
                    "text": "jit.gl.pix vsynth @name demo_along_dots @adapt 0 @dim 640 640 @type char"
                }
            },
            {
                "box": {
                    "id": "o12",
                    "maxclass": "newobj",
                    "numinlets": 0,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1797.3333333333333, 344.0, 50.0, 22.0 ],
                    "text": "r draw"
                }
            },
            {
                "box": {
                    "id": "o13",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1997.3333333333333, 152.0, 70.0, 22.0 ],
                    "text": "loadmess 1"
                }
            },
            {
                "box": {
                    "id": "o14",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "bang" ],
                    "patching_rect": [ 1997.3333333333333, 182.66666666666666, 70.0, 22.0 ],
                    "text": "metro 33"
                }
            },
            {
                "box": {
                    "id": "o15",
                    "maxclass": "newobj",
                    "numinlets": 5,
                    "numoutlets": 4,
                    "outlettype": [ "int", "", "", "int" ],
                    "patching_rect": [ 1997.3333333333333, 212.0, 70.0, 22.0 ],
                    "text": "counter"
                }
            },
            {
                "box": {
                    "id": "o16",
                    "maxclass": "newobj",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "float" ],
                    "patching_rect": [ 1997.3333333333333, 242.66666666666666, 60.0, 22.0 ],
                    "text": "* 0.03"
                }
            },
            {
                "box": {
                    "id": "o17",
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1997.3333333333333, 272.0, 123.0, 22.0 ],
                    "text": "prepend param drift_t"
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "tensormap18",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_tf_tensormap.maxpat",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 490.0, 90.0, 116.0, 99.0 ],
                    "varname": "tensormap18",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "id": "m19",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1428.0, 268.0, 320.0, 22.0 ],
                    "text": "strength 100., radius 10."
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "axisflow20",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_tf_axisflow.maxpat",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 620.0, 90.0, 133.5, 268.0 ],
                    "varname": "axisflow20",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "id": "m21",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1428.0, 296.0, 320.0, 22.0 ],
                    "text": "mode 0, gain 1., angle -90."
                }
            },
            {
                "box": {
                    "id": "pix22",
                    "linecount": 3,
                    "maxclass": "newobj",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [ "jit_gl_texture", "" ],
                    "patcher": {
                        "fileversion": 1,
                        "appversion": {
                            "major": 9,
                            "minor": 2,
                            "revision": 2,
                            "architecture": "x64",
                            "modernui": 1
                        },
                        "classnamespace": "jit.gen",
                        "rect": [ 100.0, 100.0, 600.0, 450.0 ],
                        "boxes": [
                            {
                                "box": {
                                    "id": "g0",
                                    "maxclass": "newobj",
                                    "numinlets": 0,
                                    "numoutlets": 1,
                                    "outlettype": [ "" ],
                                    "patching_rect": [ 540.0, 20.0, 40.0, 22.0 ],
                                    "text": "in 1"
                                }
                            },
                            {
                                "box": {
                                    "code": "p = norm - vec(0.5, 0.5);\nshaft = step(abs(p.y), 0.07) * step(-0.42, p.x) * step(p.x, 0.08);\ntip = step(0.08, p.x) * step(p.x, 0.45) * step(abs(p.y), (0.45 - p.x) * 0.75);\nv = clamp(shaft + tip, 0, 1);\nout1 = vec(v, v, v, 1);",
                                    "fontface": 0,
                                    "fontname": "<Monospaced>",
                                    "fontsize": 12.0,
                                    "id": "g1",
                                    "maxclass": "codebox",
                                    "numinlets": 1,
                                    "numoutlets": 1,
                                    "outlettype": [ "" ],
                                    "patching_rect": [ 20.0, 20.0, 500.0, 300.0 ]
                                }
                            },
                            {
                                "box": {
                                    "id": "g2",
                                    "maxclass": "newobj",
                                    "numinlets": 1,
                                    "numoutlets": 0,
                                    "patching_rect": [ 20.0, 340.0, 40.0, 22.0 ],
                                    "text": "out 1"
                                }
                            }
                        ],
                        "lines": [
                            {
                                "patchline": {
                                    "destination": [ "g2", 0 ],
                                    "source": [ "g1", 0 ]
                                }
                            }
                        ]
                    },
                    "patching_rect": [ 1797.3333333333333, 652.0, 220.0, 49.0 ],
                    "text": "jit.gl.pix vsynth @name demo_along_arrow @adapt 0 @dim 640 640 @type char"
                }
            },
            {
                "box": {
                    "id": "o23",
                    "maxclass": "newobj",
                    "numinlets": 0,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1797.3333333333333, 624.0, 50.0, 22.0 ],
                    "text": "r draw"
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "seeds24",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_seeds.maxpat",
                    "numinlets": 5,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 340.0, 250.0, 235.0, 191.0 ],
                    "varname": "seeds24",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "id": "m25",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1428.0, 324.0, 320.0, 22.0 ],
                    "text": "density 0.3, jitter 0., size 0.07, strength 1., mag_weight 0."
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "advect26",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_advect.maxpat",
                    "numinlets": 2,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 770.0, 250.0, 153.0, 165.0 ],
                    "varname": "advect26",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "id": "m27",
                    "maxclass": "message",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "patching_rect": [ 1428.0, 352.0, 320.0, 22.0 ],
                    "text": "dt 0.004, decay 0.955, injection 0.12, mode 0"
                }
            },
            {
                "box": {
                    "id": "c28",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 766.0, 90.0, 222.0, 20.0 ],
                    "text": "Angle sets the chosen direction;"
                }
            },
            {
                "box": {
                    "id": "c29",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 766.0, 108.0, 222.0, 20.0 ],
                    "text": "+180 reverses it. Lines"
                }
            },
            {
                "box": {
                    "id": "c30",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 766.0, 126.0, 222.0, 20.0 ],
                    "text": "perpendicular to it get zero."
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "preview31",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_preview.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 20.0, 492.0, 300.0, 220.0 ],
                    "varname": "preview31",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "preview32",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_preview.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 340.0, 492.0, 340.0, 220.0 ],
                    "varname": "preview32",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "bgmode": 1,
                    "border": 1,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "preview33",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_preview.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 750.0, 492.0, 340.0, 220.0 ],
                    "varname": "preview33",
                    "viewvisibility": 1
                }
            },
            {
                "box": {
                    "fontface": 1,
                    "id": "c34",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 40.0, 471.0, 160.0, 20.0 ],
                    "text": "Source"
                }
            },
            {
                "box": {
                    "fontface": 1,
                    "id": "c35",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 360.0, 471.0, 160.0, 20.0 ],
                    "text": "Axisflow vectors"
                }
            },
            {
                "box": {
                    "fontface": 1,
                    "id": "c36",
                    "maxclass": "comment",
                    "numinlets": 1,
                    "numoutlets": 0,
                    "patching_rect": [ 770.0, 471.0, 160.0, 20.0 ],
                    "text": "Advect output"
                }
            },
            {
                "box": {
                    "id": "rc_t",
                    "maxclass": "newobj",
                    "text": "t 0 b",
                    "patching_rect": [ 1000.0, 8.0, 40.0, 22.0 ],
                    "numinlets": 1,
                    "numoutlets": 2,
                    "outlettype": [ "", "" ],
                    "hidden": 1
                }
            },
            {
                "box": {
                    "id": "rc_msg",
                    "maxclass": "message",
                    "text": "check",
                    "patching_rect": [ 1050.0, 38.0, 45.0, 22.0 ],
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "hidden": 1
                }
            },
            {
                "box": {
                    "id": "rc_r",
                    "maxclass": "newobj",
                    "text": "r draw",
                    "patching_rect": [ 1110.0, 8.0, 45.0, 22.0 ],
                    "numinlets": 0,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "hidden": 1
                }
            },
            {
                "box": {
                    "id": "rc_gate",
                    "maxclass": "newobj",
                    "text": "gate 1 1",
                    "patching_rect": [ 1110.0, 38.0, 55.0, 22.0 ],
                    "numinlets": 2,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "hidden": 1
                }
            },
            {
                "box": {
                    "id": "rc_js",
                    "maxclass": "newobj",
                    "text": "js f_render_check.js",
                    "patching_rect": [ 1000.0, 68.0, 120.0, 22.0 ],
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "hidden": 1
                }
            },
            {
                "box": {
                    "id": "rc_pc",
                    "maxclass": "newobj",
                    "text": "pcontrol",
                    "patching_rect": [ 1000.0, 98.0, 55.0, 22.0 ],
                    "numinlets": 1,
                    "numoutlets": 1,
                    "outlettype": [ "" ],
                    "hidden": 1
                }
            }
        ],
        "lines": [
            {
                "patchline": {
                    "destination": [ "preview33", 0 ],
                    "midpoints": [ 779.5, 448.0, 759.5, 448.0 ],
                    "source": [ "advect26", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "advect26", 1 ],
                    "midpoints": [ 629.5, 450.0, 740.0, 450.0, 740.0, 228.0, 913.5, 228.0 ],
                    "order": 0,
                    "source": [ "axisflow20", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "seeds24", 1 ],
                    "midpoints": [ 629.5, 450.0, 590.0, 450.0, 590.0, 240.0, 403.5, 240.0 ],
                    "order": 1,
                    "source": [ "axisflow20", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "mix", 0 ],
                    "midpoints": [ 259.5, 244.0, 29.5, 244.0 ],
                    "order": 1,
                    "source": [ "bars", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "tensormap18", 0 ],
                    "midpoints": [ 259.5, 232.0, 466.0, 232.0, 466.0, 78.0, 499.5, 78.0 ],
                    "order": 0,
                    "source": [ "bars", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "bars", 1 ],
                    "midpoints": [ 29.5, 226.0, 232.0, 226.0, 232.0, 80.0, 345.0, 80.0 ],
                    "source": [ "bend", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "m10", 0 ],
                    "hidden": 1,
                    "order": 4,
                    "source": [ "del", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "m19", 0 ],
                    "hidden": 1,
                    "order": 3,
                    "source": [ "del", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "m21", 0 ],
                    "hidden": 1,
                    "order": 2,
                    "source": [ "del", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "m25", 0 ],
                    "hidden": 1,
                    "order": 1,
                    "source": [ "del", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "m27", 0 ],
                    "hidden": 1,
                    "order": 0,
                    "source": [ "del", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "m6", 0 ],
                    "hidden": 1,
                    "order": 6,
                    "source": [ "del", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "m8", 0 ],
                    "hidden": 1,
                    "order": 5,
                    "source": [ "del", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "del", 0 ],
                    "hidden": 1,
                    "source": [ "lb", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "mix", 0 ],
                    "hidden": 1,
                    "source": [ "m10", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "tensormap18", 0 ],
                    "hidden": 1,
                    "source": [ "m19", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "axisflow20", 0 ],
                    "hidden": 1,
                    "source": [ "m21", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "seeds24", 0 ],
                    "hidden": 1,
                    "source": [ "m25", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "advect26", 0 ],
                    "hidden": 1,
                    "source": [ "m27", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "bend", 0 ],
                    "hidden": 1,
                    "source": [ "m6", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "bars", 0 ],
                    "hidden": 1,
                    "source": [ "m8", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "advect26", 0 ],
                    "midpoints": [ 29.5, 461.0, 758.0, 461.0, 758.0, 239.0, 779.5, 239.0 ],
                    "order": 1,
                    "source": [ "mix", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "preview31", 0 ],
                    "midpoints": [ 29.5, 438.0, 29.5, 438.0 ],
                    "order": 0,
                    "source": [ "mix", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "pix11", 0 ],
                    "hidden": 1,
                    "source": [ "o12", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "o14", 0 ],
                    "hidden": 1,
                    "source": [ "o13", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "o15", 0 ],
                    "hidden": 1,
                    "source": [ "o14", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "o16", 0 ],
                    "hidden": 1,
                    "source": [ "o15", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "o17", 0 ],
                    "hidden": 1,
                    "source": [ "o16", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "pix11", 0 ],
                    "hidden": 1,
                    "source": [ "o17", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "pix22", 0 ],
                    "hidden": 1,
                    "source": [ "o23", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "mix", 1 ],
                    "hidden": 1,
                    "source": [ "pix11", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "seeds24", 0 ],
                    "hidden": 1,
                    "source": [ "pix22", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "preview32", 0 ],
                    "source": [ "seeds24", 0 ]
                }
            },
            {
                "patchline": {
                    "destination": [ "axisflow20", 0 ],
                    "midpoints": [ 596.5, 204.0, 612.0, 204.0, 612.0, 78.0, 629.5, 78.0 ],
                    "source": [ "tensormap18", 1 ]
                }
            },
            {
                "patchline": {
                    "source": [ "del", 0 ],
                    "destination": [ "rc_t", 0 ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [ "rc_t", 1 ],
                    "destination": [ "rc_msg", 0 ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [ "rc_msg", 0 ],
                    "destination": [ "rc_js", 0 ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [ "rc_t", 0 ],
                    "destination": [ "rc_gate", 0 ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [ "rc_r", 0 ],
                    "destination": [ "rc_gate", 1 ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [ "rc_gate", 0 ],
                    "destination": [ "rc_js", 0 ],
                    "hidden": 1
                }
            },
            {
                "patchline": {
                    "source": [ "rc_js", 0 ],
                    "destination": [ "rc_pc", 0 ],
                    "hidden": 1
                }
            }
        ],
        "parameters": {
            "advect26::obj-20": [ "dt", "dt", 0 ],
            "advect26::obj-23": [ "decay", "decay", 0 ],
            "advect26::obj-26": [ "injection", "injection", 0 ],
            "advect26::obj-29": [ "gain", "gain", 0 ],
            "advect26::obj-32": [ "mix_pct", "mix_pct", 0 ],
            "advect26::obj-35": [ "separate", "separate", 0 ],
            "advect26::obj-38": [ "mode", "mode", 0 ],
            "advect26::obj-41": [ "trail", "trail", 0 ],
            "axisflow20::obj-20": [ "mode[1]", "mode", 0 ],
            "axisflow20::obj-23": [ "angle", "angle", 0 ],
            "axisflow20::obj-26": [ "gain[1]", "gain", 0 ],
            "axisflow20::obj-29": [ "gate", "gate", 0 ],
            "bars::obj-10": [ "wfg3_bias", "Bias", 0 ],
            "bars::obj-14": [ "wfg3_biasm", "BM", 0 ],
            "bars::obj-17": [ "live.menu[19]", "live.menu", 0 ],
            "bars::obj-22": [ "live.toggle[1]", "live.toggle[1]", 0 ],
            "bars::obj-24": [ "live.toggle", "live.toggle", 0 ],
            "bars::obj-25": [ "wfg3_curve", "curve", 0 ],
            "bars::obj-29": [ "wfg3_freq", "Freq", 0 ],
            "bars::obj-30": [ "wfg3_angle", "Angle", 0 ],
            "bars::obj-4": [ "wfg3_fm", "FM", 0 ],
            "bars::obj-42": [ "live.toggle[2]", "live.toggle", 0 ],
            "bars::obj-53": [ "wfg3_speed", "Speed", 0 ],
            "bars::obj-6": [ "wfg3_pm", "PM", 0 ],
            "bars::obj-63": [ "wfg3_phase", "Phase", 0 ],
            "bars::obj-65": [ "wfg3_shape", "Shape", 0 ],
            "bars::obj-72": [ "wfg3_phase_time_switch", "wfg2_phase_time_switch", 0 ],
            "bend::obj-10": [ "wfg3_bias[1]", "Bias", 0 ],
            "bend::obj-14": [ "wfg3_biasm[1]", "BM", 0 ],
            "bend::obj-17": [ "live.menu[1]", "live.menu", 0 ],
            "bend::obj-22": [ "live.toggle[3]", "live.toggle[1]", 0 ],
            "bend::obj-24": [ "live.toggle[5]", "live.toggle", 0 ],
            "bend::obj-25": [ "wfg3_curve[1]", "curve", 0 ],
            "bend::obj-29": [ "wfg3_freq[1]", "Freq", 0 ],
            "bend::obj-30": [ "wfg3_angle[1]", "Angle", 0 ],
            "bend::obj-4": [ "wfg3_fm[1]", "FM", 0 ],
            "bend::obj-42": [ "live.toggle[4]", "live.toggle", 0 ],
            "bend::obj-53": [ "wfg3_speed[1]", "Speed", 0 ],
            "bend::obj-6": [ "wfg3_pm[1]", "PM", 0 ],
            "bend::obj-63": [ "wfg3_phase[1]", "Phase", 0 ],
            "bend::obj-65": [ "wfg3_shape[1]", "Shape", 0 ],
            "bend::obj-72": [ "wfg3_phase_time_switch[1]", "wfg2_phase_time_switch", 0 ],
            "mix::obj-4": [ "crossfade", "CROSSFADE", 0 ],
            "render::obj-19": [ "dim_x[2]", "dim_x", 0 ],
            "render::obj-23": [ "pwm[1]", "pwm", 0 ],
            "render::obj-36": [ "live.text[11]", "live.text", 0 ],
            "render::obj-40": [ "live.text[6]", "live.text", 0 ],
            "render::obj-41": [ "dim_y[2]", "dim_y", 0 ],
            "render::obj-42": [ "dim_x[3]", "dim_x", 0 ],
            "render::obj-45": [ "live.text[10]", "live.text", 0 ],
            "render::obj-48": [ "live.text[7]", "live.text", 0 ],
            "render::obj-5": [ "live.text[9]", "live.text", 0 ],
            "render::obj-6": [ "live.text[8]", "live.text", 0 ],
            "seeds24::obj-20": [ "density", "density", 0 ],
            "seeds24::obj-23": [ "jitter", "jitter", 0 ],
            "seeds24::obj-26": [ "size", "size", 0 ],
            "seeds24::obj-29": [ "stretch", "stretch", 0 ],
            "seeds24::obj-32": [ "strength", "strength", 0 ],
            "seeds24::obj-35": [ "mag_weight", "mag_weight", 0 ],
            "seeds24::obj-370": [ "range_field_gain", "range_field_gain", 0 ],
            "seeds24::obj-38": [ "field_priority", "field_priority", 0 ],
            "seeds24::obj-41": [ "field_gain", "field_gain", 0 ],
            "seeds24::obj-44": [ "bomb", "bomb", 0 ],
            "seeds24::obj-47": [ "phase", "phase", 0 ],
            "seeds24::obj-50": [ "size_mod", "size_mod", 0 ],
            "seeds24::obj-53": [ "stretch_mod", "stretch_mod", 0 ],
            "seeds24::obj-56": [ "color_mode", "color_mode", 0 ],
            "tensormap18::obj-20": [ "strength[1]", "strength", 0 ],
            "tensormap18::obj-23": [ "radius", "radius", 0 ],
            "parameterbanks": {
                "0": {
                    "index": 0,
                    "name": "",
                    "parameters": [ "-", "-", "-", "-", "-", "-", "-", "-" ],
                    "buttons": [ "-", "-", "-", "-", "-", "-", "-", "-" ]
                }
            },
            "parameter_overrides": {
                "advect26::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "advect26::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "advect26::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "advect26::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "advect26::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "advect26::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "advect26::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "advect26::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "axisflow20::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mode[1]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "axisflow20::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "axisflow20::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "axisflow20::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "bars::obj-29": {
                    "parameter_range": [ 0.0, 1020.0 ]
                },
                "bars::obj-4": {
                    "parameter_range": [ -1.0, 1.0 ]
                },
                "bars::obj-6": {
                    "parameter_range": [ -1.0, 1.0 ]
                },
                "bend::obj-10": {
                    "parameter_longname": "wfg3_bias[1]"
                },
                "bend::obj-14": {
                    "parameter_longname": "wfg3_biasm[1]"
                },
                "bend::obj-17": {
                    "parameter_longname": "live.menu[1]"
                },
                "bend::obj-22": {
                    "parameter_longname": "live.toggle[3]"
                },
                "bend::obj-24": {
                    "parameter_longname": "live.toggle[5]"
                },
                "bend::obj-25": {
                    "parameter_longname": "wfg3_curve[1]"
                },
                "bend::obj-29": {
                    "parameter_longname": "wfg3_freq[1]",
                    "parameter_range": [ 0.0, 1020.0 ]
                },
                "bend::obj-30": {
                    "parameter_longname": "wfg3_angle[1]"
                },
                "bend::obj-4": {
                    "parameter_longname": "wfg3_fm[1]",
                    "parameter_range": [ -1.0, 1.0 ]
                },
                "bend::obj-42": {
                    "parameter_longname": "live.toggle[4]"
                },
                "bend::obj-53": {
                    "parameter_longname": "wfg3_speed[1]"
                },
                "bend::obj-6": {
                    "parameter_longname": "wfg3_pm[1]",
                    "parameter_range": [ -1.0, 1.0 ]
                },
                "bend::obj-63": {
                    "parameter_longname": "wfg3_phase[1]"
                },
                "bend::obj-65": {
                    "parameter_longname": "wfg3_shape[1]"
                },
                "bend::obj-72": {
                    "parameter_longname": "wfg3_phase_time_switch[1]"
                },
                "tensormap18::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "strength[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "tensormap18::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                }
            },
            "inherited_shortname": 1
        },
        "autosave": 0
    }
}