# Rendering

**There is no live preview.** Nothing recomputes as you type. The viewport keeps showing the last render until you ask for a new one.

This is deliberate. Every render is a full CSG evaluation through Manifold — there is no quick approximate pass — so the geometry you see is the geometry you export.

---

## Preview and Render

As in OpenSCAD, there are two modes, **Preview** (**F5**) and **Render** (**F6**). Both do the full CSG; they differ in `$preview` and in how the [modifier characters](Language-Modifier-Characters) are drawn:

| | Preview (F5) | Render (F6) |
|---|---|---|
| `$preview` | `true` | `false` |
| `#` highlighted | drawn see-through in red | an ordinary solid; a `#` operand's highlighted copy is gone |
| `%` background | drawn as a translucent grey ghost | not drawn |

**Render shows the model as it exports.** Preview is the working view: every
automatic trigger below is a Preview, and only **Design ▸ Render** (F6, or the
toolbar's Render button) makes a Render. The toolbar's two buttons look alike;
Preview's cube is dotted, Render's is solid with one face shaded.

**Export, Quick Export and Send to Slicer** need a Render, so when what is on
screen is a Preview (or nothing has been rendered yet) they make one first and
carry on once it lands. See [Exporting](Exporting).

Scripts can branch on it, as in OpenSCAD — `if ($preview)` for cheap
placeholders while you work, full detail in the file.

---

## When a render happens

| Trigger | |
|---|---|
| **Design ▸ Preview**, or **F5** | The main one |
| **Design ▸ Render**, or **F6** | The only trigger that makes a Render |
| **Design ▸ Reload and Preview**, or **F4** | Reloads the file first if it changed on disk — see [below](#reload-and-preview) |
| **Saving a file** | Only with **Design ▸ Automatic Reload and Preview** on. A plain ⌘S writes the file and renders nothing |
| **Opening a file** | Previews once the tab is created, unless **Preferences ▸ Render ▸ Render a file when it is opened** is off — so a file that hangs the renderer can still be opened and fixed |
| **`belfryscad --preview FILE`** or **`--render FILE`** | Opens the file and previews or renders it, whatever that preference says — see [Command Line](Command-Line#preview-or-render-from-another-program) |
| **A gizmo drag committing** | On mouse-up, after the source is rewritten — unless **Design ▸ Preview After Drag** is off (see [below](#preview-after-drag)) |
| **An arrow-key nudge** | The same rewrite and the same single undo step, with no gizmo armed; also skipped with **Preview After Drag** off |
| **Stepping a value with [Adjust Value…](Code-Editor#adjust-value)** | Debounced — an arrow key repeats faster than any real model renders, so it waits until you stop |
| **Saving an "Edit as…" literal** | The Save button in a [data-viewer editor](Data-Viewers) |
| **Customizer edits settling** | Two seconds after you stop changing fields, with the pane's **Automatic update** box ticked |
| **An animation frame advancing** | Each frame during playback |
| **Accepting an AI proposal** | Same path as any other source edit |
| **The AI's `render` tool** | For a script it hasn't changed itself — see [AI Chat](AI-Chat) |
| **A watched file changing on disk** | Only with **Design ▸ Automatic Reload and Preview** on |
| **Toggling Preferences ▸ Viewport ▸ Cut faces** | The rule is baked into the geometry, so the current design re-renders to show it |

**Design ▸ Render with Profiling** is separate and explicitly opt-in — see below.

**Editing the source is never a trigger**, however the edit is made. That
includes **Reformat Selection** and **Reflow Comment…**, which rewrite the
text but only move whitespace and comment text — see
[Code Editor](Code-Editor#selection).

### Preview After Drag

**Design ▸ Preview After Drag** is on by default, and remembered. Turn it off
for a model slow enough that waiting after every drag gets in the way: a
gizmo drag or an arrow-key nudge then edits the code without previewing, the
moved part stays where you put it on screen, and the status bar reminds you
to press **F5**. You can keep dragging the same part without a preview in
between. **Undo and Redo still preview**, so the view never shows a part where
the code no longer puts it.

## When the viewport empties

The viewport normally keeps the last render, including while your code is
mid-edit and invalid. It clears when that geometry stops belonging to
anything you can see:

- **File ▸ New** — a new, empty document has rendered nothing
- **Closing the tab the render came from** — closing any *other* tab leaves
  it alone

Clearing takes the selection, the id-to-node map and any
[measurements](Viewport-and-Navigation#measuring) with it, since all three
point into geometry that is gone.

---

## What gets rendered

The **current editor buffer**, not the file on disk. Unsaved edits render. Relative `include`/`use` paths resolve as though from the real file's directory, so a work-in-progress file that includes a sibling still works.

Rendering a buffer with unsaved edits also writes it to a backup file,
`<name>-backup-XXXXXXXX.scad`, in a `backups` folder in BelfrySCAD's per-user
data folder, and the console logs where — as OpenSCAD does. There is one per
tab, rewritten at each render and deleted when the tab closes, so one is left
behind only by a crash.

---

## While it runs

Parsing and evaluation run on a background thread, so the UI never freezes.

- An overlay in the viewport shows elapsed seconds with cycling dots.
- The cursor becomes a wait cursor (except during [animation](Animation) playback).
- **Escape cancels**, as does the overlay's close box. The console logs `Render canceled.` It stops the script wherever it is, including one that loops without printing anything. The one thing it cannot interrupt is a single CSG operation already under way, such as one large `minkowski()`; the render stops as soon as that finishes.
- Starting a new render supersedes an in-flight one.
- **Preferences ▸ Render ▸ Stop rendering after N warnings** (default *Never*) stops a render once it has produced that many warnings; a render stopped this way draws nothing.
- The console shows at most 1,000 messages per render, then a count of the rest; an `ERROR` always gets through. A message repeated word for word prints its first 10 copies, then one "(Message repeats N more times)" line.

Every outcome logs its wall-clock time to the console — `(482ms)`, or `(3.117s)` past a second. Successful renders also log the bounding box and camera position.

---

## When the code is invalid

The parser is strict: a file either parses fully or not at all. There is no partial AST.

So when your source is mid-edit and broken:

- the error is underlined in the editor and reported in the console with file, line and column
- **the viewport keeps the last valid geometry** rather than going blank
- nothing crashes, and the camera doesn't move

The same applies to evaluation errors — the last good result stays on screen.

---

## The geometry cache

Every render walks the whole tree and builds a fresh CSG structure — there is no incremental parsing. But each node's *content* is hashed, and a node whose resolved content matches a previous render reuses that earlier result instead of recomputing it.

In practice: editing one branch of a model re-does that branch's Manifold work and reuses everything else. This is also what makes the [debugger's](Debugger) live partial preview affordable — every subtree you have already stepped past is a guaranteed cache hit on the next pause.

**Design ▸ Flush Caches** discards it. You want this when benchmarking, or if you suspect a stale result (which would be a bug worth reporting).

---

## Profiling

**Design ▸ Render with Profiling** runs one render with per-call-site timing instrumentation and opens the report automatically when it finishes. **Design ▸ Show Profile Report…** reopens the last one.

The report has two tabs.

### Call Tree

Shown by default. The hierarchy from `<toplevel>` down, so you can see what called what and what a *particular* call cost — not a total smeared across every caller. `cuboid` called from `bracket` and `cuboid` called from `rail` are separate rows with their own times.

This is usually the tab you want. The flat table answers "what is slow"; only the tree answers "slow *because of what*".

Branches attach when you expand them — a modest BOSL2 model produces around 9,000 nodes, and most are never opened.

**Direct** recursion folds rather than unrolling: a function that calls *itself* 400 levels deep is two rows — the outer call, and the recursive site with a call count of 400 — not a 400-row chain.

Recursion that goes *through* other calls does unroll, one row per level. It has to: a node's total is the sum of what sits beneath it, so collapsing a cycle onto a row further up would move that work out of every row in between and leave them under-reporting against the flat table.

### All Call Sites

Every call site at once, sortable by any column — total time, call count, self time. A module called 4,000 times at 0.4 ms each shows up as the 1.6 second problem it is, rather than hiding behind a single expensive-looking boolean.

The search box filters on Name, Caller and Caller File.

### What counts as one call site

A call site is a *place in the source*, not a declaration — identified by file, line **and column**:

```openscad
m(); m();          // two call sites, not one
f(g(x));           // likewise
```

Two calls on one line stay separate rows. Keyed by line alone they would aggregate into a single row carrying both calls' time.

The **Kind** column separates two things that produce the same caller→callee edge but are not the same event:

| Kind | Meaning |
|---|---|
| `module` / `function` | An ordinary call |
| `child` | Reached through `children()` — the callee was *handed* to its caller, not called by it |

```openscad
module foo(x) { if (x < 10) foo(x + 1); }   // recursion   -> module
foo() foo();                                // child-passing -> child
```

### Reading it

Double-click any row to jump to that call site; right-click also offers the declaration. **Export CSV…**, in the gear menu, writes whichever tab you are looking at — the tree export carries a depth column and the caller chain, so rows stay meaningful once a spreadsheet sorts the nesting away.

Profiling adds overhead, so the absolute numbers are inflated; compare call sites against each other, not against an unprofiled render's total.

Profiling makes a Render. Ordinary Previews and Renders are never instrumented.

To time one block without the full profiler, wrap it in [`profile_time()`](Language-Extensions#profile_time): each time it runs, the console prints a `PROFILE` line with how long it took — for a block of geometry, split into script time and geometry time.

---

## Inspecting the result

**Design ▸ Dump CSG Tree to Console** prints the resolved CSG tree as text — the actual structure of unions, differences and transforms the evaluator built, with each node's parameters. This is the quickest way to find out why a boolean isn't doing what you expected, since it shows what the evaluator *thinks* your `difference()` operands are.

---

## Performance notes

Render time is dominated by Manifold boolean operations, not by evaluating the script — except in models heavy with recursive functions or large list comprehensions, where the reverse can be true. Profiling tells you which.

Things that reliably cost time:

- **`minkowski()`** — cost rises steeply with the facet count of the sweeping shape. Keep its `$fn` low; use `offset(r=…)` for 2D rounding instead where you can.
- **High `$fn` on small features.** `$fn` is size-blind: a 1 mm fillet gets as many facets as a 100 mm barrel. Prefer `$fa`/`$fs`. See [Special Variables](Language-Special-Variables).
- **Deeply nested differences over many parts.** Grouping with an explicit `union()` before subtracting is often much faster than subtracting from each part.
- **`rands()` without a seed** defeats the cache — nothing that depends on it can ever be reused.

---

## Under the hood

```
Source → parser (LALR) → AST → evaluator → Manifold (CSG) → ModernGL → Qt
```

The AST is the single source of truth — not the rendered mesh, not the editor text. Every geometry-producing node carries both its source span and the geometry IDs it produced, which is what makes ⌘-click selection and [gizmo drag-to-edit](Viewport-and-Navigation#transform-gizmos) able to map a triangle back to the line of code that made it.


---

## Automatic Reload and Preview

**Design ▸ Automatic Reload and Preview** watches your open, saved files and
picks up changes made outside BelfrySCAD — editing in another editor, or a
script that regenerates the file. The tab reloads and previews on its own.

It also watches every file those tabs `use` or `include` (and the files *they*
use or include, and any `import()`ed with a literal filename), so editing a
library re-previews the model that relies on it. Only the current tab
previews, and only if it reaches the changed file. A library rewritten
file by file previews once, after the last change.
The setting persists between sessions.

Those files are found from the text **in the editor**, not the saved file, so
an `include` you have typed but not saved is watched from the next render.
They are checked every 200 ms by modification time and size, as OpenSCAD
checks them, so a change is seen however the other program saves it.

**Unsaved edits are never overwritten.** If a tab has changes you haven't
saved and its file changes on disk, the reload is skipped and the console
says so. Save or revert the tab to pick the change up, or press **F4**,
which asks before replacing your edits. Nothing silently
chooses between your version and the file's.

A save made *from* BelfrySCAD does not bounce back as a reload — the file
and the buffer already agree, so there is nothing to do.

Deleting a watched file leaves the tab's contents alone, and the file is
picked up again if it reappears. That last part is why the containing
directory is watched as well as the file: a watched path that stops
existing is dropped by the OS and never re-armed on its own.

---

## Reload and Preview

**Design ▸ Reload and Preview** (**F4**, as in OpenSCAD) is for working with
Automatic Reload off:

- If the file changed on disk since BelfrySCAD last read or saved it, the tab
  reloads first. With unsaved edits it asks before replacing them, and
  canceling previews nothing.
- Then it previews — even when nothing reloaded, since what changed may be a
  file the model uses or includes. Those are always read fresh when they
  change, by any render.

**F5** and **F6** alone use the editor's text and never read the file from
disk, as in OpenSCAD. **File ▸ Reload** (⌘R) reloads without rendering.
