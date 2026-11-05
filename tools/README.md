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

Append **`,edges`** to draw the wireframe. The `sphere-style-*` strip, the
`simplify-*` pair and the `mesh-repair-*` pair use it: in all three, how the
surface is triangulated *is* the subject. Append **`,bf`** to paint face backsides
magenta (`--view backfaces`) — only `mesh-repair-open` uses it, and it turns
off the repaint described below, since there the magenta is the point. Everywhere else the shape is the subject and the diagonals are
clutter — a `cube` should look like a box, not like two triangles per face.

Every image is rendered at **3× and downsampled**, which is both better
looking and how the silhouette artifact below gets averaged away.

## Regenerating everything

```
python3 regen.py
```

Rebuilds all 47 from the sources here, with the mode and distance each one
needs recorded in the script rather than typed on the day.

## The backface count

Every image reports one. **It should be 0.** The viewport paints backfaces a
hardcoded `(255,0,255)` as its inverted-normal cue, and a closed solid should
never show any -- so a nonzero count means the *winding* is inverted and the
solid is being rendered from inside, not that the renderer is misbehaving.

Check with the volume sign rather than by eye, since a reversed mesh still
builds cleanly:

```openscad
echo(render() { polyhedron(points=pts, faces=f); }.volume);   // negative == inverted
```

That is not hypothetical: `g_polyhedron.scad` first reported **78,517 px
(61%)**, which was exactly this -- the tetrahedron's faces were wound the
wrong way round. `-560` before, `+560` after.

Before BelfrySCAD **0.81.1** a few silhouette pixels also leaked here with
edges on, and these images were repainted to hide it. That is fixed at source
now -- the edge pass biases its lines toward the viewer instead of shoving
surfaces back with a slope-scaled polygon offset, which at a near-edge-on
silhouette used to push a face behind its own backface -- so the repaint is
gone and the count is a pure winding check again.

The cue shades to `(k,0,k)`: green exactly 0, red equal to blue. `#` highlight
pink is `(177,111,111)` -- red well above green, green equal to blue -- so the
two are told apart on that, not on a brightness threshold. The looser test
this replaced counted the highlight overlay as backfaces and, while the
repaint still existed, erased it from `g_highlight.scad`'s image.

## Screenshots of the dialogs

`screenshot.py` grabs `images/library-manager.png` and `images/use-library.png`
straight from the real widgets:

```
uv run --no-sync python tools/screenshot.py    # from the BelfrySCAD checkout
```

It runs under `QT_QPA_PLATFORM=offscreen` and uses `QWidget.grab()`, so it
needs no display and no screen-recording permission — the dialogs are
rendered and captured in-process. It selects BOSL2 in the manager and
`gears.scad` in the picker so both panes actually show something, and waits
a few seconds first because the catalogue thumbnails and version checks
arrive over the network.
