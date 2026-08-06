# Exporting

**File ▸ Export…** writes the last render's geometry to a file.

If nothing has been rendered yet, export tells you so — render first (**F6**).

---

## Formats

| Format | Extension | Notes |
|---|---|---|
| **STL** | `.stl` | Binary by default. The universal 3D-printing format |
| **OBJ** | `.obj` | Text, widely supported by DCC tools |
| **3MF** | `.3mf` | **Preserves per-object colour**; only offered when `lib3mf` is available |

3MF is unavailable on ARM64 (Apple Silicon, ARM Linux) because `lib3mf` publishes no wheel for it. The option is simply omitted there.

STL and OBJ carry no colour. If your model uses `color()` and you care about it, export 3MF.

An extension is appended automatically if you leave it off.

---

## What gets exported

The geometry from the **last render**, exactly as shown in the viewport, minus display-only elements:

| | Exported? |
|---|---|
| Normal geometry | yes |
| `#` highlighted | **yes** — the highlight is display-only |
| `%` background | no |
| `*` disabled | no |
| `!` show-only | that subtree only, since it restricts the render itself |

If an export comes out missing parts or containing an unexpected extra, check for a stray [modifier character](Language-Modifier-Characters) first.

Bodies are merged into one mesh for STL and OBJ. 3MF keeps them as separate objects with their own colours.

---

## Preparing a model for printing

- **Render at final resolution.** Set `$fa`/`$fs` low (`$fa = 1; $fs = 0.3;`) before exporting — a coarse preview mesh exports exactly as coarse as it looks.
- **Check it's actually one solid.** The console reports the bounding box; the AI Chat pane's `describe_geometry` reports volume, genus and per-part counts. A model that should be one part but reports three has a gap somewhere.
- **Make cutters overhang.** A subtracting solid whose face lies exactly on the surface it cuts leaves a zero-thickness sliver that some slicers choke on.
- **Open meshes export as surfaces, not solids.** A `polyhedron()` whose faces don't close is drawn and exported as loose triangles, with a console warning. Most slicers will refuse it or attempt a repair — treat that warning as a defect to fix, not a formatting quirk. A body whose *vertex data* is broken (a `nan` coordinate) is discarded outright; the console says which.

---

## From the command line

Headless, with no window:

```bash
belfryscad -o part.stl model.scad
belfryscad -o part.obj model.scad
belfryscad -o part.3mf model.scad

# ASCII STL instead of binary
belfryscad -o part.stl --export-format asciistl model.scad

# With parameter overrides
belfryscad -o part.stl -D 'width=40' -D 'holes=6' model.scad

# From a Customizer preset
belfryscad -o part.stl -p model.json -P Large model.scad
```

### Images

`.png` output renders an image instead of a mesh:

```bash
belfryscad -o preview.png --viewall --imgsize 1600,1200 model.scad
belfryscad -o preview.png --camera 0,0,0,55,0,25,140 --projection o model.scad
belfryscad -o preview.png --view axes,scales --colorscheme Cornfield model.scad
```

### Animation frames

```bash
belfryscad -o frame.png --animate 60 --animate_dir ./frames model.scad
```

See [Command Line](Command-Line) for every option, and [Animation](Animation) for turning frames into video.

---

## What isn't supported

**STEP and other B-rep formats.** Manifold produces triangle meshes; STEP is a boundary representation of exact surfaces. Exporting a faceted mesh as STEP is possible but produces a solid made of thousands of tiny planar faces — of very limited use to any downstream CAD tool. It remains under investigation rather than promised.

**2D formats (SVG, DXF).** BelfrySCAD imports both but does not currently export them. To get a 2D outline out, `projection()` it and extrude a thin plate, or import the STL into a 2D tool.
