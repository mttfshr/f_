"""
f_sirds — definition.py

Single Image Random Dot Stereogram (SIRDS) generator. Strip-based real-time
construction per Policarpo, "Real-Time Stereograms," GPU Gems Ch. 41 (2004).

NOT built via build/build_patcher.py -- pix_chain as currently
specced only wires live params (depth_factor, bypass) to the "primary"
node, but this module needs every depth-driven stage to receive both.
Built via the dedicated src/f_sirds/build_sirds.py instead, following
the f_vf_advect precedent (custom builder script, definition.py stays the
documented source of truth). See docs/f-reference/f_sirds.md for the full
research writeup this build is based on.

Architecture: num_strips is a FIXED BUILD-TIME CONSTANT (12, proven working
in scratch testing), not a live param -- decided explicitly in session,
see HANDOFF. strip_width = 1/(num_strips+1), baked as a literal into every
stage's codebox at generation time, not a runtime Param.

13 total jit.gl.pix nodes:
  - stage0 (reference/seed): tiles pattern periodically, no depth, no mask.
  - stage1..stage12 (depth-driven): each reads the previous stage's output,
    displaced by depth in its own strip; passes through elsewhere.
    Byte-identical codebox apart from the baked stage_index constant.
  - stage12 is primary -- its output is the module's outlet.

A read that would land in the stage's own strip (a positive depth * depth_factor)
takes one more repeat, and the chain is read in whole texels (2026-12-25).

Every stage draws at the render size (`r dim`, `@adapt 0`), whatever size the
pattern and depth textures are.

Bypass is Max's own @bypass (gate G-bypass-native): the toggle sends
`bypass 1` to all 13 pix, so the module outputs the pattern at the render
size, not tiled. The depth stages' `Param bypass` is not driven by the toggle.
"""

NUM_STRIPS = 12
STRIP_WIDTH = 1.0 / (NUM_STRIPS + 1)

patcher = {
    # Identity
    "name":               "f_sirds",
    "prefix":             "sirds",
    "title":              "SIRDS",

    # Presentation
    "presentation_width":  190,
    "presentation_height": 130,

    # Archetype -- processor: pattern texture on in0
    "archetype": "processor",

    # Depth texture -- broadcast mod_inlet (every depth-driven stage reads it,
    # not just primary -- see build_sirds.py, this is the documented intent,
    # not literally consumed by build_patcher.py's default single-target wiring)
    "mod_inlets": [
        {
            "label":       "depth",
            "vs_instate":  True,
            "state_param": None,  # no src_mode gating needed -- vs_black
                                  # depth (all-zero) already means "no
                                  # displacement," a graceful default
        },
    ],

    "outlets": [
        {"comment": "sirds"},
    ],

    "params": [
        {
            "name": "depth_factor", "type": "float",
            "min": -0.3, "max": 0.3, "default": 0.0,
            "hint": "Depth -> horizontal displacement scaling. Range "
                    "tightened from the theoretical -1..1 to the practical "
                    "-0.3..0.3 -- values beyond that mostly just distort "
                    "rather than adding usable depth (confirmed empirically "
                    "in session). Sign flips displacement direction "
                    "(differs from GPU Gems' abs()+invert convention -- "
                    "not yet reconciled, see docs/f-reference/f_sirds.md "
                    "Open Questions).",
            "label": "depth",
        },
        {
            "name": "bypass", "type": "bypass",
        },
    ],

    # Multi-pix chain -- documented here for reference; build_sirds.py
    # generates this same structure programmatically (stage_index and
    # strip_width baked as literals via .format(), not read from this list).
    "pix_chain": [
        {
            "id": "stage0", "name": "#0_sirds_stage0",
            "gen": "codebox_stage0.gen",
            "n_inlets": 1, "n_outlets": 1,
            "primary": False,
        },
    ] + [
        {
            "id": f"stage{i}", "name": f"#0_sirds_stage{i}",
            "gen": "codebox_stage_n.gen",
            "n_inlets": 2, "n_outlets": 1,
            "primary": (i == NUM_STRIPS),
        }
        for i in range(1, NUM_STRIPS + 1)
    ],

    # Cross-pix wiring -- documented here; build_sirds.py generates the
    # equivalent chain programmatically, plus the depth_factor/bypass/depth
    # broadcast to every depth-driven stage that this schema can't express.
    "pix_wires": (
        [["stage0", 0, "stage1", 0]] +
        [[f"stage{i}", 0, f"stage{i+1}", 0] for i in range(1, NUM_STRIPS)]
    ),
}
