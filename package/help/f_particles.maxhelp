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
          "fontsize": 36.0,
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
          "saved_attribute_attributes": {
            "textcolor": {
              "expression": "themecolor.live_control_fg"
            }
          },
          "text": "Particles",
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
          "fontsize": 14.0,
          "id": "h-2",
          "linecount": 1,
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            15.0,
            75.0,
            270.0,
            40.0
          ],
          "saved_attribute_attributes": {
            "textcolor": {
              "expression": "themecolor.live_control_fg"
            }
          },
          "text": "A persistent crowd of dots, pushed by a field: sand on a Chladni figure, or tracers in a flow",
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
          "linecount": 7,
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            15.0,
            150.0,
            270.0,
            250.0
          ],
          "saved_attribute_attributes": {
            "textcolor": {
              "expression": "themecolor.live_control_fg"
            }
          },
          "text": "External Control Messages\n\nspeed_pct [0.0 – 2.0]\nrespawn_pct [0.0 – 20.0]\ninertia [0.0 – 0.99]\nease [0.0 – 1.0]\ngain [0.0 – 4.0]\nexpo [0.3 – 1.5]\nmix_pct [0.0 – 100.0]\nsize [0 – 4]\nhardness [0.0 – 1.0]\nthresh [0.0 – 0.95]\npush_mode [0 – 2]  (Field, Descend, Ascend)\nreset [bang]",
          "textjustification": 0
        }
      },
      {
        "box": {
          "fontname": "Ableton Sans Light",
          "fontsize": 12.0,
          "id": "r-1",
          "linecount": 23,
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            15.0,
            430.0,
            270.0,
            300.0
          ],
          "text": "References\n\nScene follows f_caustic, after Vsynth's vs_xyz_disp.\nFull provenance: https://github.com/mttfshr/f_/blob/main/docs/f-reference/f_particles.md\n\nThe scatter and the exposure curve follow\nf_caustic (see its help and docs).\n\nInertia is an exponential moving average of\nthe target velocity: a standard smoothing,\nnot a spring.\n\nThe seed positions (a shuffled jittered grid)\nwere made for this module.\n\nNo outside source was consulted."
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
            23.75,
            296.4,
            125.5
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
          "id": "d-4",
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
            338.0,
            250.0,
            200.0,
            160.0
          ],
          "varname": "f_particles",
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
            430.0,
            236.0,
            249.0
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
          "bubble": 1,
          "fontface": 0,
          "fontname": "Ableton Sans Light",
          "fontsize": 12.0,
          "id": "d-9",
          "linecount": 6,
          "maxclass": "comment",
          "numinlets": 1,
          "numoutlets": 0,
          "patching_rect": [
            338.0,
            152,
            296.0,
            96
          ],
          "text": "Field (second inlet), by Push mode:\nField: a vecfield, e.g. f_vf_fluid.\nDescend: a scalar in R, e.g. f_chladni outlet 2\n(Gain 0.5 or lower). Ascend: toward the brighter.\nHere vs_sources_main feeds it: set Push to Descend or Ascend. Unplugged, the layer is silent."
        }
      }
    ],
    "lines": [
      {
        "patchline": {
          "destination": [
            "d-4",
            1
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
    "parameters": {
      "d-4::obj-20": [
        "mix_pct",
        "mix_pct",
        0
      ],
      "d-4::obj-23": [
        "gain",
        "gain",
        0
      ],
      "d-4::obj-26": [
        "scale",
        "scale",
        0
      ],
      "d-4::obj-29": [
        "softness",
        "softness",
        0
      ],
      "d-4::obj-32": [
        "color_shift",
        "color_shift",
        0
      ],
      "inherited_shortname": 1
    },
    "autosave": 0
  }
}