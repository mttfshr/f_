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
      1300.0,
      960.0
    ],
    "boxes": [
      {
        "box": {
          "id": "in0",
          "maxclass": "inlet",
          "patching_rect": [
            20.0,
            20.0,
            30.0,
            22.0
          ],
          "numinlets": 0,
          "numoutlets": 1,
          "outlettype": [
            ""
          ]
        }
      },
      {
        "box": {
          "id": "out0",
          "maxclass": "outlet",
          "patching_rect": [
            20.0,
            900.0,
            30.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 0
        }
      },
      {
        "box": {
          "id": "obj-920",
          "maxclass": "newobj",
          "text": "route weight r n k ry",
          "numinlets": 1,
          "numoutlets": 6,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "patching_rect": [
            20.0,
            60.0,
            360.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-901",
          "maxclass": "newobj",
          "text": "jit.gl.slab vsynth @inputs 1 @rectangle 0 @type float32",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "jit_gl_texture",
            ""
          ],
          "patching_rect": [
            20.0,
            120.0,
            330.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-903",
          "maxclass": "newobj",
          "text": "route out_name",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            20.0,
            160.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-906",
          "maxclass": "newobj",
          "text": "prepend texture",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            200.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-907",
          "maxclass": "newobj",
          "text": "r draw",
          "numinlets": 0,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            180.0,
            90.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-908",
          "maxclass": "message",
          "text": "getout_name",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            180.0,
            120.0,
            90.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-909",
          "maxclass": "newobj",
          "text": "jit.gl.node vsynth @capture 1 @name #0.pnode @type float32 @adapt 0 @dim 1024 1024 @erase_color 0 0 0 0",
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "jit_gl_texture",
            "",
            ""
          ],
          "patching_rect": [
            400.0,
            300.0,
            400.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-910",
          "maxclass": "newobj",
          "text": "jit.gl.shader vsynth @name #0.ps @file f_particles_points.jxs",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            20.0,
            300.0,
            330.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-911",
          "maxclass": "newobj",
          "text": "jit.gl.gridshape vsynth @shape plane @dim 2 2 @matrixoutput 1 @automatic 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "jit_matrix",
            ""
          ],
          "patching_rect": [
            20.0,
            400.0,
            400.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m0",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 1",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            20.0,
            480.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e0",
          "maxclass": "newobj",
          "text": "expr $i1 > 0",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            700.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p0",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            760.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m1",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            170.0,
            480.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e1",
          "maxclass": "newobj",
          "text": "expr $i1 > 1",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            700.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p1",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            760.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m2",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            320.0,
            480.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e2",
          "maxclass": "newobj",
          "text": "expr $i1 > 2",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            700.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p2",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            760.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m3",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            470.0,
            480.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e3",
          "maxclass": "newobj",
          "text": "expr $i1 > 3",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            700.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p3",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            760.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m4",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            620.0,
            480.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e4",
          "maxclass": "newobj",
          "text": "expr $i1 > 4",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            700.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p4",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            760.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m5",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            770.0,
            480.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e5",
          "maxclass": "newobj",
          "text": "expr $i1 > 5",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            700.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p5",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            760.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m6",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            920.0,
            480.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e6",
          "maxclass": "newobj",
          "text": "expr $i1 > 6",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            700.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p6",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            760.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m7",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            1070.0,
            480.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e7",
          "maxclass": "newobj",
          "text": "expr $i1 > 7",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            700.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p7",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            760.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m8",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            20.0,
            510.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e8",
          "maxclass": "newobj",
          "text": "expr $i1 > 8",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            730.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p8",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            790.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m9",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            170.0,
            510.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e9",
          "maxclass": "newobj",
          "text": "expr $i1 > 9",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            730.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p9",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            790.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m10",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            320.0,
            510.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e10",
          "maxclass": "newobj",
          "text": "expr $i1 > 10",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            730.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p10",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            790.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m11",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            470.0,
            510.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e11",
          "maxclass": "newobj",
          "text": "expr $i1 > 11",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            730.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p11",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            790.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m12",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            620.0,
            510.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e12",
          "maxclass": "newobj",
          "text": "expr $i1 > 12",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            730.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p12",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            790.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m13",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            770.0,
            510.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e13",
          "maxclass": "newobj",
          "text": "expr $i1 > 13",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            730.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p13",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            790.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m14",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            920.0,
            510.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e14",
          "maxclass": "newobj",
          "text": "expr $i1 > 14",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            730.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p14",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            790.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m15",
          "maxclass": "newobj",
          "text": "jit.gl.mesh #0.pnode @draw_mode points @shader #0.ps @blend_enable 1 @blend_mode 1 1 @depth_enable 0 @point_size 2 @color 1 1 1 1 @lighting_enable 0 @enable 0",
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "patching_rect": [
            1070.0,
            510.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e15",
          "maxclass": "newobj",
          "text": "expr $i1 > 15",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            730.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p15",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            790.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-921",
          "maxclass": "newobj",
          "text": "prepend param weight",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            350.0,
            130.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-923",
          "maxclass": "newobj",
          "text": "prepend param resx",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            160.0,
            350.0,
            120.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-928",
          "maxclass": "newobj",
          "text": "prepend param resy",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            160.0,
            380.0,
            120.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-927",
          "maxclass": "newobj",
          "text": "prepend param n",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            290.0,
            350.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-937",
          "maxclass": "newobj",
          "text": "pak 1024 1024",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            440.0,
            320.0,
            90.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-924",
          "maxclass": "message",
          "text": "dim $1 $2",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            440.0,
            350.0,
            70.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-925",
          "maxclass": "message",
          "text": "dim $1 $1, bang",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            520.0,
            350.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-935",
          "maxclass": "newobj",
          "text": "loadbang",
          "numinlets": 0,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "patching_rect": [
            640.0,
            60.0,
            70.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-936",
          "maxclass": "message",
          "text": "r 1024, weight 1, k 1, n 64",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            640.0,
            100.0,
            330.0,
            22.0
          ]
        }
      }
    ],
    "lines": [
      {
        "patchline": {
          "source": [
            "in0",
            0
          ],
          "destination": [
            "obj-920",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            5
          ],
          "destination": [
            "obj-901",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-901",
            1
          ],
          "destination": [
            "obj-903",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-903",
            0
          ],
          "destination": [
            "obj-906",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-907",
            0
          ],
          "destination": [
            "obj-908",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-908",
            0
          ],
          "destination": [
            "obj-901",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-909",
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
            "obj-911",
            0
          ],
          "destination": [
            "obj-m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e0",
            0
          ],
          "destination": [
            "obj-p0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p0",
            0
          ],
          "destination": [
            "obj-m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e1",
            0
          ],
          "destination": [
            "obj-p1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p1",
            0
          ],
          "destination": [
            "obj-m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e2",
            0
          ],
          "destination": [
            "obj-p2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p2",
            0
          ],
          "destination": [
            "obj-m2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e3",
            0
          ],
          "destination": [
            "obj-p3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p3",
            0
          ],
          "destination": [
            "obj-m3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e4",
            0
          ],
          "destination": [
            "obj-p4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p4",
            0
          ],
          "destination": [
            "obj-m4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e5",
            0
          ],
          "destination": [
            "obj-p5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p5",
            0
          ],
          "destination": [
            "obj-m5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e6",
            0
          ],
          "destination": [
            "obj-p6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p6",
            0
          ],
          "destination": [
            "obj-m6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e7",
            0
          ],
          "destination": [
            "obj-p7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p7",
            0
          ],
          "destination": [
            "obj-m7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e8",
            0
          ],
          "destination": [
            "obj-p8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p8",
            0
          ],
          "destination": [
            "obj-m8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m9",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m9",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e9",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e9",
            0
          ],
          "destination": [
            "obj-p9",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p9",
            0
          ],
          "destination": [
            "obj-m9",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e10",
            0
          ],
          "destination": [
            "obj-p10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p10",
            0
          ],
          "destination": [
            "obj-m10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e11",
            0
          ],
          "destination": [
            "obj-p11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p11",
            0
          ],
          "destination": [
            "obj-m11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e12",
            0
          ],
          "destination": [
            "obj-p12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p12",
            0
          ],
          "destination": [
            "obj-m12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e13",
            0
          ],
          "destination": [
            "obj-p13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p13",
            0
          ],
          "destination": [
            "obj-m13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e14",
            0
          ],
          "destination": [
            "obj-p14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p14",
            0
          ],
          "destination": [
            "obj-m14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-911",
            0
          ],
          "destination": [
            "obj-m15",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-906",
            0
          ],
          "destination": [
            "obj-m15",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            3
          ],
          "destination": [
            "obj-e15",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e15",
            0
          ],
          "destination": [
            "obj-p15",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p15",
            0
          ],
          "destination": [
            "obj-m15",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            0
          ],
          "destination": [
            "obj-921",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            1
          ],
          "destination": [
            "obj-923",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            4
          ],
          "destination": [
            "obj-928",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            4
          ],
          "destination": [
            "obj-937",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            1
          ],
          "destination": [
            "obj-937",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-937",
            0
          ],
          "destination": [
            "obj-924",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            2
          ],
          "destination": [
            "obj-927",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-920",
            2
          ],
          "destination": [
            "obj-925",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-921",
            0
          ],
          "destination": [
            "obj-910",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-923",
            0
          ],
          "destination": [
            "obj-910",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-928",
            0
          ],
          "destination": [
            "obj-910",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-927",
            0
          ],
          "destination": [
            "obj-910",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-924",
            0
          ],
          "destination": [
            "obj-909",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-925",
            0
          ],
          "destination": [
            "obj-911",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-935",
            0
          ],
          "destination": [
            "obj-936",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-936",
            0
          ],
          "destination": [
            "obj-920",
            0
          ]
        }
      }
    ]
  }
}