# Debugger

A real debugger for OpenSCAD code: breakpoints, stepping, a call stack, per-frame variable inspection — and a live partial model in the viewport that grows as you step.

Start with **⇧F6** or the toolbar's **Debug** button. (There is no Debug item in the menus.) While paused, ⇧F6 acts as Continue.

![The debugger paused at a breakpoint](images/debugger.png)

Paused at line 151, three frames deep. The call stack on the right shows the
route in — `<toplevel>` → `shoulders()` → `slat()` — and clicking any frame
retargets the variable pane below it to *that* frame's locals, here `r` and
`z`. The viewport is not stale: it holds the partial model built so far, and
grows as you step.

---

## Breakpoints

Click the line-number gutter to toggle one. They can be added or removed **while paused**, and take effect immediately — so you can set a breakpoint on the next iteration of a loop you are already inside.

Breakpoints in included files work too. When execution pauses in one, that file opens (or is focused) and the line is highlighted.

For a condition, use [`breakpoint()`](Language-Other-Modules#breakpoint) in the source instead:

```openscad
for (i = [0:100]) {
    breakpoint(i == 57);
    place_part(i);
}
```

It is a no-op outside a debug session, so it's safe to leave in a file.

---

## Controls

Toolbar order: **Continue/Pause · Step Over · Step Into · Step to Child · Step Out · Restart · Stop**

| Key | Button | |
|---|---|---|
| **F12** | Continue / Pause | One button that toggles by state |
| **F10** | Step Over | Run to the next line at this level or shallower |
| **F11** | Step Into | Run to the next line at *any* level, entering calls |
| **⌘F11** | Step to Child | See below |
| **⇧F11** | Step Out | Run until this frame returns |
| ⌃⇧F12 | Restart | Stop and start again, pausing at the first statement |
| ⇧F12 | Stop | End the session |

Continue is **F12**, not the F5 other debuggers use: F5 is Preview, as in OpenSCAD. On Windows and Linux, ⌘F11 is **Ctrl+F11** and ⌃⇧F12 is **Shift+Windows (Super)+F12**. Every one of these keys can be changed in [Preferences ▸ Keyboard](Preferences#keyboard-tab), where they are listed under **Debugger**.

**Pause** interrupts a long-running evaluation wherever it currently is — useful when a model is taking far longer than expected and you want to know where it's stuck.

### Step to Child

This one has no equivalent in an ordinary debugger, and it is the one you'll reach for most with library code.

Paused at a module call like `attachable(...) { ... }`, you have two bad options in a normal debugger: **Step Over** skips the whole thing including your own children, and **Step Into** drops you into the module's *definition*, where you have to step through BOSL2's tag filtering and attachment math line by line before reaching anything you wrote.

**Step to Child** runs the module's internals at full speed and stops the first time control reaches one of **your** `{ }` children — wherever the module's `children()` call ends up invoking them, and in whatever order. If the module never calls `children()` at all, it falls back to stopping when the call returns, so it can't hang.

### Stepping through expressions

Function bodies are expressions, not statements, so the debugger inserts statement-level stop points where they matter: at every user-defined function call site, at the start of every function body, at `let` bindings, ternary conditions, `echo`/`assert` expression forms, and at each binding and iteration of a list comprehension — including all four points of a C-style `for (init; cond; incr)`.

Finer sub-expression stops exist too, but the three step commands skip them, so stepping stays at a useful granularity.

---

## Return values

**Step Over** a line containing user-defined function calls, and each direct call's return value is printed to the console. **Step Out** prints the return value of the function you just left.

These are printed as structured values, so you can right-click them in the console and open a [data viewer](Data-Viewers) — a returned VNF or path can be examined in 3D rather than read as a wall of numbers.

Nested calls inside those functions are not printed; only the direct ones.

---

## The call stack

Shown top-down: `<toplevel>` at the top, the innermost executing frame at the bottom. Three columns — Name, File, Line — showing each frame's declaration site.

**Click a frame** to navigate to where it calls the next one down. The innermost row goes to the current pause point. Clicking a frame in another file opens that file.

The innermost frame is selected when you pause.

---

## Variables

The Variables panel shows the selected frame's scope, with:

- **A filter dropdown** — Local / Global / `$special` / CONST
- **A search box** — case-insensitive substring match on the name, re-applied after every step
- **A Hiddens checkbox** — when unticked, names starting with `_` or `$_` are hidden

Categorization: `$`-prefixed → `$special`; ALL_CAPS → CONST; in the frame's own scope → Local; otherwise Global.

**Editing.** Values can be edited in place, but only in the **Local** filter of the **innermost** frame. Everything else is read-only.

Selecting the `<toplevel>` frame shows the file's global declarations.

### Right-click a variable

- **Print to Console** — with structure preserved
- **View as…** — ListViewer, VNFViewer, GridViewer, PathViewer, and the rest, depending on the value's shape

The same two actions are available by right-clicking the variable **in the editor** while paused, which also shows the name and value as grayed-out header items in the menu.

---

## The live partial model

Every pause — breakpoint, step, manual Pause, or error — regenerates whatever geometry has been resolved so far and shows it in the viewport.

So the model **grows as you step**, instead of the viewport sitting blank until the run finishes. This works even for a script whose entire output is one deeply-nested top-level statement: already-resolved leaves are picked up from every level of the in-progress tree, not just from completed top-level statements.

If a partial regeneration fails, the viewport keeps the last good partial and a small warning appears under the status label:

```
⚠ live view stale: <reason>
```

A failure here is usually a genuine problem with the script — a malformed `polygon()`, say — surfacing earlier than it would have otherwise, rather than an artifact of incompleteness. The warning clears on the next successful pause.

### The camera while stepping

Your manual orbit/pan/zoom is preserved across pauses. The camera only moves if the **script itself** assigns `$vpt` / `$vpr` / `$vpd` / `$vpf` — the fact that those variables are in scope (they always are) doesn't count.

---

## Error breaks

Any runtime error — a failed `assert()`, a type error, anything that would abort a render — **breaks into the debugger** at the failing line, with the full call stack and every frame's variables intact.

This is the reason to debug rather than render when something is wrong: instead of a one-line console message, you get to look at the state that produced it.

The status label shows `Line N: <error>`. Stepping is disabled at an error break; Continue lets the error propagate normally.

---

## Pane states

| State | Status label | Continue/Pause | Step buttons |
|---|---|---|---|
| Running | `Running…` | **Pause** | disabled |
| Paused | `Paused at line N` | **Continue** | enabled |
| Error break | `Line N: <error>` | **Continue** | disabled |
| Idle | `Not debugging` | disabled | disabled |

---

## Performance

Long stretches you aren't stepping through run on a compiled bytecode VM rather than the interpreter, so **Continue**, **Step Over** and **Step Out** are fast even across expensive calls — and a breakpoint inside a stepped-over call is still honored, because eligibility is re-checked per call rather than assumed for the whole step.

**Step Into** and **Step to Child** need the next statement-level checkpoint wherever it is, so they stay fully interpreted. Expect them to be slower through heavy code.

---

## Debugging vs. rendering

The debugger evaluates the **current editor buffer**, same as a render — unsaved edits are included. Breakpoint positions are matched against the buffer, so they stay correct in an unsaved file.
