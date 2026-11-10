# Data Viewers

Numbers in a table are hard to reason about. Data viewers show a list of points as a **path in 3D**, a mesh as a **shaded solid with pickable faces**, a turtle's commands as **the path it draws**, a matrix as a **transformed preview** — and, in editable mode, let you drag the geometry and write the result back into your source.

![The path editor](images/path-editor.png)

The pairing is the point: the table and the picture are the same data, and a
selection in one is a selection in the other — here row 2 is selected in the
table and the matching vertex is picked out in red on the star.

Choose **Bezier Path** from **Path Type** in the gear menu and a point list is read as cubic control points instead. A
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

Right-click inside a **literal** in the editor:

- **View as…** — Object, List, VNF, VNF Tile, Grid, Heightfield, Path, Region, Turtle Path, 3D Turtle Path
- **Edit as…** — Object, Path, Grid, Heightfield, Matrix, Affine Transform, VNF, VNF Tile, Region, Turtle Path, 3D Turtle Path

This is purely lexical: it reads the bracketed literal straight out of the text, so it works with no render and no debug session. Anything containing an identifier, a call or a range is skipped.

**Comments inside a literal are ignored**, so a list with a commented-out point or turtle command still gets its menu. Save rewrites the whole list, though, so those comments are not kept.

`object(…)` is the one exception to "bracketed literal" — it is a *call*, so it has its own reader. It is offered only when every argument is a literal; see [ObjectViewer](#objectviewer).

Each shape is matched **independently**, walking outward from your click. So clicking inside a grid row offers *Edit as Path* (that row) **and** *Edit as Grid* (the whole structure) — you pick which level you meant.

### From a value

Right-click a variable in the [Debugger](Debugger)'s variable panel, a variable in the editor while paused, or a value in the [Console](User-Interface#console) that came from `echo()` or a stepped-over return, then choose **View 'name'…**.

### Creating a new one

**New ▸** on the editor's right-click menu opens an editor on a value that isn't there yet: Object, 2D Path, 3D Path, Region, Turtle Path, 3D Turtle Path, Grid, Heightfield, Matrix, Affine Transform, VNF or VNF Tile. It is offered on any writable tab.

- On a line that is an assignment with no value yet — `outline =`, with or without the `;` — Save replaces the **whole line** with a tidy `outline = [...];`.
- Anywhere else, the value is inserted where you right-clicked.

**2D Path, 3D Path and Region start empty**, and you build them a point at a time: right-click off the shape and choose **Add Vertex** to add a point where you clicked. The other shapes start from the smallest value of their kind — a triangle for a VNF, a 2×2 net for a grid, an identity matrix — since their editors reshape a structure rather than grow one.

As with Edit as…, Save is one undo step in the main editor and triggers a render.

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
| **TurtleViewer** | A BOSL2 `turtle()` command list | yes |
| **Turtle3DViewer** | A BOSL2 `turtle3d()` command list | yes |
| **VNFViewer** | `[vertices, faces]` | yes |
| **VNFTileViewer** | A VNF lying within the unit square — a BOSL2 tile texture | yes |
| **MatrixViewer** | A square matrix | yes |
| **AffineMatrixViewer** | A 3×3 (2D) or 4×4 (3D) affine transform | yes |
| **ProfileViewer** | Profiling results: call tree, call sites, CSV export — see [Rendering](Rendering#profiling) | no |

Every 3D viewer embeds the **same viewport** the main window uses. Perspective/orthographic, stereo, spin, axes, edges, scale markers, crosshairs, view presets and cursor-centered zoom all work, and the View-menu shortcuts (⌘0–⌘9, ⌘1–⌘3, ⇧⌘V) act on whichever viewer has focus.

Viewers showing 3D data — VNF, heightfield, and a 3D path, grid, turtle or affine transform — also get the main window's [view cube](Viewport-and-Navigation#the-view-cube). Click a face to turn to it, **right-click** it for a menu of the named views (Top, Bottom, Left, Right, Front, Back, Isometric, View All, Center, with their shortcuts), and **double-click** it for Isometric. The 2D viewers have none: their view is locked top-down.

Dialogs are non-modal — leave several open side by side. The drawing editors — path, region, turtle and grid — open at **90% of the screen** the first time, centred, with a maximize button, since tracing over anything needs the room. After that each kind reopens at the size and place it was last closed.

---

## The gear menu

Every viewer keeps its options behind a **gear button at the bottom left**. The bottom row holds only **Reset**, **Cancel** and **Save** (**Dismiss** in a read-only viewer), plus a status readout where a window has one, such as the VNF validation result or the tile seam check.

- A checkbox is a ticked entry.
- A dropdown is a submenu.
- A number is a submenu of values, or asks in a dialog when the range is wide, as **Length** does.
- A button is a plain entry.

An option that only applies sometimes appears only then. **Degree**, for example, is there only in the Bezier and NURBS modes.

| Viewer | In the gear menu |
|---|---|
| Grid | Display Mode, Degree u/v (NURBS modes), Wrap, Show Vertices, Drag Snap |
| Path (2D and 3D) | Show Vertices, Close Path, Fixed Length, Length, Path Type, Degree, Copy corners |
| Region | Show Vertices, Fill |
| Affine | Show Vertices, Reset to Identity |
| Matrix | Reset to Identity |
| VNF | Show Vertices, Validate |
| VNF Tile | Show Vertices, Validate, Show tiling |
| Heightfield | Style, Show points, Show tiling, Z Scale, Import Image…, Normalize… |
| Profile results | Export CSV… |

Controls that act on a table stay beside it: the **+**/**–** and **Add Face** buttons, **Add Key**/**Delete Key**, **Add Command**, the Grid's **Row** and the Region's **Path** selectors, and the affine editor's tool tabs.

---

## Selecting and viewing

Selected vertices blink red/white as dodecahedron markers, sized to stay about 9 px on screen regardless of zoom or projection. Hovering one shows its index and coordinates.

Table and viewport selection stay in sync in both directions.

| Click | |
|---|---|
| Plain click a marker | Replace the selection with that vertex |
| ⇧ + click | Add it to the selection |
| ⌘ + click | Toggle its membership |
| Click blank space | Clear the selection |

**Show Vertices** draws every unselected vertex too. It is on by default in the path and region viewers, where unticking it is how to clear the view, and off by default in VNFViewer, since a mesh can have a great many.

2D data opens in a locked top-down orthographic view with orbiting disabled; 3D data opens in perspective orbit. Panning and zooming work in both.

---

## Editing

Opened via **Edit as…**, a viewer gains Save and Cancel.

- Type into a table cell — invalid input reverts, the 3D preview updates live.
- **Drag a vertex** in the viewport to move it — press on the marker and drag; a drag that starts off every vertex turns or pans the view as usual. In VNFViewer a plain drag grabs a vertex only while **Show Vertices** is on, so a mesh with them hidden still orbits; **⌘ + drag** grabs one either way. A bottom overlay shows the plane you're constrained to (`Plane: XY`), chosen automatically as the two axes most perpendicular to your view — the third can't be controlled by a 2D mouse anyway. Drag a vertex to the edge of the view and the view scrolls gently to follow it; an arrow-key nudge keeps the vertex fully in view.
- **Arrow keys** nudge every selected vertex, snapping to one axis at a time so a press always reads as one changed coordinate. Default step 1.0; **⌘** gives 0.1, **⇧** gives 10.
- **Reset** restores the value you opened with. Matrix viewers also offer **Reset to Identity** in the gear menu.
- **⌘Z / ⇧⌘Z** undo within the dialog. A whole drag or nudge gesture is one undo step, not one per frame.

**Save** writes the edited value back to that exact source span and triggers a render, as one undo step on the main editor's stack. **Cancel** discards everything. Nothing is written until you press Save.

While an editor is open the parent source is locked read-only, so the span it's tracking can't move underneath it.

Most viewers save the value on one line, numbers written plainly (`12.5`, not `12.500000`). Two lay it out instead, where the shape on the page matters: the heightfield editor writes one row per line with the columns aligned, and the turtle editors write one command and its arguments per line.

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
- **Path Type** says how the point list is read — see below. Like Close Path, it is a way of *looking* at the points: the literal is the same list in every mode, so the mode is never written back.
- **Right-click a line segment ▸ Add Vertex** inserts a point exactly where you clicked. Right-click off the path and **Add Vertex** appends a point there instead — how an empty new path is built. In 3D the point lands on the plane facing you through the last point.
- **Right-click a vertex ▸ Delete Vertex**, or select and press Delete/Backspace.

### Modes

| Mode | The points are… |
|---|---|
| **Path** | joined by straight segments |
| **Bezier Path** | Bezier control points, of the **Degree** in the gear menu — BOSL2's `bezier_path()` |
| **NURBS Path** | the control points of a NURBS curve — `nurbs_curve(points, degree)`, with the control polygon drawn in grey under it |
| **NURBS Interpolated Path** | points the curve passes *through* — `nurbs_curve(nurbs_interp(points, degree))` |

**Degree** applies to the Bezier and NURBS modes. It is capped at one less than the number of points, so deleting points lowers it and the curve never breaks. Add points again and it comes back to the degree you chose, or the degree of the `bezier_path()` or NURBS call you opened. Where BOSL2 would refuse the points (a repeated neighbour, say), the plain polyline is drawn instead, so the points never vanish.

### Bezier paths

Every N+1 points form one segment of degree N (default 3), sharing endpoints. Open paths need N·k+1 points, closed paths N·k; points that don't complete a segment are left out. Each curve tessellates to 32 segments.

**Add Vertex** off the end of the path completes the unfinished segment: a path that isn't a whole number of segments gets only the points it needs, and a complete one gets a whole new segment. The point you click is the new segment's end.

**Cubic (degree 3)** gets full Bezier editing:

- **Add Vertex** on the curve splits that segment exactly where you clicked, without changing the curve's shape.
- **Deleting an on-curve point** merges its two segments into one, fitted to follow both as closely as it can, rather than leaving a straight gap. At an open end it just drops that last segment.
- **Bezier node types**, below.

**Any other degree** is drawn over its whole control polygon and edited like a plain path, except that each on-curve point (0, N, 2N…) can be locked: **right-click ▸ Collinear Handles** keeps the control points either side of it in line with it, so the curve passes through smoothly. Dragging a control point turns its partner onto the new tangent.

#### Bezier node types

In a cubic Bezier path, right-click an on-curve point for **Bezier Node Type**:

| Type | Effect on the opposite handle | Marker |
|---|---|---|
| **Disjointed** | Independent — a corner or cusp | round |
| **Same Angle** | Mirrors direction, keeps its own length — continuous tangent | diamond |
| **Symmetric** | Mirrors direction *and* length — fully smooth | triangle |

Types are detected automatically from the existing handle geometry when you switch to Bezier Path, and **choosing one snaps both handles into line with it immediately**. Dragging an on-curve point carries both its handles with it. Types are a viewer-only concept — an OpenSCAD path is a plain point list with nowhere to record them, so they aren't saved.

### NURBS corners

In **NURBS Interpolated Path**, **right-click a point ▸ Corner** lets the curve turn sharply there instead of passing through smoothly; a corner is drawn as a diamond. An open curve's two end points can't be corners — they are already.

The gear menu's **Copy corners=[3, 5]** entry puts the corners on the clipboard, ready to paste into a `nurbs_interp()` call.

Opened on the points of a **`nurbs_interp()` call** — its first argument or `points=`, also inside `nurbs_curve()` — the editor starts in this mode with that call's degree, `closed=` and `corners=` where they are literals, and **Save writes the corners back into the call** along with the points: replacing `corners=`, adding it, or removing it when none are left. A `corners=` the script works out is left alone. Corners follow their points as points are added and deleted.

### Fixed Length

For laying out something whose length along the path matters, such as a tube or a cable, the path editor can hold the path's lengths as you drag. It works on open 2D paths in every mode.

- **Fixed Length**: tick it in the gear menu, and dragging or nudging a point keeps every piece of the path at its length. The first point never moves, and the rest of the path trails behind the point you drag.
- **Length** shows the path's total length, in the gear menu while Fixed Length is on. Set a new one to scale the whole path about its first point.
- **Right-click a point ▸ Pin** keeps that point where it is. Pinned points and the first point are drawn as diamonds. Dragging a point between two pins bends only that span, and the point stops once the span is pulled straight. A span can't be pulled out further than straight, so two pins can't end up further apart than the length between them.
- **Option-drag** (Alt on Windows/Linux) slides a point along the path. Its two neighbouring pieces trade length and their total stays the same. The readout at the bottom shows how far along the path the point is. The ends and pinned points can't slide.

Pins are never written into the script. When you click **Save**, the editor remembers them with the points you saved, so reopening **Edit as Path** on that path brings them back. Points you change by typing in the code open without pins, and pins are forgotten when you quit.

What "length" means depends on the mode:

| Mode | What is kept | Option-drag |
|---|---|---|
| **Path** | each straight segment's length | slides the point; only that point moves |
| **Bezier Path** (cubic, whole segments) | each segment's length along the curve | slides an on-curve point along the curve; only its two segments change |
| **NURBS Interpolated Path** | the length along the curve between each pair of neighbouring points | slides the point along the curve; not at a corner |
| **NURBS Path** | each knot span's length along the curve | none, because the points aren't on the curve |

In **Bezier Path**, dragging an on-curve point keeps smooth points smooth. Dragging a handle reshapes the curves next to it without moving any on-curve point. A span pulled past where its chords would be straight keeps going: its curves straighten out to give the extra length, and stop once they're fully straight. They bow again when the span goes slack.

In **NURBS Interpolated Path**, interpolation shapes the whole curve at once. Other points can therefore shift slightly to keep their own lengths, even beyond a pin, although the pin itself never moves. For tone holes on a tube, this is the mode to use: lay the points out straight, pin them, then drag the points between pins to bend each span.

---

## Tracing over a background image

![Tracing over an image in the turtle editor](images/turtle-editor.png)

The 2D path, region and turtle editors can show **a picture under the shape** — a scan, a photo, a drawing — to trace over. Here the turtle has gone three-quarters of the way round a sketched outline; the image's own line still shows at the corner it has yet to reach. Row 3 is selected in the table, and the arc it drew is picked out in red; the green arrow is where the turtle starts, the blue dots are the joints you can drag, and the black arrowhead is where it ends up facing.

The image is drawn at half strength under the shape, and a region's fill turns see-through while one is showing. It is **never written into the script**. It is kept for the session per editor — by the name of the literal — so closing the editor and opening it again, or saving from **New ▸** and reopening with **Edit as…**, finds it where you left it. The same picture loaded in another editor starts at the same size, place and rotation, so several shapes can be traced over one scan.

While **Adjust BG Image…** is on, a label in the bottom-left corner gives the image's size, where its anchor sits, any rotation, and its **scale**: 100% is one pixel of the file to one unit.

Everything is on the viewport's right-click menu:

| | |
|---|---|
| **Choose BG Image…** | Load a picture. A new image starts fitted to the shape; a replacement keeps the old one's place and size |
| **Adjust BG Image…** | Handles at the image's nine anchor points (the anchor itself in orange). Drag a handle to resize about the anchor, **⌥**-drag one to rotate about it, drag the image or the anchor to move it. The vertices are out of the way until **Done Adjusting** or Esc |
| **Move This Point To…** | On the image: type where the point you right-clicked should be — `0, 0` to start with, so a known point goes straight to the origin |
| **Scale from This Point…** | On the image: click a second point, then type the real distance between the two. The image scales about the first point |
| **Move BG Anchor to…** | Type where the anchor should sit |
| **Set Image Size…** | Width and height, linked by the picture's proportions; it grows or shrinks about the anchor |
| **Image Anchor ▸** | Which of the nine points is the anchor. The image moves so that point sits at the anchor's position |
| **Align Image ▸** | **Anchor to Origin**, **Anchor to Shape's** *anchor* (the same point of the shape's bounding box), **Fit to Shape** |
| **Hide / Show Background Image**, **Clear Background Image** | |

Calibrating by **Move This Point To…** and **Scale from This Point…** is the quick way to make a scan measure true: put one known point where it belongs, then tell it one known distance.

Image changes are **undoable** on the editor's own undo stack, alongside your edits to the shape, and a whole drag is one step. A point pick (Scale from This Point and the like) takes the next click even while adjusting or on top of a path point, since a traced path sits right on the image.

### A model behind the shape

The same editors can also show **a 3D model to trace over**: right-click and choose **Choose BG Model…** (STL, OBJ, OFF, 3MF, AMF or X3D) or **Use Current Render as BG Model**. The model is sliced, and where the slice cuts it is drawn as an orange outline over a faint blue view of the whole model. Slice a tube down its middle and both walls show, so you can lay its centre line between them.

| | |
|---|---|
| **Seen From ▸** | **Above (XY)**, **Front (XZ)** or **Right (YZ)**: which side of the model faces you. Seen from the front, the model's X and Z become the editor's X and Y |
| **Cut at Y = …** | Where the slice is, along the axis you're looking down. A new model, or a new side, starts sliced through the middle |
| **Placement…** | Where the model's origin sits, and its scale. A model starts at its own size and position, so a path traced over it is in the model's own units |
| **Hide / Show**, **Remove** | |

Clicks don't snap to the model, because a 2D point is already on the plane. Like the image, the model is never written into the script, is kept for the session per editor, and every change to it can be undone. Choosing another model keeps the old one's side and placement.

The 3D editors take images on any plane and a reference model instead — see [Reference geometry in 3D](#reference-geometry-in-3d).

---

## Turtle editors

BOSL2's `turtle()` describes a 2D path as moves and turns: `["move", 10, "arcleft", 5, 90, ...]`. **Edit as Turtle Path…** shows that list as a table of **Command / Arg 1 / Arg 2**, one command per row, beside the path it draws. The path is worked out the same way BOSL2 does it — checked point for point against BOSL2 itself — so the preview needs no render and no library.

Selecting a row highlights the part of the path that command drew, and **clicking the path selects the command that drew it**. A black arrowhead at the end shows which way the turtle ends up facing — not always along the last segment, since a trailing turn changes it without drawing anything.

In the editor, the Command column is a menu of the 2D commands, and rows are added, inserted, moved and deleted from the table's right-click menu (**Insert Command Above/Below**, **Move Up/Down**, **Delete Command**) or **Add Command**. A list BOSL2 would reject — an unreachable `untilx`, a non-numeric radius — shows BOSL2's reason under the table and disables Save until it is fixed. `repeat`'s command list is edited as text in Arg 2.

Once you have changed anything, **the path as you opened it** is drawn faintly underneath, so you can see what moved without pressing Reset.

**Save writes one command and its arguments per line**, indented under the line the list starts on.

### Drawing

Click off the path and the editor **appends commands that take the turtle to that point**; moving the mouse previews them as a dashed blue line. What is appended depends on the modifier:

| Click | Appends |
|---|---|
| plain | a turn to face the point, then a `move` |
| **⌥** | a tangent arc (`arcleft`/`arcright`) leaving along the current heading and ending at the point |
| **⌘** | a turn and an exact `jump` |
| **⇧** | snaps angles to 30° and lengths to the smallest grid ticks shown |
| **⇧⌘** | a `jump` snapped to the grid itself |

Click the path's **first point** to close the outline — an exact `jump` back to it, or with **⌥** a tangent arc. Numbers are rounded to 0.01 and 0.1°, and the preview is drawn from the very commands the click will write, so what you see is what you get. Each click is one undo step.

### The start

A **green arrow** at the first point shows where the turtle starts and which way it faces. Drag its base to move the start, or its tip to turn it (**⇧** snaps); or right-click for **Start Here** and **Start From…** (x, y and a direction).

- **The direction** is kept in the list itself, as a leading `setdir`, so it is always saved.
- **The position** is `turtle()`'s `state=`. Opened on a list inside a `turtle(...)` call, the editor reads a literal `state=[x, y]` there and Save writes it back, adding `state=` when the call had none and the start has moved. A `state=` the script works out can't be read without running it, so the start stays put and a note says why. On a list outside any `turtle()` call there is nowhere to write it, so a moved start is kept for the session only.

### Reshaping

The end of each drawing command — `move`, `arcleft`/`arcright`, `jump` — is a **blue dot you can drag**.

- **Drag a joint** and the command ending there is refitted to end where you put it, and **every later joint stays where it was**: each later command is refitted to reach its own joint from wherever the turtle now is. Arcs stay tangent, so the path stays smooth. For tracing that is the point — joints placed on the image never move unless you move them. **⇧** snaps the joint to the grid.
- **⌥-drag a joint** to move **only that joint**: the commands either side of it are refitted, and a turn restores the heading after, so everything later draws exactly as before.

Joints are offered only when every command is one that can be refitted — no `repeat`, `untilx`, step-length changes, or `setdir` after the start. Each drag is one undo step; a press without a drag selects the command.

Inserting a command would swing everything after it round, so two tools reshape a section in place:

- **Split Here** (right-click on the path) or **Split in Half** (the table's menu) cuts a `move`, arc or `jump` in two, each piece drawing its part of the same line or arc — the path doesn't change, but you now have a joint there.
- **Replace with Straight Line** (either menu) replaces the selected rows with a straight run that leaves the turtle where, and facing the way, they did, so nothing after them moves.

Split at two points and straighten what lies between, and part of a curve goes flat while the rest stays put.

### 3D turtle editor

**Edit as 3D Turtle Path…** is the same editor for BOSL2's `turtle3d()`: the table, live preview, ghost of the original, undo, Reset and one-command-per-line Save are all as above, over a 3D view. Every `turtle3d()` command is supported, including compound commands, which take one row — `[move]` or `[arc]` in the Command column and the whole list, as text, in Arg 1. `twist`, `grow` and `shrink` don't change the path, so they are checked but otherwise not drawn.

**Which editor is offered**: a list inside `turtle3d(...)` offers only the 3D one, a list inside `turtle(...)` only the 2D one, and a list outside either offers both when both can read it — but only the 3D one when it uses anything 2D lacks.

**The turtle's frame** is drawn at the start (green) and the end (black): an arrowhead the way it faces and a fin the way its *up* points, since its roll changes what "left" means.

**Drawing** works as in 2D, landing on the plane that faces you through the turtle's current position: a plain click appends a `setdir` toward the point and a `move`, **⌥** a tangent arc, **⌘** an exact `jump`, and **⇧** snaps the point to the grid.

**The start** has no drag handle: right-click **Start Here** or **Start From…** (x, y, z and a direction). Its position is read from and written to `state=move([x, y, z])`; a `state=` that is a direction (`UP`, a literal vector) is kept and previewed.

Joints can't be dragged in 3D yet. In place of a background image, the 3D editor takes [reference geometry](#reference-geometry-in-3d).

---

## Reference geometry in 3D

The 3D path editor, the 3D turtle editor and the VNF viewer (in viewer mode too) take things to trace over from the viewport's right-click **Reference** menu. Like the 2D background image, they are kept for the session per editor and never written into the script.

**Images on planes** — as many as you like, from **Add Image…**. A new image goes on the axis plane you are looking at most squarely, fitted to the path. Each image gets its own submenu, named **Image 1: *file***:

| | |
|---|---|
| **Move Image** | Until Esc or Return, drag the image across its plane; **⇧**-drag moves it along its normal and **⌥**-drag turns it about its anchor. Right and middle drags still turn and pan the view |
| **Face This Image** | Look straight at it, upright |
| **Plane ▸** | XY, XZ or YZ |
| **Move This Point To…** | Only when you right-clicked on the image: type where the clicked point should be, and the image moves so it lands there |
| **Scale from This Point…** | Only when you right-clicked on the image: click a second point on it, then type the real distance between the two; the image is resized about the first point, which stays put. Esc cancels |
| **Move Anchor To…**, **Set Image Size…**, **Placement…** | Type the anchor's position, the size, or the whole placement (position, normal, rotation, width) |
| **Image Anchor ▸**, **Align Image ▸** | As for the 2D image: the nine anchor points; Anchor to Origin, Anchor to Path's *anchor*, Fit to Path |
| **Hide / Show**, **Remove** | |

**A model** — **Load Model…** reads an STL, OBJ, OFF, 3MF, AMF or X3D file, or **Use Current Render** takes the main window's last render. It is drawn half-transparent blue, and its **Model:** submenu has **Move Anchor To…**, **Placement…** (position, rotation, scale), **Model Anchor ▸** (the nine points at each of Top, Center and Bottom heights), **Align Model ▸**, **Hide / Show** and **Remove**, much as an image does. One model at a time.

**A work plane** — **Work Plane ▸** sets a plane that every click and drag lands on, from any view, ignoring the model's surface. It is for tracing *inside* a model: the centre line of a curved tube, say, which a click on the model would always put on its wall.

| | |
|---|---|
| **None** | No work plane: clicks land as described below |
| **XY**, **XZ**, **YZ** | An axis plane, through the origin at first (or through wherever the plane already is) |
| **Through Selected Points** | One selected point: the plane moves there, keeping its turn. Three or more: the plane that fits them best |
| **Same as Faced Image** | The plane of the image you are looking at nearly square-on |
| **Placement…** | Type a point the plane passes through, and its normal |
| **Flatten Selection onto Plane** | Move the selected points straight onto the plane, as one undo step. Not in the turtle editor |

The plane is drawn as a faint orange square, and **where it cuts the model, the model's outline is drawn on it in orange** — for a tube, its two walls, so you place points between them. Dragging a point that is off the plane moves it onto the plane, and the arrow keys move points across it. The drag note names it, as *Plane: XZ at Y = 0*.

Every change to the references — adding or removing an image or the model, moving, sizing, anchoring, placement, showing or hiding, the work plane — is **undoable** on the editor's own undo stack, alongside your edits to the path. A Move Image drag is one step.

References are always drawn behind the path, so it is never hidden. **They also decide where clicks land**:

- on the work plane, whenever one is set;
- otherwise, on the model's surface, when you click on it;
- otherwise, when you are looking at a shown image nearly square-on, on a plane parallel to it — so place a point in one view, turn to face another image, and drag it to its depth;
- otherwise, on the axis plane facing you, as with no references at all.

That covers adding and dragging points in the 3D path editor, dragging vertices in the VNF editor and drawing in the 3D turtle editor. **Arrow-key nudges** follow the work plane or a faced image too, moving across its plane.

---

## VNFViewer

![The VNF viewer](images/vnf-viewer.png)

A splitter with the mesh on the left and **Vertices** / **Faces** tabs on the right. Above, face 60 is selected in the **Faces** table and the matching quad is picked out on the solid, its corner vertices marked. Backfaces are drawn magenta, so a mesh wound inside-out reads as a magenta solid rather than a shaded one — an inverted face is obvious at a glance.

- **Click a face** in the viewport to select it — it highlights green and its vertices are selected. Click a vertex and the vertex wins; faces are the fallback.
- **Vertices tab**: `+` duplicates a vertex at a nearby free position; `−` (or Delete) removes the selected ones, **cascade-deleting** any face that referenced them and renumbering the survivors.
- **Faces tab**: **Add Face** is enabled with exactly three vertices selected and appends them in ascending order. Right-click a face — in the table or in the viewport — for **Delete Face** and **Reverse Face**.

Winding isn't inferred from geometry, so a new face may come out backwards. Reverse it if the magenta backface is showing.

**Validate** checks the mesh for holes, flipped faces, T-joints, faces passing through each other and overlapping coplanar faces, highlights what it finds on the solid, and sums it up in the bottom row. It runs only when you press it, since the face-against-face tests are the slow part and a mesh is usually opened to look at rather than to audit.

The viewport's right-click **Reference** menu adds images and a model to compare against or trace over — see [Reference geometry in 3D](#reference-geometry-in-3d).

### VNF Tile

A VNF whose X and Y all lie in the unit square is also offered as a **VNF Tile** — the shape of a BOSL2 `texture=` tile. It is the VNFViewer plus three things a lone mesh cannot show:

- **Show tiling**, in the gear menu, draws the tile's eight neighbors around it in gray, so the seams between copies are visible. The neighbors can't be picked.
- A live **seam check** reads *Tiles cleanly*, or *Won't tile* with what BOSL2 would reject: vertices outside the unit square, or edge vertices with no twin at the same height on the opposite edge.
- Dragging or typing an **edge vertex moves its twin** on the opposite edge with it, so a seam that matched keeps matching.

---

## GridViewer and RegionViewer

![The grid editor](images/grid-editor.png)

Editing row 0 of a 9-column control net: the whole row is highlighted in the
table and its points are picked out in the viewport, so a drag and a typed
coordinate are interchangeable. **Display Mode** and **Wrap** control how
the net is closed into a surface.

**GridViewer** handles a list of lists of points — a surface control net, a set of profile rings. **RegionViewer** handles a list of closed paths, the shape `import()` returns for SVG and DXF, and what `polygon(paths=…)` describes. Both use the same selection, dragging, nudging and add/delete conventions as PathViewer, with the table showing one row or path at a time.

**Display Mode**, first in the gear menu, offers **Grid Only** (the net alone), **Grid Faces** (flat quads, the default), **Bezier Patch** (a smooth bicubic patch, offered only for an exact 4×4 grid), and, for any rectangular grid, **NURBS Surface** (the grid as a NURBS control net — BOSL2's `nurbs_patch_points()`) and **NURBS Interpolated Surface** (a surface passing through every point — `nurbs_interp_surface()`). The NURBS modes add **Degree u/v**: u runs down the rows, v along each. Like the path's Degree, each is capped by the number of points and comes back to your choice when there are enough again. **Wrap** — **No Wrap**, **Wrap Columns**, **Wrap Rows**, **Wrap Both** — closes the net, or the surface, in either direction. Like the path editor's mode, none of this is written back.

In the grid editor:

- **Drag Snap** — **Off**, **10**, **1** or **0.1** — makes a dragged vertex land on multiples of that step, the same steps the arrow keys move by. Only the two coordinates you are dragging snap; the third keeps its value. **Off**, the default, drags freely. Your choice carries over to the next grid editor you open in the session.
- **Set X/Y/Z of a row or column** gives one coordinate of many points the same value. Right-click a table cell for **Set Z of Row r…** and **Set Z of Column c…** (for that cell's axis). Right-click an X, Y or Z column heading to set that axis for the row shown, or a point number to set an axis along that column. It asks once, starting from the first point's value, and is one undo step. It works in **Bezier Patch** mode too, which makes flattening a patch's edge quick.
- After an arrow-key nudge the vertex stays selected.
- The gear menu's settings are remembered per grid, by the name of the variable it is assigned to, for the session. A grid not opened yet starts with the settings last used, even after a restart.
- A surface's back is drawn magenta, as in the main viewport, so a stretch wound inside-out shows.

In the region editor, right-clicking off every line offers **Add Vertex**, which appends a point to the path the table is showing, and **Add Path**, which starts a new one there as a small rectangle. A new, empty region is built that way, and can be traced over a [background image](#tracing-over-a-background-image) like a path.

---

## HeightfieldViewer

![The heightfield editor](images/heightfield-viewer.png)

A rectangular array of plain numbers — what you hand BOSL2's `heightfield()` —
edited as a table of heights beside a 3D surface of the same values.

It fills a real gap between its neighbors: **Grid** wants rows of *points*,
one nesting level deeper, and **Matrix** wants a square 2×2 to 5×5. A 30×40
array of heights is neither, and used to have no editor at all.

**Row 0 is the top of the field**, matching the row order of every raster
format, so an imported picture reads the same way up as its source.

**Editing is constrained to height**, because x and y *are* the cell's position
in the array:

- **Dragging** a vertex moves it up and down and leaves its place alone.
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

**Z Scale**, in the gear menu, exaggerates the preview only, never the stored heights. A height
map's values are often a small fraction of its width and render as a flat
sheet; 15%–400% are offered as presets, and **Other…** takes any positive percentage.

A 3×3 array of numbers legitimately offers **Heightfield**, **Matrix** *and*
**Path** at once — each is a true reading of the same literal.

### Building a field from an image

**Import Image…**, in the gear menu, replaces the field with one sampled from a picture's
brightness — a grayscale terrain map, a logo to emboss, a texture.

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

**Normalize…**, in the gear menu, rescales every height into a range you give — 0 to 1 by default — **keeping
the shape of the field**. The dialog shows the field's current range first, so
you can see what is being replaced.

A heightfield is normally consumed as a 0..1 field, and one built by hand or
lifted from data rarely arrives that way. Undoable, like every other edit
here.

---

## Matrix viewers

**MatrixViewer** shows a square matrix, 2×2 to 5×5; **AffineMatrixViewer** shows a 3×3 (2D) or 4×4 (3D) affine transform with a live preview of what it does to a reference square or cube — the first corner marked red, so a mirroring transform is obvious. Both are editable with Save/Cancel, and the gear menu offers **Reset to Identity**.

In the editor, **Translate**, **Rotate**, **Scale** and **Skew** tabs compose a new operation onto the matrix with **Apply**, applied after what is already there, rather than making you work out the numbers. Rotate and Scale take a centre, filled in from the matrix's current translation, so turning or scaling in place needs no typing.

Since `multmatrix()` is otherwise a wall of sixteen numbers, this is by far the quickest way to work out whether a hand-written transform does what you meant.

---

## Colors

Marker color for unselected vertices comes from the active [color theme](Preferences#color-themes), which every viewer picks up on open — including the theme and field of view of the main window, so a viewer never looks jarringly different from the main viewport.
