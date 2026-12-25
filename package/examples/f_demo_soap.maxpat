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
      30.0,
      70.0,
      1600.0,
      900.0
    ],
    "boxes": [
      {
        "box": {
          "id": "h1",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            20.0,
            70.0,
            170.0,
            20.0
          ],
          "text": "1. Turn the render on",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "render",
          "maxclass": "bpatcher",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "jit_gl_texture"
          ],
          "patching_rect": [
            20.0,
            94.0,
            97.0,
            146.0
          ],
          "name": "vs_render.maxpat",
          "varname": "render"
        }
      },
      {
        "box": {
          "id": "h2",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            20.0,
            256.0,
            200.0,
            20.0
          ],
          "text": "2. What the large window shows",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "w0",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            280.0,
            28.0,
            22.0
          ],
          "text": "1"
        }
      },
      {
        "box": {
          "id": "wt0",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            54.0,
            281.0,
            170.0,
            20.0
          ],
          "text": "film"
        }
      },
      {
        "box": {
          "id": "w1",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            306.0,
            28.0,
            22.0
          ],
          "text": "2"
        }
      },
      {
        "box": {
          "id": "wt1",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            54.0,
            307.0,
            170.0,
            20.0
          ],
          "text": "thickness, colored"
        }
      },
      {
        "box": {
          "id": "w2",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            332.0,
            28.0,
            22.0
          ],
          "text": "3"
        }
      },
      {
        "box": {
          "id": "wt2",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            54.0,
            333.0,
            170.0,
            20.0
          ],
          "text": "outlet 2 carrying the film"
        }
      },
      {
        "box": {
          "id": "sw",
          "maxclass": "newobj",
          "numinlets": 4,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            364.0,
            80.0,
            22.0
          ],
          "text": "switch 3 1"
        }
      },
      {
        "box": {
          "id": "out",
          "maxclass": "bpatcher",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            20.0,
            396.0,
            157.0,
            22.0
          ],
          "name": "vs_output.maxpat",
          "varname": "out"
        }
      },
      {
        "box": {
          "id": "h3",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            250.0,
            70.0,
            190.0,
            20.0
          ],
          "text": "f_soap",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "soap",
          "maxclass": "bpatcher",
          "numinlets": 4,
          "numoutlets": 3,
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "patching_rect": [
            250.0,
            94.0,
            190.0,
            172.0
          ],
          "name": "f_soap.maxpat",
          "varname": "soap"
        }
      },
      {
        "box": {
          "id": "restart",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            250.0,
            276.0,
            60.0,
            22.0
          ],
          "text": "restart"
        }
      },
      {
        "box": {
          "id": "pfilm",
          "maxclass": "bpatcher",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "jit_gl_texture"
          ],
          "patching_rect": [
            250.0,
            310.0,
            156.0,
            174.0
          ],
          "name": "vs_preview.maxpat",
          "varname": "pfilm"
        }
      },
      {
        "box": {
          "id": "h4",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            480.0,
            70.0,
            200.0,
            20.0
          ],
          "text": "3. Mask, inlet 3",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "mon",
          "maxclass": "toggle",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "patching_rect": [
            480.0,
            94.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "mt",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            508.0,
            95.0,
            190.0,
            20.0
          ],
          "text": "on: patched in; off: unplugged"
        }
      },
      {
        "box": {
          "id": "p0",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            480.0,
            124.0,
            85.0,
            22.0
          ],
          "text": "param pick 0"
        }
      },
      {
        "box": {
          "id": "pt0",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            572.0,
            125.0,
            140.0,
            20.0
          ],
          "text": "disc"
        }
      },
      {
        "box": {
          "id": "p1",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            480.0,
            150.0,
            85.0,
            22.0
          ],
          "text": "param pick 1"
        }
      },
      {
        "box": {
          "id": "pt1",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            572.0,
            151.0,
            140.0,
            20.0
          ],
          "text": "ring"
        }
      },
      {
        "box": {
          "id": "p2",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            480.0,
            176.0,
            85.0,
            22.0
          ],
          "text": "param pick 2"
        }
      },
      {
        "box": {
          "id": "pt2",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            572.0,
            177.0,
            140.0,
            20.0
          ],
          "text": "thin cross"
        }
      },
      {
        "box": {
          "id": "p3",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            480.0,
            202.0,
            85.0,
            22.0
          ],
          "text": "param pick 3"
        }
      },
      {
        "box": {
          "id": "pt3",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            572.0,
            203.0,
            140.0,
            20.0
          ],
          "text": "disc, right half gray"
        }
      },
      {
        "box": {
          "id": "mv",
          "maxclass": "toggle",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "patching_rect": [
            480.0,
            232.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "mvt",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            508.0,
            233.0,
            220.0,
            20.0
          ],
          "text": "move it slowly (12 s across and back)"
        }
      },
      {
        "box": {
          "id": "mlfo",
          "maxclass": "bpatcher",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "patching_rect": [
            480.0,
            1060.0,
            330.0,
            156.0
          ],
          "name": "f_lfo.maxpat",
          "varname": "mlfo"
        }
      },
      {
        "box": {
          "id": "mg",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            480.0,
            260.0,
            60.0,
            22.0
          ],
          "text": "gate 1 0"
        }
      },
      {
        "box": {
          "id": "ms",
          "maxclass": "newobj",
          "numinlets": 6,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            480.0,
            286.0,
            125.0,
            22.0
          ],
          "text": "scale 0. 1. 0.3 0.7"
        }
      },
      {
        "box": {
          "id": "mc",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            480.0,
            312.0,
            85.0,
            22.0
          ],
          "text": "param cx $1"
        }
      },
      {
        "box": {
          "id": "mback",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            580.0,
            312.0,
            85.0,
            22.0
          ],
          "text": "param cx 0.5"
        }
      },
      {
        "box": {
          "id": "msel",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "bang",
            ""
          ],
          "patching_rect": [
            550.0,
            260.0,
            45.0,
            22.0
          ],
          "text": "sel 0"
        }
      },
      {
        "box": {
          "id": "draw",
          "maxclass": "newobj",
          "numinlets": 0,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "patching_rect": [
            480.0,
            342.0,
            50.0,
            22.0
          ],
          "text": "r draw"
        }
      },
      {
        "box": {
          "id": "rdim",
          "maxclass": "newobj",
          "numinlets": 0,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            540.0,
            342.0,
            40.0,
            22.0
          ],
          "text": "r dim"
        }
      },
      {
        "box": {
          "id": "rd",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            584.0,
            342.0,
            62.0,
            22.0
          ],
          "text": "route dim"
        }
      },
      {
        "box": {
          "id": "mdim",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            650.0,
            342.0,
            185.0,
            22.0
          ],
          "text": "dim $1 $2, param wide $1, param tall $2"
        }
      },
      {
        "box": {
          "id": "mpix",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "jit_gl_texture",
            ""
          ],
          "patching_rect": [
            480.0,
            372.0,
            300.0,
            22.0
          ],
          "text": "jit.gl.pix vsynth @name demo_soap_mask @adapt 0 @dim 640 640 @type char",
          "varname": "demo_soap_mask",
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
              700.0,
              600.0
            ],
            "boxes": [
              {
                "box": {
                  "id": "g1",
                  "maxclass": "newobj",
                  "numinlets": 0,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    22.0,
                    30.0,
                    28.0,
                    22.0
                  ],
                  "text": "in 1"
                }
              },
              {
                "box": {
                  "id": "g2",
                  "maxclass": "codebox",
                  "code": "// test masks for f_soap's inlet 3, white on black. pick: 0 disc, 1 ring, 2 thin cross, 3 disc with a gray half\nParam pick(0);\nParam cx(0.5);\nParam wide(640);\nParam tall(640);\nbig = max(wide, tall);\nlow = min(wide, tall);\nx = (norm.x - cx) * wide / low;\ny = (norm.y - 0.5) * tall / low;\nr = sqrt(x * x + y * y);\ndisc = clamp((0.36 - r) * low + 0.5, 0, 1);\nring = min(clamp((0.42 - r) * low + 0.5, 0, 1), clamp((r - 0.2) * low + 0.5, 0, 1));\nbar_a = min(clamp((0.03 - abs(x)) * low + 0.5, 0, 1), clamp((0.42 - abs(y)) * low + 0.5, 0, 1));\nbar_b = min(clamp((0.015 - abs(y)) * low + 0.5, 0, 1), clamp((0.42 - abs(x)) * low + 0.5, 0, 1));\nhalf_gray = disc * switch(x > 0, 0.4, 1);\nv = switch(pick < 0.5, disc, switch(pick < 1.5, ring, switch(pick < 2.5, max(bar_a, bar_b), half_gray)));\nout1 = vec(v, v, v, 1);\n",
                  "fontface": 0,
                  "fontname": "<Monospaced>",
                  "fontsize": 12.0,
                  "numinlets": 1,
                  "numoutlets": 1,
                  "outlettype": [
                    ""
                  ],
                  "patching_rect": [
                    22.0,
                    80.0,
                    550.0,
                    380.0
                  ]
                }
              },
              {
                "box": {
                  "id": "g3",
                  "maxclass": "newobj",
                  "numinlets": 1,
                  "numoutlets": 0,
                  "patching_rect": [
                    22.0,
                    490.0,
                    35.0,
                    22.0
                  ],
                  "text": "out 1"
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
              },
              {
                "patchline": {
                  "source": [
                    "g2",
                    0
                  ],
                  "destination": [
                    "g3",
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
          "id": "mgate",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            480.0,
            404.0,
            60.0,
            22.0
          ],
          "text": "gate 1 0"
        }
      },
      {
        "box": {
          "id": "h5",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            840.0,
            70.0,
            200.0,
            20.0
          ],
          "text": "4. Pops and pushes",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "pop",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            840.0,
            94.0,
            75.0,
            22.0
          ],
          "text": "pop 0.5 0.5"
        }
      },
      {
        "box": {
          "id": "popt",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            922.0,
            95.0,
            130.0,
            20.0
          ],
          "text": "one in the middle"
        }
      },
      {
        "box": {
          "id": "beat",
          "maxclass": "toggle",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "patching_rect": [
            840.0,
            124.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "beatt",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            868.0,
            125.0,
            200.0,
            20.0
          ],
          "text": "a pop on every beat, 90 a minute"
        }
      },
      {
        "box": {
          "id": "met",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "patching_rect": [
            840.0,
            152.0,
            70.0,
            22.0
          ],
          "text": "metro 667"
        }
      },
      {
        "box": {
          "id": "tb",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "bang",
            "bang"
          ],
          "patching_rect": [
            920.0,
            152.0,
            40.0,
            22.0
          ],
          "text": "t b b"
        }
      },
      {
        "box": {
          "id": "rx",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "patching_rect": [
            840.0,
            180.0,
            70.0,
            22.0
          ],
          "text": "random 61"
        }
      },
      {
        "box": {
          "id": "ry",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "patching_rect": [
            920.0,
            180.0,
            70.0,
            22.0
          ],
          "text": "random 61"
        }
      },
      {
        "box": {
          "id": "sx",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            840.0,
            206.0,
            130.0,
            22.0
          ],
          "text": "expr ($f1 + 20.) / 100."
        }
      },
      {
        "box": {
          "id": "sy",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            980.0,
            206.0,
            130.0,
            22.0
          ],
          "text": "expr ($f1 + 20.) / 100."
        }
      },
      {
        "box": {
          "id": "pk",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            840.0,
            232.0,
            70.0,
            22.0
          ],
          "text": "pack 0. 0."
        }
      },
      {
        "box": {
          "id": "pm",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            232.0,
            70.0,
            22.0
          ],
          "text": "pop $1 $2"
        }
      },
      {
        "box": {
          "id": "padt",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            840.0,
            264.0,
            270.0,
            20.0
          ],
          "text": "push: drag quickly in the pad (it is the frame)"
        }
      },
      {
        "box": {
          "id": "pad",
          "maxclass": "pictslider",
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            840.0,
            286.0,
            120.0,
            120.0
          ]
        }
      },
      {
        "box": {
          "id": "padjs",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            840.0,
            412.0,
            100.0,
            22.0
          ],
          "text": "v8 f_soap_pad.js"
        }
      },
      {
        "box": {
          "id": "ct",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            968.0,
            286.0,
            140.0,
            50.0
          ],
          "text": "From a controller: send push x y dx dy, 0 to 1"
        }
      },
      {
        "box": {
          "id": "h6",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            1130.0,
            70.0,
            200.0,
            20.0
          ],
          "text": "5. Tilt from an LFO",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "ton",
          "maxclass": "toggle",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "patching_rect": [
            1130.0,
            94.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tt",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            1158.0,
            95.0,
            260.0,
            20.0
          ],
          "text": "on: 20 s a swing, -90 to 90. Off: use the dial"
        }
      },
      {
        "box": {
          "id": "tlfo",
          "maxclass": "bpatcher",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "patching_rect": [
            1130.0,
            124.0,
            330.0,
            156.0
          ],
          "name": "f_lfo.maxpat",
          "varname": "tlfo"
        }
      },
      {
        "box": {
          "id": "tg",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1130.0,
            288.0,
            60.0,
            22.0
          ],
          "text": "gate 1 0"
        }
      },
      {
        "box": {
          "id": "ts",
          "maxclass": "newobj",
          "numinlets": 6,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1200.0,
            288.0,
            130.0,
            22.0
          ],
          "text": "scale 0. 1. -90. 90."
        }
      },
      {
        "box": {
          "id": "tp",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1340.0,
            288.0,
            80.0,
            22.0
          ],
          "text": "prepend tilt"
        }
      },
      {
        "box": {
          "id": "h7",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            20.0,
            510.0,
            230.0,
            20.0
          ],
          "text": "6. Inlet 1: what pushes the film",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "v0",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            534.0,
            28.0,
            22.0
          ],
          "text": "0"
        }
      },
      {
        "box": {
          "id": "vt0",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            54.0,
            535.0,
            180.0,
            20.0
          ],
          "text": "nothing"
        }
      },
      {
        "box": {
          "id": "v1",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            560.0,
            28.0,
            22.0
          ],
          "text": "1"
        }
      },
      {
        "box": {
          "id": "vt1",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            54.0,
            561.0,
            180.0,
            20.0
          ],
          "text": "vortex"
        }
      },
      {
        "box": {
          "id": "v2",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            586.0,
            28.0,
            22.0
          ],
          "text": "2"
        }
      },
      {
        "box": {
          "id": "vt2",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            54.0,
            587.0,
            180.0,
            20.0
          ],
          "text": "camera's motion (turn the camera on)"
        }
      },
      {
        "box": {
          "id": "vsw",
          "maxclass": "newobj",
          "numinlets": 3,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            616.0,
            80.0,
            22.0
          ],
          "text": "switch 2 0"
        }
      },
      {
        "box": {
          "id": "vortex",
          "maxclass": "bpatcher",
          "numinlets": 5,
          "numoutlets": 1,
          "outlettype": [
            "jit_gl_texture"
          ],
          "patching_rect": [
            250.0,
            510.0,
            196.0,
            198.0
          ],
          "name": "f_vf_vortex.maxpat",
          "varname": "vortex"
        }
      },
      {
        "box": {
          "id": "lk",
          "maxclass": "bpatcher",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "patching_rect": [
            460.0,
            510.0,
            190.0,
            199.0
          ],
          "name": "f_vf_lk.maxpat",
          "varname": "lk"
        }
      },
      {
        "box": {
          "id": "h8",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            670.0,
            510.0,
            140.0,
            20.0
          ],
          "text": "7. Camera",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "cam",
          "maxclass": "bpatcher",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "jit_gl_texture"
          ],
          "patching_rect": [
            670.0,
            534.0,
            220.0,
            250.0
          ],
          "name": "vs_camera_s.maxpat",
          "varname": "cam"
        }
      },
      {
        "box": {
          "id": "con",
          "maxclass": "toggle",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "patching_rect": [
            670.0,
            794.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "cont",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            698.0,
            795.0,
            280.0,
            20.0
          ],
          "text": "camera into inlet 2: bright parts thin the film"
        }
      },
      {
        "box": {
          "id": "cg",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            670.0,
            822.0,
            60.0,
            22.0
          ],
          "text": "gate 1 0"
        }
      },
      {
        "box": {
          "id": "h9",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            910.0,
            510.0,
            190.0,
            20.0
          ],
          "text": "8. Outlet 1 into a color map",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "cos",
          "maxclass": "bpatcher",
          "numinlets": 2,
          "numoutlets": 3,
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "patching_rect": [
            910.0,
            534.0,
            420.0,
            236.0
          ],
          "name": "vs_cos_palettes.maxpat",
          "varname": "cos"
        }
      },
      {
        "box": {
          "id": "h10",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            1345.0,
            510.0,
            240.0,
            20.0
          ],
          "text": "9. Outlet 2 carrying the film's picture",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "adv",
          "maxclass": "bpatcher",
          "numinlets": 2,
          "numoutlets": 3,
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "patching_rect": [
            1345.0,
            534.0,
            190.0,
            199.0
          ],
          "name": "f_vf_advect.maxpat",
          "varname": "adv"
        }
      },
      {
        "box": {
          "id": "pv2",
          "maxclass": "bpatcher",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "jit_gl_texture"
          ],
          "patching_rect": [
            990.0,
            780.0,
            156.0,
            174.0
          ],
          "name": "vs_preview.maxpat",
          "varname": "pv2"
        }
      },
      {
        "box": {
          "id": "pv3",
          "maxclass": "bpatcher",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "jit_gl_texture"
          ],
          "patching_rect": [
            1345.0,
            780.0,
            156.0,
            174.0
          ],
          "name": "vs_preview.maxpat",
          "varname": "pv3"
        }
      },
      {
        "box": {
          "id": "h11",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            20.0,
            660.0,
            150.0,
            20.0
          ],
          "text": "Opening settings",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "lb",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "patching_rect": [
            20.0,
            684.0,
            60.0,
            22.0
          ],
          "text": "loadbang"
        }
      },
      {
        "box": {
          "id": "dl",
          "maxclass": "newobj",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "patching_rect": [
            90.0,
            684.0,
            65.0,
            22.0
          ],
          "text": "delay 500"
        }
      },
      {
        "box": {
          "id": "o1",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            712.0,
            205.0,
            22.0
          ],
          "text": "convergence 0., curl 1., falloff 2."
        }
      },
      {
        "box": {
          "id": "o2",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            738.0,
            205.0,
            22.0
          ],
          "text": "waveform 0, freq 0.05, curve 0."
        }
      },
      {
        "box": {
          "id": "o3",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            764.0,
            205.0,
            22.0
          ],
          "text": "waveform 0, freq 0.0833, curve 0."
        }
      },
      {
        "box": {
          "id": "o4",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            790.0,
            28.0,
            22.0
          ],
          "text": "1"
        }
      },
      {
        "box": {
          "id": "h12",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            480.0,
            1040.0,
            150.0,
            20.0
          ],
          "text": "The mask's LFO",
          "fontface": 1
        }
      },
      {
        "box": {
          "id": "title",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            20.0,
            8.0,
            800.0,
            32.0
          ],
          "text": "f_soap: a soap film you can pop, push, tilt and wall in",
          "fontface": 1,
          "fontsize": 20.0
        }
      },
      {
        "box": {
          "id": "sub",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "outlettype": [],
          "patching_rect": [
            20.0,
            38.0,
            900.0,
            20.0
          ],
          "text": "Turn the render on, then try the numbered parts in any order. The large window follows section 2.",
          "fontface": 1,
          "fontsize": 12.0
        }
      }
    ],
    "lines": [
      {
        "patchline": {
          "source": [
            "w0",
            0
          ],
          "destination": [
            "sw",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w1",
            0
          ],
          "destination": [
            "sw",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w2",
            0
          ],
          "destination": [
            "sw",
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
            "soap",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "soap",
            0
          ],
          "destination": [
            "pfilm",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "soap",
            0
          ],
          "destination": [
            "sw",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "p0",
            0
          ],
          "destination": [
            "mpix",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "p1",
            0
          ],
          "destination": [
            "mpix",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "p2",
            0
          ],
          "destination": [
            "mpix",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "p3",
            0
          ],
          "destination": [
            "mpix",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mv",
            0
          ],
          "destination": [
            "mg",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mv",
            0
          ],
          "destination": [
            "msel",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "msel",
            0
          ],
          "destination": [
            "mback",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mlfo",
            1
          ],
          "destination": [
            "mg",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mg",
            0
          ],
          "destination": [
            "ms",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ms",
            0
          ],
          "destination": [
            "mc",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mc",
            0
          ],
          "destination": [
            "mpix",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mback",
            0
          ],
          "destination": [
            "mpix",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rdim",
            0
          ],
          "destination": [
            "rd",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rd",
            0
          ],
          "destination": [
            "mdim",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mdim",
            0
          ],
          "destination": [
            "mpix",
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
            "mpix",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mon",
            0
          ],
          "destination": [
            "mgate",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mpix",
            0
          ],
          "destination": [
            "mgate",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mgate",
            0
          ],
          "destination": [
            "soap",
            3
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pop",
            0
          ],
          "destination": [
            "soap",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "beat",
            0
          ],
          "destination": [
            "met",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "met",
            0
          ],
          "destination": [
            "tb",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb",
            0
          ],
          "destination": [
            "rx",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb",
            1
          ],
          "destination": [
            "ry",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rx",
            0
          ],
          "destination": [
            "sx",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ry",
            0
          ],
          "destination": [
            "sy",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sx",
            0
          ],
          "destination": [
            "pk",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sy",
            0
          ],
          "destination": [
            "pk",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk",
            0
          ],
          "destination": [
            "pm",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pm",
            0
          ],
          "destination": [
            "soap",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pad",
            0
          ],
          "destination": [
            "padjs",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pad",
            1
          ],
          "destination": [
            "padjs",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "padjs",
            0
          ],
          "destination": [
            "soap",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ton",
            0
          ],
          "destination": [
            "tg",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tlfo",
            1
          ],
          "destination": [
            "tg",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tg",
            0
          ],
          "destination": [
            "ts",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ts",
            0
          ],
          "destination": [
            "tp",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tp",
            0
          ],
          "destination": [
            "soap",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v0",
            0
          ],
          "destination": [
            "vsw",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v1",
            0
          ],
          "destination": [
            "vsw",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v2",
            0
          ],
          "destination": [
            "vsw",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "vsw",
            0
          ],
          "destination": [
            "soap",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "vortex",
            0
          ],
          "destination": [
            "vsw",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk",
            0
          ],
          "destination": [
            "vsw",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cam",
            0
          ],
          "destination": [
            "lk",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "con",
            0
          ],
          "destination": [
            "cg",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cam",
            0
          ],
          "destination": [
            "cg",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cg",
            0
          ],
          "destination": [
            "soap",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "soap",
            1
          ],
          "destination": [
            "cos",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cos",
            2
          ],
          "destination": [
            "sw",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "soap",
            0
          ],
          "destination": [
            "adv",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "soap",
            2
          ],
          "destination": [
            "adv",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "adv",
            0
          ],
          "destination": [
            "sw",
            3
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cos",
            2
          ],
          "destination": [
            "pv2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "adv",
            0
          ],
          "destination": [
            "pv3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lb",
            0
          ],
          "destination": [
            "dl",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dl",
            0
          ],
          "destination": [
            "o1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "o1",
            0
          ],
          "destination": [
            "vortex",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dl",
            0
          ],
          "destination": [
            "o2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "o2",
            0
          ],
          "destination": [
            "tlfo",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dl",
            0
          ],
          "destination": [
            "o3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "o3",
            0
          ],
          "destination": [
            "mlfo",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dl",
            0
          ],
          "destination": [
            "o4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "o4",
            0
          ],
          "destination": [
            "mon",
            0
          ]
        }
      }
    ]
  }
}