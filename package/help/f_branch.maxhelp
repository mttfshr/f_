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
          "text": "Branch",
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
            56.0
          ],
          "text": "A tree to play with light and by hand; its tips, flow and flash drive other modules",
          "saved_attribute_attributes": {
            "textcolor": {
              "expression": "themecolor.live_control_fg"
            }
          },
          "fontsize": 14.0,
          "varname": "autohelp_top_digest[3]"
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
            140.0,
            270.0,
            262.0
          ],
          "text": "External Control Messages\n\nspeed [0 – 3]\nlinger [0 – 5]\nlevel [0 – 0.9]\ndensity [0.05 – 1]\nwidth [0.3 – 5]\nreach [2 – 60]\ngain [-4 – 4]\nfade [0.05 – 5]\nroot [across 0 – 1] [down 0 – 1]\ncut [across 0 – 1] [down 0 – 1]\ncut\nreplant [across 0 – 1] [down 0 – 1]\nrestart\ntiming [0 / 1]",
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
          "id": "i-1",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            15.0,
            412.0,
            270.0,
            205.0
          ],
          "text": "Using it\n\nWith nothing patched it reaches for two lights of its own. A few bright shapes on a dark ground work best; Level thins a bright picture.\nSpeed and Linger show only when light moves.\ncut alone cuts the trunk, so a beat can drive it.\nGain below 0 runs the flow toward the root.",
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
            622.0,
            270.0,
            155.0
          ],
          "text": "References\n\nSpace colonization growth, written from memory, checked afterward against:\nRunions, Lane, Prusinkiewicz (2007), algorithmicbotany.org/papers/colonization.egwnp2007.pdf\nNo code taken.\n\nhttps://github.com/mttfshr/f_/blob/main/docs/f-reference/f_branch.md",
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
            560.0,
            24.0,
            296.4,
            125.5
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
            560.0,
            156.0,
            290.0,
            26.0
          ],
          "text": "any picture, carried along the branches by f_vf_advect",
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
          "name": "f_branch.maxpat",
          "numinlets": 2,
          "numoutlets": 4,
          "offset": [
            0.0,
            0.0
          ],
          "outlettype": [
            "",
            "",
            "",
            ""
          ],
          "patching_rect": [
            338.0,
            56.0,
            156.0,
            208.0
          ],
          "viewvisibility": 1,
          "varname": "f_branch"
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
            402.0,
            236.0,
            249.0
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
          "id": "d-13",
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
            590.0,
            402.0,
            236.0,
            249.0
          ],
          "viewvisibility": 1
        }
      },
      {
        "box": {
          "id": "d-15",
          "maxclass": "message",
          "text": "root 0.2 0.99",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            338.0,
            24.0,
            72.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "d-16",
          "maxclass": "message",
          "text": "root 0.8 0.99",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            416.0,
            24.0,
            72.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "d-17",
          "maxclass": "message",
          "text": "cut",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            494.0,
            24.0,
            30.0,
            22.0
          ]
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
            338.0,
            272.0,
            210.0,
            110.0
          ],
          "text": "Drag it with root, and cut it with cut.\nTo grow it toward a picture, patch the picture into inlet 1.",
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
          "id": "d-11",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            338.0,
            658.0,
            500.0,
            120.0
          ],
          "text": "Outlets\n\n0  the branches (left preview)\n1  a soft dot at each tip, such as for the force inlet of f_wave_field\n2  vecfield along the branches, from the root (here, into inlet 1 of f_vf_advect; right preview)\n3  flash where a branch has just grown, also for the force inlet of f_wave_field",
          "fontsize": 12.0,
          "bubble": 1
        }
      },
      {
        "box": {
          "id": "d-14",
          "maxclass": "bpatcher",
          "name": "f_vf_advect.maxpat",
          "numinlets": 4,
          "numoutlets": 3,
          "outlettype": [
            "jit_gl_texture",
            "jit_gl_texture",
            "jit_gl_texture"
          ],
          "patching_rect": [
            560.0,
            190.0,
            208.0,
            199.0
          ],
          "bgmode": 1,
          "border": 1,
          "clickthrough": 0,
          "enablehscroll": 0,
          "enablevscroll": 0,
          "lockeddragscroll": 0,
          "lockedsize": 0,
          "offset": [
            0.0,
            0.0
          ],
          "viewvisibility": 1,
          "varname": "f_vf_advect"
        }
      }
    ],
    "lines": [
      {
        "patchline": {
          "source": [
            "d-15",
            0
          ],
          "destination": [
            "d-4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "d-16",
            0
          ],
          "destination": [
            "d-4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "d-17",
            0
          ],
          "destination": [
            "d-4",
            0
          ]
        }
      },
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
      },
      {
        "patchline": {
          "source": [
            "d-4",
            2
          ],
          "destination": [
            "d-14",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "d-3",
            0
          ],
          "destination": [
            "d-14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "d-14",
            0
          ],
          "destination": [
            "d-13",
            0
          ]
        }
      }
    ],
    "autosave": 0
  }
}
