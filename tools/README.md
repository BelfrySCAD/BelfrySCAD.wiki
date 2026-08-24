# Regenerating the language images

`images/lang/*.png` are rendered by BelfrySCAD itself, headlessly, from the
`g_*.scad` sources beside this file. Nothing is drawn by hand, so a change in
how the app renders shows up in the docs the next time these are rebuilt.

```
./mkimg.sh g_cube.scad ../images/lang/cube.png 3d 300
```

`mkimg.sh <scad> <out.png> <mode> <size> [dist]`

| mode | what it does | use for |
|---|---|---|
| `3d` / `2d` | `--viewall` keeps the rotation and fits only the distance | a standalone illustration, framed to its own subject |
| `3do` / `2do` | fixed distance, axes drawn | anything about `center=` — auto-framing hides the very difference being shown |
| `fixed:<spec>` | one explicit camera | a comparison **set**, where sizes must stay comparable across images (the `sphere-style-*` strip) |

Every image is rendered at **3× and downsampled**, which is both better
looking and how the silhouette artifact below gets averaged away.

## Two things worth knowing

**The magenta repaint.** The viewport paints backfaces a hardcoded
`(255,0,255)` as its inverted-normal cue. Drawn *with edges*, a few silhouette
pixels of a closed solid lose the depth tie and show it — an artifact the
shader already half-mitigates with a depth nudge. `mkimg.sh` repaints those
from a neighbouring pixel, so the documentation shows geometry rather than a
rendering bug. It reports the count.

**A big count means the winding is wrong, not that the artifact is bad.**
`g_polyhedron.scad` first reported 78,517 px (61%) — that was the whole solid
rendering inside-out because its faces were wound the wrong way, not a
fringe. Check with the volume sign rather than by eye:

```openscad
echo(render() { polyhedron(points=pts, faces=f); }.volume);   // negative == inverted
```
