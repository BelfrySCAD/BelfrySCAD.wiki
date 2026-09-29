# User Interface

```
┌──────────────────────────────────────────────────────────────────────────┐
│ [New][Open][Export] │ [Undo][Redo] │ [Render][Debug][Animate] │ [T][R][S] │  toolbar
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
| Open… | ⌘O |
| Open Recent ▸ | stale entries are pruned automatically; **Clear Menu** at the bottom |
| Examples ▸ | scripts that ship with BelfrySCAD, grouped as Basics, Functions and Advanced |
| Close | ⌘W |
| Save | ⌘S — renders too, but only with **Automatic Reload and Render** on |
| Save As… | ⇧⌘S |
| Save All | ⌥⌘S — every modified tab in the window; an untitled one asks for a name, and cancelling stops the rest |
| Export… | STL / OBJ / 3MF — see [Exporting](Exporting) |
| Quit | ⌘Q — prompts per modified tab |

### Edit

Undo, Redo, Cut, Copy, Paste, Select All, then:

| Item | |
|---|---|
| Expand / Contract Selection | grow or shrink the selection by syntactic unit |
| Indent / Undent | Tab / ⇧Tab |
| Comment / Uncomment | ⌘/ and ⇧⌘/ |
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
| About BelfrySCAD | version, licence, and the versions of the libraries under it (in the application menu on macOS) |
| Documentation | opens this wiki in your browser |
| Report an Issue… | opens the issue tracker in your browser |
| Check for Updates… | asks whether a newer release is out |
| Font List… | every font `text()` can use, with the `font=` spec to copy — see [Fonts](Fonts) |
| Color List… | every colour name `color()` accepts, sortable and filterable, with the name to copy |
| Show Library Folder | opens the folder installed libraries live in (`~/Documents/OpenSCAD/libraries`, or `~/.local/share/OpenSCAD/libraries` on Linux), creating it if needed |

### Design

| Item | |
|---|---|
| Render | **F6** |
| Render with Profiling | per-call-site timing for one render |
| Show Profile Report… | opens the last profiling result |
| Send to Slicer | **F8** — opens the current render in your slicer as a 3MF, colours and parts intact — see [Exporting](Exporting#send-to-slicer) |
| Choose Slicer… | which slicer Send to Slicer uses |
| Run Tests… | pick a directory of `.scadtest` files and open the Testing pane — see [Testing and Coverage](Testing-and-Coverage) |
| Dump CSG Tree to Console | the resolved CSG tree, as text |
| Flush Caches | discards the geometry cache — for benchmarking, or if you suspect a stale result |
| Automatic Reload and Render | re-render when a watched file changes on disk — and make ⌘S render too |
| Stop on First Warning | halt the render at the first warning instead of carrying on |
| Measure / Clear Measurements | the viewport measuring tool — see [Viewport and Navigation](Viewport-and-Navigation#measuring) |
| Insert Primitive ▸ | Cube, Sphere, Cylinder, Cone |
| Boolean Operation ▸ | Union, Difference, Intersection |
| Use Library ▸ | inserts the include line for an installed library |
| Manage Libraries… | see [Libraries](Libraries) |

### View

Pane toggles (above), then:

| Group | Items |
|---|---|
| View presets | Top ⌘4, Bottom ⌘5, Left ⌘6, Right ⌘7, Front ⌘8, Back ⌘9, Isometric ⌘0, View All ⇧⌘V |
| Zoom | Zoom In ⌘], Zoom Out ⌘[ |
| Modes | Spin ⌃⌘1, Perspective ⌃⌘2, Stereo (Cross-eye) ⌃⌘3 |
| Display | Show Edges ⌘1, Show Axes ⌘2, Show Crosshairs ⌘3, Show Grid ⌘G, Show Scale Markers |
| X-ray | X-ray Flashlight ⇧⌘X — see [Viewport and Navigation](Viewport-and-Navigation#x-ray-flashlight) |

These shortcuts are application-wide: they work while a [data viewer](Data-Viewers) dialog has focus, driving *that* dialog's viewport.

### Window

Minimize ⌘M, Zoom, New Window ⇧⌘N, Open in New Window…, Move Tab to New Window, Bring All to Front.

Multiple windows stay in sync: the same file open in two windows shares its text as you type, including unsaved changes.


### Examples

**File ▸ Examples** opens the scripts that come with BelfrySCAD, in three groups:

- **Basics** — `csg`, `transforms`, `mirror`, `resize`, `color`, `polygon`, `text`, `linear_extrude`, `rotate_extrude`, `modules`
- **Functions** — `functions`, `list_comprehensions`, `recursion`
- **Advanced** — `hull`, `minkowski`, `offset`, `projection`, `polyhedron`, `multmatrix`, `intersection_for`, `import`, `surface`, `children`

One feature per file, named for it, so the menu doubles as a lookup: to see what `offset()` does, open **offset**.

They open **read-only**, because they live inside the application itself — editing one in place would write into the installed package. **Save As** makes it yours, and is the intended way to start from one.

---

## Toolbar

New · Open · Export | Undo · Redo | Render · Debug · Animate | **T** · **R** · **S**

The last three are the [transform gizmo](Viewport-and-Navigation#transform-gizmos) tools — Translate, Rotate, Scale — enabled once geometry is selected.

Hide the toolbar or the tab bar independently from the View menu.

---

## Tabs

The tab bar spans the full window width, independently of how wide the editor dock is, so it stays usable with many files open.

- Drag to reorder.
- A modified tab is marked `*`; a read-only tab (a library file) is marked `(ro)`.
- **Hover a tab to see the file's full path.** The label is only the basename, so two files of the same name in different directories look identical until you hover. A buffer never saved says so rather than showing a path it does not have.
- Opening a file while the only tab is an empty untitled one replaces it rather than adding a second.
- **Window ▸ Move Tab to New Window** tears a tab off.

Files open by: **File ▸ Open**, Recent Files, drag-and-drop onto the window, double-click in Finder (macOS), or as command-line arguments.
