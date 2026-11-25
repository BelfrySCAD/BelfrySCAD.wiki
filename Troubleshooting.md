# Troubleshooting

---

## Nothing happens when I edit the code

**Nothing re-renders as you type.** Press **F5** to preview, or **F6** for a full render. See [Rendering](Rendering).

---

## The viewport is blank

- Nothing rendered yet — press **F5**. If files never render as they open, **Render a file when it is opened** is off in [Preferences ▸ Render](Preferences#render-tab).
- The model rendered but is off-screen — press **⇧⌘V** (View All).
- The model produced no geometry — check the [Console](User-Interface#console), which reports it explicitly.
- Everything is disabled with `*`, or backgrounded with `%` — and a Render (**F6**) does not draw `%` objects at all. Search your source for stray [modifier characters](Language-Modifier-Characters).
- A black viewport on first launch means the OpenGL 3.3 core context failed. Check hardware acceleration, especially on a VM or remote desktop.

---

## The viewport shows an old model

That's the design — the viewport holds the last successful render while your source is invalid or unrendered. Check the console for a parse or evaluation error.

---

## Part of my model is missing

In roughly descending order of likelihood:

1. **A stray modifier character.** `*` disables, `%` backgrounds, `!` hides everything *else*. All easy to leave behind.
2. **A body's vertex data is broken** — a `nan` coordinate, usually from a degenerate transform. Such a body is discarded rather than poisoning the whole boolean, with the reason in the console. (An *open* mesh is different: it renders as a surface — see below.)
3. **An empty operand.** `intersection()` with any empty child is empty; `difference()` with an empty *first* operand is empty. This is correct set semantics, and usually means an earlier statement produced nothing.
4. **A `difference()` operand-order mistake.** The first top-level statement is the positive; everything after subtracts. Adding a statement in the wrong place silently turns your part into a cutter.

**Design ▸ Dump CSG Tree to Console** shows exactly what the evaluator built, which settles most of these in seconds.

---

## A `polyhedron()` shows as a surface and won't cut anything

Its faces don't close the solid. The console names how many edges are open, and — when the `polyhedron()` is inside a library — which line of *your* script reached it:

```
WARNING: polyhedron: mesh is not closed -- 31 boundary edge(s), first at
[0, 2, 0.249988] - [-0.0000111048, 2, 0.25]; drawing the object as an open
surface rather than a solid -- nothing is patched. hull() can still use its
points, but it cannot take part in union/difference/intersection
in file BOSL2/vnf.scad, line 1624, from my_model.scad, line 4
```

It's drawn so you can see it, but it isn't a solid, so `difference()` and friends skip it entirely rather than merging it.

Usually one face is missing or a face list has a wrong index. Three things that find it quickly:

- **The `from` clause** is your own line — the call that reached the broken mesh, even when the `polyhedron()` itself lives deep in a library.
- The edge count tells you roughly how much is missing — 4 is one absent quad, 3 one absent triangle.
- **The coordinates name one of the open edges**, which is the only way to find the hole in generated geometry: three bad edges in a few thousand triangles are invisible by eye.
- Right-click the point list in the editor → **View as VNF…** to inspect vertices and faces in 3D, with backfaces in magenta.

**If the two coordinates are almost identical**, as in the example above — 2×10⁻⁵ apart — nothing is missing at all. Two vertices that should be one have drifted apart, so triangles that ought to share an index don't, and their shared edge reads as two boundary edges. Generated meshes do this when the same point is computed independently by each cell that owns it. [`mesh_repair()`](Language-Other-Modules#mesh_repair) with a tolerance a little larger than the gap welds them back together:

```openscad
mesh_repair(0.0001) isosurface(...);
```

Fixing whatever emitted the duplicate vertices is better still — repair costs a full pass over the geometry on every render.

Note that a **closed** mesh always builds, no matter how badly wound or self-intersecting. If your polyhedron renders as a solid but looks inside-out, that's reversed winding, not this problem — OpenSCAD wants faces listed clockwise seen from outside. A solid whose faces are **all** wound backwards is turned right side out and drawn anyway, as OpenSCAD 2026.11 does, with the warning `the solid is inside out -- every face is wound backwards`; reverse the point order of every face to silence it. (BelfrySCAD 1.101 and earlier drew it as given, inside out.)

---

## A message says "(unsaved)" after my file's name

```
ERROR: Assertion 'false' failed in file part.scad (unsaved), line 7
```

That is the tab you are editing, with changes not yet written to disk. Render always uses the **live buffer**, not the file on disk, so what the message describes is what you can see — not what is saved.

Messages name the tab rather than the temporary file the evaluator actually parsed. Paths of real files — an `include`, a library — are shown as-is, since those are what tell you where a warning came from.

---

## A warning points into a library, not my code

It names both. The location after `in file` is where the problem was raised; the `from` clause is the line of **your** script that reached it:

```
WARNING: Ignoring unknown variable 'nope'
in file BOSL2/shapes3d.scad, line 812, from my_model.scad, line 17
```

Start with the `from` line — that's the call you can actually change. The `in file` location matters when the library itself is at fault.

Warnings raised during evaluation also carry a `TRACE:` chain showing every frame in between. The console folds multi-line entries, so that chain collapses behind the headline; click the `▼` to expand it.

A warning with nothing above it — raised directly in your own top-level code — stays a single line with no `from` and no trace.

---

## My variable has the wrong value

Read the assignment rules again — this is the most common OpenSCAD surprise:

```openscad
x = 1;
echo(x);   // 2
x = 2;
```

Within a scope, **the last assignment wins regardless of position**. Assignments are not sequential statements. If you need sequential behavior, use `let()` or module parameters. See [Syntax ▸ Variables](Language-Syntax#variables).

---

## `WARNING: Ignoring unknown function 'is_range'`

`is_range`, `is_nan` and `is_finite` are **not** language builtins despite the naming — they're BOSL2 functions. Add `include <BOSL2/std.scad>`.

The same warning for any other name means the defining file wasn't included, or was `use`d where `include` was needed.

---

## A cylinder came out as a cone

`r2` has its own default of 1 — it does **not** fall back to `r1`. So a lone `r1`, or a lone second positional argument, always tapers:

```openscad
cylinder(10, 5);          // cone 5 → 1
cylinder(h=10, r1=5);     // cone 5 → 1
cylinder(h=10, r=5);      // straight cylinder — use r for both ends
```

Also remember `d` overrides `r` outright, so `cylinder(h=10, r=5, d=8)` is r=4. Both behaviors match OpenSCAD exactly. See [3D Primitives ▸ cylinder](Language-3D-Primitives#cylinder).

---

## A misspelled variable produced plausible geometry

It shouldn't — a numeric function given `undef` returns `undef`, so `cos(widht)` yields `undef` rather than quietly becoming `1`.

So the geometry came from somewhere else. `echo()` the suspect variable directly — `is_undef()` on the *input* always tells the truth.

---

## Renders are slow

1. **Profile it.** Design ▸ Render with Profiling shows per-call-site timing. Start on the **Call Tree** tab — it shows what a particular call cost, where the flat table shows only a total across every caller. Guessing is usually wrong.
2. **`minkowski()`** costs rise steeply with the sweeping shape's facet count. Keep its `$fn` low; use `offset(r=…)` for 2D rounding.
3. **Use `$fa`/`$fs`, not `$fn`.** `$fn` is size-blind, so tiny features get as many facets as huge ones.
4. **Seed `rands()`.** Without a seed nothing depending on it can ever be cached.
5. **Group before subtracting.** One `union()` then one `difference()` usually beats subtracting from each part.

Press **Escape** to cancel a render that's taking too long. It works even when the script is looping silently; only a single CSG operation already running, such as one large `minkowski()`, has to finish first.

---

## A file hangs BelfrySCAD as soon as it opens

Opening a file renders it, so a script that takes forever, or floods the console with warnings, can make itself hard to open and fix. Untick **Render a file when it is opened** in [Preferences ▸ Render](Preferences#render-tab): files then open without rendering, and you preview with **F5** when you're ready.

---

## `ERROR: Recursion detected calling module '…'`

A module called itself, directly or through other modules, more than 16,384 levels deep. It is almost always recursion that never reaches its stopping case: check that every path through the module either stops calling itself or moves its argument toward the case that does.

```openscad
module steps(n) { if (n > 0) { cube(1); translate([1,0,1]) steps(n - 1); } }
steps(10);          // stops: n reaches 0
```

OpenSCAD stops the same kind of script at around 14,000 levels. Recursive functions have a far higher limit.

---

## `text()` renders nothing, or the wrong font

- The font name must match what the platform reports. Try `fontmetrics(font="…").font` to see what actually resolved.
- Right-to-left or complex scripts shaping wrongly: set `direction`, `script` and `language` explicitly (for example `direction="rtl", script="arab"`). They are passed to the text shaper; left unset, it guesses from the text.

---

## `import()` or `surface()` fails

| Message | Fix |
|---|---|
| `.json returns data, not geometry` | Use it as an expression: `data = import("f.json");` |
| An STL warns "not a closed solid" | The file is open (has holes). It's drawn as a surface so you can inspect it, but can't be used in a boolean — repair it upstream |

Paths resolve relative to the `.scad` file, not the working directory.

---

## Go to Definition says to render first

It uses the scope table built during evaluation. Press **F5** or **F6** once; after that it works.

---

## I can't edit a library file

Files under the library directory open read-only — the tab shows `(ro)` — so following a definition into BOSL2 can't become an accidental edit. Untick **Edit ▸ Read Only** if you really do mean to edit it.

---

## The AI pane looks hung

Watch the elapsed-seconds counter on the activity line. A local model can take a minute or more before its first token; that's slow, not stuck.

If it errors instead:

| Symptom | Cause |
|---|---|
| `does not support tools`, or a Jinja template traceback | The model lacks the `tools` capability. Pick another — the pane always sends tools |
| 404 naming the URL | Wrong base URL. For Ollama use `http://localhost:11434/v1` |
| 401 / 403 | API key problem |
| It answers in prose instead of acting | Some small tool-capable models do this. Try a larger one |

---

## The camera keeps jumping back while debugging

It shouldn't — only a script that **assigns** `$vpt`/`$vpr`/`$vpd`/`$vpf` moves the camera. If yours does and you'd rather it didn't, comment out the assignment.

---

## My layout is broken

**View ▸ Reset Panel Layout** puts every pane back where it started, immediately. Or drag docks back where you want them; the layout saves on quit. Panes can also be re-shown from the **View** menu if one has been closed.

---

## BelfrySCAD crashed — is my work lost?

Probably not, if you had rendered since your last edit. Every Preview or Render of a tab with unsaved changes first writes its text to a backup file, `<name>-backup-XXXXXXXX.scad`, and the console logs where (`Saved backup file: …`). There is one per tab, rewritten at each render, and it is deleted when the tab closes normally — so a backup is still there only after a crash or a forced quit, which is when you want one.

They live in a `BelfrySCAD/backups` folder in your per-user data folder: `~/Library/Application Support` on macOS, `~/.local/share` on Linux, `AppData\Local` on Windows.

---

## The window stops responding to input

If the window still responds but has stopped updating on screen (common on macOS after reconnecting a display), try **Window ▸ Redraw Window**, or **Window ▸ Move Tab to New Window**, which also works on a window's last tab.

On macOS and Linux, send the process `SIGUSR1`:

```bash
kill -USR1 <pid>
```

(If the menus still work, **Help ▸ Write Diagnostic Report…** does the same.) BelfrySCAD writes a snapshot of its window state to its terminal output and to `~/.cache/BelfrySCAD/crash.log`: any modal dialog or popup, which widget has the focus, every window and whether it is exposed (actually being drawn), the screens, the last mouse or key event it received, the recent window events, and every thread's Python stack. That is usually what tells a hidden dialog swallowing input apart from a window that has stopped being drawn. Attach it to a bug report.

`crash.log` also records the traceback when BelfrySCAD dies outright, which is worth attaching too.

---

## Something looks like a real bug

Useful things to include in a report:

- The output of `belfryscad --info`
- The smallest `.scad` file that reproduces it
- The console output
- For a crash or a hang, `~/.cache/BelfrySCAD/crash.log`
- For a geometry difference, what real OpenSCAD produces for the same file

[github.com/BelfrySCAD/BelfrySCAD/issues](https://github.com/BelfrySCAD/BelfrySCAD/issues)
