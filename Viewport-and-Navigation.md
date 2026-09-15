# Viewport and Navigation

One viewport is shared by every tab. It always shows the last render's result and stays put while you edit.

---

## Camera controls

| Input | Action |
|---|---|
| **Left drag** | Orbit — turntable |
| **⇧ + left drag** | Orbit — trackball |
| **⌥ + left drag** | Rotate the lighting |
| **Right drag** | Pan |
| **Scroll** | Zoom toward the cursor |
| **⇧ + scroll** | Field of view, 1°–120° |
| **⌘ + click** | Select geometry |
| **Click the view cube** | Turn that face, edge or corner to the viewer |
| **Drag the view cube** | Orbit — turntable, same as dragging the model |

### Trackpad

| Gesture | Action |
|---|---|
| Click and drag | Orbit |
| **Two-finger scroll** | Pan |
| **Pinch** | Zoom, centred on the cursor |
| **Two-finger twist** | Roll the view |
| **Two-finger double-tap** | View All |
| **⌘ + two-finger scroll** | Zoom |
| ⇧ + two-finger scroll | Field of view |

Two-finger scroll pans rather than zooms, matching the platform convention — use ⌘+scroll or a pinch to zoom.

Unlike the mouse wheel's fixed step per notch, pinch zoom and two-finger pan are continuous and track your fingers 1:1.

### Turntable vs trackball

**Turntable** (plain left-drag) keeps world Z pointing up: horizontal movement spins around the vertical axis, vertical movement tilts, and the tilt clamps just short of the poles. This is what you want almost all of the time, because the model never ends up subtly rolled.

**Trackball** (⇧ + left-drag) is a true arcball: the rotation happens around the camera's *own* current axes, so successive drags compose the way a physical trackball does, and the view can tumble continuously through the poles with no clamp and no jump.

**Outer-ring roll.** During a ⇧-drag, if the pointer is in the outer 20% of the viewport, the drag rolls the view around the view axis — like turning a dial rim — following your mouse's angular sweep 1:1. Inside that ring it tilts normally. So one ⇧-drag can both tumble and roll depending on where you grab.

Any named view preset resets roll to zero. Presets are always level.

### Zoom

Scrolling zooms **toward the cursor**, not toward the view centre — so you can dive into a detail without panning first. This adjusts both `$vpd` and, since the point you zoom toward generally isn't the current target, `$vpt`.

---

## View presets

| | | | |
|---|---|---|---|
| ⌘4 Top | ⌘5 Bottom | ⌘6 Left | ⌘7 Right |
| ⌘8 Front | ⌘9 Back | ⌘0 Isometric | ⇧⌘V View All |

Changing view **swings** the camera round over about a third of a second rather than cutting, so you can see how the new orientation relates to the old one. Azimuth always takes the shorter way round, and a rolled camera levels out on the way. Any drag, zoom or second view change during the swing takes over immediately.

**View All** fits the whole model to the window — that is framing rather than a turn, so it applies at once. Zoom with ⌘] / ⌘[.

### The view cube

A small bevelled cube sits in the viewport's top-right corner, turning with the camera. It has **26 clickable patches**:

| Patch | Click it to |
|---|---|
| One of the six **faces** — `X+` `X-` `Y+` `Y-` `Z+` `Z-` | Look straight down that axis |
| One of the twelve **edge** bevels | Look down that edge, with both its faces obliquely in view |
| One of the eight **corner** bevels | Look down that diagonal, with all three faces obliquely in view |

`X+`, `Y+` and `Z+` are tinted the same red, green and blue as the positive axes. **Dragging** the cube orbits the model exactly as dragging the model does — it is a second handle on the same camera. A press only counts as a drag once the pointer has actually moved, so a slightly shaky click still snaps to the view you aimed at.

The bevels are drawn thin but click as though they were larger, corners most of all — aiming at one does not need pixel precision.

---

## Display options

All in the **View** menu:

| Option | Shortcut | |
|---|---|---|
| **Show Edges** | ⌘1 | Draws the triangulation wireframe, correctly occluded |
| **Show Axes** | ⌘2 | X/Y/Z lines, coloured red/green/blue in the positive direction |
| **Show Grid** | ⌘G | A grid on the XY plane, one line per minor tick. **Off by default** |
| **Show Scale Markers** | | Tick marks with distance labels along the axes |
| **Show Crosshairs** | ⌘3 | Four diagonals meeting at the camera target |
| **Perspective** | ⌃⌘2 | Toggles perspective/orthographic |
| **Spin** | ⌃⌘1 | Rotates the camera at 6 RPM. Not saved between sessions |
| **Stereo (Cross-eye)** | ⌃⌘3 | Two side-by-side views for cross-eyed free-viewing |
| **X-ray Flashlight** | ⇧⌘X | Shines a beam under the pointer that shows what the model hides there |

**Orthographic** is the right choice for judging true proportions and checking alignment — parallel lines stay parallel and nothing is foreshortened. The small button in the viewport's upper-left corner toggles it too, and always shows the current mode.

**The grid** follows the axes' own tick spacing, so it rescales as you zoom, and its colour is derived from your colour scheme — a quarter of the way from the background towards the axes, so it stays subordinate to them in any theme. It toggles separately from Show Axes, since it is the one overlay dense enough to want gone while keeping the axes and their labels.

**Scale markers** thin themselves out as an axis swings toward end-on to the camera, and disappear within 5° of it, so labels never pile up illegibly.

**Stereo** arranges the panels for cross-eyed viewing: the left panel is the right eye. Eye separation is computed from your measured IPD and screen distance, set in [Preferences ▸ Viewport](Preferences#viewport-tab). Reduce **Stereo depth scale** if it's uncomfortable.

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

**⌘-click** a surface to select it.

The click ray-casts to a triangle, looks up which AST node produced it, and highlights **both** — the geometry in the viewport (tinted green) and the corresponding source span in the editor.

A click selects one body — the innermost primitive under the cursor. Selecting again replaces the selection; there is no multi-select.

Background geometry (`%`) is never selectable, so reference objects don't get in the way.

> **Not yet implemented:** walking the selection *up* the AST (`cube()` → the enclosing `translate()` → the enclosing `difference()`) and back down toward the leaf. `docs/wysiwyg.md` describes this, but it is design intent, not current behaviour.

---

## Transform gizmos

Three buttons sit down the left edge of the viewport, under the
perspective toggle: **translate**, **rotate** and **scale**.

They appear **only while a shape is selected** — a gizmo needs something to
act on. Only one runs at a time, and clicking the running one puts it away.
Deselecting, or clearing the viewport, hides them and disarms whatever was
running, so a gizmo is never left over an empty selection.

Activating a transform tool draws axis handles on the selection, in local (post-transform) space.

Dragging a handle **edits your source code**.

| Tool | Handle | Source effect |
|---|---|---|
| Translate | An arrow per axis | Modifies or inserts a `translate([x,y,z])` wrapper |
| Rotate | An arc per axis | Modifies or inserts a `rotate(...)` wrapper |
| Scale | A handle per axis | Modifies or inserts a `scale([x,y,z])` wrapper |
| Scale + ⇧ | Any handle | Scales all three axes uniformly |

A readout at the bottom of the viewport shows the current delta while you drag. The source edit and the re-render happen on **mouse-up**, as one undo step.

### How the source is rewritten

Two cases, decided by what sits immediately before the selected node in the source text:

| What's there | What happens |
|---|---|
| A matching wrapper with **all-numeric literal** components — `translate([10, 0, 0])` | The delta is added and all three components are rewritten: `translate([15, 0, 0])` |
| Anything else — no wrapper, or one containing a variable or expression | A **new** wrapper is inserted immediately before the node |

The active tool decides which wrapper type is matched, so a Translate drag never disturbs a `rotate()`.

Two consequences worth knowing:

- **Numbers are reformatted.** Merged components are rewritten to 4 significant figures, so `translate([10.0, 0, 0])` becomes `translate([10, 0, 0])`. Spacing and named-vs-positional style are not preserved.
- **Expressions are never edited — they're wrapped.** Dragging geometry positioned by `translate([base/2, 0, 0])` leaves that call untouched and inserts a second `translate()` inside it. Your parametric relationship survives, but you get nested transforms rather than an adjusted one.

> **Not yet implemented:** the intent-preserving rewrites `docs/wysiwyg.md` describes — updating a literal at its *variable declaration site*, or appending a delta to an expression (`x = base/2 + 5`). Only the all-literal merge above exists.

### The value overlay

While dragging, a readout appears at the bottom of the viewport showing the current translation, rotation angle or scale factor. The same overlay names the constrained plane when you drag a vertex in a [data viewer](Data-Viewers).

It is **display-only** — read it as you drag, then release to commit.

> **Not yet implemented:** typing an exact value into the overlay instead of dragging, with Enter to commit and Escape to cancel. `docs/wysiwyg.md` describes this; the overlay is currently a plain label.

---

## Lighting

Blinn-Phong shading with a key light, fill light and specular highlights. By default the key light follows the camera.

**⌥ + left-drag** aims the light. The adjustment is made relative to your point of view, so the light stays put on screen as you orbit — useful for bringing out a shallow surface detail that the default lighting flattens.

---

## Colours

Object colour, background and axis colour all come from the active colour theme — 13 built-ins plus any you create. See [Preferences ▸ Color themes](Preferences#color-themes).

A model's own `color()` calls always win over the theme. Selected geometry is tinted green.

Bodies merged by a boolean operation keep each part's original colour per-triangle, so a `difference()` between a red and a blue part doesn't collapse to one colour.


---

## Measuring

Two toolbar toggles — a **linear dimension** icon and an **angle** icon —
or **Design ▸ Measure**. They are the same two commands in both places, so
the toolbar and the menu always agree.

**Only one can be active at a time**, and clicking the active one puts the
tool down.

Both are **disabled until something has been rendered** — there is nothing
to measure before that. The Design menu entries grey out with them, since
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
nothing.

### What a click snaps to

Clicks snap, because a raw surface point a fraction of a millimetre off a
corner gives a measurement that looks precise and is wrong.

| priority | snaps to | |
|---|---|---|
| 1 | **Vertex** | Wins near a corner even when an edge is nearer the cursor — near a corner, the edges through it always are |
| 2 | **Feature edge** | Only edges where the surface actually turns |
| 3 | **Face** | The surface point itself, for a click out in the open |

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

### Measurements do not survive a render

Rendering clears them, and the console says so. They are anchored to world
points, so a measurement kept across a render would keep drawing a
confident number against a model that no longer has those corners.

The last 10 are kept; **Clear Measurements** empties the list. They are not
saved between sessions.
