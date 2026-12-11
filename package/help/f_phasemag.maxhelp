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
          "text": "Phase Mag",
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
            15.0,
            75.0,
            270.0,
            40.0
          ],
          "text": "Magnitude of one picture with the phase of another: B's layout, A's grain",
          "saved_attribute_attributes": {
            "textcolor": {
              "expression": "themecolor.live_control_fg"
            }
          },
          "fontsize": 14.0,
          "varname": "autohelp_top_digest[3]",
          "linecount": 2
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
            150.0,
            270.0,
            122.0
          ],
          "text": "External Control Messages\n\nhybrid_pct [0 – 100]\nwindow [0 / 1]\nout_range [0 / 1]\ngain [0.0 – 32.0]\nmix [0 – 100]",
          "saved_attribute_attributes": {
            "textcolor": {
              "expression": "themecolor.live_control_fg"
            }
          },
          "linecount": 7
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
            15.0,
            290.0,
            270.0,
            262.0
          ],
          "text": "Inlets and outlets\n\nIn 0: A, the magnitude donor: the grain. Also the dry picture for Mix and the bypass output.\nIn 1 (optional): B, the phase donor: the layout. Empty: B is A.\nOut 0: the swapped picture, gray. It runs on a 256 by 256 grid, so it is soft.\nWorks best with a structured picture on In 1 (a face, a scene) and a grainy texture on In 0. Noise as B gives no layout.\nHybrid 100 trades the two roles.\n\nIn a chain: feed In 1 from a camera or movie. In 0 can be any grainy texture; f_ks, a self-sustaining pattern, would be a living grain (not tried). Out 0 is gray: f_blend in Luminosity mode can put In 1's color back under the swapped picture (not tried).",
          "saved_attribute_attributes": {
            "textcolor": {
              "expression": "themecolor.live_control_fg"
            }
          },
          "linecount": 17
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
            566.0,
            270.0,
            185.0
          ],
          "text": "References\n\nPhase carries where things are, magnitude how much of each frequency: Oppenheim and Lim (1981), \"The importance of phase in signals\", Proc. IEEE 69(5). Cited from the idea note, not re-read.\nHann window: standard.\nThe per-bin mix without atan2 was designed in development.\nThe transform stages are the library's direct sum, copied from f_vf_fluid.\n\nSee docs/f-reference/f_phasemag.md",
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
            0.0,
            -2.0,
            303.0,
            765.0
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
          "id": "d-3",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "vs_sources_main.maxpat",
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
            296.0,
            126.0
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
          "id": "d-3b",
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "maxclass": "bpatcher",
          "name": "vs_sources_main.maxpat",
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
            176.0,
            296.0,
            126.0
          ],
          "viewvisibility": 1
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
            352.0,
            152.0,
            200.0,
            24.0
          ],
          "text": "A: magnitude (grain)",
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
          "id": "d-9b",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            352.0,
            304.0,
            200.0,
            24.0
          ],
          "text": "B: phase (layout)",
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
          "id": "d-4",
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
          "outlettype": [
            "jit_gl_texture"
          ],
          "patching_rect": [
            338.0,
            335.0,
            191.0,
            150.0
          ],
          "viewvisibility": 1,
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
            505.0,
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
          "destination": [
            "d-4",
            0
          ],
          "source": [
            "d-3",
            0
          ]
        }
      },
      {
        "patchline": {
          "destination": [
            "d-4",
            1
          ],
          "source": [
            "d-3b",
            0
          ]
        }
      },
      {
        "patchline": {
          "destination": [
            "d-5",
            0
          ],
          "source": [
            "d-4",
            0
          ]
        }
      }
    ],
    "autosave": 0
  }
}