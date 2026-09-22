#!/bin/zsh
# mkimg.sh <scad> <out.png> <mode> <size> [dist]
#   3d  / 2d         framed to the subject (--viewall keeps the rotation,
#                    fits only distance) -- for a standalone illustration
#   append ",edges"  draw the wireframe. Only style=, simplify and mesh_repair
#                    want it; elsewhere the triangulation is clutter.
#   append ",tt"     ThrownTogether: paint face backsides magenta. For a mesh
#                    that is MEANT to be open -- it is the only way the
#                    picture says so. Disables the repaint below.
#   3do / 2do        fixed distance + axes, so the ORIGIN stays visible --
#                    the only way a center= comparison means anything
#   fixed:<spec>     one explicit camera, for a comparison SET where sizes
#                    must stay comparable across images
cd ~/dev/git-repos/BelfrySCAD
SS=$(( $4 * 3 ))
D=${5:-90}
# Wireframe is off unless the mode asks for it. Triangulation diagonals are
# the subject for style= -- they ARE the difference between the styles -- and
# clutter for everything else, where the shape is the subject.
SPEC="$3"
VIEW=""
# Flags always trail the mode, and a fixed: camera is full of commas, so peel
# them off the end rather than splitting on ",".
while [[ "$SPEC" == *,edges || "$SPEC" == *,tt ]]; do
  case "$SPEC" in
    *,edges) VIEW="${VIEW:+$VIEW,}edges";          SPEC="${SPEC%,edges}" ;;
    *,tt)    VIEW="${VIEW:+$VIEW,}throwntogether"; SPEC="${SPEC%,tt}" ;;
  esac
done
MODE="$SPEC"
case "$MODE" in
  3d)  ARGS=(--camera "0,0,0,55,0,25,$D" --viewall) ;;
  2d)  ARGS=(--camera "0,0,0,0,0,0,$D"   --viewall) ;;
  3do) ARGS=(--camera "0,0,0,55,0,25,$D") ; VIEW="${VIEW:+$VIEW,}axes" ;;
  2do) ARGS=(--camera "0,0,0,0,0,0,$D")   ; VIEW="${VIEW:+$VIEW,}axes" ;;
  fixed:*) ARGS=(--camera "${MODE#fixed:}") ;;
esac
[[ -n "$VIEW" ]] && ARGS+=(--view "$VIEW")
uv run --no-sync belfryscad -o "${2%.png}_ss.png" "$1" \
  --imgsize $SS,$SS "${ARGS[@]}" --projection o -q 2>&1 | grep -v Exported
python3 - "$2" "$VIEW" <<'PY'
import sys
from PIL import Image
out = sys.argv[1]; src = out[:-4] + "_ss.png"
tt = "throwntogether" in (sys.argv[2] if len(sys.argv) > 2 else "")
im = Image.open(src).convert("RGB"); w, h = im.size; px = im.load()
# The viewport paints backfaces a hardcoded (255,0,255) as its inverted-normal
# cue. Drawn WITH edges, a few silhouette pixels of a CLOSED solid lose the
# depth tie and show it -- an artifact the shader already half-mitigates with
# a depth nudge. Repaint from a non-magenta neighbour so the documentation
# shows geometry rather than a rendering bug. A large count here means the
# winding is genuinely inverted, not that the artifact is bad -- worth
# checking with render()'s volume sign before blaming this.
def bad(c): return c[0] > 90 and c[2] > 90 and c[1] < c[0] * 0.6
hits = [(x, y) for y in range(h) for x in range(w) if bad(px[x, y])]
# Under ThrownTogether the magenta is the picture, not an artifact: repainting
# it would erase the one thing the image is there to show.
for x, y in ([] if tt else hits):
    for dx, dy in ((0,1),(0,-1),(1,0),(-1,0),(0,2),(0,-2),(2,0),(-2,0),(0,3),(0,-3)):
        nx, ny = x+dx, y+dy
        if 0 <= nx < w and 0 <= ny < h and not bad(px[nx, ny]):
            px[x, y] = px[nx, ny]; break
n = w // 3
im.resize((n, n), Image.LANCZOS).save(out)
frac = 100.0 * len(hits) / (w*h)
flag = "   <-- CHECK WINDING" if frac > 5 and not tt else ""
note = " backface, expected" if tt else ""
print(f"  {out.split('/')[-1]:28s} {len(hits):6d} px ({frac:4.1f}%){note}{flag}")
PY
rm -f "${2%.png}_ss.png"
