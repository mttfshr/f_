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
        "rect": [ 94.0, 95.0, 1505.0, 921.0 ],
        "boxes": [
            {
                "box": {
                    "bgmode": 1,
                    "border": 0,
                    "clickthrough": 0,
                    "enablehscroll": 0,
                    "enablevscroll": 0,
                    "id": "obj-116",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_pendulum_lfo.maxpat",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "" ],
                    "patching_rect": [ 1698.0, 1338.0, 330.0, 146.0 ],
                    "varname": "f_pendulum_lfo",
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
                    "id": "obj-115",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_lfo.maxpat",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "float" ],
                    "patching_rect": [ 1698.0, 1175.0, 330.0, 156.0 ],
                    "varname": "f_lfo",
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
                    "id": "obj-112",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_engrave.maxpat",
                    "numinlets": 2,
                    "numoutlets": 4,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 1486.0, 1340.0, 190.0, 289.0 ],
                    "varname": "f_engrave",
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
                    "id": "obj-106",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_particles.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 742.0, 1530.0, 200.0, 199.0 ],
                    "varname": "f_particles",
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
                    "id": "obj-104",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_erode.maxpat",
                    "numinlets": 4,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 664.0, 1377.0, 196.0, 133.0 ],
                    "varname": "f_vf_erode[1]",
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
                    "id": "obj-103",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_a_purr.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "signal", "signal" ],
                    "patching_rect": [ 50.0, 1504.0, 330.0, 416.0 ],
                    "varname": "f_a_purr",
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
                    "id": "obj-102",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_a_ripple.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "signal" ],
                    "patching_rect": [ 397.0, 1537.0, 330.0, 260.0 ],
                    "varname": "f_a_ripple",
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
                    "id": "obj-101",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_gs.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 762.0, 480.0, 158.0, 192.0 ],
                    "varname": "f_gs",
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
                    "id": "obj-100",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_lbm.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 561.0, 629.0, 197.0, 218.0 ],
                    "varname": "f_vf_lbm[1]",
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
                    "id": "obj-99",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_vortex.maxpat",
                    "numinlets": 5,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 931.5, 480.0, 196.0, 322.0 ],
                    "varname": "f_vf_vortex[1]",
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
                    "id": "obj-95",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_timemap.maxpat",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 890.0, 1271.0, 150.0, 170.0 ],
                    "varname": "f_timemap",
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
                    "id": "obj-86",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_stamp.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 462.0, 1186.0, 190.0, 340.0 ],
                    "varname": "f_vf_stamp[1]",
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
                    "id": "obj-83",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_blend.maxpat",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1259.0, 1167.0, 192.0, 234.83333882689476 ],
                    "varname": "f_blend",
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
                    "id": "obj-51",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_channel_grader.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1100.0, 1156.25, 153.0, 297.0 ],
                    "varname": "f_channel_grader[1]",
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
                    "id": "obj-4",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_crossover.maxpat",
                    "numinlets": 1,
                    "numoutlets": 4,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 249.0, 1224.75, 191.5, 262.5 ],
                    "varname": "f_crossover",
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
                    "id": "obj-3",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_resonate.maxpat",
                    "numinlets": 4,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 36.0, 1181.0, 193.0, 286.0 ],
                    "varname": "f_vf_resonate",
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
                    "id": "obj-2",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_dynamics.maxpat",
                    "numinlets": 2,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 656.6666678190231, 1057.0, 198.0, 274.0 ],
                    "varname": "f_dynamics",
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
                    "id": "obj-78",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_util_vary.maxpat",
                    "numinlets": 2,
                    "numoutlets": 8,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "", "", "", "", "", "", "", "" ],
                    "patching_rect": [ 2032.0, 306.375, 372.0, 488.0 ],
                    "varname": "f_util_vary",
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
                    "id": "obj-77",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_stamp.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 1829.0, 932.0, 190.0, 232.0 ],
                    "varname": "f_vf_stamp",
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
                    "id": "obj-76",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_tf_axisflow.maxpat",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1615.0, 873.0, 158.0, 220.625 ],
                    "varname": "f_tf_axisflow",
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
                    "id": "obj-75",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_tf_hatch.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 1400.0, 913.0, 194.0, 153.0 ],
                    "varname": "f_tf_hatch",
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
                    "id": "obj-71",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_tf_glyph.maxpat",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 2065.0, 849.0, 197.0, 156.0 ],
                    "varname": "f_tf_glyph",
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
                    "id": "obj-70",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_tf_aniso_blur.maxpat",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1801.0, 632.0, 193.0, 146.0 ],
                    "varname": "f_tf_aniso_blur",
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
                    "id": "obj-69",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_tf_sharpen.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1831.0, 515.0, 158.0, 102.0 ],
                    "varname": "f_tf_sharpen",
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
                    "id": "obj-62",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_tf_smooth.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1831.0, 414.0, 154.0, 97.0 ],
                    "varname": "f_tf_smooth",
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
                    "id": "obj-59",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_tf_tensormap.maxpat",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 1831.0, 306.375, 154.0, 101.5 ],
                    "varname": "f_tf_tensormap",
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
                    "id": "obj-55",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_prism.maxpat",
                    "numinlets": 4,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 1182.0, 1478.5, 197.0, 159.0 ],
                    "varname": "f_vf_prism",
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
                    "id": "obj-54",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_glow.maxpat",
                    "numinlets": 3,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 987.0, 1478.0, 186.0, 160.0 ],
                    "varname": "f_vf_glow",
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
                    "id": "obj-52",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_chroma.maxpat",
                    "numinlets": 4,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 890.0, 1076.0, 190.0, 180.0 ],
                    "varname": "f_vf_chroma",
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
                    "id": "obj-50",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_wave_field.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 1821.0, 24.0, 188.0, 261.0 ],
                    "varname": "f_wave_field",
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
                    "id": "obj-49",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_vorticity.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 697.0, 241.0, 144.0, 99.0 ],
                    "varname": "f_vf_vorticity",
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
                    "id": "obj-48",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_repulse.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1480.0, 1156.25, 168.0, 159.0 ],
                    "varname": "f_vf_repulse",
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
                    "id": "obj-46",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_lk.maxpat",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 1583.0, 528.875, 195.0, 163.5 ],
                    "varname": "f_vf_lk",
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
                    "id": "obj-45",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_lbm.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1589.0, 411.5, 197.0, 110.0 ],
                    "varname": "f_vf_lbm",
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
                    "id": "obj-43",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_fluid.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1607.0, 208.0, 195.0, 154.0 ],
                    "varname": "f_vf_fluid",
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
                    "id": "obj-42",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_flow.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1314.0, 262.0, 155.0, 167.0 ],
                    "varname": "f_vf_flow",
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
                    "id": "obj-41",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_ch.maxpat",
                    "numinlets": 3,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 1583.0, -14.0, 195.0, 202.0 ],
                    "varname": "f_vf_ch",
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
                    "id": "obj-40",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_separate.maxpat",
                    "numinlets": 1,
                    "numoutlets": 4,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 340.0, 1057.0, 300.0, 118.0 ],
                    "varname": "f_separate",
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
                    "id": "obj-39",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_halftone.maxpat",
                    "numinlets": 4,
                    "numoutlets": 4,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 36.0, 966.0, 295.0, 180.0 ],
                    "varname": "f_halftone",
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
                    "id": "obj-37",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_sirds.maxpat",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1177.5, 875.0, 190.0, 130.0 ],
                    "varname": "f_sirds",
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
                    "id": "obj-35",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_poincare.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 256.0, 521.0, 212.0, 90.0 ],
                    "varname": "f_poincare",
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
                    "id": "obj-34",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_ngon.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 330.0416753143072, 385.0, 154.0, 125.0 ],
                    "varname": "f_ngon",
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
                    "id": "obj-33",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_weave.maxpat",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1334.0, 71.0, 232.0, 180.0 ],
                    "varname": "f_weave",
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
                    "id": "obj-32",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_wc.maxpat",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 567.0, 855.5, 277.0, 191.5 ],
                    "varname": "f_wc",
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
                    "id": "obj-29",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_seeds.maxpat",
                    "numinlets": 4,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 898.0, 839.5, 190.0, 201.0 ],
                    "varname": "f_vf_seeds",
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
                    "id": "obj-25",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_quasi.maxpat",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 850.0, 305.0, 232.0, 160.0 ],
                    "varname": "f_quasi",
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
                    "id": "obj-6",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_ks.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 522.5, 359.0, 195.0, 96.0 ],
                    "varname": "f_ks",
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
                    "id": "obj-31",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_streak.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 340.0, 674.0, 191.0, 153.0 ],
                    "varname": "f_vf_streak",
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
                    "id": "obj-30",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_warp.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 131.0, 527.0, 81.0, 96.0 ],
                    "varname": "f_vf_warp",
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
                    "id": "obj-23",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_util_profile.maxpat",
                    "numinlets": 1,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 1179.0, 741.0, 200.0, 120.0 ],
                    "varname": "f_util_profile",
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
                    "id": "obj-22",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_texrouter.maxpat",
                    "numinlets": 4,
                    "numoutlets": 4,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "", "", "", "" ],
                    "patching_rect": [ 1394.0, 741.0, 213.0, 130.0 ],
                    "varname": "f_texrouter",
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
                    "id": "obj-21",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_tone_curve.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1129.5, 292.0, 153.0, 253.5 ],
                    "varname": "f_tone_curve",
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
                    "id": "obj-20",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_luma_processor.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1409.0, 615.375, 152.0, 123.625 ],
                    "varname": "f_luma_processor",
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
                    "id": "obj-19",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_hue_processor.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1378.0, 461.0, 153.0, 127.99999806284904 ],
                    "varname": "f_hue_processor",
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
                    "id": "obj-17",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_caustic.maxpat",
                    "numinlets": 2,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 504.0, 468.0, 232.0, 155.0 ],
                    "varname": "f_caustic",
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
                    "id": "obj-14",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_stereo.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 348.5, 140.0, 164.0, 222.0 ],
                    "varname": "f_stereo",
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
                    "id": "obj-13",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_mobius.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 118.0, 217.0, 191.0, 106.0 ],
                    "varname": "f_mobius",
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
                    "id": "obj-12",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_droste.maxpat",
                    "numinlets": 2,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 520.0, 241.0, 156.33333468437195, 106.0 ],
                    "varname": "f_droste",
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
                    "id": "obj-11",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_stipple.maxpat",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 379.0, -27.0, 195.0, 161.0 ],
                    "varname": "f_stipple",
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
                    "id": "obj-10",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_chladni.maxpat",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 635.0, 42.0, 246.0, 167.0 ],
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
                    "id": "obj-9",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_masonry.maxpat",
                    "numinlets": 4,
                    "numoutlets": 2,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 909.0, 41.0, 311.0, 248.0 ],
                    "varname": "f_masonry",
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
                    "id": "obj-8",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_vortex_multi.maxpat",
                    "numinlets": 5,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 118.0, 674.0, 194.0, 290.0 ],
                    "varname": "f_vf_vortex_multi",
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
                    "id": "obj-5",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_lens.maxpat",
                    "numinlets": 5,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 1164.0, 547.5, 189.0, 187.0 ],
                    "varname": "f_lens",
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
                    "id": "obj-28",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_fieldmap.maxpat",
                    "numinlets": 1,
                    "numoutlets": 1,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture" ],
                    "patching_rect": [ 148.5, 370.0, 153.0, 104.0 ],
                    "presentation": 1,
                    "presentation_rect": [ 148.5, 370.0, 153.0, 90.0 ],
                    "varname": "f_vf_fieldmap",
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
                    "id": "obj-27",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_grain.maxpat",
                    "numinlets": 1,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 110.0, 16.0, 245.0, 174.0 ],
                    "varname": "f_grain",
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
                    "id": "obj-24",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_vf_advect.maxpat",
                    "numinlets": 2,
                    "numoutlets": 3,
                    "offset": [ 0.0, 0.0 ],
                    "outlettype": [ "jit_gl_texture", "jit_gl_texture", "jit_gl_texture" ],
                    "patching_rect": [ 348.0, 842.0, 196.0, 205.0 ],
                    "varname": "f_vf_advect",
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
                    "id": "obj-7",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "f_modules.maxpat",
                    "numinlets": 0,
                    "numoutlets": 0,
                    "offset": [ 0.0, 0.0 ],
                    "patching_rect": [ 15.0, 339.16668024659157, 111.0, 468.0 ],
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
                    "id": "obj-1",
                    "lockeddragscroll": 0,
                    "lockedsize": 0,
                    "maxclass": "bpatcher",
                    "name": "vs_modules.maxpat",
                    "numinlets": 0,
                    "numoutlets": 0,
                    "offset": [ 0.0, 0.0 ],
                    "patching_rect": [ 3.0, 7.0, 79.0, 316.0 ],
                    "viewvisibility": 1
                }
            }
        ],
        "lines": [],
        "parameters": {
            "obj-100::obj-20": [ "omega[1]", "omega", 0 ],
            "obj-100::obj-23": [ "inflow[1]", "inflow", 0 ],
            "obj-100::obj-26": [ "tilt[2]", "tilt", 0 ],
            "obj-100::obj-29": [ "gain[13]", "gain", 0 ],
            "obj-100::obj-32": [ "speed[3]", "speed", 0 ],
            "obj-101::obj-20": [ "regime", "regime", 0 ],
            "obj-101::obj-23": [ "scale[5]", "scale", 0 ],
            "obj-101::obj-26": [ "rate[1]", "rate", 0 ],
            "obj-101::obj-29": [ "gain[14]", "gain", 0 ],
            "obj-101::obj-32": [ "mix", "mix", 0 ],
            "obj-102::obj-20": [ "band", "band", 0 ],
            "obj-102::obj-23": [ "mod_type", "mod_type", 0 ],
            "obj-102::obj-26": [ "depth[1]", "depth", 0 ],
            "obj-102::obj-29": [ "tmr", "tmr", 0 ],
            "obj-102::obj-32": [ "smr_mean", "smr_mean", 0 ],
            "obj-102::obj-35": [ "smr_range", "smr_range", 0 ],
            "obj-102::obj-38": [ "smr_cycle", "smr_cycle", 0 ],
            "obj-102::obj-41": [ "pm_turns", "pm_turns", 0 ],
            "obj-102::obj-44": [ "f0_lo", "f0_lo", 0 ],
            "obj-102::obj-47": [ "f0_hi", "f0_hi", 0 ],
            "obj-102::obj-50": [ "stim_dur", "stim_dur", 0 ],
            "obj-102::obj-53": [ "ramp_pct", "ramp_pct", 0 ],
            "obj-102::obj-56": [ "hearing_profile", "hearing_profile", 0 ],
            "obj-102::obj-59": [ "gain[15]", "gain", 0 ],
            "obj-102::obj-62": [ "bypass", "bypass", 0 ],
            "obj-103::obj-20": [ "rate_hz", "rate_hz", 0 ],
            "obj-103::obj-23": [ "rate_jit", "rate_jit", 0 ],
            "obj-103::obj-26": [ "amp_jit", "amp_jit", 0 ],
            "obj-103::obj-29": [ "jit_tau", "jit_tau", 0 ],
            "obj-103::obj-32": [ "decay_ms", "decay_ms", 0 ],
            "obj-103::obj-35": [ "decay_jit", "decay_jit", 0 ],
            "obj-103::obj-38": [ "tilt[3]", "tilt", 0 ],
            "obj-103::obj-41": [ "res_hz", "res_hz", 0 ],
            "obj-103::obj-44": [ "res_q", "res_q", 0 ],
            "obj-103::obj-47": [ "breath_hz", "breath_hz", 0 ],
            "obj-103::obj-50": [ "breath_skew", "breath_skew", 0 ],
            "obj-103::obj-53": [ "breath_depth", "breath_depth", 0 ],
            "obj-103::obj-56": [ "breath_rate_mod", "breath_rate_mod", 0 ],
            "obj-103::obj-59": [ "breath_shape", "breath_shape", 0 ],
            "obj-103::obj-62": [ "breath_jit", "breath_jit", 0 ],
            "obj-103::obj-65": [ "run_prob", "run_prob", 0 ],
            "obj-103::obj-68": [ "run_oct", "run_oct", 0 ],
            "obj-103::obj-71": [ "breath_noise", "breath_noise", 0 ],
            "obj-103::obj-74": [ "breath_src", "breath_src", 0 ],
            "obj-103::obj-77": [ "breath_src_ms", "breath_src_ms", 0 ],
            "obj-103::obj-80": [ "ph_gain", "ph_gain", 0 ],
            "obj-103::obj-83": [ "ph_tilt", "ph_tilt", 0 ],
            "obj-103::obj-86": [ "ph_res", "ph_res", 0 ],
            "obj-103::obj-89": [ "ph_rate", "ph_rate", 0 ],
            "obj-103::obj-92": [ "gain[16]", "gain", 0 ],
            "obj-103::obj-95": [ "bypass[2]", "bypass", 0 ],
            "obj-104::obj-20": [ "polar_sw[1]", "polar_sw", 0 ],
            "obj-104::obj-23": [ "flow[1]", "flow", 0 ],
            "obj-104::obj-26": [ "push[1]", "push", 0 ],
            "obj-104::obj-29": [ "lift[1]", "lift", 0 ],
            "obj-104::obj-32": [ "settle[1]", "settle", 0 ],
            "obj-104::obj-35": [ "dry[1]", "dry", 0 ],
            "obj-104::obj-38": [ "speed[4]", "speed", 0 ],
            "obj-104::obj-41": [ "flood[1]", "flood", 0 ],
            "obj-104::obj-44": [ "feed[1]", "feed", 0 ],
            "obj-104::obj-47": [ "fade[1]", "fade", 0 ],
            "obj-106::obj-20": [ "speed_pct", "speed_pct", 0 ],
            "obj-106::obj-23": [ "respawn_pct", "respawn_pct", 0 ],
            "obj-106::obj-26": [ "inertia", "inertia", 0 ],
            "obj-106::obj-29": [ "ease", "ease", 0 ],
            "obj-106::obj-32": [ "gain[17]", "gain", 0 ],
            "obj-106::obj-35": [ "expo", "expo", 0 ],
            "obj-106::obj-38": [ "mix_pct[8]", "mix_pct", 0 ],
            "obj-106::obj-41": [ "size[2]", "size", 0 ],
            "obj-106::obj-44": [ "hardness", "hardness", 0 ],
            "obj-106::obj-47": [ "thresh[2]", "thresh", 0 ],
            "obj-106::obj-50": [ "push_mode", "push_mode", 0 ],
            "obj-10::obj-20": [ "z2", "note", 0 ],
            "obj-10::obj-23": [ "z5", "amp", 0 ],
            "obj-10::obj-26": [ "ph0", "dishradius", 0 ],
            "obj-10::obj-29": [ "ph3", "reflectamt", 0 ],
            "obj-10::obj-32": [ "ph6", "linesharpness", 0 ],
            "obj-10::obj-35": [ "reflectamt", "ph0", 0 ],
            "obj-10::obj-38": [ "view_mode", "spread", 0 ],
            "obj-10::obj-41": [ "mode[2]", "mode", 0 ],
            "obj-10::obj-44": [ "view_mode[1]", "view_mode", 0 ],
            "obj-10::obj-47": [ "gain[1]", "gain", 0 ],
            "obj-112::obj-20": [ "pitch[1]", "pitch", 0 ],
            "obj-112::obj-23": [ "stroke_len", "stroke_len", 0 ],
            "obj-112::obj-26": [ "line_angle", "line_angle", 0 ],
            "obj-112::obj-29": [ "order", "order", 0 ],
            "obj-112::obj-32": [ "lattice", "lattice", 0 ],
            "obj-112::obj-35": [ "areas", "areas", 0 ],
            "obj-112::obj-38": [ "soften", "soften", 0 ],
            "obj-112::obj-41": [ "angle_spread", "angle_spread", 0 ],
            "obj-112::obj-44": [ "bend", "bend", 0 ],
            "obj-112::obj-47": [ "outline", "outline", 0 ],
            "obj-112::obj-50": [ "marks", "marks", 0 ],
            "obj-112::obj-53": [ "swell", "swell", 0 ],
            "obj-112::obj-56": [ "hairline", "hairline", 0 ],
            "obj-112::obj-59": [ "spacing[1]", "spacing", 0 ],
            "obj-112::obj-62": [ "cross_hatch", "cross_hatch", 0 ],
            "obj-112::obj-65": [ "tone_lo", "tone_lo", 0 ],
            "obj-112::obj-68": [ "tone_hi", "tone_hi", 0 ],
            "obj-112::obj-71": [ "tone_falloff", "tone_falloff", 0 ],
            "obj-112::obj-74": [ "field_amt", "field_amt", 0 ],
            "obj-112::obj-77": [ "drift[3]", "drift", 0 ],
            "obj-115::c_bipolar": [ "bipolar", "bipolar", 0 ],
            "obj-115::c_curve": [ "curve", "curve", 0 ],
            "obj-115::c_cycles": [ "cycles", "cycles", 0 ],
            "obj-115::c_depth": [ "depth[2]", "depth", 0 ],
            "obj-115::c_freq": [ "freq[3]", "freq", 0 ],
            "obj-115::c_freq_range": [ "freq_range", "freq_range", 0 ],
            "obj-115::c_offset": [ "offset[3]", "offset", 0 ],
            "obj-115::c_phase": [ "phase[4]", "phase", 0 ],
            "obj-115::c_pw": [ "pw", "pw", 0 ],
            "obj-115::c_ripple": [ "ripple", "ripple", 0 ],
            "obj-115::c_ripple_rate": [ "ripple_rate", "ripple_rate", 0 ],
            "obj-115::c_shape": [ "shape[2]", "shape", 0 ],
            "obj-115::c_steps": [ "steps", "steps", 0 ],
            "obj-115::c_waveform": [ "waveform", "waveform", 0 ],
            "obj-116::c_bipolar": [ "bipolar[1]", "bipolar", 0 ],
            "obj-116::c_depth": [ "depth[3]", "depth", 0 ],
            "obj-116::c_energy": [ "energy", "energy", 0 ],
            "obj-116::c_map": [ "map", "map", 0 ],
            "obj-116::c_offset": [ "offset[4]", "offset", 0 ],
            "obj-116::c_source": [ "source", "source", 0 ],
            "obj-116::c_speed": [ "speed", "speed", 0 ],
            "obj-116::c_theta1": [ "theta1", "theta1", 0 ],
            "obj-116::c_theta2": [ "theta2", "theta2", 0 ],
            "obj-11::obj-20": [ "freq", "freq", 0 ],
            "obj-11::obj-23": [ "coarseness", "coarseness", 0 ],
            "obj-11::obj-26": [ "anisotropy", "anisotropy", 0 ],
            "obj-11::obj-29": [ "angle[1]", "angle", 0 ],
            "obj-11::obj-32": [ "zoom", "zoom", 0 ],
            "obj-11::obj-35": [ "threshold", "threshold", 0 ],
            "obj-11::obj-38": [ "colorize", "colorize", 0 ],
            "obj-11::obj-41": [ "along_phase", "along_phase", 0 ],
            "obj-11::obj-44": [ "across_phase", "across_phase", 0 ],
            "obj-11::obj-47": [ "softness[3]", "softness", 0 ],
            "obj-12::obj-20": [ "zoom[1]", "zoom", 0 ],
            "obj-12::obj-23": [ "n_arms", "n_arms", 0 ],
            "obj-12::obj-26": [ "twist", "twist", 0 ],
            "obj-12::obj-29": [ "rotation", "rotation", 0 ],
            "obj-13::obj-20": [ "cx[1]", "cx", 0 ],
            "obj-13::obj-23": [ "cy", "cy", 0 ],
            "obj-13::obj-26": [ "rotate[1]", "rotate", 0 ],
            "obj-13::obj-29": [ "zoom[2]", "zoom", 0 ],
            "obj-13::obj-32": [ "invert", "invert", 0 ],
            "obj-14::obj-20": [ "lon", "lon", 0 ],
            "obj-14::obj-23": [ "lat", "lat", 0 ],
            "obj-14::obj-26": [ "spin", "spin", 0 ],
            "obj-14::obj-29": [ "proj", "proj", 0 ],
            "obj-14::obj-32": [ "circ", "circ", 0 ],
            "obj-17::obj-20": [ "intensity", "mix_pct", 0 ],
            "obj-17::obj-23": [ "scale[1]", "scale", 0 ],
            "obj-17::obj-26": [ "softness[2]", "softness", 0 ],
            "obj-17::obj-29": [ "color_shift[1]", "expo", 0 ],
            "obj-17::obj-310": [ "range_gain", "range_gain", 0 ],
            "obj-17::obj-32": [ "edge", "edge", 0 ],
            "obj-17::obj-320": [ "range_scale", "range_scale", 0 ],
            "obj-19::obj-20": [ "hue_upper[1]", "sat_amt", 0 ],
            "obj-19::obj-23": [ "lum_shift", "lum_shift", 0 ],
            "obj-19::obj-26": [ "edge_falloff[1]", "hue_shift", 0 ],
            "obj-19::obj-901": [ "live.numbox[2]", "live.numbox", 0 ],
            "obj-19::obj-904": [ "hue_upper", "hue_upper", 0 ],
            "obj-19::obj-905": [ "hue_lower", "hue_lower", 0 ],
            "obj-19::obj-906": [ "edge_falloff", "edge_falloff", 0 ],
            "obj-1::obj-14": [ "live.menu[1]", "live.menu", 0 ],
            "obj-1::obj-16": [ "live.menu[2]", "live.menu", 0 ],
            "obj-1::obj-18": [ "live.menu[16]", "live.menu", 0 ],
            "obj-1::obj-2": [ "live.menu", "live.menu", 0 ],
            "obj-1::obj-22": [ "live.menu[17]", "live.menu", 0 ],
            "obj-1::obj-24": [ "live.menu[9]", "live.menu", 0 ],
            "obj-1::obj-25": [ "live.menu[10]", "live.menu", 0 ],
            "obj-1::obj-26": [ "live.menu[11]", "live.menu", 0 ],
            "obj-1::obj-27": [ "live.menu[12]", "live.menu", 0 ],
            "obj-1::obj-29": [ "live.menu[13]", "live.menu", 0 ],
            "obj-1::obj-30": [ "live.menu[14]", "live.menu", 0 ],
            "obj-1::obj-33": [ "live.menu[15]", "live.menu", 0 ],
            "obj-1::obj-36": [ "live.menu[3]", "live.menu", 0 ],
            "obj-1::obj-52": [ "live.menu[4]", "live.menu", 0 ],
            "obj-1::obj-53": [ "live.menu[5]", "live.menu", 0 ],
            "obj-1::obj-56": [ "live.menu[6]", "live.menu", 0 ],
            "obj-20::obj-20": [ "mid_high", "sat_amt", 0 ],
            "obj-20::obj-23": [ "lum_shift[1]", "lum_shift", 0 ],
            "obj-20::obj-26": [ "edge_falloff[3]", "edge_falloff", 0 ],
            "obj-20::obj-901": [ "live.numbox[3]", "live.numbox", 0 ],
            "obj-20::obj-904": [ "mid_high[1]", "mid_high", 0 ],
            "obj-20::obj-905": [ "low_mid", "low_mid", 0 ],
            "obj-20::obj-906": [ "edge_falloff[4]", "edge_falloff", 0 ],
            "obj-21::obj-20": [ "shadows", "shadows", 0 ],
            "obj-21::obj-23": [ "midtones", "midtones", 0 ],
            "obj-21::obj-26": [ "highlights", "highlights", 0 ],
            "obj-21::obj-29": [ "live.numbox", "edge_falloff", 0 ],
            "obj-21::obj-901": [ "live.numbox[4]", "live.numbox", 0 ],
            "obj-21::obj-904": [ "mid_high[2]", "mid_high", 0 ],
            "obj-21::obj-905": [ "low_mid[1]", "low_mid", 0 ],
            "obj-22::obj-29": [ "tog_00", "tog_00", 0 ],
            "obj-22::obj-30": [ "tog_01", "tog_01", 0 ],
            "obj-22::obj-31": [ "tog_02", "tog_02", 0 ],
            "obj-22::obj-32": [ "tog_03", "tog_03", 0 ],
            "obj-22::obj-33": [ "tog_10", "tog_10", 0 ],
            "obj-22::obj-34": [ "tog_11", "tog_11", 0 ],
            "obj-22::obj-35": [ "tog_12", "tog_12", 0 ],
            "obj-22::obj-36": [ "tog_13", "tog_13", 0 ],
            "obj-22::obj-37": [ "tog_20", "tog_20", 0 ],
            "obj-22::obj-38": [ "tog_21", "tog_21", 0 ],
            "obj-22::obj-39": [ "tog_22", "tog_22", 0 ],
            "obj-22::obj-40": [ "tog_23", "tog_23", 0 ],
            "obj-22::obj-41": [ "tog_30", "tog_30", 0 ],
            "obj-22::obj-42": [ "tog_31", "tog_31", 0 ],
            "obj-22::obj-43": [ "tog_32", "tog_32", 0 ],
            "obj-22::obj-44": [ "tog_33", "tog_33", 0 ],
            "obj-22::obj-45": [ "bypass[1]", "bypass", 0 ],
            "obj-23::obj-20": [ "res_rows", "res_rows", 0 ],
            "obj-23::obj-23": [ "res_cols", "res_cols", 0 ],
            "obj-23::obj-26": [ "freq[1]", "freq", 0 ],
            "obj-23::obj-70": [ "row_op", "row_op", 0 ],
            "obj-23::obj-80": [ "col_op", "col_op", 0 ],
            "obj-24::obj-20": [ "dt", "dt", 0 ],
            "obj-24::obj-23": [ "decay", "decay", 0 ],
            "obj-24::obj-26": [ "injection", "injection", 0 ],
            "obj-24::obj-29": [ "mix_amt", "gain", 0 ],
            "obj-24::obj-32": [ "separate", "mix_pct", 0 ],
            "obj-24::obj-35": [ "mode[1]", "separate", 0 ],
            "obj-24::obj-38": [ "mode", "mode", 0 ],
            "obj-24::obj-41": [ "trail", "trail", 0 ],
            "obj-25::obj-20": [ "zoom[3]", "zoom", 0 ],
            "obj-25::obj-23": [ "zoom_rate", "zoom_rate", 0 ],
            "obj-25::obj-26": [ "drift[1]", "drift", 0 ],
            "obj-25::obj-29": [ "drift_rate", "drift_rate", 0 ],
            "obj-25::obj-32": [ "density[1]", "density", 0 ],
            "obj-25::obj-35": [ "envelope", "envelope", 0 ],
            "obj-25::obj-38": [ "bands", "bands", 0 ],
            "obj-25::obj-41": [ "angle[2]", "angle", 0 ],
            "obj-25::obj-44": [ "gain[2]", "waves", 0 ],
            "obj-25::obj-47": [ "gain[3]", "gain", 0 ],
            "obj-27::obj-20": [ "density", "density", 0 ],
            "obj-27::obj-23": [ "gain", "gain", 0 ],
            "obj-27::obj-26": [ "persistence", "persistence", 0 ],
            "obj-27::obj-29": [ "shape[1]", "shape", 0 ],
            "obj-27::obj-32": [ "size", "size", 0 ],
            "obj-27::obj-35": [ "size_var", "size_var", 0 ],
            "obj-27::obj-38": [ "shape", "shape", 0 ],
            "obj-27::obj-41": [ "softness", "softness", 0 ],
            "obj-27::obj-44": [ "jitter", "jitter", 0 ],
            "obj-27::obj-47": [ "ch_diverge", "ch_diverge", 0 ],
            "obj-27::obj-50": [ "luma_gate", "luma_gate", 0 ],
            "obj-27::obj-53": [ "displace", "displace", 0 ],
            "obj-27::obj-56": [ "mix_pct[1]", "mix_pct", 0 ],
            "obj-27::obj-901": [ "field", "field", 0 ],
            "obj-27::obj-906": [ "edge_mode_menu", "edge_mode_menu", 0 ],
            "obj-27::obj-912": [ "sv_seed", "sv_seed", 0 ],
            "obj-28::obj-20": [ "strength", "gain", 0 ],
            "obj-28::obj-23": [ "scale", "scale", 0 ],
            "obj-28::obj-26": [ "rotate", "rotate", 0 ],
            "obj-28::obj-29": [ "thresh", "thresh", 0 ],
            "obj-29::obj-20": [ "density[2]", "density", 0 ],
            "obj-29::obj-23": [ "jitter[1]", "jitter", 0 ],
            "obj-29::obj-26": [ "size[1]", "size", 0 ],
            "obj-29::obj-29": [ "stretch", "stretch", 0 ],
            "obj-29::obj-32": [ "strength[4]", "strength", 0 ],
            "obj-29::obj-35": [ "mag_weight", "mag_weight", 0 ],
            "obj-29::obj-370": [ "range_field_gain", "range_field_gain", 0 ],
            "obj-29::obj-38": [ "field_priority", "field_priority", 0 ],
            "obj-29::obj-41": [ "field_gain", "field_gain", 0 ],
            "obj-29::obj-44": [ "bomb", "bomb", 0 ],
            "obj-29::obj-47": [ "phase[1]", "phase", 0 ],
            "obj-29::obj-50": [ "size_mod", "size_mod", 0 ],
            "obj-29::obj-53": [ "stretch_mod", "stretch_mod", 0 ],
            "obj-29::obj-56": [ "color_mode", "color_mode", 0 ],
            "obj-2::obj-20": [ "mode[5]", "mode", 0 ],
            "obj-2::obj-23": [ "attack[1]", "attack", 0 ],
            "obj-2::obj-26": [ "release[2]", "release", 0 ],
            "obj-2::obj-29": [ "threshold[5]", "threshold", 0 ],
            "obj-2::obj-32": [ "ratio", "ratio", 0 ],
            "obj-2::obj-35": [ "hold", "hold", 0 ],
            "obj-2::obj-38": [ "hysteresis", "hysteresis", 0 ],
            "obj-2::obj-41": [ "floor_gain", "floor_gain", 0 ],
            "obj-2::obj-44": [ "knee", "knee", 0 ],
            "obj-2::obj-47": [ "makeup", "makeup", 0 ],
            "obj-30::obj-20": [ "strength[3]", "strength", 0 ],
            "obj-30::obj-23": [ "mix_pct[2]", "mix_pct", 0 ],
            "obj-31::obj-20": [ "strength[2]", "strength", 0 ],
            "obj-31::obj-23": [ "length", "mix_pct", 0 ],
            "obj-31::obj-26": [ "falloff[2]", "falloff", 0 ],
            "obj-31::obj-29": [ "color_shift[3]", "color_shift", 0 ],
            "obj-31::obj-32": [ "color_shift[2]", "color_shift", 0 ],
            "obj-32::obj-19a": [ "freeze_on", "freeze_on", 0 ],
            "obj-32::obj-20": [ "pulse_depth", "pulse_depth", 0 ],
            "obj-32::obj-23": [ "pulse_period", "pulse_period", 0 ],
            "obj-32::obj-26": [ "sim_rate", "sim_rate", 0 ],
            "obj-32::obj-29": [ "pulse_mix", "pulse_mix", 0 ],
            "obj-32::obj-32": [ "pulse_gain", "pulse_gain", 0 ],
            "obj-32::obj-35": [ "grain_scale", "grain_scale", 0 ],
            "obj-32::obj-38": [ "out_mode", "out_mode", 0 ],
            "obj-32::obj-41": [ "pulse_space", "pulse_space", 0 ],
            "obj-32::obj-44": [ "out_view", "out_view", 0 ],
            "obj-33::obj-20": [ "density[3]", "density", 0 ],
            "obj-33::obj-23": [ "angle[3]", "angle", 0 ],
            "obj-33::obj-26": [ "weight", "weight", 0 ],
            "obj-33::obj-29": [ "marklen", "marklen", 0 ],
            "obj-33::obj-32": [ "offset[1]", "offset", 0 ],
            "obj-33::obj-35": [ "phase[2]", "phase", 0 ],
            "obj-33::obj-38": [ "softness[4]", "softness", 0 ],
            "obj-33::obj-41": [ "variant", "variant", 0 ],
            "obj-33::obj-44": [ "irreg", "irreg", 0 ],
            "obj-33::obj-47": [ "nscale", "nscale", 0 ],
            "obj-33::obj-50": [ "weight_m", "weight_m", 0 ],
            "obj-33::obj-53": [ "irreg_m", "irreg_m", 0 ],
            "obj-33::obj-56": [ "marklen_m", "marklen_m", 0 ],
            "obj-33::obj-59": [ "mmode", "mmode", 0 ],
            "obj-34::obj-20": [ "n_mirrors", "n_mirrors", 0 ],
            "obj-34::obj-23": [ "rotation[1]", "rotation", 0 ],
            "obj-34::obj-26": [ "scale[3]", "scale", 0 ],
            "obj-35::obj-20": [ "fold_mode", "fold_mode", 0 ],
            "obj-35::obj-23": [ "p_sides", "p_sides", 0 ],
            "obj-35::obj-26": [ "q_vertex", "q_vertex", 0 ],
            "obj-35::obj-29": [ "tile_scale", "tile_scale", 0 ],
            "obj-35::obj-32": [ "cam_x", "cam_x", 0 ],
            "obj-35::obj-35": [ "cam_y", "cam_y", 0 ],
            "obj-35::obj-38": [ "rot", "rot", 0 ],
            "obj-37::obj-220": [ "depth_factor", "depth_factor", 0 ],
            "obj-39::obj-20": [ "screen", "screen", 0 ],
            "obj-39::obj-23": [ "plate_mode", "plate_mode", 0 ],
            "obj-39::obj-26": [ "pitch", "pitch", 0 ],
            "obj-39::obj-29": [ "scale_r", "scale_r", 0 ],
            "obj-39::obj-32": [ "scale_g", "scale_g", 0 ],
            "obj-39::obj-35": [ "scale_b", "scale_b", 0 ],
            "obj-39::obj-38": [ "softness[5]", "softness", 0 ],
            "obj-39::obj-41": [ "dot_shape", "dot_shape", 0 ],
            "obj-39::obj-44": [ "jitter[2]", "jitter", 0 ],
            "obj-39::obj-47": [ "seed", "seed", 0 ],
            "obj-39::obj-50": [ "levels", "levels", 0 ],
            "obj-39::obj-53": [ "level", "level", 0 ],
            "obj-39::obj-56": [ "bayer_cell", "bayer_cell", 0 ],
            "obj-39::obj-59": [ "angle_r", "angle_r", 0 ],
            "obj-39::obj-62": [ "angle_g", "angle_g", 0 ],
            "obj-39::obj-65": [ "angle_b", "angle_b", 0 ],
            "obj-39::obj-68": [ "phase_r_x", "phase_r_x", 0 ],
            "obj-39::obj-71": [ "phase_r_y", "phase_r_y", 0 ],
            "obj-39::obj-74": [ "phase_g_x", "phase_g_x", 0 ],
            "obj-39::obj-77": [ "phase_g_y", "phase_g_y", 0 ],
            "obj-39::obj-80": [ "phase_b_x", "phase_b_x", 0 ],
            "obj-39::obj-83": [ "phase_b_y", "phase_b_y", 0 ],
            "obj-39::obj-86": [ "plate_out", "plate_out", 0 ],
            "obj-3::obj-20": [ "radius[3]", "radius", 0 ],
            "obj-3::obj-23": [ "freq[2]", "freq", 0 ],
            "obj-3::obj-26": [ "decay[2]", "decay", 0 ],
            "obj-3::obj-29": [ "phase[3]", "phase", 0 ],
            "obj-3::obj-32": [ "taps", "taps", 0 ],
            "obj-3::obj-35": [ "direction[2]", "direction", 0 ],
            "obj-3::obj-38": [ "spacing", "spacing", 0 ],
            "obj-3::obj-41": [ "echoes", "echoes", 0 ],
            "obj-3::obj-44": [ "echo_decay", "echo_decay", 0 ],
            "obj-3::obj-47": [ "angle[6]", "angle", 0 ],
            "obj-3::obj-50": [ "jitter[3]", "jitter", 0 ],
            "obj-3::obj-53": [ "color_mix[1]", "color_mix", 0 ],
            "obj-3::obj-56": [ "gain[12]", "gain", 0 ],
            "obj-3::obj-59": [ "mix_pct[4]", "mix_pct", 0 ],
            "obj-3::obj-62": [ "kernel", "kernel", 0 ],
            "obj-3::obj-65": [ "walk", "walk", 0 ],
            "obj-40::obj-20": [ "n_inks", "n_inks", 0 ],
            "obj-40::obj-23": [ "sep_mode", "sep_mode", 0 ],
            "obj-40::obj-26": [ "ink1_h", "ink1_h", 0 ],
            "obj-40::obj-29": [ "ink1_s", "ink1_s", 0 ],
            "obj-40::obj-32": [ "ink1_l", "ink1_l", 0 ],
            "obj-40::obj-35": [ "gain1", "gain1", 0 ],
            "obj-40::obj-38": [ "ink2_h", "ink2_h", 0 ],
            "obj-40::obj-41": [ "ink2_s", "ink2_s", 0 ],
            "obj-40::obj-44": [ "ink2_l", "ink2_l", 0 ],
            "obj-40::obj-47": [ "gain2", "gain2", 0 ],
            "obj-40::obj-50": [ "ink3_h", "ink3_h", 0 ],
            "obj-40::obj-53": [ "ink3_s", "ink3_s", 0 ],
            "obj-40::obj-56": [ "ink3_l", "ink3_l", 0 ],
            "obj-40::obj-59": [ "gain3", "gain3", 0 ],
            "obj-41::obj-20": [ "dt[1]", "dt", 0 ],
            "obj-41::obj-23": [ "iface", "iface", 0 ],
            "obj-41::obj-26": [ "coarsen", "coarsen", 0 ],
            "obj-41::obj-29": [ "inject", "inject", 0 ],
            "obj-41::obj-32": [ "thresh[1]", "thresh", 0 ],
            "obj-41::obj-35": [ "pull", "pull", 0 ],
            "obj-41::obj-38": [ "fill", "fill", 0 ],
            "obj-41::obj-41": [ "mix_pct", "mix_pct", 0 ],
            "obj-42::obj-20": [ "angle[4]", "angle", 0 ],
            "obj-42::obj-23": [ "spread", "spread", 0 ],
            "obj-43::obj-20": [ "force", "force", 0 ],
            "obj-43::obj-23": [ "dt[2]", "dt", 0 ],
            "obj-43::obj-26": [ "viscosity", "viscosity", 0 ],
            "obj-43::obj-29": [ "project", "project", 0 ],
            "obj-43::obj-32": [ "drag", "drag", 0 ],
            "obj-43::obj-35": [ "gain[4]", "gain", 0 ],
            "obj-43::obj-38": [ "drift[2]", "drift", 0 ],
            "obj-45::obj-20": [ "omega", "omega", 0 ],
            "obj-45::obj-23": [ "inflow", "inflow", 0 ],
            "obj-45::obj-26": [ "tilt[1]", "tilt", 0 ],
            "obj-45::obj-29": [ "gain[5]", "gain", 0 ],
            "obj-45::obj-32": [ "speed[1]", "speed", 0 ],
            "obj-46::obj-20": [ "scale[4]", "scale", 0 ],
            "obj-46::obj-23": [ "gain[6]", "gain", 0 ],
            "obj-46::obj-26": [ "mask_lo", "mask_lo", 0 ],
            "obj-46::obj-29": [ "mask_hi", "mask_hi", 0 ],
            "obj-46::obj-32": [ "decay[1]", "decay", 0 ],
            "obj-46::obj-35": [ "injection[1]", "injection", 0 ],
            "obj-46::obj-38": [ "step", "step", 0 ],
            "obj-46::obj-41": [ "reach", "reach", 0 ],
            "obj-46::obj-44": [ "mix_pct[3]", "mix_pct", 0 ],
            "obj-48::obj-20": [ "gain[7]", "gain", 0 ],
            "obj-48::obj-23": [ "reach[1]", "reach", 0 ],
            "obj-48::obj-26": [ "threshold[1]", "threshold", 0 ],
            "obj-48::obj-29": [ "mode[3]", "mode", 0 ],
            "obj-49::obj-20": [ "confinement", "confinement", 0 ],
            "obj-49::obj-23": [ "step_mode", "step_mode", 0 ],
            "obj-49::obj-26": [ "step_n", "step_n", 0 ],
            "obj-49::obj-300": [ "range_confinement", "range_confinement", 0 ],
            "obj-4::obj-20": [ "gain_low", "gain_low", 0 ],
            "obj-4::obj-23": [ "gain_mid", "gain_mid", 0 ],
            "obj-4::obj-26": [ "gain_high", "gain_high", 0 ],
            "obj-4::obj-29": [ "mode[6]", "mode", 0 ],
            "obj-4::obj-32": [ "crossover_low", "crossover_low", 0 ],
            "obj-4::obj-35": [ "crossover_high", "crossover_high", 0 ],
            "obj-4::obj-38": [ "norm_on", "norm_on", 0 ],
            "obj-50::obj-20": [ "speed[2]", "speed", 0 ],
            "obj-50::obj-23": [ "damping", "damping", 0 ],
            "obj-50::obj-26": [ "dispersion", "dispersion", 0 ],
            "obj-50::obj-29": [ "ring", "ring", 0 ],
            "obj-50::obj-32": [ "edge[1]", "edge", 0 ],
            "obj-50::obj-35": [ "force[1]", "force", 0 ],
            "obj-50::obj-38": [ "strength[5]", "strength", 0 ],
            "obj-50::obj-41": [ "gain[8]", "gain", 0 ],
            "obj-50::obj-44": [ "lmode", "lmode", 0 ],
            "obj-51::obj-20": [ "r_lift[1]", "r_lift", 0 ],
            "obj-51::obj-23": [ "r_gamma[1]", "r_gamma", 0 ],
            "obj-51::obj-26": [ "r_gain[1]", "r_gain", 0 ],
            "obj-51::obj-29": [ "g_lift[1]", "live.dial", 0 ],
            "obj-51::obj-32": [ "g_gamma[1]", "g_gamma", 0 ],
            "obj-51::obj-35": [ "g_gain[1]", "g_gain", 0 ],
            "obj-51::obj-38": [ "b_lift[1]", "b_lift", 0 ],
            "obj-51::obj-41": [ "b_gamma[1]", "b_gamma", 0 ],
            "obj-51::obj-44": [ "b_gain[1]", "b_gain", 0 ],
            "obj-51::obj-47": [ "m_lift[1]", "m_lift", 0 ],
            "obj-51::obj-50": [ "m_gamma[1]", "m_gamma", 0 ],
            "obj-51::obj-53": [ "m_gain[1]", "m_gain", 0 ],
            "obj-52::obj-20": [ "radius", "radius", 0 ],
            "obj-52::obj-23": [ "hue", "hue", 0 ],
            "obj-52::obj-26": [ "dispersion[1]", "dispersion", 0 ],
            "obj-52::obj-29": [ "saturation", "saturation", 0 ],
            "obj-52::obj-32": [ "falloff[4]", "falloff", 0 ],
            "obj-52::obj-35": [ "threshold[2]", "threshold", 0 ],
            "obj-52::obj-38": [ "threshold_width", "threshold_width", 0 ],
            "obj-52::obj-41": [ "strength[6]", "strength", 0 ],
            "obj-52::obj-44": [ "direction", "direction", 0 ],
            "obj-54::obj-20": [ "radius[1]", "radius", 0 ],
            "obj-54::obj-23": [ "falloff[5]", "falloff", 0 ],
            "obj-54::obj-26": [ "gain[9]", "gain", 0 ],
            "obj-54::obj-29": [ "mix_pct[5]", "mix_pct", 0 ],
            "obj-54::obj-32": [ "color_mix", "color_mix", 0 ],
            "obj-54::obj-35": [ "direction[1]", "direction", 0 ],
            "obj-55::obj-20": [ "reach[2]", "reach", 0 ],
            "obj-55::obj-23": [ "spread[1]", "spread", 0 ],
            "obj-55::obj-26": [ "threshold[3]", "threshold", 0 ],
            "obj-55::obj-29": [ "threshold_width[1]", "threshold_width", 0 ],
            "obj-55::obj-32": [ "feather", "feather", 0 ],
            "obj-55::obj-35": [ "gain[10]", "gain", 0 ],
            "obj-55::obj-38": [ "mix_pct[6]", "mix_pct", 0 ],
            "obj-59::obj-20": [ "strength[7]", "strength", 0 ],
            "obj-59::obj-23": [ "radius[2]", "radius", 0 ],
            "obj-5::obj-19d": [ "panel_toggle", "panel_toggle", 0 ],
            "obj-5::obj-20": [ "aberration", "aberration", 0 ],
            "obj-5::obj-23": [ "tilt", "distortion", 0 ],
            "obj-5::obj-26": [ "slope", "transmission", 0 ],
            "obj-5::obj-29": [ "aberration_mod", "aberration_mod", 0 ],
            "obj-5::obj-300": [ "range_aberration", "range_aberration", 0 ],
            "obj-5::obj-310": [ "range_distortion", "range_distortion", 0 ],
            "obj-5::obj-32": [ "distortion_mod", "distortion_mod", 0 ],
            "obj-5::obj-320": [ "range_transmission", "range_transmission", 0 ],
            "obj-5::obj-35": [ "transmission_mod", "transmission_mod", 0 ],
            "obj-5::obj-38": [ "surface_mod", "surface_mod", 0 ],
            "obj-5::obj-390": [ "range_ghost_spacing", "range_ghost_spacing", 0 ],
            "obj-5::obj-41": [ "ghost", "ghost", 0 ],
            "obj-5::obj-44": [ "ghost_count", "ghost_count", 0 ],
            "obj-5::obj-47": [ "ghost_spacing", "ghost_spacing", 0 ],
            "obj-5::obj-50": [ "halation", "halation", 0 ],
            "obj-5::obj-53": [ "halation_threshold", "halation_threshold", 0 ],
            "obj-62::obj-20": [ "release", "release", 0 ],
            "obj-69::obj-20": [ "sharpen", "sharpen", 0 ],
            "obj-6::obj-20": [ "rate", "rate", 0 ],
            "obj-6::obj-23": [ "scale[2]", "scale", 0 ],
            "obj-6::obj-26": [ "sharp", "sharp", 0 ],
            "obj-70::obj-20": [ "strength_scale", "strength_scale", 0 ],
            "obj-70::obj-23": [ "length[1]", "length", 0 ],
            "obj-70::obj-26": [ "width_gate", "width_gate", 0 ],
            "obj-70::obj-29": [ "floor_pct", "floor_pct", 0 ],
            "obj-70::obj-32": [ "strength[8]", "strength", 0 ],
            "obj-71::obj-20": [ "grid", "grid", 0 ],
            "obj-71::obj-23": [ "glyph_scale", "glyph_scale", 0 ],
            "obj-71::obj-26": [ "thickness", "thickness", 0 ],
            "obj-71::obj-29": [ "softness[6]", "softness", 0 ],
            "obj-71::obj-32": [ "gate", "gate", 0 ],
            "obj-71::obj-35": [ "max_aspect", "max_aspect", 0 ],
            "obj-75::obj-20": [ "reach[3]", "reach", 0 ],
            "obj-75::obj-23": [ "grain", "grain", 0 ],
            "obj-75::obj-26": [ "density[4]", "density", 0 ],
            "obj-75::obj-29": [ "contrast", "contrast", 0 ],
            "obj-75::obj-32": [ "line_hard", "line_hard", 0 ],
            "obj-75::obj-35": [ "structure_floor", "structure_floor", 0 ],
            "obj-75::obj-38": [ "angle_offset", "angle_offset", 0 ],
            "obj-75::obj-41": [ "coh_floor", "coh_floor", 0 ],
            "obj-76::obj-20": [ "mode[4]", "mode", 0 ],
            "obj-76::obj-23": [ "angle[5]", "angle", 0 ],
            "obj-76::obj-26": [ "gain[11]", "gain", 0 ],
            "obj-76::obj-29": [ "gate[1]", "gate", 0 ],
            "obj-77::obj-20": [ "threshold[4]", "threshold", 0 ],
            "obj-77::obj-23": [ "softness[7]", "softness", 0 ],
            "obj-77::obj-26": [ "amount", "amount", 0 ],
            "obj-77::obj-29": [ "force[2]", "force", 0 ],
            "obj-77::obj-32": [ "rim", "rim", 0 ],
            "obj-77::obj-35": [ "attack", "attack", 0 ],
            "obj-77::obj-38": [ "release[1]", "release", 0 ],
            "obj-77::obj-41": [ "invert[1]", "invert", 0 ],
            "obj-77::obj-44": [ "impulse", "impulse", 0 ],
            "obj-78::d_amount": [ "amount[1]", "amount", 0 ],
            "obj-78::d_chance": [ "chance", "chance", 0 ],
            "obj-78::d_g1": [ "g1", "g1", 0 ],
            "obj-78::d_g2": [ "g2", "g2", 0 ],
            "obj-78::d_g3": [ "g3", "g3", 0 ],
            "obj-78::d_g4": [ "g4", "g4", 0 ],
            "obj-78::d_slew": [ "slew", "slew", 0 ],
            "obj-78::d_wobble": [ "wobble", "wobble", 0 ],
            "obj-7::obj-12": [ "f_module_1_disp", "live.menu", 0 ],
            "obj-7::obj-13": [ "f_module_1_file", "live.menu", 0 ],
            "obj-7::obj-16": [ "f_module_2_disp", "live.menu", 0 ],
            "obj-7::obj-17": [ "f_module_2_file", "live.menu", 0 ],
            "obj-7::obj-20": [ "cx", "live.menu", 0 ],
            "obj-7::obj-21": [ "f_module_3_file", "live.menu", 0 ],
            "obj-7::obj-24": [ "f_module_4_disp", "live.menu", 0 ],
            "obj-7::obj-25": [ "f_module_4_file", "live.menu", 0 ],
            "obj-7::obj-28": [ "f_module_5_disp", "live.menu", 0 ],
            "obj-7::obj-29": [ "f_module_5_file", "live.menu", 0 ],
            "obj-7::obj-32": [ "f_module_6_disp", "live.menu", 0 ],
            "obj-7::obj-33": [ "f_module_6_file", "live.menu", 0 ],
            "obj-7::obj-36": [ "f_module_7_disp", "live.menu", 0 ],
            "obj-7::obj-37": [ "f_module_7_file", "live.menu", 0 ],
            "obj-7::obj-40": [ "f_module_8_disp", "live.menu", 0 ],
            "obj-7::obj-41": [ "f_module_8_file", "live.menu", 0 ],
            "obj-7::obj-44": [ "f_module_9_disp", "live.menu", 0 ],
            "obj-7::obj-45": [ "f_module_9_file", "live.menu", 0 ],
            "obj-7::obj-48": [ "f_module_10_disp", "live.menu", 0 ],
            "obj-7::obj-49": [ "f_module_10_file", "live.menu", 0 ],
            "obj-7::obj-8": [ "f_module_0_disp", "live.menu", 0 ],
            "obj-7::obj-9": [ "f_module_0_file", "live.menu", 0 ],
            "obj-83::obj-20": [ "lvl_a", "lvl_a", 0 ],
            "obj-83::obj-23": [ "lvl_b", "lvl_b", 0 ],
            "obj-83::obj-26": [ "mix_pct[7]", "mix_pct", 0 ],
            "obj-83::obj-29": [ "mode[7]", "mode", 0 ],
            "obj-83::obj-32": [ "range_mode", "range_mode", 0 ],
            "obj-83::obj-35": [ "dissolve_seed", "dissolve_seed", 0 ],
            "obj-86::obj-20": [ "threshold[6]", "threshold", 0 ],
            "obj-86::obj-23": [ "softness[8]", "softness", 0 ],
            "obj-86::obj-26": [ "amount[2]", "amount", 0 ],
            "obj-86::obj-29": [ "force[3]", "force", 0 ],
            "obj-86::obj-32": [ "rim[1]", "rim", 0 ],
            "obj-86::obj-35": [ "attack[2]", "attack", 0 ],
            "obj-86::obj-38": [ "release[3]", "release", 0 ],
            "obj-86::obj-41": [ "invert[2]", "invert", 0 ],
            "obj-86::obj-44": [ "impulse[1]", "impulse", 0 ],
            "obj-8::obj-20": [ "s1_cx", "s1_cx", 0 ],
            "obj-8::obj-23": [ "s1_cy", "s1_cy", 0 ],
            "obj-8::obj-26": [ "s1_conv", "s1_conv", 0 ],
            "obj-8::obj-29": [ "s1_curl", "s1_curl", 0 ],
            "obj-8::obj-32": [ "s2_cx", "s2_cx", 0 ],
            "obj-8::obj-35": [ "s2_cy", "s2_cy", 0 ],
            "obj-8::obj-38": [ "s2_conv", "s2_conv", 0 ],
            "obj-8::obj-41": [ "s2_curl", "s2_curl", 0 ],
            "obj-8::obj-44": [ "s3_cx", "s3_cx", 0 ],
            "obj-8::obj-47": [ "s3_cy", "s3_cy", 0 ],
            "obj-8::obj-50": [ "s3_conv", "s3_conv", 0 ],
            "obj-8::obj-53": [ "s3_curl", "s3_curl", 0 ],
            "obj-8::obj-56": [ "falloff", "falloff", 0 ],
            "obj-8::obj-59": [ "cx_amt", "cx_amt", 0 ],
            "obj-8::obj-62": [ "cy_amt", "cy_amt", 0 ],
            "obj-8::obj-65": [ "conv_amt", "conv_amt", 0 ],
            "obj-8::obj-68": [ "curl_amt", "curl_amt", 0 ],
            "obj-8::obj-901": [ "nodes", "nodes", 0 ],
            "obj-8::obj-902::obj-2": [ "vs_phase_ctrl", "vs_phase_ctrl", 0 ],
            "obj-95::obj-20": [ "depth", "depth", 0 ],
            "obj-95::obj-23": [ "offset[2]", "offset", 0 ],
            "obj-95::obj-26": [ "interp", "interp", 0 ],
            "obj-95::obj-29": [ "freeze", "freeze", 0 ],
            "obj-99::obj-20": [ "cx[3]", "cx", 0 ],
            "obj-99::obj-23": [ "cy[2]", "cy", 0 ],
            "obj-99::obj-26": [ "convergence[1]", "convergence", 0 ],
            "obj-99::obj-29": [ "curl[1]", "curl", 0 ],
            "obj-99::obj-32": [ "falloff[6]", "falloff", 0 ],
            "obj-99::obj-35": [ "cx_amt[2]", "cx_amt", 0 ],
            "obj-99::obj-38": [ "cy_amt[2]", "cy_amt", 0 ],
            "obj-99::obj-41": [ "convergence_amt[1]", "convergence_amt", 0 ],
            "obj-99::obj-44": [ "curl_amt[2]", "curl_amt", 0 ],
            "obj-9::obj-125": [ "panel_toggle[1]", "panel_toggle", 0 ],
            "obj-9::obj-20": [ "courses", "courses", 0 ],
            "obj-9::obj-21": [ "bond", "bond", 0 ],
            "obj-9::obj-22": [ "offset", "offset", 0 ],
            "obj-9::obj-23": [ "angle", "angle", 0 ],
            "obj-9::obj-24": [ "skip", "skip", 0 ],
            "obj-9::obj-26": [ "regularity", "regularity", 0 ],
            "obj-9::obj-27": [ "drift", "drift", 0 ],
            "obj-9::obj-28": [ "phase", "phase", 0 ],
            "obj-9::obj-29": [ "speed_var", "speed_var", 0 ],
            "obj-9::obj-30": [ "mortar", "mortar", 0 ],
            "obj-9::obj-31": [ "softness[1]", "softness", 0 ],
            "obj-9::obj-32": [ "width", "width", 0 ],
            "obj-9::obj-33": [ "roundness", "roundness", 0 ],
            "obj-9::obj-35": [ "course_color", "course_color", 0 ],
            "obj-9::obj-36": [ "brick_color", "brick_color", 0 ],
            "obj-9::obj-90": [ "course_seed", "course_seed", 0 ],
            "obj-9::obj-91": [ "brick_seed", "brick_seed", 0 ],
            "parameterbanks": {
                "0": {
                    "index": 0,
                    "name": "",
                    "parameters": [ "-", "-", "-", "-", "-", "-", "-", "-" ],
                    "buttons": [ "-", "-", "-", "-", "-", "-", "-", "-" ]
                }
            },
            "parameter_overrides": {
                "obj-100::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "omega[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-100::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "inflow[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-100::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "tilt[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-100::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[13]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-100::obj-32": {
                    "parameter_longname": "speed[3]"
                },
                "obj-101::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-101::obj-23": {
                    "parameter_longname": "scale[5]"
                },
                "obj-101::obj-26": {
                    "parameter_longname": "rate[1]"
                },
                "obj-101::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[14]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-102::obj-26": {
                    "parameter_longname": "depth[1]"
                },
                "obj-102::obj-59": {
                    "parameter_longname": "gain[15]"
                },
                "obj-103::obj-38": {
                    "parameter_longname": "tilt[3]"
                },
                "obj-103::obj-92": {
                    "parameter_longname": "gain[16]"
                },
                "obj-103::obj-95": {
                    "parameter_longname": "bypass[2]"
                },
                "obj-104::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "polar_sw[1]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-104::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "flow[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-104::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "push[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-104::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "lift[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-104::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "settle[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-104::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "dry[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-104::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_longname": "speed[4]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-104::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_longname": "flood[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-104::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_longname": "feed[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-104::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_longname": "fade[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[17]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mix_pct[8]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_longname": "size[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_longname": "thresh[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-106::obj-50": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-10::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "z2",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-10::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "z5",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-10::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "ph0",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-10::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "ph3",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-10::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "ph6",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-10::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "reflectamt",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-10::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_longname": "view_mode",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-10::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mode[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-10::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_longname": "view_mode[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-10::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "pitch[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-50": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-53": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-56": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-59": {
                    "parameter_invisible": 0,
                    "parameter_longname": "spacing[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-62": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-65": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-68": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-71": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-74": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-112::obj-77": {
                    "parameter_invisible": 0,
                    "parameter_longname": "drift[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-115::c_depth": {
                    "parameter_longname": "depth[2]"
                },
                "obj-115::c_freq": {
                    "parameter_longname": "freq[3]",
                    "parameter_range": [ 0.0, 1.0 ]
                },
                "obj-115::c_offset": {
                    "parameter_longname": "offset[3]"
                },
                "obj-115::c_phase": {
                    "parameter_longname": "phase[4]"
                },
                "obj-115::c_shape": {
                    "parameter_longname": "shape[2]"
                },
                "obj-116::c_bipolar": {
                    "parameter_longname": "bipolar[1]"
                },
                "obj-116::c_depth": {
                    "parameter_longname": "depth[3]"
                },
                "obj-116::c_offset": {
                    "parameter_longname": "offset[4]"
                },
                "obj-11::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-11::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-11::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-11::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "angle[1]",
                    "parameter_modmode": 3,
                    "parameter_shortname": "angle",
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-11::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-11::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-11::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-11::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-11::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-11::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_longname": "softness[3]",
                    "parameter_modmode": 3,
                    "parameter_shortname": "softness",
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-12::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "zoom[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-12::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-12::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-12::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-13::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "cx[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-13::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-13::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "rotate[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-13::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "zoom[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-13::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-14::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-14::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-14::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-14::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-17::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "intensity",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-17::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "scale[1]",
                    "parameter_modmode": 3,
                    "parameter_shortname": "scale",
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-17::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "softness[2]",
                    "parameter_modmode": 3,
                    "parameter_shortname": "softness",
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-17::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "color_shift[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-19::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "hue_upper[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-19::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-19::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "edge_falloff[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-19::obj-904": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-19::obj-905": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-19::obj-906": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-1::obj-14": {
                    "parameter_longname": "live.menu[1]"
                },
                "obj-1::obj-16": {
                    "parameter_longname": "live.menu[2]"
                },
                "obj-1::obj-18": {
                    "parameter_longname": "live.menu[16]"
                },
                "obj-1::obj-22": {
                    "parameter_longname": "live.menu[17]"
                },
                "obj-20::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mid_high",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-20::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "lum_shift[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-20::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "edge_falloff[3]",
                    "parameter_modmode": 3,
                    "parameter_shortname": "edge_falloff",
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-20::obj-901": {
                    "parameter_longname": "live.numbox[3]"
                },
                "obj-20::obj-904": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mid_high[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-20::obj-905": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-20::obj-906": {
                    "parameter_invisible": 0,
                    "parameter_longname": "edge_falloff[4]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-21::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-21::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-21::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-21::obj-29": {
                    "parameter_longname": "live.numbox"
                },
                "obj-21::obj-901": {
                    "parameter_longname": "live.numbox[4]"
                },
                "obj-21::obj-904": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mid_high[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-21::obj-905": {
                    "parameter_invisible": 0,
                    "parameter_longname": "low_mid[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-23::obj-26": {
                    "parameter_longname": "freq[1]"
                },
                "obj-24::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-24::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-24::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-24::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mix_amt",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-24::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "separate",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-24::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mode[1]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-24::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-24::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-25::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "zoom[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-25::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "drift[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-25::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "density[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-25::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-25::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-25::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_longname": "angle[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-25::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-25::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "shape[1]",
                    "parameter_modmode": 3,
                    "parameter_shortname": "shape",
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-50": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-53": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-56": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mix_pct[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-901": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-27::obj-912": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-28::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "strength",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-28::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-28::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-28::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-29::obj-20": {
                    "parameter_longname": "density[2]"
                },
                "obj-29::obj-23": {
                    "parameter_longname": "jitter[1]"
                },
                "obj-29::obj-26": {
                    "parameter_longname": "size[1]"
                },
                "obj-29::obj-32": {
                    "parameter_longname": "strength[4]"
                },
                "obj-29::obj-47": {
                    "parameter_longname": "phase[1]"
                },
                "obj-2::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mode[5]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-2::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "attack[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-2::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "release[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-2::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "threshold[5]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-2::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-2::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-2::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-2::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-2::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-2::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-30::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "strength[3]",
                    "parameter_modmode": 3,
                    "parameter_shortname": "strength",
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-30::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mix_pct[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-31::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "strength[2]",
                    "parameter_modmode": 3,
                    "parameter_shortname": "strength",
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-31::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "length",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-31::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "falloff[2]",
                    "parameter_modmode": 3,
                    "parameter_shortname": "falloff",
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-31::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "color_shift[3]",
                    "parameter_modmode": 3,
                    "parameter_shortname": "color_shift",
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-31::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "color_shift[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-32::obj-19a": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-32::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-32::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-32::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-32::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-32::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-32::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-32::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-33::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "density[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "angle[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "offset[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "phase[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_longname": "softness[4]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-33::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-50": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-53": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-56": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-33::obj-59": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-34::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-34::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "rotation[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-34::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "scale[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-35::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-35::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-35::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-35::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-35::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-35::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-35::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-39::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-39::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_longname": "softness[5]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_longname": "jitter[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-50": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-53": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-56": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-59": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-62": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-65": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-68": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-71": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-74": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-77": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-80": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-83": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-39::obj-86": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "radius[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "freq[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "decay[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "phase[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "direction[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_longname": "angle[6]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-50": {
                    "parameter_invisible": 0,
                    "parameter_longname": "jitter[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-53": {
                    "parameter_invisible": 0,
                    "parameter_longname": "color_mix[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-56": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[12]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-59": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mix_pct[4]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-62": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-3::obj-65": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-40::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-50": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-53": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-56": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-40::obj-59": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-41::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "dt[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-41::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-41::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-41::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-41::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "thresh[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-41::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-41::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-41::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-42::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "angle[4]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-42::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-43::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-43::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "dt[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-43::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-43::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-43::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-43::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[4]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-43::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_longname": "drift[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-45::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-45::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-45::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "tilt[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-45::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[5]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-45::obj-32": {
                    "parameter_longname": "speed[1]"
                },
                "obj-46::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "scale[4]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-46::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[6]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-46::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-46::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-46::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "decay[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-46::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "injection[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-46::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-46::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-46::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mix_pct[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-48::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[7]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-48::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "reach[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-48::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "threshold[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-48::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mode[3]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-49::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-49::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-49::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-4::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-4::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-4::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-4::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mode[6]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-4::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-4::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-4::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-50::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "speed[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-50::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-50::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-50::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-50::obj-32": {
                    "parameter_longname": "edge[1]"
                },
                "obj-50::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "force[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-50::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_longname": "strength[5]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-50::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[8]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-50::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "r_lift[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "r_gamma[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "r_gain[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "g_lift[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "g_gamma[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "g_gain[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_longname": "b_lift[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_longname": "b_gamma[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_longname": "b_gain[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_longname": "m_lift[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-50": {
                    "parameter_invisible": 0,
                    "parameter_longname": "m_gamma[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-51::obj-53": {
                    "parameter_invisible": 0,
                    "parameter_longname": "m_gain[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-52::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-52::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-52::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "dispersion[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-52::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-52::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "falloff[4]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-52::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "threshold[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-52::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-52::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_longname": "strength[6]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-52::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-54::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "radius[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-54::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "falloff[5]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-54::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[9]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-54::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mix_pct[5]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-54::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-54::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "direction[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-55::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "reach[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-55::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "spread[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-55::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "threshold[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-55::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "threshold_width[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-55::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-55::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[10]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-55::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mix_pct[6]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-59::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "strength[7]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-59::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "radius[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-5::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_range": [ -1.0, 1.0 ],
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-5::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "tilt",
                    "parameter_modmode": 3,
                    "parameter_range": [ -1.0, 1.0 ],
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-5::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "slope",
                    "parameter_modmode": 3,
                    "parameter_range": [ -1.0, 1.0 ],
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-5::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-5::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-5::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-5::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-5::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-5::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-5::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_range": [ -1.0, 1.0 ],
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-62::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-69::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-6::obj-23": {
                    "parameter_longname": "scale[2]"
                },
                "obj-6::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-70::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-70::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "length[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-70::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-70::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-70::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "strength[8]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-71::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-71::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-71::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-71::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "softness[6]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-71::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-71::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-75::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "reach[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-75::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-75::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "density[4]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-75::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-75::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-75::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-75::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-75::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-76::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mode[4]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-76::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "angle[5]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-76::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gain[11]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-76::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "gate[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-77::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "threshold[4]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-77::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "softness[7]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-77::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-77::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "force[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-77::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-77::obj-38": {
                    "parameter_longname": "release[1]"
                },
                "obj-77::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_longname": "invert[1]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-77::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-78::d_amount": {
                    "parameter_longname": "amount[1]"
                },
                "obj-7::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "cx",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-83::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-83::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-83::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mix_pct[7]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-83::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "mode[7]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-83::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 9
                },
                "obj-83::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-86::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "threshold[6]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-86::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "softness[8]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-86::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "amount[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-86::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "force[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-86::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "rim[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-86::obj-35": {
                    "parameter_longname": "attack[2]"
                },
                "obj-86::obj-38": {
                    "parameter_longname": "release[3]"
                },
                "obj-86::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_longname": "invert[2]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-86::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_longname": "impulse[1]",
                    "parameter_modmode": 0,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-47": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-50": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-53": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-56": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-59": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-62": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-65": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-8::obj-68": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-95::obj-23": {
                    "parameter_longname": "offset[2]"
                },
                "obj-99::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_longname": "cx[3]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-99::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_longname": "cy[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-99::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_longname": "convergence[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-99::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_longname": "curl[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-99::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_longname": "falloff[6]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-99::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_longname": "cx_amt[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-99::obj-38": {
                    "parameter_invisible": 0,
                    "parameter_longname": "cy_amt[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-99::obj-41": {
                    "parameter_invisible": 0,
                    "parameter_longname": "convergence_amt[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-99::obj-44": {
                    "parameter_invisible": 0,
                    "parameter_longname": "curl_amt[2]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-125": {
                    "parameter_longname": "panel_toggle[1]"
                },
                "obj-9::obj-20": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-21": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-22": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-23": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-24": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-26": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-27": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-28": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-29": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-30": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-31": {
                    "parameter_invisible": 0,
                    "parameter_longname": "softness[1]",
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-32": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-33": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-35": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-36": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-90": {
                    "parameter_invisible": 0,
                    "parameter_modmode": 3,
                    "parameter_steps": 0,
                    "parameter_type": 0,
                    "parameter_unitstyle": 1
                },
                "obj-9::obj-91": {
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