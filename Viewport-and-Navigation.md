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

### Trackpad

There is **no multi-touch gesture support**. A trackpad works only insofar as it produces ordinary mouse and wheel events:

| Input | What actually happens |
|---|---|
| Click and drag | Orbit — an ordinary mouse drag |
| Two-finger scroll | **Zooms**, not pans — it arrives as a wheel event |
| Pinch | **Nothing.** Pinch, rotate and swipe gestures are ignored entirely |

Scrolling also applies a fixed ±1% step per event regardless of how fast you scroll, so trackpad zoom feels slow compared to a mouse wheel.

To pan, use a right-button drag.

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

Also available from the **view cube** in the viewport corner — click a face, edge or corner.

**View All** fits the whole model to the window. Zoom with ⌘] / ⌘[.

---

## Display options

All in the **View** menu:

| Option | Shortcut | |
|---|---|---|
| **Show Edges** | ⌘1 | Draws the triangulation wireframe, correctly occluded |
| **Show Axes** | ⌘2 | X/Y/Z lines, coloured red/green/blue in the positive direction |
| **Show Scale Markers** | | Tick marks with distance labels along the axes |
| **Show Crosshairs** | ⌘3 | Four diagonals meeting at the camera target |
| **Perspective** | ⌃⌘2 | Toggles perspective/orthographic |
| **Spin** | ⌃⌘1 | Rotates the camera at 6 RPM. Not saved between sessions |
| **Stereo (Cross-eye)** | ⌃⌘3 | Two side-by-side views for cross-eyed free-viewing |

**Orthographic** is the right choice for judging true proportions and checking alignment — parallel lines stay parallel and nothing is foreshortened. The small button in the viewport's upper-left corner toggles it too, and always shows the current mode.

**Scale markers** thin themselves out as an axis swings toward end-on to the camera, and disappear within 5° of it, so labels never pile up illegibly.

**Stereo** arranges the panels for cross-eyed viewing: the left panel is the right eye. Eye separation is computed from your measured IPD and screen distance, set in [Preferences ▸ Viewport](Preferences#viewport-tab). Reduce **Stereo depth scale** if it's uncomfortable.

---

## Selection

**⌘-click** a surface to select it.

The click ray-casts to a triangle, looks up which AST node produced it, and highlights **both** — the geometry in the viewport (tinted green) and the corresponding source span in the editor.

A click always lands on the innermost primitive. From there you can walk the selection **up** the tree — `cube()` → the enclosing `translate()` → the enclosing `difference()` — with the whole subtree's geometry and source span highlighted at each step, and back **down** toward the leaf.

Walking down from a node with several children picks the child nearest your original click point.

Selections are always complete subtrees. There is no arbitrary multi-select.

Background geometry (`%`) is never selectable, so reference objects don't get in the way.

---

## Transform gizmos

Selecting geometry enables the **T** (translate), **R** (rotate) and **S** (scale) toolbar buttons. Activating one draws axis handles on the selection, in local (post-transform) space.

Dragging a handle **edits your source code**.

| Tool | Handle | Source effect |
|---|---|---|
| Translate | An arrow per axis | Modifies or inserts a `translate([x,y,z])` wrapper |
| Rotate | An arc per axis | Modifies or inserts a `rotate(...)` wrapper |
| Scale | A handle per axis | Modifies or inserts a `scale([x,y,z])` wrapper |
| Scale + ⇧ | Any handle | Scales all three axes uniformly |

During the drag you see a wireframe ghost. The source edit and the re-render happen on **mouse-up**, as one undo step.

### How the source is rewritten

This is the part that matters, because a naive tool would flatten your parametric model into hard-coded numbers. The rewrite depends on what it finds:

| What's in the source | What happens |
|---|---|
| A literal — `translate([10, 0, 0])` | The affected components are replaced in place, keeping named vs. positional style |
| A variable holding a literal — `x = 10` | The literal at the **declaration site** is updated |
| A variable holding an expression — `x = base/2` | A delta is appended at the declaration: `x = base/2 + 5` |
| An inline expression — `[base/2, 0, 0]` | A delta is appended inline: `[base/2 + 5, 0, 0]` |

Editing a variable's declaration naturally affects every use of it. That is intentional — it preserves the relationships you built the model out of, rather than silently breaking one of them.

Other rules:

- **Nested transforms of the same type**: the innermost matching one is modified.
- **No matching wrapper**: a new one is inserted *outside* any existing transform wrappers.
- The active tool declares which transform type to edit, so there is never any guessing about your intent.

### The value overlay

While dragging, a readout shows the current value. Click it and type an exact number instead of dragging — committing applies the same rewrite rules.

**Enter** commits, **Escape** cancels and reverts. The ghost updates on commit, not while you type. The field only takes focus when clicked, so it never steals your drag.

The displayed value follows the same classification as the rewrite: an absolute value for a literal or a literal-valued variable, a delta for an expression.

---

## Lighting

Blinn-Phong shading with a key light, fill light and specular highlights. By default the key light follows the camera.

**⌥ + left-drag** aims the light. The adjustment is made relative to your point of view, so the light stays put on screen as you orbit — useful for bringing out a shallow surface detail that the default lighting flattens.

---

## Colours

Object colour, background and axis colour all come from the active colour theme — 13 built-ins plus any you create. See [Preferences ▸ Color themes](Preferences#color-themes).

A model's own `color()` calls always win over the theme. Selected geometry is tinted green.

Bodies merged by a boolean operation keep each part's original colour per-triangle, so a `difference()` between a red and a blue part doesn't collapse to one colour.
