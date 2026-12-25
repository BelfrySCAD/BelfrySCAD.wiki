# Viewport and Navigation

One viewport is shared by every tab. It always shows the last render's result and stays put while you edit.

That result is either a **Preview** (**F5**, and what every automatic render makes) or a **Render** (**F6**). A Preview draws `#` objects in see-through red and `%` objects as grey ghosts; a Render shows the model exactly as it would export, with `#` objects ordinary solids and `%` objects gone. See [Rendering ▸ Preview and Render](Rendering#preview-and-render).

---

## Camera controls

| Input | Action |
|---|---|
| **Left drag** | Orbit — turntable |
| **⇧ + left drag** | Orbit — trackball |
| **⌥ + left drag** | Move the light to the pointer |
| **Right drag** | Pan |
| **Scroll** | Zoom toward the cursor |
| **⇧ + scroll** | Field of view, 1°–120° |
| **⌘ + click** | Select geometry |
| **Double-click** the model | Centre the view on that point, keeping angle and distance |
| **Click the view cube** | Turn that face, edge or corner to the viewer |
| **Double-click the view cube** | Isometric |
| **Right-click the view cube** | A menu of the named views |
| **Drag the view cube** | Orbit — turntable, same as dragging the model |

### Trackpad

| Gesture | Action |
|---|---|
| Click and drag | Orbit |
| **Two-finger swipe** on a trackpad | Pan |
| **Swipe** on a Magic Mouse (macOS) | Zoom, toward the cursor |
| **Pinch** | Zoom, centered on the cursor |
| **Two-finger twist** | Roll the view |
| **Two-finger double-tap** | View All |
| **⌘ + swipe** | Swaps pan and zoom: a trackpad zooms, a Magic Mouse pans |
| ⇧ + swipe | Field of view |

A trackpad swipe pans rather than zooms, matching the platform convention — use ⌘+swipe or a pinch to zoom. A Magic Mouse swipe zooms, like a wheel. BelfrySCAD tells the two apart because only the trackpad sends touch points as your fingers rest on it.

On Windows and Linux a swipe always pans, and **Ctrl + swipe** zooms.

The mouse wheel zooms by OpenSCAD's own step, a factor of 0.9 per notch; a high-resolution wheel gives the same zoom over the same travel. Pinch zoom and two-finger pan are continuous and track your fingers 1:1.

### Turntable vs trackball

**Turntable** (plain left-drag) keeps world Z pointing up: horizontal movement spins around the vertical axis, vertical movement tilts, and the tilt clamps just short of the poles. This is what you want almost all of the time, because the model never ends up subtly rolled.

**Trackball** (⇧ + left-drag) is a true arcball: the rotation happens around the camera's *own* current axes, so successive drags compose the way a physical trackball does, and the view can tumble continuously through the poles with no clamp and no jump.

**Outer-ring roll.** During a ⇧-drag, if the pointer is in the outer 20% of the viewport, the drag rolls the view around the view axis — like turning a dial rim — following your mouse's angular sweep 1:1. Inside that ring it tilts normally. So one ⇧-drag can both tumble and roll depending on where you grab.

Any named view preset resets roll to zero. Presets are always level.

### Zoom

Scrolling zooms **toward the cursor**, not toward the view center — so you can dive into a detail without panning first. This adjusts both `$vpd` and, since the point you zoom toward generally isn't the current target, `$vpt`.

### Centring on a point

**Double-click** the model to make the point under the cursor the new centre of the view. The camera keeps its angle and distance and simply re-aims, so whatever you clicked is what it now orbits around. A double-click on empty space does nothing, and it is off while a measuring tool is active.

### Typing in the view

Clicking the viewport gives it the keyboard, for the [arrow keys](#arrow-keys-move-the-selection). You don't have to click back into the editor to carry on typing, though: any text you type in the view goes to the editor, at the caret and selection it already had. With nothing selected, the arrow keys, Home/End and Page Up/Down go back to the editor the same way and move its caret — so an arrow is the quickest way back to the code.

---

## View presets

| | | | |
|---|---|---|---|
| ⌘4 Top | ⌘5 Bottom | ⌘6 Left | ⌘7 Right |
| ⌘8 Front | ⌘9 Back | ⌘0 Isometric | ⇧⌘V View All |
| ⇧⌘0 Center | | | |

Changing view **swings** the camera round over about a third of a second rather than cutting, so you can see how the new orientation relates to the old one. Azimuth always takes the shorter way round, and a rolled camera levels out on the way. Any drag, zoom or second view change during the swing takes over immediately.

**View All** fits the whole model to the window — that is framing rather than a turn, so it applies at once. **Center** moves the origin back to the middle of the view, leaving rotation and zoom alone. Zoom with ⌘] / ⌘[.

### The view cube

A small bevelled cube sits in the viewport's top-right corner, turning with the camera. It has **26 clickable patches**:

| Patch | Click it to |
|---|---|
| One of the six **faces** — `X+` `X-` `Y+` `Y-` `Z+` `Z-` | Look straight down that axis |
| One of the twelve **edge** bevels | Look down that edge, with both its faces obliquely in view |
| One of the eight **corner** bevels | Look down that diagonal, with all three faces obliquely in view |

`X+`, `Y+` and `Z+` are tinted the same red, green and blue as the positive axes. **Dragging** the cube orbits the model exactly as dragging the model does — it is a second handle on the same camera. A press only counts as a drag once the pointer has actually moved, so a slightly shaky click still snaps to the view you aimed at.

The bevels are drawn thin but click as though they were larger, corners most of all — aiming at one does not need pixel precision.

**Double-click** the cube for the Isometric view. **Right-click** it for a menu of the named views — Top, Bottom, Left, Right, Front, Back, Isometric, View All and Center — each showing its shortcut as currently bound.

The same cube appears in the [data viewers](Data-Viewers) whenever what they show is 3D, and turns that viewer's view.

### The reference axes

In the lower-left corner, the small X/Y/Z axes OpenSCAD draws: red, green and blue, each labelled, turning with the camera. Unlike the main axes they are always in view, however far you have panned.

**Orientation** in [Preferences ▸ Viewport](Preferences#viewport-tab) chooses what is shown: the cube and the reference axes (the default), just the cube, or just the axes.

---

## Display options

All in the **View** menu:

| Option | Shortcut | |
|---|---|---|
| **Show Edges** | ⌘1 | Draws the triangulation wireframe, correctly occluded |
| **Show Axes** | ⌘2 | X/Y/Z lines, colored red/green/blue in the positive direction |
| **Show Grid** | ⌘G | A grid on the XY plane, one line per minor tick. **Off by default** |
| **Show Scale Markers** | | Tick marks along the axes, with their distance labels |
| **Show Crosshairs** | ⌘3 | Four diagonals meeting at the camera target |
| **Perspective** | ⌃⌘2 | Toggles perspective/orthographic |
| **Spin** | ⌃⌘1 | Rotates the camera at 6 RPM. Not saved between sessions |
| **Stereo** | ⌃⌘3 | Stereo 3D, in the mode chosen in Preferences |
| **X-ray Flashlight** | ⇧⌘X | Shines a beam under the pointer that shows what the model hides there |

**Orthographic** is the right choice for judging true proportions and checking alignment — parallel lines stay parallel and nothing is foreshortened. The small button in the viewport's upper-left corner toggles it too, and always shows the current mode.

**The grid** follows the axes' own tick spacing, so it rescales as you zoom, and its color is derived from your color scheme — a quarter of the way from the background towards the axes, so it stays subordinate to them in any theme. It toggles separately from Show Axes, since it is the one overlay dense enough to want gone while keeping the axes and their labels.

**Scale markers** thin themselves out as an axis swings toward end-on to the camera, and disappear within 5° of it, so labels never pile up illegibly.

**Stereo** has four modes, chosen with **Stereo mode** in [Preferences ▸ Viewport](Preferences#viewport-tab): **Cross-eyed** (the default; side-by-side panels, the left panel is the right eye), **Wall-eyed** (side by side, eyes not swapped), and **Grayscale** or **Color Anaglyph** (red/cyan, full width). Eye separation is computed from your measured IPD and screen distance, set in [Preferences ▸ Viewport](Preferences#viewport-tab). Reduce **Stereo depth scale** if it's uncomfortable.

The anaglyphs put the whole model just behind the screen, as if seen through a window. Zooming in magnifies its depth along with its size until the model fills the view, and no further, so a close-up stays easy to fuse.

**Calibrate Anaglyph Colors…**, next to Stereo mode in [Preferences ▸ Viewport](Preferences#viewport-tab), tunes **Grayscale Anaglyph**'s red and cyan to your own glasses, so each eye sees only its own picture. Like a display calibrator, it gives one setting per screen. For each screen, look through the lens it names, with the other eye closed, and move the slider until the pattern **just disappears**:

1. **Red brightness**: through the red lens, raise it until the red pattern vanishes into the white, then stop.
2. **Red tint**: from Magenta to Orange, wherever the pattern is hardest to see.
3. **Cyan brightness**: the same through the cyan lens.
4. **Cyan tint**: from Green to Blue. Red/blue glasses usually want it well towards Blue.
5. **Ghosting**: through each lens, the *other* colour's pattern should vanish into the black. Whatever still shows leaks into the wrong eye; go back and lower that colour's brightness or move its tint.
6. **Try it**: a ring that should float in front of a frame as one clean shape, with a checkbox to compare against plain red and cyan.

Every change shows in the viewport at once. **Cancel** puts the colours back, **Done** keeps them, and **Reset to Factory Defaults** returns both to pure red and cyan. Brightness past 100% mixes in white, for lenses that let through a little of the other colours. **Color Anaglyph** uses fixed red/cyan matrices and is not affected by the calibration.

Both eyes share the view's own up direction, so the pair stays level and fuses even looking straight down — the Top and Bottom views included.

### Aspect ratio

**View ▸ Aspect Ratio** resizes the main window so the viewport is **1:1**, **4:3**, **3:2**, **16:10**, **16:9** or **2:1**. Use it to frame a model for a screenshot, a video or an animation at a set shape.

- **How the window changes:** the viewport keeps its longer side and the shorter one changes to fit. If that would make the window bigger than the screen, the viewport is shrunk to the largest size of that shape that fits. A maximized window is restored first.
- **Afterwards:** this is a one-off resize. You can resize the window freely afterwards, and the choice isn't saved.
- **Checking it:** the status bar's size readout shows the viewport's exact pixel size.
- **Images:** Save Image, Copy Image and animation frames all come out at the chosen shape.

---

## X-ray Flashlight

**View ▸ X-ray Flashlight** (⇧⌘X) shines a beam wherever the pointer is. Inside
the beam you see what the model hides there — a sealed cavity, a boss inside a
housing, a channel that never reaches the surface. Move the pointer and the beam
follows; everything outside it is drawn exactly as it would be with the torch off.

**The model is never cut.** The beam composites hidden geometry *over* the intact
model rather than opening a hole in it, which is what keeps it from having a
visible rim: the only thing that varies across the edge of the beam is how
strongly the hidden surfaces show, and that fades to nothing.

Where a body has several nested shells — an outside, a cavity inside it,
something solid inside that — they are drawn in nesting order, with deeper ones
progressively dimmed so the stack reads as a stack rather than as one muddle.

**It is for solids with cavities.** A perforated lattice — a Menger sponge, a
gyroid infill — is explicitly out of scope: a view ray crosses it a dozen times,
and a dozen translucent layers are unreadable however they are ordered. You will
get a wash, not an insight — cut those open with a `difference()` in the script
instead.

---

## Selection

![A selected shape](images/selection.png)

A ⌘-click tints the shape and highlights the line that made it — here the
`cuboid()` call in the user's own file, not the BOSL2 node that built the mesh.

**⌘-click** a surface to select it.

The click ray-casts to a triangle, looks up which AST node produced it, and highlights **both** — the geometry in the viewport (tinted green) and the corresponding source span in the editor.

A click selects one body — the innermost primitive under the cursor. Selecting again replaces the selection; there is no multi-select.

Background geometry (`%`) is never selectable, so reference objects don't get in the way.

### It selects *your* call, not the library's

A library builds your geometry, so the node that literally produced a triangle is usually inside the library. With BOSL2 included that is true even of a plain `cube(10)`, since BOSL2 overrides the built-in primitives:

```openscad
include <BOSL2/std.scad>
cuboid(10, rounding=2);      // the geometry is built in BOSL2/vnf.scad
```

Clicking that selects **the `cuboid(10, rounding=2)` you wrote**, not the library internals — a pick resolves to the innermost frame in the file you are editing. Dragging it therefore edits your line.

Two cases decided deliberately:

- **Your own module** selects the **call site**, not the body. Wrapping a module's body in a `translate()` would move every instance of it, which is not what dragging one of them means.
- **Geometry with no call in your file at all** — top level of a `use`d file — stays unselectable rather than guessing.

### Walking the call chain

The whole chain is recorded, not just your frame, so you can step through the library layers when you actually want them:

| | |
|---|---|
| **⌃⌘↑** | Outwards, toward top level |
| **⌃⌘↓** | Inwards, toward the code that built the geometry |

Stepping inwards opens the library file in a tab as it goes. You start at the last frame in your own script, which is the level you want nearly always.

**Right-click** a shape — without dragging, since a right-drag pans — for the whole chain at once, as OpenSCAD's right-click after F5 shows it: every call behind the shape, outermost first, each as `name (file:line)`, with calls inside a library listed under a **Library Calls** submenu at the bottom, each as `name (library BOSL2/…:line)`. Choose one to select the shape at that level and show its line, exactly as stepping there with ⌃⌘↑/↓ would.

> These files open **read-only**, and a read-only tab gets **selection only** — no gizmos, no nudging. There is nothing useful about editing BOSL2 from a drag. Turn read-only off for the tab if you really mean to.

---

## Transform gizmos

Buttons sit down the left edge of the viewport, under the
perspective toggle: **translate**, **rotate** and **scale**, plus
**extrude** and **extrude centered** when the selection is a 2D shape or is
already inside a `linear_extrude()`.

They appear **only while a shape is selected** — a gizmo needs something to
act on. Only one runs at a time, and clicking the running one puts it away.
Deselecting, or clearing the viewport, hides them and disarms whatever was
running, so a gizmo is never left over an empty selection.

Activating a transform tool draws axis handles at the centre of the selection, aligned with the world axes — and a drag moves the shape along the world axis you grabbed, whatever it is already wrapped in.

| Translate | Rotate | Scale |
|---|---|---|
| ![Translate gizmo](images/gizmo-translate.png) | ![Rotate gizmo](images/gizmo-rotate.png) | ![Scale gizmo](images/gizmo-scale.png) |

Dragging a handle **edits your source code**.

| Tool | Handle | Source effect |
|---|---|---|
| Translate | An arrow per axis | Modifies or inserts a `translate([x,y,z])` wrapper |
| Rotate | An arc per axis | Modifies or inserts a `rotate(...)` wrapper |
| Scale | A handle per axis | Modifies or inserts a `scale([x,y,z])` wrapper |
| Scale + ⇧ | Any handle | Scales all three axes uniformly |
| Extrude | One +Z arrow | Modifies or inserts a `linear_extrude(height=…)` wrapper |
| Extrude Centered | One +Z arrow | The same, with `center=true` |

**The selection moves as you drag.** The shape follows the handle live; a readout at the bottom of the viewport shows the current delta. The source edit and a Preview happen on **mouse-up**, as one undo step.

**Rotate and scale pivot about the selection's centre**, as the shape does while you drag. Away from the origin that is written as `translate(c) rotate(a) translate(-c)` (or the same around a `scale()`), since a bare `rotate()` or `scale()` pivots about the origin; a later drag about the same centre updates the middle call rather than adding three more. At the origin a plain `rotate()` or `scale()` is written.

**A released drag stays where you dropped it** until its Preview arrives, rather than snapping back while the model rebuilds. You don't have to wait for it, either: a second drag made in the meantime starts from where the first one left the shape, and both edits land.

On a model slow to preview, untick **Design ▸ Preview After Drag** and a drag edits the code without previewing — see [Rendering ▸ Preview After Drag](Rendering#preview-after-drag).

### Drags land on round numbers

A drag snaps to the same steps the arrow keys use, so a shape dragged into place leaves a `4` in your source rather than a `3.7`. Hold a modifier to change the step — read live, so you can change your mind partway through a drag:

| Tool | plain | ⇧ | ⌘ |
|---|---|---|---|
| Translate | 1 | 10 | 0.1 |
| Rotate | 15° | 90° | 1° |
| Scale | ×0.1 | ×0.1 *(uniform)* | ×0.01 |

Scale has no coarse step because ⇧ is already spent there on uniform scaling. The extrude tools step like Translate.

### Extruding

Dragging the extrude arrow previews the extrusion live, with the new height shown beside the arrow. A new extrusion wraps the shape outside its transforms — `translate([10,0]) circle(4)` becomes `linear_extrude(height=10) translate([10,0]) circle(4)` — and needs an upward drag. An existing one has its height adjusted the way a translate component is (a number recomputed, an expression appended to), keeping every other argument; a missing height is taken as OpenSCAD's default of 100. **Extrude** writes `center=false` into a `center` that is already there and adds none otherwise; **Extrude Centered** sets `center=true`.

### Arrow keys move the selection

You do not need a gizmo armed to nudge something — select it and press an arrow. Movement is in the plane facing you, along the two world axes the screen most nearly shows.

| | Translate | With the Rotate tool armed |
|---|---|---|
| plain | 1 unit | 15° |
| **⇧** | 10 units | 90° |
| **⌘** | 0.1 units | 1° |

With the Rotate tool armed, **←** turns counter-clockwise and **→** clockwise as *you* see it — rotation about the view axis, which is the one a drag cannot use because it is foreshortened to a point. **↑** and **↓** tip the model away from and toward you.

A nudge is the same source rewrite and the same single undo step as a drag commit.

### How the source is rewritten

Two cases, decided by the transforms already wrapped around the selected node:

| What's there | What happens |
|---|---|
| The outermost of them is the tool's own kind — `translate([10, 0, 0]) cube(5)` dragged +5 in X | That wrapper is updated: `translate([15, 0, 0]) cube(5)` |
| Anything else — no wrapper, or a different kind outermost | A **new** wrapper is added **outside** all of them |

The active tool decides which wrapper type is matched, so a Translate drag never disturbs a `rotate()`. A new wrapper goes outside, rather than next to the node, so that the world-aligned handle tells the truth: inside `rotate([0,0,45])`, a `translate()` would move the shape along the *rotated* X.

Only plain transforms (`translate`, `rotate`, `scale`, `mirror`, `resize`, `multmatrix`, `color`) are walked out through. A `for`, an `if`, a `difference()` operand or a module call stops it, so dragging one copy made by a loop moves that copy, not every iteration.

Two consequences worth knowing:

- **Only the component you moved is rewritten.** The others are copied through verbatim, so a `translate([10.0, 0, 0])` dragged along X keeps its `0, 0` exactly as typed. The moved component is recomputed to 4 significant figures.
- **An expression grows a delta rather than being replaced.** Dragging geometry positioned by `translate([base/2, 0, 0])` gives `translate([base/2 + 5, 0, 0])` — your parametric relationship survives *and* you keep a single transform instead of nested ones. A scale multiplies instead: `scale([base/2 * 2, 1, 1])`.

> **Not yet implemented:** updating a literal at its *variable declaration site*, so that dragging a shape edits `x = 12;` further up the file. `docs/wysiwyg.md` describes it; the rewrite always happens at the call.

### The value overlay

While dragging, a readout appears at the bottom of the viewport showing the current translation, rotation angle or scale factor. The same overlay names the constrained plane when you drag a vertex in a [data viewer](Data-Viewers).

It is **display-only** — read it as you drag, then release to commit.

> **Not yet implemented:** typing an exact value into the overlay instead of dragging, with Enter to commit and Escape to cancel ([#455](https://github.com/BelfrySCAD/BelfrySCAD/issues/455)); the overlay is currently a plain label. For an exact number today, nudge with the arrow keys, or edit the value in the code editor with [Adjust Value…](Code-Editor#adjust-value).

---

## Lighting

Blinn-Phong shading with a key light, fill light and specular highlights. By default the key light follows the camera.

**⌥ + left-drag** puts the light where the pointer is: in front of the screen, at the pointer's position in the viewport, shining back at the model. It moves there as soon as you press and follows the drag. The pointer at the centre lights the model head-on, and a corner rakes light across it from that side, which is useful for bringing out a shallow surface detail that the default lighting flattens. The light stays put on screen as you orbit. The default light is where the pointer would be up and to the right of centre.

---

## Colors

Object color, background and axis color all come from the active color theme — 13 built-ins plus any you create. See [Preferences ▸ Color themes](Preferences#color-themes).

A model's own `color()` calls always win over the theme. Selected geometry is tinted green.

Bodies merged by a boolean operation keep each part's original color per-triangle, so a `difference()` between a red and a blue part doesn't collapse to one color.

A face exposed by a `difference()` takes the cutting object's color, or green when the cutter has none, as in OpenSCAD. A `difference()` with no color anywhere is the exception: it is drawn in the theme's object color like anything else uncoloured, following the theme when you change it, with its cut faces a shade darker so a cut still reads as a cut. **Cut faces** in [Preferences ▸ Viewport](Preferences#viewport-tab) switches cut faces to the color of the object that was cut.

In a Preview, a `%` or `#` face lying flat on a solid face tints it evenly, rather than flickering in stripes where the two meet.


---

## Measuring

Three toolbar toggles, also under **Design ▸ Measure**. They are the same
commands in both places, so the toolbar and the menu always agree.

| Tool | You click | It reports |
|---|---|---|
| **Distance Between Two Points** | two points | the distance, with ΔX / ΔY / ΔZ |
| **Angle Between Three Points** | three points, the vertex second | the angle, and both leg lengths |
| **Edges and Faces** | two points, edges or faces | [everything the pair defines](#edges-and-faces) |

**Only one can be active at a time**, and clicking the active one puts the
tool down.

All are **disabled until something has been rendered** — there is nothing
to measure before that. The Design menu entries gray out with them, since
they are the same commands.

A script that renders *no* geometry is not the same thing: the previous
model stays on screen, so it stays measurable. Click points on the model; the result is drawn in the viewport and
logged to the console.

For an angle, **the second click is the vertex** — the corner the angle is
measured at. The status bar says which click it wants next.

A distance reports its length and the **ΔX / ΔY / ΔZ** components, which is
usually what you actually wanted. An angle reports degrees and both leg
lengths.

### Dismissing them

**Click a measurement's label** to dismiss just that one. The label is the
only part of a measurement big enough to aim at, so it is what the click
lands on — the cursor turns into a pointing hand over it.

**Escape** peels one layer at a time, cheapest to lose first:

1. a half-taken measurement, if you are mid-click
2. otherwise, all the finished measurements on screen
3. otherwise, the measuring tool itself

Escape clears measurements even when the tool is off, since that is when
they are most likely just clutter. A click that misses the model adds
nothing, unless it is [inside a hole](#hole-centers).

### What a click snaps to

Clicks snap, because a raw surface point a fraction of a millimeter off a
corner gives a measurement that looks precise and is wrong.

| priority | snaps to | |
|---|---|---|
| 1 | **Vertex** | Wins near a corner even when an edge is nearer the cursor — near a corner, the edges through it always are |
| 2 | **Feature edge** | Only edges where the surface actually turns |
| 3 | **Face** | The surface point itself, for a click out in the open |

A click inside a hole can also snap to [the hole's center](#hole-centers).

The console records which was used, so a surprising number is explicable.

**Only *feature* edges snap.** The viewport shows a triangulated mesh, not a
B-rep: a flat square face is two triangles with a diagonal across it, and
that diagonal is not part of your model — it moves when `$fn` changes.
Snapping to it would be meaningless. Edges only count where the faces
meeting along them turn by more than 20°, which also stops every facet of a
cylinder becoming a snap target.

Clicking a corner on the model's **silhouette** works, even though the ray
through such a corner grazes the surface and misses it. When the exact ray
finds nothing, nearby pixels are tried outward; the snap is still chosen
against your real cursor position, so probing cannot drag the result
sideways.

### Hole centers

*BelfrySCAD versions after 1.120.0.*

Click inside a hole to measure from its exact **center**, with any of the
three tools. To check the spacing between two holes, click in one, then in
the other:

```openscad
$fn = 48;
difference() {
    cube([60, 40, 5]);
    translate([12, 12, -1]) cylinder(d = 10, h = 10);
    translate([46, 28, -1]) cylinder(d = 14, h = 10);
}
```

With **Edges and Faces**, the console then shows:

```
selection 1 point [12, 12, 5] [hole cp] diameter 10
selection 2 point [46, 28, 5] [hole cp] diameter 14
distance: 37.5766  (dx 34, dy 16, dz 0) from [12, 12, 5] to [46, 28, 5]
```

- **Where to click.** If you can see straight through the hole, anywhere
  inside it will do. If its wall or another part shows behind, click near
  the center.
- **The rim still snaps.** A vertex or edge wins when it is nearer the
  cursor than the center is.
- **Which point it is.** The center lies in the plane of the face the hole
  is in: the top of a plate when you look from above, the underside when you
  look from below.
- **Any shape of hole works**, square holes and slots included. Edges and
  Faces also gives the **diameter** of a round one, measured over its
  corners, so it matches the `d` you gave `circle()` or `cylinder()`.
- **Blind holes.** In Edges and Faces, clicking the middle of the floor
  picks the floor's own center, `[face cp]`, at the bottom of the hole.
- **Curved surfaces.** A hole drilled into the side of a cylinder is not
  found, because it has no flat rim.

### Edges and Faces

This tool selects whole edges and faces as well as points. What a click
would select is highlighted as you hover, in this order of priority:

1. a **vertex**
2. an **edge's midpoint**, reported as `[edge cp]`, or a **face's center**,
   `[face cp]`
3. the **edge** itself
4. the **face** itself

A hole's center, `[hole cp]`, is offered as [described above](#hole-centers).

The first selection is reported at once: a point's position, an edge's length
and ends, or a face's normal, area and center. The second completes the
measurement:

| Pair | Reports |
|---|---|
| point and point | the distance, with dx / dy / dz |
| point and edge | the shortest distance to the edge, and to its infinite line |
| point and face | the distance to the face's plane, negative behind it |
| edge and edge | the shortest distance, and the angle between them (0–90°) |
| edge and face | the angle to the face's plane, and the distance when parallel |
| face and face | the angle between the normals, and the distance between the planes when parallel |

A **face** is a flat, connected area, so the side of a cube is one face and
each facet of a cylinder is its own.

### Measurements do not survive a render

Rendering clears them, and the console says so. They are anchored to world
points, so a measurement kept across a render would keep drawing a
confident number against a model that no longer has those corners.

The last 10 are kept; **Clear Measurements** empties the list. They are not
saved between sessions.
