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
      68.0,
      152.0,
      1260.0,
      700.0
    ],
    "openinpresentation": 0,
    "parameters": {},
    "autosave": 0,
    "boxes": [
      {
        "box": {
          "bgmode": 0,
          "border": 0,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "menu",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "f_modules.maxpat",
          "numinlets": 0,
          "numoutlets": 0,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            153,
            11,
            96,
            420
          ],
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
          "id": "vsmod",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "vs_modules.maxpat",
          "numinlets": 0,
          "numoutlets": 0,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            62,
            11,
            79,
            316
          ],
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
          "id": "render",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "vs_render.maxpat",
          "numinlets": 1,
          "numoutlets": 1,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            1130,
            20,
            96.9,
            146.5
          ],
          "viewvisibility": 1,
          "outlettype": [
            ""
          ],
          "varname": "vs_render"
        }
      },
      {
        "box": {
          "bgmode": 1,
          "border": 1,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "output",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "vs_output.maxpat",
          "numinlets": 1,
          "numoutlets": 0,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            830,
            640,
            157,
            22
          ],
          "viewvisibility": 1,
          "varname": "vs_output[1]"
        }
      },
      {
        "box": {
          "bgmode": 0,
          "border": 0,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "ch",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "f_chladni.maxpat",
          "numinlets": 1,
          "numoutlets": 3,
          "offset": [
            0.0,
            0.0
          ],
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "patching_rect": [
            290,
            60,
            234.5,
            164
          ],
          "varname": "f_chladni",
          "viewvisibility": 1
        }
      },
      {
        "box": {
          "bgmode": 1,
          "border": 0,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "pa",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "f_particles.maxpat",
          "numinlets": 2,
          "numoutlets": 2,
          "offset": [
            0.0,
            0.0
          ],
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "patching_rect": [
            290,
            330,
            200,
            160
          ],
          "varname": "f_particles_sand",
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
          "id": "pva",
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
            510,
            330,
            245,
            183
          ],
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
          "id": "n",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "f_nematic.maxpat",
          "numinlets": 1,
          "numoutlets": 3,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            790,
            60,
            190,
            150
          ],
          "viewvisibility": 1,
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "varname": "f_nematic"
        }
      },
      {
        "box": {
          "bgmode": 1,
          "border": 1,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "c",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "f_cores.maxpat",
          "numinlets": 1,
          "numoutlets": 2,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            790,
            230,
            190,
            120
          ],
          "viewvisibility": 1,
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "varname": "f_cores"
        }
      },
      {
        "box": {
          "bgmode": 1,
          "border": 1,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "s",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "f_vf_stamp.maxpat",
          "numinlets": 2,
          "numoutlets": 2,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            1000,
            60,
            190,
            232
          ],
          "viewvisibility": 1,
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "varname": "f_vf_stamp"
        }
      },
      {
        "box": {
          "bgmode": 1,
          "border": 1,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "f",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "f_vf_fluid.maxpat",
          "numinlets": 1,
          "numoutlets": 1,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            1000,
            310,
            190,
            122
          ],
          "viewvisibility": 1,
          "outlettype": [
            "jit_gl_texture"
          ],
          "varname": "f_vf_fluid"
        }
      },
      {
        "box": {
          "bgmode": 1,
          "border": 0,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "pb",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "f_particles.maxpat",
          "numinlets": 2,
          "numoutlets": 2,
          "offset": [
            0.0,
            0.0
          ],
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "patching_rect": [
            790,
            440,
            200,
            160
          ],
          "varname": "f_particles_tracer",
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
          "id": "pvb",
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
            1000,
            440,
            245,
            183
          ],
          "viewvisibility": 1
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
            290,
            10,
            60,
            22
          ],
          "text": "loadbang"
        }
      },
      {
        "box": {
          "id": "mn",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            290,
            235,
            60,
            22
          ],
          "text": "note 60"
        }
      },
      {
        "box": {
          "id": "mp",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            290,
            290,
            80,
            22
          ],
          "text": "push_mode 1"
        }
      },
      {
        "box": {
          "id": "lb2",
          "maxclass": "newobj",
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "patching_rect": [
            1000,
            10,
            60,
            22
          ],
          "text": "loadbang"
        }
      },
      {
        "box": {
          "id": "m",
          "maxclass": "message",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            1000,
            35,
            50,
            22
          ],
          "text": "stamp 1"
        }
      },
      {
        "box": {
          "id": "t1",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            360,
            10,
            420,
            34
          ],
          "text": "f_particles demo: sand on a Chladni figure (left) and tracers in a flow (right); two instances",
          "fontname": "Ableton Sans Light",
          "fontsize": 13.0
        }
      },
      {
        "box": {
          "id": "t2",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            290,
            500,
            215,
            110
          ],
          "text": "Sand: f_chladni out 2 (third outlet) into f_particles inlet 1, Push = Descend. Keep f_chladni Gain at 0.5 or lower. Change the note to move the sand. The panel menu may still read Field: the load message sets Descend.",
          "fontname": "Ableton Sans Light",
          "fontsize": 13.0
        }
      },
      {
        "box": {
          "id": "t3",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            790,
            610,
            340,
            80
          ],
          "text": "Tracers: the f_cores demo flow (f_nematic cores stamped into f_vf_fluid) into f_particles inlet 1, Push = Field. Raise Respawn to keep it lively.",
          "fontname": "Ableton Sans Light",
          "fontsize": 13.0
        }
      },
      {
        "box": {
          "id": "t4",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            290,
            620,
            300,
            50
          ],
          "text": "Draft, built offline 2026-11-30, not opened in Max.",
          "fontname": "Ableton Sans Light",
          "fontsize": 13.0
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
            "mn",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mn",
            0
          ],
          "destination": [
            "ch",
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
            "mp",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mp",
            0
          ],
          "destination": [
            "pa",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ch",
            2
          ],
          "destination": [
            "pa",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pa",
            0
          ],
          "destination": [
            "output",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pa",
            0
          ],
          "destination": [
            "pva",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "n",
            1
          ],
          "destination": [
            "c",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c",
            0
          ],
          "destination": [
            "s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lb2",
            0
          ],
          "destination": [
            "m",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "m",
            0
          ],
          "destination": [
            "s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s",
            1
          ],
          "destination": [
            "f",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "f",
            0
          ],
          "destination": [
            "pb",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pb",
            0
          ],
          "destination": [
            "pvb",
            0
          ]
        }
      }
    ]
  }
}