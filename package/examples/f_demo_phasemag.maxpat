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
      34.0,
      100.0,
      1260.0,
      640.0
    ],
    "bglocked": 0,
    "openinpresentation": 0,
    "default_fontsize": 12.0,
    "default_fontface": 0,
    "default_fontname": "Arial",
    "gridonopen": 1,
    "gridsize": [
      15.0,
      15.0
    ],
    "boxes": [
      {
        "box": {
          "bgmode": 1,
          "border": 1,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "obj-5",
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
            26.0,
            22.0,
            79.0,
            316.0
          ],
          "viewvisibility": 1
        }
      },
      {
        "box": {
          "bgmode": 0,
          "border": 0,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "obj-4",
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
            113.0,
            22.0,
            101.0,
            425.0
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
          "id": "obj-2",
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
          "outlettype": [
            ""
          ],
          "patching_rect": [
            800.0,
            150.0,
            96.85526317358028,
            146.5
          ],
          "varname": "vs_render",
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
          "id": "obj-20",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "sources_movie.maxpat",
          "numinlets": 1,
          "numoutlets": 1,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            240.0,
            90.0,
            285.0,
            125.0
          ],
          "viewvisibility": 1,
          "outlettype": [
            "jit_gl_texture"
          ],
          "varname": "src_a"
        }
      },
      {
        "box": {
          "bgmode": 1,
          "border": 1,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "obj-21",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "sources_movie.maxpat",
          "numinlets": 1,
          "numoutlets": 1,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            240.0,
            250.0,
            285.0,
            125.0
          ],
          "viewvisibility": 1,
          "outlettype": [
            "jit_gl_texture"
          ],
          "varname": "src_b"
        }
      },
      {
        "box": {
          "bgmode": 1,
          "border": 0,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "obj-22",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "f_phasemag.maxpat",
          "numinlets": 2,
          "numoutlets": 1,
          "offset": [
            0.0,
            0.0
          ],
          "patching_rect": [
            600.0,
            150.0,
            150.0,
            150.0
          ],
          "viewvisibility": 1,
          "outlettype": [
            "jit_gl_texture"
          ],
          "varname": "f_phasemag"
        }
      },
      {
        "box": {
          "bgmode": 1,
          "border": 1,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "id": "obj-23",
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
          "patching_rect": [
            240.0,
            400.0,
            156.0,
            174.0
          ],
          "viewvisibility": 1,
          "outlettype": [
            "jit_gl_texture"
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
          "id": "obj-24",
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
          "patching_rect": [
            410.0,
            400.0,
            156.0,
            174.0
          ],
          "viewvisibility": 1,
          "outlettype": [
            "jit_gl_texture"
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
          "id": "obj-25",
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
          "patching_rect": [
            600.0,
            330.0,
            156.0,
            174.0
          ],
          "viewvisibility": 1,
          "outlettype": [
            "jit_gl_texture"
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
          "id": "obj-3",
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
            600.0,
            520.0,
            157.0,
            22.0
          ],
          "varname": "vs_output[1]",
          "viewvisibility": 1
        }
      },
      {
        "box": {
          "id": "obj-30",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            240.0,
            14.0,
            700.0,
            22.0
          ],
          "text": "f_phasemag demo: the picture on the lower loader keeps its layout; the upper loader supplies the grain (A's magnitude, B's phase).",
          "fontsize": 14
        }
      },
      {
        "box": {
          "id": "obj-31",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            240.0,
            40.0,
            560.0,
            20.0
          ],
          "text": "1. Drop a texture with grain (gravel, noise, fabric) on the top loader: A, the magnitude donor.",
          "fontsize": 12
        }
      },
      {
        "box": {
          "id": "obj-32",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            240.0,
            62.0,
            760.0,
            20.0
          ],
          "text": "2. Drop a structured picture (portrait, scene) on the lower loader: B, the phase donor. Different pictures give the best swap.",
          "fontsize": 12
        }
      },
      {
        "box": {
          "id": "obj-33",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            240.0,
            218.0,
            980.0,
            20.0
          ],
          "text": "3. Try Window Off (sharper) and Hann (smoother, darker at the edges), Range Mid-gray and Keep mean, and Hybrid 0 to 100.",
          "fontsize": 12
        }
      },
      {
        "box": {
          "id": "obj-34",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            240.0,
            600.0,
            980.0,
            20.0
          ],
          "text": "Result is gray, soft (256 grid). No B connected = B is A. Offline pair used in the S1 tests: scratch/cross_synthesis_s1/inputs/ (gravel, NASA portrait; not in the repo).",
          "fontsize": 12
        }
      },
      {
        "box": {
          "id": "obj-35",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            240.0,
            380.0,
            100.0,
            20.0
          ],
          "text": "A (magnitude)",
          "fontsize": 12
        }
      },
      {
        "box": {
          "id": "obj-36",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            410.0,
            380.0,
            100.0,
            20.0
          ],
          "text": "B (phase)",
          "fontsize": 12
        }
      },
      {
        "box": {
          "id": "obj-37",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            600.0,
            310.0,
            100.0,
            20.0
          ],
          "text": "result",
          "fontsize": 12
        }
      }
    ],
    "lines": [
      {
        "patchline": {
          "destination": [
            "obj-22",
            0
          ],
          "source": [
            "obj-20",
            0
          ]
        }
      },
      {
        "patchline": {
          "destination": [
            "obj-22",
            1
          ],
          "source": [
            "obj-21",
            0
          ]
        }
      },
      {
        "patchline": {
          "destination": [
            "obj-3",
            0
          ],
          "source": [
            "obj-22",
            0
          ]
        }
      },
      {
        "patchline": {
          "destination": [
            "obj-23",
            0
          ],
          "source": [
            "obj-20",
            0
          ]
        }
      },
      {
        "patchline": {
          "destination": [
            "obj-24",
            0
          ],
          "source": [
            "obj-21",
            0
          ]
        }
      },
      {
        "patchline": {
          "destination": [
            "obj-25",
            0
          ],
          "source": [
            "obj-22",
            0
          ]
        }
      }
    ],
    "autosave": 0
  }
}