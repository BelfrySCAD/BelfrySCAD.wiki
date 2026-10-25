# A Tour of BelfrySCAD

**Your `.scad` files, in an application that actually helps you write them.**

BelfrySCAD reads and writes plain OpenSCAD files and implements the full OpenSCAD language, so your existing models and libraries work unchanged. What it adds is everything around the language: a real debugger, a profiler, editable data viewers, a library installer, and an AI that can see your model.

![BelfrySCAD](images/hero.png)

---

## It renders faster

The same five models, rendered from the command line on one machine. BelfrySCAD and OpenSCAD's modern Manifold backend both use the same geometry kernel, so this is the cost of everything around it — parsing, evaluating the language, and feeding the kernel:

| Model | OpenSCAD (CGAL) | OpenSCAD (Manifold) | BelfrySCAD |
|---|---:|---:|---:|
| MouseTrap | 39.7 s | 0.65 s | **0.49 s** |
| Anklet | 3.97 s | 1.71 s | **1.04 s** |
| Dalek | 333 s | 1.15 s | **0.51 s** |
| ntest4 (NURBS) | 1,575 s | 52.0 s | **25.6 s** |

Between 1.1x and 2.3x faster than OpenSCAD's Manifold backend across the set, and in a different category entirely from the CGAL backend that the released OpenSCAD still ships with — a Dalek that takes five and a half minutes there renders here in half a second.

Those figures come with their full method, including the cases where the comparison is *not* clean: **[Render Performance](Render-Performance)**.

---

## The language runs fast, not just the booleans

Most of what a real model costs is not boolean operations — it is *running the language*: evaluating library functions, building point lists, sweeping paths. That cost is easy to miss. On the NURBS model above, OpenSCAD's own render timer reports 2.5 s while the process takes 29.1 s; the missing 26.6 s is BOSL2 evaluation its timer never looks at.

So the evaluator matters as much as the kernel, and BelfrySCAD's is written in C++. Five scripts that each do a great deal of evaluation and then emit a single `cube(1)` — identical, negligible geometry, so what is being timed is the language:

| | OpenSCAD | BelfrySCAD | |
|---|---:|---:|---|
| Load BOSL2 — `include <BOSL2/std.scad>` | 0.13 s | **0.11 s** | 1.1x |
| 1.6M recursive function calls — `fib(29)` | 0.69 s | **0.66 s** | 1.0x |
| 810k trig calls and vector dot products | 1.53 s | **1.16 s** | 1.3x |
| 1,201 Bezier curves through BOSL2's `path_length()` | 0.74 s | **0.44 s** | 1.7x |
| 1.5M vectors built, then indexed and combined | 0.78 s | **0.21 s** | 3.8x |

Where it counts for real models — building lists, calling library functions, grinding through vector maths — the evaluator is between 1.3x and 3.8x quicker. On raw recursive function calls the two are level, and BOSL2 loads a shade faster; neither is a difference you would notice.

Both tools' echoed answers are compared on every run, because a timing difference only means anything if both computed the same result. Same machine and method as the render figures above, with each tool's startup subtracted.

---

## You can watch a model build

Set a breakpoint and run. BelfrySCAD stops mid-evaluation and shows you the call stack, every frame's variables, and the geometry **as far as it has been built** — here, paused four frames deep inside `slat()`, with the skirt, belt and shoulder drum already in the viewport and the head not yet placed.

![The debugger](images/debugger.png)

Step by statement or by expression, walk up and down the stack, and inspect any frame's locals. When a model produces the wrong shape, this is how you find out where.

→ **[Debugger](Debugger)**

---

## You can find the slow part

Render with profiling and get a per-call-site report: total time, self time, and call counts, as a call tree or a flat list, sortable and exportable.

![The profiling report](images/profile-report.png)

No guessing about which module costs you the wait.

→ **[Rendering](Rendering)**

---

## Your data is not a wall of numbers

Right-click a list, path, matrix, grid, VNF or region in the editor and open it in a viewer built for that shape. Most of them are **editors**, not just viewers — drag a point, change a coordinate, hit Save, and the literal is rewritten in your source.

A 2D path, with every point draggable and a mode menu for Bezier and NURBS paths:

![The path editor](images/path-editor.png)

The same viewer in Bezier mode, reading a point list as cubic control points — anchors on the curve, handles reaching off it:

![A path read as a Bezier](images/path-bezier.png)

A control net, with its points editable in place:

![The grid editor](images/grid-editor.png)

A VNF, rendered as a solid alongside its vertex and face tables:

![The VNF viewer](images/vnf-viewer.png)

→ **[Data Viewers](Data-Viewers)**

---

## Parameters without editing code

Annotate variables the way you already do for the OpenSCAD Customizer and get a live form — sliders, dropdowns, checkboxes, grouped into tabs. Stop typing for two seconds and it previews again. Save named presets, and load them from the command line with `-p` / `-P`.

![The Customizer](images/customizer.png)

→ **[Customizer](Customizer)**

---

## Libraries in two clicks

A catalog of 27 OpenSCAD libraries — BOSL2, NopSCADlib, dotSCAD, BOLTS and the rest — with descriptions, thumbnails, licenses and one-click install and upgrade.

![The Library Manager](images/library-manager.png)

Design ▸ Use Library then lists every file each installed library offers — including libraries you put in the library folder yourself — with a description of what it is for, and inserts the `include` or `use` statement for you.

→ **[Libraries](Libraries)**

---

## An assistant that can see your model

The AI Chat pane is provider-agnostic — Claude, ChatGPT, Gemini, Kimi, GitHub Copilot, any OpenAI-protocol endpoint, or a model running locally under Ollama — and it has tools: it can read your source, render, inspect the resulting geometry, set breakpoints and step through a debug session.

![AI Chat](images/ai-chat.png)

Every edit it proposes arrives as a diff you review before anything touches your file, and a permission mode controls how much it may do on its own.

Oh, by the way — that Dalek above? It was created by Claude.

→ **[AI Chat](AI-Chat)**

---

## It is still OpenSCAD

- **The full language** — variables, functions, modules, loops, comprehensions, `include`/`use`, every built-in primitive and transform, `$`-variables, modifier characters
- **Plain `.scad` files** — no project format, no lock-in, no conversion step
- **Your libraries** — BOSL2, NopSCADlib, dotSCAD and friends run unmodified
- **A compatible command line** — `-o`, `-D`, `-p`/`-P`, `-d`/`-m`, `--animate`, `--summary`, PNG export, STL/OBJ/3MF

The keys are OpenSCAD's: **F5** previews and **F6** renders, and ⇧F6 debugs. Both modes are a full evaluation through Manifold — Preview sets `$preview` to true and shows `#` and `%` objects, Render shows exactly what an export writes, and Export makes a Render first when the screen shows a Preview. Nothing recomputes as you type.

→ **[Language Reference](Language-Reference)** · **[Command Line](Command-Line)**

---

## Try it

**[Installation](Installation)** has the steps. **[Getting Started](Getting-Started)** builds your first model in five minutes, and **File ▸ Examples** ships 25 worked scripts covering everything from `linear_extrude` to `surface()`.

BelfrySCAD is in active development: the pipeline, renderer, editor, debugger and the features shown above are implemented and in daily use, and work continues on the WYSIWYG drag-to-edit side. Bug reports and feedback are welcome.
