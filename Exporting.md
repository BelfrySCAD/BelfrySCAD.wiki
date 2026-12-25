# Exporting

**File ▸ Export…** (⌘E) writes the current model to a file.

An export is always a [Render](Rendering#preview-and-render) — `$preview` false, `%` objects left out. If what's on screen is a Preview, or nothing has been rendered yet, Export makes a Render first and opens the save dialog once it lands. The viewport then shows the model as it was written.

The dialog opens on the model's own name: the source file's basename, in the source file's directory. Export the same design again and it starts in the folder that design was last exported to instead, so a separate output folder is chosen once. An untitled tab has no directory of its own, so its export starts in the folder a `.scad` file was last opened from or saved to (Documents if none). A script can override the name by setting [`$export_name`](Language-Special-Variables#export-name-export_name), so a parametric part can name itself after the parameters it was built with.

The format list opens on the format you exported last. Both are remembered between sessions.

### Quick Export

**File ▸ Quick Export…** (**F7**, or its toolbar button) is for exporting the same way again: the save dialog opens set to the last export's format, and the file is written with that format's options from last time, without asking for them. Like Export, it makes a Render first if needed. Before your first export, it is an ordinary Export….

F7 is OpenSCAD's Export as STL key; here it is whatever format you used last.

### Export as Image

**File ▸ Export as Image…** saves the viewport exactly as it is now — Preview or Render, the camera you set up — as a PNG at the viewport's size. **Edit ▸ Copy Viewport Image** (⇧⌘C) puts the same image on the clipboard. Both keep the viewport's background colour; neither is transparent. For an image with its own size and camera, use the [command line](#images).

---

## Formats

| Format | Extension | Color | Notes |
|---|---|:---:|---|
| **3MF** | `.3mf` | **yes** | The default. Per-object color, and per-triangle where a boolean produced it |
| **STL** | `.stl` | no | Binary by default. The universal 3D-printing format |
| **OBJ** | `.obj` | **yes** | Widely supported by DCC tools; writes a companion `.mtl` beside it |
| **AMF** | `.amf` | **yes** | XML. Color lives on the volume, so a multi-colored solid is written as one volume per color |
| **OFF** | `.off` | no | Plain-text mesh |
| **PLY** | `.ply` | **yes** | Per-vertex color |
| **VRML** | `.wrl` | **yes** | |
| **X3D** | `.x3d` | **yes** | |
| **POV-Ray** | `.pov` | **yes** | A scene for POV-Ray to render, framed by the viewport's camera — see below |
| **SVG** | `.svg` | stroke/fill | **2D only.** Millimeters at 1:1 — see below |
| **PDF** | `.pdf` | stroke/fill | **2D only.** Centered on a paper size, with a ruler |
| **DXF** | `.dxf` | no | **2D only.** Closed polylines for CAD and cutters |
| **CSG** | `.csg` | **yes** | The model as plain OpenSCAD calls, 2D or 3D, with its shapes kept exact |
| **STEP** | `.step` | no | **Needs [FreeCAD](https://www.freecad.org) installed.** Exact solids for other CAD programs |

### Color survives in the more capable formats

3MF is the default for exactly this reason. It records the color of every
object in the model — and, where a CSG merge left a surface with more than one
color on it, of every individual triangle.

That matters at the printer. Open a colored 3MF in a **multimaterial slicer**
— Bambu Studio, PrusaSlicer, OrcaSlicer — and each color arrives as its own
object or material, ready to assign to a filament or a tool. A model built with
`color()` prints in those colors instead of arriving as one anonymous gray
lump you have to paint by hand in the slicer.

**AMF** is the other format built for this. It stores color on the *volume*
rather than the triangle, so a single welded solid whose surface carries two
colors is written as one object containing two volumes — which is exactly the
shape a slicer wants when deciding what to print in which filament. Reach for
it when your slicer prefers AMF; otherwise 3MF is the better-supported of the
two.

OBJ, PLY, VRML and X3D carry color too, so any of them round-trips a colored
model into a renderer or DCC tool.

### Naming the parts

Without names, an export is split by color, and then (if you ask) into
separate pieces: two touching parts in one color weld into a single object,
and a slicer calls whatever comes out `Object 1`, `Object 2`.
[`export_as()`](Language-Extensions#export_as) names a part instead:

```openscad
export_as("jar") jar();
export_as("lid") translate([80, 0, 0]) lid();
```

3MF, OBJ and AMF then hold one object per name, `jar` and `lid`, whatever their
colors and however they touch. With **One object per disconnected piece** on, a
named part is split into its connected pieces, numbered `jar_1`, `jar_2`, ...;
with it off, each name is one object.

Put one `export_as()` inside another to make **one object of several parts**:
in 3MF the outer name is the object on the build plate and the inner names are
its parts, so a multi-color model loads as one object whose parts stay aligned
and can each take a filament. OrcaSlicer shows each part by its name. See
[Nesting](Language-Extensions#nesting-one-object-made-of-parts).

**POV-Ray** is a scene rather than a mesh for a machine: one solid `mesh2` per
object, in its colors, with a camera matching the viewport **at the moment you
chose Export** — so a POV-Ray render shows what was on screen. From the command
line, `--camera` sets it; without one the scene is framed to fit the model.
The scene has a four-light studio setup and radiosity, and needs POV-Ray 3.7.

**STL and OFF store geometry only.** They are the right choice for a
single-material print and nothing else — export one and every color in your
model is gone.

Every format above is offered by both **File ▸ Export…** and the command line's
`-o` (STEP only when FreeCAD is found). The dialog's list, the CLI's, and the evaluator's are one list now: they
are read from the writer table rather than restated, so a format that can be
written can always be reached.

An extension is appended automatically if you leave it off.

---

## Models that mix 2D and 3D

The viewport draws a 2D shape beside 3D ones — handy for an annotation — just
as OpenSCAD's preview does. A file holds what OpenSCAD's *render* holds: the
**first** top-level object decides whether the model is 2D or 3D, and objects of
the other kind are left out, with OpenSCAD's two warnings:

```
WARNING: export: Mixing 2D and 3D objects is not supported
WARNING: export: Ignoring 2D child object for 3D operation
```

So `cube(2); square(1);` exports the cube, and `square(1); cube(2);` exports
only as SVG, PDF or DXF. A model whose first object is 2D — or that is only 2D —
can't be written to a mesh format at all:

> Current top level object is not a 3D object.

A model with **nothing to export** is refused in OpenSCAD's words for the
format: `Current top level object is empty.` for a mesh format, `Current top
level object is not a 2D object.` for SVG, PDF and DXF. (BelfrySCAD 1.69 and
earlier said "not a 3D object" for every format.)

(BelfrySCAD 1.67 and earlier wrote a 2D-only model to STL and the other mesh
formats as a 1-unit slab, and gave no warning for a mix.)

## 2D export: SVG, PDF and DXF

A model that is **entirely 2D** — `square()`, `circle()`, `text()`, `offset()`,
`projection()`, anything that never gets extruded — can be written as SVG,
PDF or DXF instead of a mesh.

All three are drawn at **1:1 in millimeters**, so a print measures what the script
says. That is the point of them: cut paths for a laser or vinyl cutter, and
printed templates and scales you check with a ruler.

```openscad
difference() {
    square([70, 25]);
    translate([35, 12]) circle(5);
}
```

**A model whose first object is 3D is refused**, with

> Current top level object is not a 2D object

which is what OpenSCAD does too. There is no silhouette or projection fallback:
that would be a different model from the one you wrote. If you want the outline
of a solid, ask for it explicitly with `projection()`.

### SVG

The page is cut to fit the drawing — no margins to fight, no page size to pick.
Every contour, holes included, is one path. Options are stroke width and fill;
the default is a hairline outline with no fill, which is what a cutter wants.

Stroke width also *changes the page*: half of it sits outside the contour, so a
wider stroke makes a slightly larger document.

### PDF

The drawing is **centered on a fixed sheet** — A6, A5, A4 (the default), A3,
Letter, Legal or Tabloid, in portrait, landscape, or automatic (landscape when
the model is wider than tall).

Around it, unless you turn it off, is a **millimeter ruler labeled in model
coordinates**, with ticks every 10 mm and numbers every 20, plus a caption:

> Scale is to calibrate actual printed dimension. Check both X and Y. Measure
> between tick 0 and last tick

That ruler is the feature. Print the page, measure between the `0` tick and the
last one, and the difference between what the ruler says and what your ruler
says *is* your printer's scaling error. A model too large for the sheet is
drawn anyway and warns.

An optional grid can be drawn across the page as well.

### DXF

The same layout OpenSCAD writes: every contour, holes included, is a closed
`LWPOLYLINE` on layer 0, in millimeters. Coordinates are written at full
precision rather than OpenSCAD's 6 significant digits, since a DXF usually
feeds a cutter. There are no options.

---

## CSG: the model as plain OpenSCAD calls

A `.csg` file is what your script builds, with the script gone: no variables,
modules or loops, just `cube()`, `cylinder()`, `difference()` and so on with
their final numbers. OpenSCAD writes the same kind of file, and opens this one.
A cylinder stays a radius and a height rather than a mesh, so a program that
reads it, such as FreeCAD, can work with the real shape.

`text()` and BelfrySCAD's own extensions, such as 3D `offset()` and
`alpha_wrap()`, have no plain call that would come out the same everywhere, so
they are written as finished polygons and polyhedra, and the console names them.

---

## STEP, through FreeCAD

With [FreeCAD](https://www.freecad.org) installed, BelfrySCAD can export
**STEP**, the format most other CAD programs read. It runs FreeCAD in the
background; FreeCAD's window never opens, and its settings aren't touched. A
progress box with a **Cancel** button shows while it works.

```bash
belfryscad -o part.step model.scad
```

- **Cylinders stay true cylinders**, and other primitives and booleans stay
  exact. A shape with `$fn` under 16 is taken to be a polygon on purpose, so
  `$fn = 6` stays a hexagon.
- **Some shapes come out with flat faces**: `hull()`, `minkowski()`, `resize()`,
  `projection()`, `text()`, twisted `linear_extrude()` and BelfrySCAD's own
  extensions. The console names the ones in your model.
- **The result is checked.** The STEP file's volume is compared with the
  model's. If it is wrong, the whole model is written with flat faces instead,
  and a warning says so. If that is wrong too, no file is written.
- **Very detailed models can take minutes**, because FreeCAD handles each flat
  face as its own surface.
- **3D only, and no colors.**

STEP isn't listed in the dialog when FreeCAD isn't found. The Flatpak build can
never offer it, since a sandboxed app can't run programs installed outside it.

---

## Export options

![PDF export options](images/export-options-pdf.png)

Once you have named the file and chosen the format, BelfrySCAD asks for the
options that apply **to that format** — and shows nothing at all for a format
with nothing to choose:

| Format | Asks about |
|---|---|
| PDF | Paper size, orientation, ruler, grid |
| SVG | Stroke width, fill |
| STL | ASCII instead of binary |
| 3MF, AMF, OBJ, PLY, VRML, X3D | What the print is for; separate pieces |
| OFF, DXF, POV-Ray, CSG, STEP | *nothing — no dialog appears* |

Your answers become the next export's defaults, so the second export opens on
what the first one used — and [Quick Export](#quick-export) uses them without
asking. Canceling the options cancels the
export.

### Multi-material or single-material?

Every format that can hold more than one object asks what the file is **for**.
All of them carry material or color per object — 3MF a material per object,
AMF one per volume, OBJ a `usemtl` per run in its companion `.mtl`, PLY
per-vertex color, VRML and X3D a Material per Shape — so the answer decides
something real in each:

- **Multi-material print** (the default) — one object per color, so a slicer
  can assign each to a filament or a tool. This is what makes a `color()`ed
  model print in its colors.
- **Single-material print** — the whole model welds into **one solid**. A
  single-material print has no use for the colors, and splitting on them only
  fills the slicer's object list with parts you never asked about.

The weld matters: two touching regions of different colors come out as one
surface, rather than two objects sharing a pair of faces where they meet.

Slicers read 3MF and AMF, but the choice is not only about printing: a DCC tool
importing an OBJ faces the same one — a mesh per color to assign materials to,
or a single merged mesh.

**One object per disconnected piece** is a separate question, off by default.
It is about *geometry*, not color: on, every disjoint lump becomes its own
object, which a slicer lists individually — useful when they really are
separate parts, tedious when a tile has two hundred holes.

---

## What gets exported

The model as a **Render** shows it — which is why Export makes one first:

| | Exported? |
|---|---|
| Normal geometry | yes |
| `#` highlighted | **yes** — the highlight is display-only; a Render draws it as an ordinary solid |
| `%` background | no |
| `*` disabled | no |
| `!` show-only | that subtree only, since it restricts the render itself |

If an export comes out missing parts or containing an unexpected extra, check for a stray [modifier character](Language-Modifier-Characters) first.

STL and OFF merge everything into one mesh, because neither format can say otherwise. The color-carrying formats keep the model split into separate objects with their own colors — one per color, then one per connected component, so no two exported objects share volume.

---

## Send to Slicer

**Design ▸ Send to Slicer** (**F8**) opens the current model straight in your slicer — no save dialog, no file to find. It's BelfrySCAD's take on OpenSCAD's 3D Print: a printer prints G-code, not models, so the slicer is the step every print goes through, and PrusaSlicer, OrcaSlicer and Bambu Studio already send jobs on to your printer.

- Like Export, it makes a Render first if what's on screen is a Preview.
- The model goes over as **3MF**, with the options your last 3MF export used, so colors and separate parts arrive intact. **PrusaSlicer, OrcaSlicer and Bambu Studio** read a multi-colored 3MF as multi-material, one filament per object, which is why they're listed first. Cura and others import the parts; assign filaments there by hand.
- The first time, it asks which slicer to use. BelfrySCAD looks for PrusaSlicer, OrcaSlicer, Bambu Studio, UltiMaker Cura, SuperSlicer and Creality's slicers where they normally install; you can also pick **System Default App** (whatever opens `.3mf` files) or any other application. **Design ▸ Choose Slicer…** changes it later.
- The file is named like an export would be (`$export_name`, else the script's name) and written to a temporary folder the slicer reads from. Save the project from the slicer if you want to keep it.
- A 2D model is refused: extrude it first.
- In the **Flatpak** build only *System Default App* is offered — a sandboxed app can't see or start the slicers installed on the host.

## Preparing a model for printing

- **Render at final resolution.** Set `$fa`/`$fs` low (`$fa = 1; $fs = 0.3;`) before exporting — a coarse preview mesh exports exactly as coarse as it looks.
- **Check it's actually one solid.** The console reports the bounding box; the AI Chat pane's `describe_geometry` reports volume, genus and per-part counts. A model that should be one part but reports three has a gap somewhere.
- **Make cutters overhang.** A subtracting solid whose face lies exactly on the surface it cuts leaves a zero-thickness sliver that some slicers choke on.
- **Open meshes export as surfaces, not solids.** A `polyhedron()` whose faces don't close is drawn and exported as loose triangles, with a console warning. Most slicers will refuse it or attempt a repair — treat that warning as a defect to fix, not a formatting quirk. A body whose *vertex data* is broken (a `nan` coordinate) is discarded outright; the console says which.

---

## Zero-area faces are removed

CSG routinely leaves triangles with no area. They break nothing
topologically — a mesh full of them can be a perfectly good closed solid —
but slicers commonly discard them and are then left with the holes their
removal opens, which is how a sound model becomes a failed print.

So they are stripped before the file is written, and the console says so:

```
export: stripped 14 zero-area faces, splitting 14 neighbors to keep it closed
```

The splitting is the part that matters. A zero-area triangle's corners are
collinear, so one sits between the other two; deleting the face alone would
leave that middle vertex on the interior of its neighbor's edge and open a
gap. Splitting the neighbor there keeps the surface closed. **No geometry
changes** — same solid, same volume, and usually the same triangle count,
since each face removed takes its neighbor with it and the neighbor's two
halves come back.

---

## The export check

Every export checks the mesh it is about to write and names anything that
isn't a closed manifold solid:

```
WARNING: export: part 2 is not a closed manifold solid -- 4 boundary edges, 1 pinched vertex
```

**It warns; it doesn't refuse.** An open surface is sometimes exactly what
you meant to export, and a save you asked for shouldn't be blocked. But if
the part is headed for a printer, treat this as a defect — a slicer will
either reject it or silently guess at a repair of its own.

A part that isn't a closed solid is reported separately, before the mesh
check, because it takes a different route out:

```
WARNING: export: part 1 is not a closed solid; its surface is written as-is, and most slicers will reject it.
```

Solids are unioned together with Manifold, which discards anything that
isn't closed — so an open surface can't go through that path and its
triangles are appended to the result instead. Both the GUI and `-o` report
it the same way.

Four conditions are tested, and they fail independently:

| | |
|---|---|
| **boundary edges** | An edge used by one face — a hole |
| **non-manifold edges** | An edge used by three or more — surfaces fused along a seam |
| **pinched vertices** | Two cones meeting at a point. Every edge still has exactly two faces, so an edge count alone can't see this |
| **inconsistent winding** | Two faces traversing a shared edge the same way round, so their normals disagree |

A mesh can be **watertight and still not manifold** — two boxes fused along
a face have no holes at all — which is why "watertight" alone isn't the
test.

The check runs on the **merged, welded** mesh rather than on each part,
because that is what the file contains. A model built from many touching
parts — a Menger sponge is thousands of abutting cubes — has parts that are
each flawless and a file that need not be. And an STL carries no vertex
indices at all, so the check welds by position first, exactly as anything
reading the file will.

For a broken mesh you imported rather than modeled, see
[`import(..., repair=true)`](Language-Other-Modules#repairing-a-broken-mesh).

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

# 2D, for a cutter or a printed template
belfryscad -o outline.svg plate.scad
belfryscad -o scale.pdf --pdf-paper-size letter --pdf-orientation landscape scale.scad

# Every disjoint piece as its own object
belfryscad -o parts.3mf --split-components model.scad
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

**STEP import, and STEP without FreeCAD.** Manifold, the geometry engine, produces triangle meshes, while STEP describes exact surfaces. Doing that ourselves would mean bundling OpenCASCADE, a very large library, so [export goes through an installed FreeCAD](#step-through-freecad) and import isn't planned.

