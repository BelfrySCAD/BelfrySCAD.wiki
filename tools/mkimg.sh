#!/bin/zsh
# mkimg.sh <scad> <out.png> <mode> <size> [dist]
#   3d  / 2d         framed to the subject (--viewall keeps the rotation,
#                    fits only distance) -- for a standalone illustration
#   append ",edges"  draw the wireframe. Only style=, simplify and mesh_repair
#                    want it; elsewhere the triangulation is clutter.
#   append ",bf"     paint face backsides magenta. For a mesh that is MEANT to
#                    be open -- it is the only way the picture says so.
#                    Disables the repaint below.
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
while [[ "$SPEC" == *,edges || "$SPEC" == *,bf ]]; do
  case "$SPEC" in
    *,edges) VIEW="${VIEW:+$VIEW,}edges";          SPEC="${SPEC%,edges}" ;;
    *,bf)    VIEW="${VIEW:+$VIEW,}backfaces";      SPEC="${SPEC%,bf}" ;;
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
bf = "backfaces" in (sys.argv[2] if len(sys.argv) > 2 else "")
im = Image.open(src).convert("RGB"); w, h = im.size; px = im.load()
# The viewport's inverted-normal cue: a hardcoded (255,0,255) that shades to
# (k,0,k). Count it and report it -- on a closed solid it should be 0, so a
# nonzero count means the winding is inverted and the solid is being drawn
# from inside. Check with render()'s volume sign, not by eye.
#
# The green channel is exactly 0 and r == b, which is what separates the cue
# from `#` highlight pink -- (177,111,111), r >> g == b. A looser test used
# to catch the highlight overlay and, back when this repainted what it found,
# erased it.
def bad(c): return c[1] == 0 and c[0] > 40 and abs(c[0] - c[2]) <= 2
hits = sum(1 for y in range(h) for x in range(w) if bad(px[x, y]))
n = w // 3
im.resize((n, n), Image.LANCZOS).save(out)
frac = 100.0 * hits / (w*h)
flag = "   <-- CHECK WINDING" if frac > 1 and not bf else ""
note = " backface, expected" if bf else ""
print(f"  {out.split('/')[-1]:28s} {hits:6d} px ({frac:4.1f}%){note}{flag}")
PY
rm -f "${2%.png}_ss.png"
