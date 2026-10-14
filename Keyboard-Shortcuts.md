# Keyboard Shortcuts

Shown with macOS modifiers. On Windows and Linux, **⌘ → Ctrl** and **⌥ → Alt**.

---

## File

| Key | Action |
|---|---|
| ⌘N | New |
| ⌘O | Open |
| ⌘W | Close tab |
| ⌘S | Save. Renders too, but only with **Design ▸ Automatic Reload and Render** on |
| ⇧⌘S | Save As |
| ⌥⌘S | Save All |
| ⌘R | Reload from disk (no render — **F4** does both) |
| ⌘E | Export… |
| ⌘Q | Quit |

## Edit

| Key | Action |
|---|---|
| ⌘Z / ⇧⌘Z | Undo / Redo (Ctrl+Y also redoes) |
| ⌘X / ⌘C / ⌘V | Cut / Copy / Paste — acts on whatever has focus: the editor, the console, the AI pane. With focus somewhere that cannot copy, such as the viewport, they fall back to the editor |
| ⌘A | Select All |
| Tab | Indents the selected lines to the next [indent stop](Code-Editor#indentation). With nothing selected it types spaces to the next stop from the cursor |
| ⇧Tab | Undent the line or selection, selection or not |
| ⌥↑ / ⌥↓ | Move the current line, or the selected lines, up or down |
| ⌘/ | Comment |
| ⇧⌘/ | Uncomment |
| ⌘F | Find |
| ⇧⌘F | Find & Replace (Ctrl+H also works on Windows and Linux) |
| ⌘' | Jump to Next Error |
| ⌘F2 | Toggle Bookmark |
| F2 / ⇧F2 | Next / Previous Bookmark |
| ⌘, | Preferences |
| ⌘+ / ⌘− | Increase / decrease editor font size |
| ⌥Ins | [Insert Template…](Code-Editor#templates) (no Insert key on a Mac: use the Edit menu or the editor's right-click menu) |
| ⇧⌘C | Copy Viewport Image |

### Inside the Find bar

| Key | Action |
|---|---|
| Enter | Next match |
| ⇧Enter | Previous match |
| Escape | Close and return focus to the editor |

## Selection and gizmos

Act on the selected shape, with the viewport focused. See [Viewport ▸ Selection](Viewport-and-Navigation#selection).

| Key | Action |
|---|---|
| ↑ ↓ ← → | Nudge the selection 1 unit, in the plane facing you — or turn it 15° with the Rotate tool armed |
| ⇧ + arrow | Coarse: 10 units, or 90° |
| ⌘ + arrow | Fine: 0.1 units, or 1° |
| ⌃⌘↑ | Step the selection **outwards** along the call chain, toward top level |
| ⌃⌘↓ | Step it **inwards**, toward the code that built the geometry |

With the Rotate tool armed, ← turns counter-clockwise and → clockwise as you see it; ↑ and ↓ tip the model away from and toward you.

Holding a modifier while **dragging** a gizmo handle changes its step the same way.

## Adjusting a value in the editor

After **Adjust Value…** from the [right-click menu](Code-Editor#adjust-value).

| Key | Action |
|---|---|
| ↑ / ↓ | Step the armed value by 1, or 15° for an angle |
| ⇧↑ / ⇧↓ | By 10, or 90° |
| ⌘↑ / ⌘↓ | By 0.1, or 1° |
| Escape | Stop adjusting |

## Design

| Key | Action |
|---|---|
| **F4** | Reload and Render — reload the file if it changed on disk, then render |
| **F6** | Render |
| **⇧F6** | Debug |
| **F8** | Send to Slicer |
| **F7** | Animate |
| Escape | Cancel an in-progress render |

## View

| Key | Action |
|---|---|
| ⌘0 | Isometric |
| ⌘4 / ⌘5 | Top / Bottom |
| ⌘6 / ⌘7 | Left / Right |
| ⌘8 / ⌘9 | Front / Back |
| ⇧⌘V | View All (fit to window) |
| ⇧⌘0 | Center (put the origin back in the middle) |
| ⌘] / ⌘[ | Zoom In / Out |
| ⌘1 | Toggle Show Edges |
| ⌘2 | Toggle Show Axes |
| ⌘3 | Toggle Show Crosshairs |
| ⌘G | Toggle Show Grid |
| ⇧⌘X | Toggle X-ray Flashlight |
| ⌃⌘1 | Toggle Spin |
| ⌃⌘2 | Toggle Perspective |
| ⌃⌘3 | Toggle Stereo (which kind is set in [Preferences](Preferences#viewport-tab)) |

All View shortcuts are **application-wide** — they act on whichever viewport has focus, including one embedded in a [data viewer](Data-Viewers) dialog.

## Debugger

| Key | Action |
|---|---|
| **F5** | Continue / Pause |
| **F10** | Step Over |
| **F11** | Step Into |
| **⌘F11** | Step to Child |
| **⇧F11** | Step Out |
| ⌃⇧F5 | Restart |
| ⇧F5 | Stop |

## Window

| Key | Action |
|---|---|
| ⌘M | Minimize |
| ⇧⌘N | New Window |
| ⇧⌘] / ⇧⌘[ | Show Next / Previous Tab (also ⌃Tab / ⌃⇧Tab) |

---

## Mouse

### Viewport

| Input | Action |
|---|---|
| Left drag | Orbit (turntable — world Z stays up) |
| ⇧ + left drag | Orbit (trackball — free tumble; grab the outer 20% to roll) |
| ⌥ + left drag | Rotate the lighting |
| Right drag | Pan |
| Mouse wheel | Zoom toward the cursor |
| ⇧ + scroll | Adjust field of view (1°–120°) |
| ⌘ + click | Select the geometry under the cursor |
| Click the view cube | Turn that face, edge or corner to the viewer |
| Drag the view cube | Orbit (turntable) |
| Trackpad click+drag | Orbit |
| Two-finger swipe (trackpad) | Pan |
| Swipe (Magic Mouse, macOS) | Zoom; ⌘ + swipe pans |
| Pinch | Zoom |
| Two-finger twist | Roll |
| Two-finger double-tap | View All |
| ⌘ + two-finger swipe (trackpad) | Zoom |

See [Viewport ▸ Trackpad](Viewport-and-Navigation#trackpad) and [Viewport ▸ The view cube](Viewport-and-Navigation#the-view-cube).

### Editor

| Input | Action |
|---|---|
| Click the gutter | Toggle a breakpoint |
| Click a fold marker | Fold / unfold |
| Right-click an identifier | Go to Definition, and — while paused — Print / View value |
| Right-click a numeric literal | View as… / Edit as… (list, path, grid, matrix, VNF, region) |
| Right-click a number or expression | [Adjust Value…](Code-Editor#adjust-value) — then ↑/↓ to step it |
| Right-click a comment | [Reflow Comment…](Code-Editor#reflowing-a-comment) — rewraps the block to a column you give |

### Completion popup

| Key | Action |
|---|---|
| Enter or Tab | Accept |
| Escape | Dismiss |

The popup appears after two identifier characters. Tab only indents when the popup is *not* showing.
