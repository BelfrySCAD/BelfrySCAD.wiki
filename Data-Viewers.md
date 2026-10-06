# Data Viewers

Numbers in a table are hard to reason about. Data viewers show a list of points as a **path in 3D**, a mesh as a **shaded solid with pickable faces**, a matrix as a **transformed preview** — and, in editable mode, let you drag the geometry and write the result back into your source.

![The path editor](images/path-editor.png)

The pairing is the point: the table and the picture are the same data, and a
selection in one is a selection in the other — here row 2 is selected in the
table and the matching vertex is picked out in red on the star.

Tick **Bezier** and a point list is read as cubic control points instead. A
different path below — twelve points, not the star — because a star's corners
are not meaningful control data. The anchors sit on the curve and the handles
reach off it, so you can see what each point is doing; row 1 is selected, and
the red dot shows it is one of the off-curve handles rather than a point on the
curve. **Close Path** supplies the final segment, which is why twelve points
draw a closed loop rather than leaving a gap:

![A path read as a Bezier](images/path-bezier.png)

---

## Opening one

There are two independent routes.

### From the source (no render needed)

Right-click a **numeric literal** in the editor:

- **View as…** — Object, List, VNF, VNF Tile, Grid, Heightfield, Path, Region
- **Edit as…** — Object, Path, Grid, Heightfield, Matrix, Affine Transform, VNF, VNF Tile, Region

This is purely lexical: it reads the bracketed literal straight out of the text, so it works with no render and no debug session. Anything containing an identifier, a call or a range is skipped.

`object(…)` is the one exception to "bracketed literal" — it is a *call*, so it has its own reader. It is offered only when every argument is a literal; see [ObjectViewer](#objectviewer).

Each shape is matched **independently**, walking outward from your click. So clicking inside a grid row offers *Edit as Path* (that row) **and** *Edit as Grid* (the whole structure) — you pick which level you meant.

### From a value

Right-click a variable in the [Debugger](Debugger)'s variable panel, a variable in the editor while paused, or a value in the [Console](User-Interface#console) that came from `echo()` or a stepped-over return, then choose **View 'name'…**.

---

## The viewers

| Viewer | Shape | Editable |
|---|---|---|
| **ListViewer** | Any list or object | no |
| **ObjectViewer** | An `object()` | yes (all-literal calls) |
| **PathViewer** | A sequence of 2D or 3D points | yes |
| **GridViewer** | A list of lists of points | yes |
| **HeightfieldViewer** | A rectangular array of heights — BOSL2's `heightfield()` data | yes |
| **RegionViewer** | A list of closed paths | yes |
| **VNFViewer** | `[vertices, faces]` | yes |
| **VNFTileViewer** | A VNF lying within the unit square — a BOSL2 tile texture | yes |
| **MatrixViewer** | A square matrix | yes |
| **AffineMatrixViewer** | A 4×4 / 4×3 transform | yes |
| **ProfileViewer** | Profiling results: call tree, call sites, CSV export — see [Rendering](Rendering#profiling) | no |

Every 3D viewer embeds the **same viewport** the main window uses. Perspective/orthographic, stereo, spin, axes, edges, scale markers, crosshairs, view presets and cursor-centred zoom all work, and the View-menu shortcuts (⌘0–⌘9, ⌘1–⌘3, ⇧⌘V) act on whichever viewer has focus.

Dialogs are non-modal — leave several open side by side.

---

## Selecting and viewing

Selected vertices blink red/white as dodecahedron markers, sized to stay about 12 px on screen regardless of zoom or projection. Hovering one shows its index and coordinates.

Table and viewport selection stay in sync in both directions.

| Click | |
|---|---|
| Plain click a marker | Replace the selection with that vertex |
| ⇧ + click | Add it to the selection |
| ⌘ + click | Toggle its membership |
| Click blank space | Clear the selection |

**Show Vertices** (in VNFViewer) draws every unselected vertex too — off by default, since a mesh can have a great many.

2D data opens in a locked top-down orthographic view with orbiting disabled; 3D data opens in perspective orbit. Panning and zooming work in both.

---

## Editing

Opened via **Edit as…**, a viewer gains Save and Cancel.

- Type into a table cell — invalid input reverts, the 3D preview updates live.
- **⌘ + drag a vertex** in the viewport to move it. A bottom overlay shows the plane you're constrained to (`Plane: XY`), chosen automatically as the two axes most perpendicular to your view — the third can't be controlled by a 2D mouse anyway.
- **Arrow keys** nudge every selected vertex, snapping to one axis at a time so a press always reads as one changed coordinate. Default step 1.0; **⌘** gives 0.1, **⇧** gives 10.
- **Reset to Original** restores the value you opened with. Matrix viewers also offer **Reset to Identity**.
- **⌘Z / ⇧⌘Z** undo within the dialog. A whole drag or nudge gesture is one undo step, not one per frame.

**Save** writes the edited value back to that exact source span and triggers a render, as one undo step on the main editor's stack. **Cancel** discards everything. Nothing is written until you press Save.

While an editor is open the parent source is locked read-only, so the span it's tracking can't move underneath it.

The saved value is pretty-printed with the same formatter the rest of the app uses — line-wrapped past 80 columns, not dumped as one long line.

---

## ObjectViewer

A **Key / Type / Value** table for an [`object()`](Language-Functions#objects).

Values are shown — and typed — as **OpenSCAD source**, not Python: `true`, `undef`, `"lid"`, `[3, 3]`. That is what you are editing, so that is what you see.

**Right-click a row** to open that value in whichever other viewer fits, so an object holding a mesh reaches the VNFViewer in one step.

### Editing is offered only for all-literal calls

```openscad
settings = object(width = 40, rounded = true);    // Edit as Object…
derived  = object(settings, [["rounded"]]);       // not offered
```

`derived` depends on `settings`, whose contents cannot be known from the source text alone — rewriting the call would silently destroy that reference. So editing is withheld rather than risk it.

Such an object is still fully inspectable **at runtime**: pause in the [Debugger](Debugger) and right-click the variable, where the value is real and resolved.

Beyond the shared editing controls, the editor adds **Add Key** and **Delete Key**, and lets you rename a key by editing its cell. Duplicate and malformed key names revert.

---

## Geometry objects

An object produced by [`render()` in expression position](Language-Other-Modules#as-an-expression--measuring-your-own-geometry) carries a mesh, so it opens directly in the mesh viewers — no need to pull `.vertices` and `.faces` apart yourself.

| `dim` | Opens as |
|---|---|
| `3` | **VNFViewer** — from `vertices` + `faces` |
| `2` | **RegionViewer** — from `vertices` + `paths`, and **PathViewer** too when there is only one contour |

For the 2D case this is not a plain unwrap: `paths` holds *indices* into `vertices`, so the contours are resolved to real points first.

```openscad
part = render() { difference() { cube([30,30,10], center=true);
                                 cylinder(d=12, h=40, center=true); } };
```

Pause in the debugger, right-click `part`, and **View as VNF…** shows the mesh with pickable faces.

---

## PathViewer

Beyond vertex editing:

- **Close Path** connects the last vertex back to the first.
- **Bezier** interprets the points as cubic segments — every 4 points form one segment (P0, C1, C2, P3), sharing endpoints. Open paths need 3k+1 points, closed paths 3k. Each curve tessellates to 32 segments.
- **Right-click a line segment ▸ Add Vertex** inserts a point exactly where you clicked.
- **Right-click a vertex ▸ Delete Vertex**, or select and press Delete/Backspace. It refuses to drop below two points.

### Bezier node types

In Bezier mode, right-click an on-curve point for **Bezier Node Type**:

| Type | Effect on the opposite handle |
|---|---|
| **Disjointed** | Independent — a corner or cusp |
| **Same Angle** | Mirrors direction, keeps its own length — continuous tangent |
| **Symmetric** | Mirrors direction *and* length — fully smooth |

Types are detected automatically from the existing handle geometry when you switch Bezier on, and **choosing one snaps both handles into line with it immediately**. They are a viewer-only concept — an OpenSCAD path is a plain point list with nowhere to record them, so they aren't saved.

---

## VNFViewer

![The VNF viewer](images/vnf-viewer.png)

A splitter with the mesh on the left and **Vertices** / **Faces** tabs on the right. Above, face 21 is selected in the **Faces** table and the matching quad is picked out on the solid, its corner vertices marked. Backfaces are drawn magenta, so a mesh wound inside-out reads as a magenta solid rather than a shaded one — an inverted face is obvious at a glance.

- **Click a face** in the viewport to select it — it highlights green and its vertices are selected. Click a vertex and the vertex wins; faces are the fallback.
- **Vertices tab**: `+` duplicates a vertex at a nearby free position; `−` (or Delete) removes the selected ones, **cascade-deleting** any face that referenced them and renumbering the survivors.
- **Faces tab**: **Add Face** is enabled with exactly three vertices selected and appends them in ascending order. Right-click a face — in the table or in the viewport — for **Delete Face** and **Reverse Face**.

Winding isn't inferred from geometry, so a new face may come out backwards. Reverse it if the magenta backface is showing.

### VNF Tile

A VNF whose X and Y all lie in the unit square is also offered as a **VNF Tile** — the shape of a BOSL2 `texture=` tile. It is the VNFViewer plus three things a lone mesh cannot show:

- **Show tiling** draws the tile's eight neighbours around it in grey, so the seams between copies are visible. The neighbours can't be picked.
- A live **seam check** reads *Tiles cleanly*, or *Won't tile* with what BOSL2 would reject: vertices outside the unit square, or edge vertices with no twin at the same height on the opposite edge.
- Dragging or typing an **edge vertex moves its twin** on the opposite edge with it, so a seam that matched keeps matching.

---

## GridViewer and RegionViewer

![The grid editor](images/grid-editor.png)

Editing row 0 of a 9-column control net: the whole row is highlighted in the
table and its points are picked out in the viewport, so a drag and a typed
coordinate are interchangeable. **Grid Faces** and the wrap mode control how
the net is closed into a surface.

**GridViewer** handles a list of lists of points — a surface control net, a set of profile rings. **RegionViewer** handles a list of closed paths, the shape `import()` returns for SVG and DXF, and what `polygon(paths=…)` describes. Both use the same selection, dragging, nudging and add/delete conventions as PathViewer, with the table showing one row or path at a time.

---

## HeightfieldViewer

![The heightfield editor](images/heightfield-viewer.png)

A rectangular array of plain numbers — what you hand BOSL2's `heightfield()` —
edited as a table of heights beside a 3D surface of the same values.

It fills a real gap between its neighbours: **Grid** wants rows of *points*,
one nesting level deeper, and **Matrix** wants a square 2×2 to 5×5. A 30×40
array of heights is neither, and used to have no editor at all.

**Row 0 is the top of the field**, matching the row order of every raster
format, so an imported picture reads the same way up as its source.

**Editing is constrained to height**, because x and y *are* the cell's position
in the array:

- **⌘-drag** a vertex moves it up and down and leaves its place alone.
- **Arrow keys** nudge with ↑/↓ only — sideways is not a height change, so
  ←/→ fall through to the viewport.
- Steps are **0.05**, with **⇧** 0.5 and **⌘** 0.005. Sized for a 0..1 field,
  where the 1-unit step the other viewers use would leap clean past it.
- Heights show to three decimals — what the finest nudge steps by, so a cell
  always shows the change a keypress made.

Select several cells and the viewport raises and lowers them together; the
table and the viewport keep each other's selection in step either way.
**Right-clicking a row or column header** offers Duplicate and Delete for that
line.

**Z scale** exaggerates the preview only, never the stored heights. A height
map's values are often a small fraction of its width and render as a flat
sheet; 15%–400% are offered as presets and anything positive can be typed.

A 3×3 array of numbers legitimately offers **Heightfield**, **Matrix** *and*
**Path** at once — each is a true reading of the same literal.

### Building a field from an image

**Import Image…** replaces the field with one sampled from a picture's
brightness — a greyscale terrain map, a logo to emboss, a texture.

![Importing a heightfield from an image](images/heightfield-import.png)

The source is on the left and **the result is on the right** — sampled to the
chosen grid with the levels applied, not a copy of the original. That is the
thing being decided, and showing the file instead would hide exactly the
choices the dialog exists to make.

| | |
|---|---|
| **Drag on the source** | Crop to a region. A click without a drag goes back to the whole image |
| **Sample to** | The output grid, rows × columns. **Uniform** keeps the source's aspect ratio as you change either |
| **Levels** | Which brightnesses count as the lowest and highest points. The **eyedropper** beside each sets it by clicking that part of the picture, which beats guessing a number |
| **Heights** | The low and high values the field is written in — 0 and 1 by default |
| **Invert** | Dark becomes high, for a depth map rather than a height map |

Any image format Qt can read is accepted. The import is **one undo step**, so
one that comes out wrong is ⌘Z away rather than something to be careful about.

### Normalize…

Rescales every height into a range you give — 0 to 1 by default — **keeping
the shape of the field**. The dialog shows the field's current range first, so
you can see what is being replaced.

A heightfield is normally consumed as a 0..1 field, and one built by hand or
lifted from data rarely arrives that way. Undoable, like every other edit
here.

---

## Matrix viewers

**MatrixViewer** shows a square matrix; **AffineMatrixViewer** shows a 4×4 or 4×3 transform with a live preview of what it does to a reference object. Both are editable with Save/Cancel and offer **Reset to Identity** alongside **Reset to Original**.

Since `multmatrix()` is otherwise a wall of sixteen numbers, this is by far the quickest way to work out whether a hand-written transform does what you meant.

---

## Colours

Marker colour for unselected vertices comes from the active [colour theme](Preferences#color-themes), which every viewer picks up on open — including the theme and field of view of the main window, so a viewer never looks jarringly different from the main viewport.
