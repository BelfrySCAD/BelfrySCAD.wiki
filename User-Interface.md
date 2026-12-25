# User Interface

```
┌──────────────────────────────────────────────────────────────────────────┐
│ New Open Save Export Quick │ Undo Redo │ Preview Render Debug │ views…    │  toolbars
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

The separators between docked panes are 6 px wide, so they are easy to find and drag. On Windows and Linux a floating pane is an ordinary window, with **minimize** and **maximize** buttons beside close, and the main window's shortcuts (Ctrl+F, F2, F5 and the rest) work in it as they do docked. **Window ▸ Dock All Panes** puts every floating pane back where it was docked, for when finding the drop spot is fiddly.

---

## Panes

| Pane | Default | Toggle |
|---|---|---|
| **Code Editor** | visible, left | Window ▸ Show Editor |
| **3D Viewport** | always visible (central) | — |
| **Console** | visible, bottom | Window ▸ Show Console |
| **Debugger** | visible, right top | Window ▸ Show Debugger |
| **Animate** | hidden, right bottom | Window ▸ Show Animate, or **F9** |
| **Customizer** | hidden, right bottom | Window ▸ Show Customizer |
| **AI Chat** | hidden, right bottom | Window ▸ Show AI Chat |
| **Testing** | hidden, right bottom | Window ▸ Show Testing, or Design ▸ Run Tests… |
| **Docs** | hidden, right bottom | Window ▸ Show Docs |
| **Color List** | hidden, right bottom | Window ▸ Show Color List, or Help ▸ Color List — see [Colors](Colors) |

Animate, Customizer, AI Chat, Testing, Docs and Color List share one tabbed dock.

### Viewport

One viewport, shared by every tab — it always shows the result of the last render, whichever file that was. It does not change when you switch tabs; it changes when you render.

A **view cube** in the top-right corner sets the view angle by clicking a face; double-click it for the isometric view, or right-click it for a menu of the standard views. Small **reference axes** sit in the lower-left corner, as OpenSCAD draws them. **Preferences ▸ Viewport ▸ Orientation** shows the cube, the axes, or both. A small **perspective/orthographic button** in the upper-left toggles projection and always shows the current mode.

Clicking the viewport gives it the keyboard, for the arrow keys. Start typing and the text goes to the editor, at the caret it already had; with nothing selected in the view, the arrow keys and Home/End/Page Up/Page Down also go back to the editor.

See [Viewport and Navigation](Viewport-and-Navigation).

### Console

One running log per window (not per tab). It shows:

- parse and evaluation errors, with file, line and column
- `echo()` output
- the bounding box and camera position after each render
- library install/update progress

Multi-line entries are **collapsible** — click the `▼` to fold a long block.

In a failed `assert()`, the **message** is in bold and the condition is dimmed, since the message is what you can act on and the condition is usually a library's internals. Every line of the error is banded, including a message that starts on a line of its own, as BOSL2's do.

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

The shortcuts below are the defaults. Any command's shortcut can be changed in [Preferences ▸ Keyboard](Preferences#keyboard-tab).

On Windows and Linux every menu and menu item has an **Alt-key mnemonic**, the underlined letter, following OpenSCAD's where the commands overlap: Alt+F opens File, and so on. The Edit menu has more items than the alphabet has letters, so a few share one, and pressing a shared letter moves between them. macOS does not use mnemonics.

### File

| Item | |
|---|---|
| New | ⌘N |
| Open… | ⌘O — starts in the folder a `.scad` was last opened from or saved to (exports don't count); the first time, `Documents/BelfrySCAD`, else `Documents/OpenSCAD`, else `Documents` (your home folder on Linux). Save As… on an untitled tab, and Window ▸ Open in New Window…, start in the same place |
| Open Recent ▸ | stale entries are pruned automatically; **Clear Menu** at the bottom |
| Examples ▸ | scripts that ship with BelfrySCAD, grouped as Basics, Functions and Advanced |
| Close | ⌘W |
| Save | ⌘S — previews too, but only with **Automatic Reload and Preview** on |
| Save As… | ⇧⌘S — refused onto a file another tab or window has open: close that one first |
| Save All | ⌥⌘S — every modified tab in the window; an untitled one asks for a name, and canceling stops the rest |
| Reload | ⌘R — re-reads the current file from disk (asks first if that would discard edits); does not render — **Design ▸ Reload and Preview** (F4) does both |
| Export… | ⌘E — 3MF, STL, OBJ, AMF, OFF, PLY, VRML, X3D, POV-Ray, CSG, SVG / PDF / DXF for 2D, and STEP if FreeCAD is installed — see [Exporting](Exporting). If what is on screen is a Preview, it makes a Render first |
| Quick Export… | **F7** — the save dialog already set to the format you exported last, written with that format's saved options and no options dialog. Before your first export it is a full Export… |
| Export as Image… | saves the viewport as a PNG |
| Play Demo Script… | types a script into the editor and drives the view, for a live demo or a recording — see [Demo Scripts](Demo-Scripts) |
| Record Demo Script | checkable: writes a demo script from what you do, until chosen again |
| Quit | ⌘Q — prompts per modified tab |

### Edit

Undo, Redo, Cut, Copy, Paste, Select All, then:

| Item | |
|---|---|
| Expand / Contract Selection | grow or shrink the selection by syntactic unit |
| Indent / Undent | Tab / ⇧Tab |
| Toggle Comment | ⌘/ — see [Code Editor](Code-Editor#commenting) |
| Comment / Uncomment | no key, and ⇧⌘/ |
| Move Line Up / Down | ⌥↑ / ⌥↓ |
| Convert Tabs to Spaces | |
| Insert Template… / Manage Templates… | Alt+Ins (Macs have no Insert key, so there it is menu-only) — see [Code Editor](Code-Editor#templates) |
| Increase / Decrease Font Size | ⌘+ / ⌘- |
| Copy Viewport Image | ⇧⌘C |
| Find… / Find & Replace… | ⌘F / ⇧⌘F |
| Jump to Next Error | ⌘' — puts the cursor on the syntax error the editor has marked |
| Toggle Bookmark | ⌘F2 — marks the cursor's line; its number gets a blue pill in the gutter |
| Next / Previous Bookmark | F2 / ⇧F2 — jump between marked lines, wrapping round the file (on a Mac keyboard, add fn unless the F-keys are set to act as standard function keys) |
| Fold/Unfold | the innermost foldable block around the cursor; no default key — see [Code folding](Code-Editor#code-folding) |
| Fold/Unfold All | folds every top-level block, or unfolds everything if the first one is folded; no default key |
| Word Wrap | checkable, persisted |
| Read Only | checkable — reflects and overrides the current tab's state |
| Preferences… | ⌘, (in the application menu on macOS) |

### Help

| Item | |
|---|---|
| Documentation | opens this wiki in your browser |
| Cheat Sheet | the language on one page, BelfrySCAD's extensions included — see [Cheat Sheet](Cheat-Sheet) |
| AI Chat Setup Guide | how to connect a provider — see [AI Chat](AI-Chat) |
| Font List… | every font `text()` can use, with the `font=` spec to copy — see [Fonts](Fonts) |
| Color List | opens the Color List pane: every color name `color()` accepts — Web, XKCD or your own palettes — sortable and filterable, with the name to copy or insert. See [Colors](Colors) |
| Show Library Folder | opens the folder installed libraries live in (`~/Documents/OpenSCAD/libraries`, or `~/.local/share/OpenSCAD/libraries` on Linux), creating it if needed |
| Welcome Screen… | reopens the welcome window |
| Show Release Notes… | what changed in each release |
| Check for Updates… | asks whether a newer release is out |
| Report an Issue… | opens the issue tracker in your browser |
| Write Diagnostic Report… | adds a snapshot of the window state to `~/.cache/BelfrySCAD/crash.log`, to attach to a bug report — see [Troubleshooting](Troubleshooting#the-window-stops-responding-to-input) |
| About BelfrySCAD | version, license, and the versions of the libraries under it (in the application menu on macOS) |

### Design

| Item | |
|---|---|
| Automatic Reload and Preview | preview when an open file, or a file it uses or includes, changes on disk — and make ⌘S preview too |
| Preview After Drag | checkable, on by default and remembered. Off, a gizmo drag edits the code but does not preview; the moved part stays where you dropped it until you press F5 — for a model slow to preview. Undo and Redo of a drag still preview |
| Reload and Preview | **F4** — reload the file if it changed on disk, then preview. See [Rendering](Rendering#reload-and-preview) |
| Preview | **F5** — `$preview` is true, and `#` and `%` objects are shown |
| Render | **F6** — `$preview` is false, and the model is shown as it exports |
| Render with Profiling | per-call-site timing for one render |
| Show Profile Report… | opens the last profiling result |
| Send to Slicer | **F8** — opens the current render in your slicer as a 3MF, colors and parts intact — see [Exporting](Exporting#send-to-slicer) |
| Choose Slicer… | which slicer Send to Slicer uses |
| Run Tests… | pick a directory of `.scadtest` files and open the Testing pane — see [Testing and Coverage](Testing-and-Coverage) |
| Measure ▸ | Distance Between Two Points, Angle Between Three Points, Edges and Faces, Clear Measurements — see [Viewport and Navigation](Viewport-and-Navigation#measuring) |
| Check Validity | checks the last render's mesh — each part, and the merged mesh an export would write — and reports problems to the Console |
| Dump CSG Tree to Console | the resolved CSG tree, as text |
| Flush Caches | discards the geometry cache — for benchmarking, or if you suspect a stale result |
| Use Library… | pick an installed library and one of its files; inserts the `include` or `use` line |
| Manage Libraries… | see [Libraries](Libraries) |

Every automatic render — opening a file, saving with Automatic Reload and Preview on, a gizmo drag, the Customizer, animation, the AI — is a Preview. Export, Quick Export and Send to Slicer make a Render first when what is on screen is a Preview, then carry on once it lands.

### View

| Group | Items |
|---|---|
| View presets | Top ⌘4, Bottom ⌘5, Left ⌘6, Right ⌘7, Front ⌘8, Back ⌘9, Isometric ⌘0, View All ⇧⌘V, Center ⇧⌘0 |
| Editor | Split Editor Right ⌘\\, Split Editor Below ⇧⌘\\, Close Editor Split (see [Code Editor](Code-Editor#split-editor)) |
| Layout | Aspect Ratio ▸ 1:1, 4:3, 3:2, 16:10, 16:9, 2:1 (resizes the window to fit the viewport; see [Viewport and Navigation](Viewport-and-Navigation#aspect-ratio)), Reset Panel Layout |
| Zoom | Zoom In ⌘], Zoom Out ⌘[ |
| Modes | Spin ⌃⌘1, Perspective ⌃⌘2, Stereo ⌃⌘3 (which kind of stereo is **Preferences ▸ Viewport ▸ Stereo mode**) |
| Display | Show Edges ⌘1, X-ray Flashlight ⇧⌘X (see [Viewport and Navigation](Viewport-and-Navigation#x-ray-flashlight)), Show Axes ⌘2, Show Grid ⌘G, Show Scale Markers, Show Crosshairs ⌘3 |

These shortcuts are application-wide: they work while a [data viewer](Data-Viewers) dialog has focus, driving *that* dialog's viewport.

### Window

Minimize ⌘M, Zoom, New Window ⇧⌘N, Open in New Window…, Move Tab to New Window, Redraw Window, Show Next Tab / Show Previous Tab (⇧⌘] / ⇧⌘[, or ⌃Tab / ⌃⇧Tab), Bring All to Front, Dock All Panes.

Then what is shown: Show Editor Toolbar, Show 3D View Toolbar, Show Tools Toolbar, Show Tab Bar, the pane toggles (above), Show Status Bar and Show Testing.

Multiple windows stay in sync: the same file open in two windows shares its text as you type, including unsaved changes.

**Move Tab to New Window** moves unsaved edits with the tab, without asking to save. Moving a window's last tab closes that window.

**Redraw Window** rebuilds the window in place, keeping its tabs, panes and unsaved edits. It is for a window that has stopped updating on screen, which can happen on macOS after displays are disconnected and reconnected. On macOS every window also does this by itself, two seconds after the displays stop changing. See [Troubleshooting](Troubleshooting#the-window-stops-responding-to-input).


### Examples

**File ▸ Examples** opens the scripts that come with BelfrySCAD, in three groups:

- **Basics** — `csg`, `transforms`, `mirror`, `resize`, `color`, `polygon`, `text`, `linear_extrude`, `rotate_extrude`, `modules`
- **Functions** — `functions`, `list_comprehensions`, `recursion`
- **Advanced** — `hull`, `minkowski`, `offset`, `projection`, `polyhedron`, `multmatrix`, `intersection_for`, `import`, `surface`, `children`, `gyroid`, `profiling`

One feature per file, named for it, so the menu doubles as a lookup: to see what `offset()` does, open **offset**.

They open **read-only**, because they live inside the application itself — editing one in place would write into the installed package. **Save As** makes it yours, and is the intended way to start from one.

---

## Toolbar

Three toolbars, each movable and each hidden on its own from the Window menu:

- **Editor** — New · Open · Save · Export · Quick Export | Undo · Redo | Preview · Render · Debug
- **3D View** — Top, Bottom, Left, Right, Front, Back, Isometric, View All, Center
- **Tools** — Perspective · Spin · Stereo · Animate | Measure Distance · Measure Angle · Measure Edges and Faces

The [transform gizmo](Viewport-and-Navigation#transform-gizmos) tools — Translate, Rotate, Scale — are not on a toolbar: they appear in the viewport, down its left edge, once geometry is selected.

Preview's icon is a cube drawn dotted; Render's is a solid cube with a shaded face.

The toolbars, and the tab bar, are hidden from the **Window** menu.

---

## Tabs

The tab bar spans the full window width, independently of how wide the editor dock is, so it stays usable with many files open.

- Drag to reorder.
- A modified tab is marked `*`; a read-only tab (a library file) is marked `(ro)`.
- When the tabs don't all fit, `.scad` is left off every tab name first (a file with any other extension keeps it), and comes back once there is room.
- If they still don't fit, the longest names shrink first, cut in the middle, until every tab is the same width. Short names stay whole. No name gets shorter than about 8 characters; past that the bar scrolls, with arrows at its ends.
- **Hover a tab to see the file's full path.** The label is only the basename, so two files of the same name in different directories look identical until you hover. A buffer never saved says so rather than showing a path it does not have.
- Opening a file while the only tab is an empty untitled one replaces it rather than adding a second.
- **Window ▸ Move Tab to New Window** tears a tab off.

Files open by: **File ▸ Open**, Recent Files, dropping a `.scad` file onto the window, double-click in Finder (macOS), as command-line arguments, or Cmd-click on an `include`/`use` line (see [Code Editor](Code-Editor#opening-an-included-file)). With **Reopen the files that were open when BelfrySCAD last quit** on ([Preferences ▸ Editor](Preferences#editor-tab)), a launch with no file brings back the last session's tabs.
