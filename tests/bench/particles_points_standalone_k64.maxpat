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
          "id": "obj-m16",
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
            540.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e16",
          "maxclass": "newobj",
          "text": "expr $i1 > 16",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            760.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p16",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            820.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m17",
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
            540.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e17",
          "maxclass": "newobj",
          "text": "expr $i1 > 17",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            760.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p17",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            820.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m18",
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
            540.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e18",
          "maxclass": "newobj",
          "text": "expr $i1 > 18",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            760.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p18",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            820.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m19",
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
            540.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e19",
          "maxclass": "newobj",
          "text": "expr $i1 > 19",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            760.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p19",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            820.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m20",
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
            540.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e20",
          "maxclass": "newobj",
          "text": "expr $i1 > 20",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            760.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p20",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            820.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m21",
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
            540.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e21",
          "maxclass": "newobj",
          "text": "expr $i1 > 21",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            760.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p21",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            820.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m22",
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
            540.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e22",
          "maxclass": "newobj",
          "text": "expr $i1 > 22",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            760.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p22",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            820.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m23",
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
            540.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e23",
          "maxclass": "newobj",
          "text": "expr $i1 > 23",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            760.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p23",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            820.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m24",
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
            570.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e24",
          "maxclass": "newobj",
          "text": "expr $i1 > 24",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            790.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p24",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            850.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m25",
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
            570.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e25",
          "maxclass": "newobj",
          "text": "expr $i1 > 25",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            790.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p25",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            850.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m26",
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
            570.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e26",
          "maxclass": "newobj",
          "text": "expr $i1 > 26",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            790.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p26",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            850.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m27",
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
            570.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e27",
          "maxclass": "newobj",
          "text": "expr $i1 > 27",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            790.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p27",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            850.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m28",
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
            570.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e28",
          "maxclass": "newobj",
          "text": "expr $i1 > 28",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            790.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p28",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            850.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m29",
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
            570.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e29",
          "maxclass": "newobj",
          "text": "expr $i1 > 29",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            790.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p29",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            850.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m30",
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
            570.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e30",
          "maxclass": "newobj",
          "text": "expr $i1 > 30",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            790.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p30",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            850.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m31",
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
            570.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e31",
          "maxclass": "newobj",
          "text": "expr $i1 > 31",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            790.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p31",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            850.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m32",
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
            600.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e32",
          "maxclass": "newobj",
          "text": "expr $i1 > 32",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            820.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p32",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            880.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m33",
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
            600.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e33",
          "maxclass": "newobj",
          "text": "expr $i1 > 33",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            820.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p33",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            880.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m34",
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
            600.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e34",
          "maxclass": "newobj",
          "text": "expr $i1 > 34",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            820.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p34",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            880.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m35",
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
            600.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e35",
          "maxclass": "newobj",
          "text": "expr $i1 > 35",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            820.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p35",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            880.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m36",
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
            600.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e36",
          "maxclass": "newobj",
          "text": "expr $i1 > 36",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            820.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p36",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            880.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m37",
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
            600.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e37",
          "maxclass": "newobj",
          "text": "expr $i1 > 37",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            820.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p37",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            880.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m38",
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
            600.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e38",
          "maxclass": "newobj",
          "text": "expr $i1 > 38",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            820.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p38",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            880.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m39",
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
            600.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e39",
          "maxclass": "newobj",
          "text": "expr $i1 > 39",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            820.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p39",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            880.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m40",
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
            630.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e40",
          "maxclass": "newobj",
          "text": "expr $i1 > 40",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            850.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p40",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            910.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m41",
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
            630.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e41",
          "maxclass": "newobj",
          "text": "expr $i1 > 41",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            850.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p41",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            910.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m42",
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
            630.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e42",
          "maxclass": "newobj",
          "text": "expr $i1 > 42",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            850.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p42",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            910.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m43",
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
            630.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e43",
          "maxclass": "newobj",
          "text": "expr $i1 > 43",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            850.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p43",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            910.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m44",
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
            630.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e44",
          "maxclass": "newobj",
          "text": "expr $i1 > 44",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            850.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p44",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            910.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m45",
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
            630.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e45",
          "maxclass": "newobj",
          "text": "expr $i1 > 45",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            850.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p45",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            910.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m46",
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
            630.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e46",
          "maxclass": "newobj",
          "text": "expr $i1 > 46",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            850.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p46",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            910.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m47",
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
            630.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e47",
          "maxclass": "newobj",
          "text": "expr $i1 > 47",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            850.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p47",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            910.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m48",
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
            660.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e48",
          "maxclass": "newobj",
          "text": "expr $i1 > 48",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            880.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p48",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            940.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m49",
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
            660.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e49",
          "maxclass": "newobj",
          "text": "expr $i1 > 49",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            880.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p49",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            940.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m50",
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
            660.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e50",
          "maxclass": "newobj",
          "text": "expr $i1 > 50",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            880.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p50",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            940.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m51",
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
            660.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e51",
          "maxclass": "newobj",
          "text": "expr $i1 > 51",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            880.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p51",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            940.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m52",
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
            660.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e52",
          "maxclass": "newobj",
          "text": "expr $i1 > 52",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            880.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p52",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            940.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m53",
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
            660.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e53",
          "maxclass": "newobj",
          "text": "expr $i1 > 53",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            880.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p53",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            940.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m54",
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
            660.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e54",
          "maxclass": "newobj",
          "text": "expr $i1 > 54",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            880.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p54",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            940.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m55",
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
            660.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e55",
          "maxclass": "newobj",
          "text": "expr $i1 > 55",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            880.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p55",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            940.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m56",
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
            690.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e56",
          "maxclass": "newobj",
          "text": "expr $i1 > 56",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            910.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p56",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            20.0,
            970.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m57",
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
            690.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e57",
          "maxclass": "newobj",
          "text": "expr $i1 > 57",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            910.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p57",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            170.0,
            970.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m58",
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
            690.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e58",
          "maxclass": "newobj",
          "text": "expr $i1 > 58",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            910.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p58",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            320.0,
            970.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m59",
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
            690.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e59",
          "maxclass": "newobj",
          "text": "expr $i1 > 59",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            910.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p59",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            470.0,
            970.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m60",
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
            690.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e60",
          "maxclass": "newobj",
          "text": "expr $i1 > 60",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            910.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p60",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            620.0,
            970.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m61",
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
            690.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e61",
          "maxclass": "newobj",
          "text": "expr $i1 > 61",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            910.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p61",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            770.0,
            970.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m62",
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
            690.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e62",
          "maxclass": "newobj",
          "text": "expr $i1 > 62",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            910.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p62",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            920.0,
            970.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-m63",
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
            690.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-e63",
          "maxclass": "newobj",
          "text": "expr $i1 > 63",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            910.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "obj-p63",
          "maxclass": "newobj",
          "text": "prepend enable",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1070.0,
            970.0,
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
            "obj-911",
            0
          ],
          "destination": [
            "obj-m16",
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
            "obj-m16",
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
            "obj-e16",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e16",
            0
          ],
          "destination": [
            "obj-p16",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p16",
            0
          ],
          "destination": [
            "obj-m16",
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
            "obj-m17",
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
            "obj-m17",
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
            "obj-e17",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e17",
            0
          ],
          "destination": [
            "obj-p17",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p17",
            0
          ],
          "destination": [
            "obj-m17",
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
            "obj-m18",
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
            "obj-m18",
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
            "obj-e18",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e18",
            0
          ],
          "destination": [
            "obj-p18",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p18",
            0
          ],
          "destination": [
            "obj-m18",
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
            "obj-m19",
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
            "obj-m19",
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
            "obj-e19",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e19",
            0
          ],
          "destination": [
            "obj-p19",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p19",
            0
          ],
          "destination": [
            "obj-m19",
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
            "obj-m20",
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
            "obj-m20",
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
            "obj-e20",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e20",
            0
          ],
          "destination": [
            "obj-p20",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p20",
            0
          ],
          "destination": [
            "obj-m20",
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
            "obj-m21",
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
            "obj-m21",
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
            "obj-e21",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e21",
            0
          ],
          "destination": [
            "obj-p21",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p21",
            0
          ],
          "destination": [
            "obj-m21",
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
            "obj-m22",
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
            "obj-m22",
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
            "obj-e22",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e22",
            0
          ],
          "destination": [
            "obj-p22",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p22",
            0
          ],
          "destination": [
            "obj-m22",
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
            "obj-m23",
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
            "obj-m23",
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
            "obj-e23",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e23",
            0
          ],
          "destination": [
            "obj-p23",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p23",
            0
          ],
          "destination": [
            "obj-m23",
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
            "obj-m24",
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
            "obj-m24",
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
            "obj-e24",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e24",
            0
          ],
          "destination": [
            "obj-p24",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p24",
            0
          ],
          "destination": [
            "obj-m24",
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
            "obj-m25",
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
            "obj-m25",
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
            "obj-e25",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e25",
            0
          ],
          "destination": [
            "obj-p25",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p25",
            0
          ],
          "destination": [
            "obj-m25",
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
            "obj-m26",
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
            "obj-m26",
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
            "obj-e26",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e26",
            0
          ],
          "destination": [
            "obj-p26",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p26",
            0
          ],
          "destination": [
            "obj-m26",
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
            "obj-m27",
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
            "obj-m27",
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
            "obj-e27",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e27",
            0
          ],
          "destination": [
            "obj-p27",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p27",
            0
          ],
          "destination": [
            "obj-m27",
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
            "obj-m28",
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
            "obj-m28",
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
            "obj-e28",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e28",
            0
          ],
          "destination": [
            "obj-p28",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p28",
            0
          ],
          "destination": [
            "obj-m28",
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
            "obj-m29",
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
            "obj-m29",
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
            "obj-e29",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e29",
            0
          ],
          "destination": [
            "obj-p29",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p29",
            0
          ],
          "destination": [
            "obj-m29",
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
            "obj-m30",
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
            "obj-m30",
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
            "obj-e30",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e30",
            0
          ],
          "destination": [
            "obj-p30",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p30",
            0
          ],
          "destination": [
            "obj-m30",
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
            "obj-m31",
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
            "obj-m31",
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
            "obj-e31",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e31",
            0
          ],
          "destination": [
            "obj-p31",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p31",
            0
          ],
          "destination": [
            "obj-m31",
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
            "obj-m32",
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
            "obj-m32",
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
            "obj-e32",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e32",
            0
          ],
          "destination": [
            "obj-p32",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p32",
            0
          ],
          "destination": [
            "obj-m32",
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
            "obj-m33",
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
            "obj-m33",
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
            "obj-e33",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e33",
            0
          ],
          "destination": [
            "obj-p33",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p33",
            0
          ],
          "destination": [
            "obj-m33",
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
            "obj-m34",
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
            "obj-m34",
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
            "obj-e34",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e34",
            0
          ],
          "destination": [
            "obj-p34",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p34",
            0
          ],
          "destination": [
            "obj-m34",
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
            "obj-m35",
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
            "obj-m35",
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
            "obj-e35",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e35",
            0
          ],
          "destination": [
            "obj-p35",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p35",
            0
          ],
          "destination": [
            "obj-m35",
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
            "obj-m36",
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
            "obj-m36",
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
            "obj-e36",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e36",
            0
          ],
          "destination": [
            "obj-p36",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p36",
            0
          ],
          "destination": [
            "obj-m36",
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
            "obj-m37",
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
            "obj-m37",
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
            "obj-e37",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e37",
            0
          ],
          "destination": [
            "obj-p37",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p37",
            0
          ],
          "destination": [
            "obj-m37",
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
            "obj-m38",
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
            "obj-m38",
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
            "obj-e38",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e38",
            0
          ],
          "destination": [
            "obj-p38",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p38",
            0
          ],
          "destination": [
            "obj-m38",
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
            "obj-m39",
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
            "obj-m39",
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
            "obj-e39",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e39",
            0
          ],
          "destination": [
            "obj-p39",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p39",
            0
          ],
          "destination": [
            "obj-m39",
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
            "obj-m40",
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
            "obj-m40",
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
            "obj-e40",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e40",
            0
          ],
          "destination": [
            "obj-p40",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p40",
            0
          ],
          "destination": [
            "obj-m40",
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
            "obj-m41",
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
            "obj-m41",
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
            "obj-e41",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e41",
            0
          ],
          "destination": [
            "obj-p41",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p41",
            0
          ],
          "destination": [
            "obj-m41",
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
            "obj-m42",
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
            "obj-m42",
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
            "obj-e42",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e42",
            0
          ],
          "destination": [
            "obj-p42",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p42",
            0
          ],
          "destination": [
            "obj-m42",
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
            "obj-m43",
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
            "obj-m43",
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
            "obj-e43",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e43",
            0
          ],
          "destination": [
            "obj-p43",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p43",
            0
          ],
          "destination": [
            "obj-m43",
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
            "obj-m44",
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
            "obj-m44",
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
            "obj-e44",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e44",
            0
          ],
          "destination": [
            "obj-p44",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p44",
            0
          ],
          "destination": [
            "obj-m44",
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
            "obj-m45",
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
            "obj-m45",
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
            "obj-e45",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e45",
            0
          ],
          "destination": [
            "obj-p45",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p45",
            0
          ],
          "destination": [
            "obj-m45",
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
            "obj-m46",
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
            "obj-m46",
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
            "obj-e46",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e46",
            0
          ],
          "destination": [
            "obj-p46",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p46",
            0
          ],
          "destination": [
            "obj-m46",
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
            "obj-m47",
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
            "obj-m47",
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
            "obj-e47",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e47",
            0
          ],
          "destination": [
            "obj-p47",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p47",
            0
          ],
          "destination": [
            "obj-m47",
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
            "obj-m48",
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
            "obj-m48",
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
            "obj-e48",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e48",
            0
          ],
          "destination": [
            "obj-p48",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p48",
            0
          ],
          "destination": [
            "obj-m48",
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
            "obj-m49",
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
            "obj-m49",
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
            "obj-e49",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e49",
            0
          ],
          "destination": [
            "obj-p49",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p49",
            0
          ],
          "destination": [
            "obj-m49",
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
            "obj-m50",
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
            "obj-m50",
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
            "obj-e50",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e50",
            0
          ],
          "destination": [
            "obj-p50",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p50",
            0
          ],
          "destination": [
            "obj-m50",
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
            "obj-m51",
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
            "obj-m51",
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
            "obj-e51",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e51",
            0
          ],
          "destination": [
            "obj-p51",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p51",
            0
          ],
          "destination": [
            "obj-m51",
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
            "obj-m52",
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
            "obj-m52",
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
            "obj-e52",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e52",
            0
          ],
          "destination": [
            "obj-p52",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p52",
            0
          ],
          "destination": [
            "obj-m52",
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
            "obj-m53",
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
            "obj-m53",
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
            "obj-e53",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e53",
            0
          ],
          "destination": [
            "obj-p53",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p53",
            0
          ],
          "destination": [
            "obj-m53",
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
            "obj-m54",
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
            "obj-m54",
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
            "obj-e54",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e54",
            0
          ],
          "destination": [
            "obj-p54",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p54",
            0
          ],
          "destination": [
            "obj-m54",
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
            "obj-m55",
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
            "obj-m55",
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
            "obj-e55",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e55",
            0
          ],
          "destination": [
            "obj-p55",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p55",
            0
          ],
          "destination": [
            "obj-m55",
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
            "obj-m56",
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
            "obj-m56",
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
            "obj-e56",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e56",
            0
          ],
          "destination": [
            "obj-p56",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p56",
            0
          ],
          "destination": [
            "obj-m56",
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
            "obj-m57",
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
            "obj-m57",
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
            "obj-e57",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e57",
            0
          ],
          "destination": [
            "obj-p57",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p57",
            0
          ],
          "destination": [
            "obj-m57",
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
            "obj-m58",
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
            "obj-m58",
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
            "obj-e58",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e58",
            0
          ],
          "destination": [
            "obj-p58",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p58",
            0
          ],
          "destination": [
            "obj-m58",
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
            "obj-m59",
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
            "obj-m59",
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
            "obj-e59",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e59",
            0
          ],
          "destination": [
            "obj-p59",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p59",
            0
          ],
          "destination": [
            "obj-m59",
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
            "obj-m60",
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
            "obj-m60",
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
            "obj-e60",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e60",
            0
          ],
          "destination": [
            "obj-p60",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p60",
            0
          ],
          "destination": [
            "obj-m60",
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
            "obj-m61",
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
            "obj-m61",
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
            "obj-e61",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e61",
            0
          ],
          "destination": [
            "obj-p61",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p61",
            0
          ],
          "destination": [
            "obj-m61",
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
            "obj-m62",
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
            "obj-m62",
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
            "obj-e62",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e62",
            0
          ],
          "destination": [
            "obj-p62",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p62",
            0
          ],
          "destination": [
            "obj-m62",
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
            "obj-m63",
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
            "obj-m63",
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
            "obj-e63",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-e63",
            0
          ],
          "destination": [
            "obj-p63",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "obj-p63",
            0
          ],
          "destination": [
            "obj-m63",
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