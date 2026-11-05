#!/usr/bin/env python3
"""Rebuild every images/lang/*.png from the g_*.scad beside this file.

The mode and distance for each is a deliberate choice, not a default -- see
README.md. Keeping them here rather than in a shell loop means a regenerated
image is reproducible instead of depending on what was typed that day.
"""
import subprocess, sys
from pathlib import Path

HERE = Path(__file__).parent
STYLE_CAM = "0,0,0,55,0,25,70"   # sphere-style strip, and the simplify pair
REPAIR_CAM = "0,0,0,55,0,25,95"  # the mesh_repair pair -- a 20mm cube needs
                                 # more back-off than a 20mm sphere

# name -> (mode, distance)
SPEC = {
    # Drawn WITH the wireframe: the whole point of style= is how the surface
    # is triangulated, so the triangulation is the subject.
    **{f"sphere-style-{s}": (f"fixed:{STYLE_CAM},edges", None)
       for s in ("orig", "aligned", "stagger", "octa", "icosa")},
    # The simplify pair shares that camera for the same reason: the two are
    # read against each other, so they cannot be framed independently.
    # Edges on, because the triangle count is the whole subject.
    **{f"simplify-{k}": (f"fixed:{STYLE_CAM},edges", None)
       for k in ("dense", "coarse")},
    # Same again for mesh_repair: the filled fan is only visible as wireframe,
    # and the hole has to be seen to be in the same place as what covers it.
    # ,bf on the open one only: the magenta backsides are what say "this is
    # a surface, not a solid". On the repaired one there are none to show.
    "mesh-repair-open":   (f"fixed:{REPAIR_CAM},edges,bf", None),
    "mesh-repair-closed": (f"fixed:{REPAIR_CAM},edges", None),
    "cube": ("3d", None), "sphere": ("3d", None), "polyhedron": ("3d", None),
    "cylinder": ("3d", None), "cylinder-cone": ("3d", None),
    "union": ("3d", None), "difference": ("3d", None), "intersection": ("3d", None),
    "hull": ("3d", None), "minkowski": ("3d", None),
    "intersection-for": ("3d", None),
    "minkowski-difference": ("3d", None),
    "offset-3d": ("3d", None),             # delta=, chamfer=, r= side by side
    "linear-extrude": ("3d", None), "linear-extrude-twist": ("3d", None),
    "rotate-extrude": ("3d", None),
    "roof": ("3d", None), "roof-complex": ("3d", None), "roof-letter": ("3d", None),
    "highlight": ("3d", None), "background": ("3d", None),
    "square": ("2d", None), "circle": ("2d", None), "polygon": ("2d", None),
    # Needs Geeza Pro and Devanagari MT -- macOS system fonts. Elsewhere,
    # substitute faces that have the glyphs.
    "text": ("2d", None),
    "offset": ("2d", None), "fill": ("2d", None),
    # Reads g_surface.dat beside it -- surface() resolves the path against the
    # script, not the cwd, so mkimg.sh cd-ing elsewhere does not matter.
    "surface": ("3d", None),
    # Shown in 3D on purpose: the point is the shadow lying under the solid.
    "projection": ("3d", None), "projection-cut": ("3d", None),
    # center= needs the origin visible, so a fixed distance and axes -- auto
    # framing centres the subject and hides the very thing being shown.
    "sq-origin": ("2do", 130), "sq-center-origin": ("2do", 130),
    # levelset: each shows something the operation alone can do.
    "levelset-metaballs": ("3d", None),   # blending -- no boolean does this
    "levelset-gyroid": ("3d", None),      # a surface that exists only as an equation
    "levelset-shell": ("3d", None),       # a bounded isovalue range, cut open
    "levelset-2d": ("2d", None),          # 2D contours
}
RENAME = {"center3d": "cube-origin", "center3dc": "cube-center-origin"}
SPEC.update({"cube-origin": ("3do", 130), "cube-center-origin": ("3do", 130)})

def src_for(name):
    for stem, out in RENAME.items():
        if out == name:
            return HERE / f"g_{stem}.scad"
    return HERE / f"g_{name}.scad"

bad = 0
for name, (mode, dist) in sorted(SPEC.items()):
    src = src_for(name)
    if not src.exists():
        print(f"  MISSING SOURCE {src.name}"); bad += 1; continue
    cmd = [str(HERE / "mkimg.sh"), str(src),
           str(HERE.parent / "images" / "lang" / f"{name}.png"), mode, "300"]
    if dist: cmd.append(str(dist))
    r = subprocess.run(cmd, capture_output=True, text=True)
    out = (r.stdout + r.stderr).strip()
    print(out or f"  {name}: no output")
    if "INVERTED" in out: bad += 1
sys.exit(1 if bad else 0)
