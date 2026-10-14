# User Interface

```
┌──────────────────────────────────────────────────────────────────────────┐
│ [New][Open][Save][Export] │ [Undo][Redo] │ [Render][Debug] │ views │tools │  toolbars
├──────────────────────────────────────────────────────────────────────────┤
│ [file1 ×][file2 ×][file3 ×]                                              │  tab bar
├──────────────────────┬─────────────────────────────┬─────────────────────┤
│                      │                             │      Debugger       │
│                      │      3D Viewport     [cube] ├─────────────────────┤
│     Code Editor      │      (central widget)       │ Animate│Cust│AI Chat│
│                      │                             │      (tabbed)       │
│                      ├─────────────────────────────┤                     │
│                      │  Console                    │                     │
├──────────────────────┴─────────────────────────────┴─────────────────────┤
│ Viewport: translate=[…] rotate=[…] dist=… FoV=…   (1024 × 768)    0 FPS  │  status bar
└──────────────────────────────────────────────────────────────────────────┘
```

Everything except the viewport is a dock — drag any pane to another edge, float it, or tab it with another. Your layout is saved and restored between sessions.

---

## Panes

| Pane | Default | Toggle |
|---|---|---|
| **Code Editor** | visible, left | View ▸ Show Editor |
| **3D Viewport** | always visible (central) | — |
| **Console** | visible, bottom | View ▸ Show Console |
| **Debugger** | visible, right top | View ▸ Show Debugger |
| **Animate** | hidden, right bottom | View ▸ Show Animate, or **F7** |
| **Customizer** | hidden, right bottom | View ▸ Show Customizer |
| **AI Chat** | hidden, right bottom | View ▸ Show AI Chat |
| **Testing** | hidden, right bottom | View ▸ Show Testing, or Design ▸ Run Tests… |
| **Docs** | hidden, right bottom | View ▸ Show Docs |

Animate, Customizer, AI Chat, Testing and Docs share one tabbed dock.

### Viewport

One viewport, shared by every tab — it always shows the result of the last render, whichever file that was. It does not change when you switch tabs; it changes when you render.

A **view cube** in the corner sets the view angle by clicking a face. A small **perspective/orthographic button** in the upper-left toggles projection and always shows the current mode.

See [Viewport and Navigation](Viewport-and-Navigation).

### Console

One running log per window (not per tab). It shows:

- parse and evaluation errors, with file, line and column
- `echo()` output
- the bounding box and camera position after each render
- library install/update progress

Multi-line entries are **collapsible** — click the `▼` to fold a long block.

A **warning** raised inside a library names both where it happened and the line of *your* script that reached it (the `from` clause), followed by a `TRACE:` chain of the frames in between. **Errors** have always carried that chain, but name only where they were raised:

```
WARNING: Ignoring unknown variable 'nope'
in file BOSL2/shapes3d.scad, line 812, from my_model.scad, line 17
TRACE: called by 'cuboid' in file my_model.scad, line 17
```

Since multi-line entries fold, the chain collapses behind the headline. See [Troubleshooting](Troubleshooting#a-warning-points-into-a-library-not-my-code).

Right-clicking a value that came from `echo()` or from the debugger offers **View 'name'…**, which opens the appropriate [data viewer](Data-Viewers). Values keep their structure in the console, so a list of points can be opened as a 3D path rather than read as text.

**Clear Console** is in the right-click menu.

### Status bar

| Field | Meaning |
|---|---|
| `translate=[…]` | `$vpt` — camera target |
| `rotate=[…]` | `$vpr` — camera rotation (the middle component is roll) |
| `dist=…` | `$vpd` — camera distance |
| `FoV=…` | `$vpf` — field of view, default 22.5° |
| `(W × H)` | Viewport size in logical pixels |
| `FPS` | Frame rate |

Right-click any of the four camera fields for **Copy $vp\*** (that one) or **Copy all $vp\* values** (all four, as pasteable OpenSCAD assignments). Handy for pinning a camera angle into a script or a `--camera` CLI argument.

---

## Menus

### File

| Item | |
|---|---|
| New | ⌘N |
| Open… | ⌘O — starts in the folder a `.scad` was last opened from or saved to (exports don't count); the first time, `Documents/BelfrySCAD`, else `Documents/OpenSCAD`, else `Documents` (your home folder on Linux). Save As… on an untitled tab, and Window ▸ Open in New Window…, start in the same place |
| Open Recent ▸ | stale entries are pruned automatically; **Clear Menu** at the bottom |
| Examples ▸ | scripts that ship with BelfrySCAD, grouped as Basics, Functions and Advanced |
| Close | ⌘W |
| Save | ⌘S — renders too, but only with **Automatic Reload and Render** on |
| Save As… | ⇧⌘S |
| Save All | ⌥⌘S — every modified tab in the window; an untitled one asks for a name, and canceling stops the rest |
| Reload | ⌘R — re-reads the current file from disk (asks first if that would discard edits); does not render — **Design ▸ Reload and Render** (F4) does both |
| Export… | ⌘E — 3MF, STL, OBJ, AMF, OFF, PLY, VRML, X3D, POV-Ray, and SVG / PDF / DXF for 2D — see [Exporting](Exporting) |
| Export as Image… | saves the viewport as a PNG |
| Quit | ⌘Q — prompts per modified tab |

### Edit

Undo, Redo, Cut, Copy, Paste, Select All, then:

| Item | |
|---|---|
| Expand / Contract Selection | grow or shrink the selection by syntactic unit |
| Indent / Undent | Tab / ⇧Tab |
| Comment / Uncomment | ⌘/ and ⇧⌘/ |
| Move Line Up / Down | ⌥↑ / ⌥↓ |
| Convert Tabs to Spaces | |
| Insert Template… / Manage Templates… | Alt+Ins (Macs have no Insert key, so there it is menu-only) — see [Code Editor](Code-Editor#templates) |
| Increase / Decrease Font Size | ⌘+ / ⌘- |
| Copy Viewport Image | ⇧⌘C |
| Find… / Find & Replace… | ⌘F / ⇧⌘F |
| Jump to Next Error | ⌘' — puts the cursor on the syntax error the editor has marked |
| Toggle Bookmark | ⌘F2 — marks the cursor's line; its number gets a blue pill in the gutter |
| Next / Previous Bookmark | F2 / ⇧F2 — jump between marked lines, wrapping round the file (on a Mac keyboard, add fn unless the F-keys are set to act as standard function keys) |
| Word Wrap | checkable, persisted |
| Read Only | checkable — reflects and overrides the current tab's state |
| Preferences… | ⌘, (in the application menu on macOS) |

### Help

| Item | |
|---|---|
| About BelfrySCAD | version, license, and the versions of the libraries under it (in the application menu on macOS) |
| Documentation | opens this wiki in your browser |
| AI Chat Setup Guide | how to connect a provider — see [AI Chat](AI-Chat) |
| Report an Issue… | opens the issue tracker in your browser |
| Check for Updates… | asks whether a newer release is out |
| Font List… | every font `text()` can use, with the `font=` spec to copy — see [Fonts](Fonts) |
| Color List… | every color name `color()` accepts — Web, XKCD or your own palettes — sortable and filterable, with the name to copy. See [Colors](Colors) |
| Welcome Screen… | reopens the welcome window |
| Show Library Folder | opens the folder installed libraries live in (`~/Documents/OpenSCAD/libraries`, or `~/.local/share/OpenSCAD/libraries` on Linux), creating it if needed |

### Design

| Item | |
|---|---|
| Automatic Reload and Render | re-render when an open file, or a file it uses or includes, changes on disk — and make ⌘S render too |
| Reload and Render | **F4** — reload the file if it changed on disk, then render. See [Rendering](Rendering#reload-and-render) |
| Render | **F6** |
| Render with Profiling | per-call-site timing for one render |
| Show Profile Report… | opens the last profiling result |
| Send to Slicer | **F8** — opens the current render in your slicer as a 3MF, colors and parts intact — see [Exporting](Exporting#send-to-slicer) |
| Choose Slicer… | which slicer Send to Slicer uses |
| Run Tests… | pick a directory of `.scadtest` files and open the Testing pane — see [Testing and Coverage](Testing-and-Coverage) |
| Check Validity | checks the last render's mesh — each part, and the merged mesh an export would write — and reports problems to the Console |
| Dump CSG Tree to Console | the resolved CSG tree, as text |
| Flush Caches | discards the geometry cache — for benchmarking, or if you suspect a stale result |
| Measure / Clear Measurements | the viewport measuring tool — see [Viewport and Navigation](Viewport-and-Navigation#measuring) |
| Insert Primitive ▸ | Cube, Sphere, Cylinder, Cone |
| Boolean Operation ▸ | Union, Difference, Intersection |
| Use Library… | pick an installed library and one of its files; inserts the `include` or `use` line |
| Manage Libraries… | see [Libraries](Libraries) |

### View

Show Editor Toolbar / Show 3D View Toolbar / Show Tools Toolbar, Show Tab Bar, Show Status Bar and the pane toggles (above), then:

| Group | Items |
|---|---|
| View presets | Top ⌘4, Bottom ⌘5, Left ⌘6, Right ⌘7, Front ⌘8, Back ⌘9, Isometric ⌘0, View All ⇧⌘V, Center ⇧⌘0 |
| Layout | Reset Panel Layout |
| Zoom | Zoom In ⌘], Zoom Out ⌘[ |
| Modes | Spin ⌃⌘1, Perspective ⌃⌘2, Stereo (Cross-eye) ⌃⌘3 |
| Display | Show Edges ⌘1, Show Axes ⌘2, Show Crosshairs ⌘3, Show Grid ⌘G, Show Scale Markers |
| X-ray | X-ray Flashlight ⇧⌘X — see [Viewport and Navigation](Viewport-and-Navigation#x-ray-flashlight) |

These shortcuts are application-wide: they work while a [data viewer](Data-Viewers) dialog has focus, driving *that* dialog's viewport.

### Window

Minimize ⌘M, Zoom, New Window ⇧⌘N, Open in New Window…, Move Tab to New Window, Show Next Tab / Show Previous Tab (⇧⌘] / ⇧⌘[, or ⌃Tab / ⌃⇧Tab), Bring All to Front.

Multiple windows stay in sync: the same file open in two windows shares its text as you type, including unsaved changes.


### Examples

**File ▸ Examples** opens the scripts that come with BelfrySCAD, in three groups:

- **Basics** — `csg`, `transforms`, `mirror`, `resize`, `color`, `polygon`, `text`, `linear_extrude`, `rotate_extrude`, `modules`
- **Functions** — `functions`, `list_comprehensions`, `recursion`
- **Advanced** — `hull`, `minkowski`, `offset`, `projection`, `polyhedron`, `multmatrix`, `intersection_for`, `import`, `surface`, `children`, `gyroid`, `profiling`

One feature per file, named for it, so the menu doubles as a lookup: to see what `offset()` does, open **offset**.

They open **read-only**, because they live inside the application itself — editing one in place would write into the installed package. **Save As** makes it yours, and is the intended way to start from one.

---

## Toolbar

Three toolbars, each movable and each hidden on its own from the View menu:

- **Editor** — New · Open · Save · Export | Undo · Redo | Render · Debug
- **3D View** — Top, Bottom, Left, Right, Front, Back, Isometric, View All, Center
- **Tools** — Perspective · Spin · Stereo · Animate | Measure Distance · Measure Angle

The [transform gizmo](Viewport-and-Navigation#transform-gizmos) tools — Translate, Rotate, Scale — are not on a toolbar: they appear in the viewport, down its left edge, once geometry is selected.

The tab bar can be hidden the same way.

---

## Tabs

The tab bar spans the full window width, independently of how wide the editor dock is, so it stays usable with many files open.

- Drag to reorder.
- A modified tab is marked `*`; a read-only tab (a library file) is marked `(ro)`.
- **Hover a tab to see the file's full path.** The label is only the basename, so two files of the same name in different directories look identical until you hover. A buffer never saved says so rather than showing a path it does not have.
- Opening a file while the only tab is an empty untitled one replaces it rather than adding a second.
- **Window ▸ Move Tab to New Window** tears a tab off.

Files open by: **File ▸ Open**, Recent Files, drag-and-drop onto the window, double-click in Finder (macOS), or as command-line arguments.
