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
      930.0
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
          "text": "Rivalry",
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
          "text": "Two pictures compete for every point: patches flip between them and waves of dominance spread",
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
            272.0
          ],
          "text": "External Control Messages\n\nrivalry [0 – 1]\nadapt [0 – 1]\ncoupling [0 – 1]\nnoise [0 – 1]\nbalance [-1 – 1]\nrate [0 – 60]\nsoft [0 – 1]\ncells [16 – 512]\nmode [0 – 2]\ncolor [0 / 1]\nmix [0 – 100]\nreset",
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
            430.0,
            270.0,
            285.0
          ],
          "text": "Using it\n\nRivalry: blend, then alternate, then stuck.\nAdapt: how soon the winner tires.\nCoupling: speckle to wide waves.\nBalance: favor A or B.\nRate: steps per second; 0 holds.\nSoft: how sharp the patch edges are.\nMode: Pixels, Seamless (patches rebuilt from\nthe mixed gradients, no hard edges) or\nFrequency (the pictures compete bin by bin in\nfrequency, a hybrid; out1 maps frequency).\nColor: Seamless only, per channel or luminance.\nMix: plain picture to full effect.\nReset: a new random start.",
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
            730.0,
            270.0,
            180.0
          ],
          "text": "References\n\nBinocular rivalry and neural competition\nmodels: classical, from model memory.\nThe loop, clock and reset follow f_ca and\nf_sandpile (our own code).\nMore: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_rivalry.md",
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
            675.0,
            420.0,
            130.0
          ],
          "text": "Inlets, both optional\n\n0  picture A (also takes the messages)\n1  picture B\nUnpatched, each is a built-in grating.\nTry two videos or noise textures; a\nbrighter picture wins more often.",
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
          "id": "d-12",
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            338.0,
            24.0,
            230.0,
            80.0
          ],
          "text": "out0 is the picture, out1 the dominance map\n(A white, B black). Let out1 drive a mask,\nwarp or blend module while out0 is the picture.",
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
            940.0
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
          "name": "f_rivalry.maxpat",
          "numinlets": 4,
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
            338.0,
            130.0,
            190.0,
            252.0
          ],
          "viewvisibility": 1,
          "varname": "f_rivalry"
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
          "text": "reset",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            338.0,
            104.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "d-16",
          "maxclass": "message",
          "text": "coupling 0.7",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            398.0,
            104.0,
            90.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "d-17",
          "maxclass": "message",
          "text": "mode 2",
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "patching_rect": [
            498.0,
            104.0,
            80.0,
            22.0
          ]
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
      },
      {
        "patchline": {
          "source": [
            "d-4",
            1
          ],
          "destination": [
            "d-13",
            0
          ]
        }
      },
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
      }
    ],
    "autosave": 0
  }
}