# BelfrySCAD

A hybrid procedural CAD application that combines OpenSCAD-style script-based modeling with live WYSIWYG 3D interaction. Edit code or drag geometry — both stay in sync.

BelfrySCAD reads and writes plain `.scad` files and implements the full OpenSCAD language, so your existing models and libraries (BOSL2, NopSCADlib, dotSCAD, …) work unchanged.

---

## Getting started

| Page | What's in it |
|---|---|
| **[A Tour of BelfrySCAD](Tour)** | What it does, in screenshots |
| **[Installation](Installation)** | Downloads for Windows and Linux, running from source, building installers |
| **[Getting Started](Getting-Started)** | Your first model, in five minutes |
| **[User Interface](User-Interface)** | Window layout, menus, toolbar, docks |
| **[Keyboard Shortcuts](Keyboard-Shortcuts)** | Every shortcut in one table |

## Using the application

| Page | What's in it |
|---|---|
| **[Code Editor](Code-Editor)** | Find/replace, folding, completion, go-to-definition, context menus |
| **[Viewport and Navigation](Viewport-and-Navigation)** | Camera controls, view presets, selection, transform gizmos |
| **[Rendering](Rendering)** | When renders happen, cancelling, profiling, the CSG tree |
| **[Render Performance](Render-Performance)** | Timings against OpenSCAD's CGAL and Manifold backends |
| **[Debugger](Debugger)** | Breakpoints, stepping, call stack, variable inspection |
| **[Customizer](Customizer)** | Parameter forms, constraint syntax, presets |
| **[Animation](Animation)** | `$t` playback, frame export |
| **[Data Viewers](Data-Viewers)** | Inspecting and editing lists, paths, grids, matrices, VNFs |
| **[AI Chat](AI-Chat)** | Providers, tools, permission modes, review-before-apply |
| **[Libraries](Libraries)** | Installing BOSL2 and friends, `include` vs `use` |
| **[Exporting](Exporting)** | 3MF, STL, OBJ, AMF, OFF, PLY, VRML, X3D, POV-Ray, plus SVG/PDF/DXF for 2D and PNG images |
| **[Testing and Coverage](Testing-and-Coverage)** | `.scadtest` suites, the Testing pane, coverage reports |
| **[Documentation Generation](Documentation-Generation)** | Doc comment blocks, the Docs pane, `--docsgen`, `--mdimggen` |
| **[Preferences](Preferences)** | Editor, viewport, color themes, AI settings |
| **[Command Line](Command-Line)** | Headless export, batch rendering, dependency files |
| **[Troubleshooting](Troubleshooting)** | Common problems and what they mean |

## Language reference

The complete OpenSCAD language as BelfrySCAD implements it.

| Page | What's in it |
|---|---|
| **[Language Reference](Language-Reference)** | Index and quick lookup table |
| **[Syntax](Language-Syntax)** | Values, operators, control flow, modules, functions, comprehensions |
| **[3D Primitives](Language-3D-Primitives)** | `cube`, `sphere`, `cylinder`, `polyhedron` |
| **[2D Primitives](Language-2D-Primitives)** | `circle`, `square`, `polygon`, `text` |
| **[Transformations](Language-Transformations)** | `translate`, `rotate`, `scale`, `mirror`, `multmatrix`, `resize`, `color`, `offset` |
| **[Boolean Operations](Language-Boolean-Operations)** | `union`, `difference`, `intersection` |
| **[2D to 3D](Language-2D-to-3D)** | `linear_extrude`, `rotate_extrude`, `roof`, `projection` |
| **[Other Modules](Language-Other-Modules)** | `hull`, `minkowski`, `import`, `surface`, `render`, `children`, `echo`, `assert` |
| **[Functions](Language-Functions)** | Math, string, list, type-check and font functions |
| **[Special Variables](Language-Special-Variables)** | `$fn`/`$fa`/`$fs`, `$t`, `$vp*`, `$children`, `$parent_modules` |
| **[Modifier Characters](Language-Modifier-Characters)** | `*` `!` `#` `%` |
| **[Extensions](Language-Extensions)** | What this evaluator adds to the language, and how to detect it from a script |

---

## How BelfrySCAD differs from OpenSCAD

- **No live preview / no F5 preview mode.** There is one render path, and it is always a full CSG render. See [Rendering](Rendering).
- **Manifold only.** There is no CGAL backend. Manifold is the CSG kernel for everything.
- **A real debugger.** Breakpoints, stepping, a call stack and per-frame variable inspection, with the viewport showing a live partial model at every pause. See [Debugger](Debugger).
- **Editable data viewers.** Right-click a numeric literal in the source and edit it as a path, grid, matrix or VNF in a 3D dialog. See [Data Viewers](Data-Viewers).
- **WYSIWYG gizmos.** Drag or arrow-key geometry in the viewport and the source rewrites itself. Clicking selects the call *you* wrote rather than the library node that built it, drags land on the same round numbers the arrow keys use, and a `translate([base/2, 0, 0])` grows a delta instead of being wrapped — your parametric relationship survives. See [Viewport and Navigation](Viewport-and-Navigation).
- **The editor edits values, not just text.** Right-click any number or expression for [Adjust Value…](Code-Editor#adjust-value) and step it with the arrow keys, in units or degrees; right-click a comment to [rewrap it](Code-Editor#reflowing-a-comment) to a column, keeping its prefix.
- **Language extensions.** `render()` in expression position measures its own geometry; `children(separate=true)` splices forwarded children as real statements. A script can detect them with `supported_feature()` and stay portable. See [Extensions](Language-Extensions).
- **A built-in AI assistant** that can read your libraries and open scripts, look at the rendered viewport, measure the geometry, and propose edits for review. See [AI Chat](AI-Chat).
- **2D export.** A model that is entirely 2D can be written as SVG, PDF or DXF at 1:1 — cut paths, and printed templates with a millimetre ruler on them. See [Exporting](Exporting#2d-export-svg-pdf-and-dxf).
- **A font picker.** Right-click a `font=` argument for a family/style picker with a preview you type into, rather than guessing at a name the system spells differently. See [Fonts](Fonts).
- **`roof()` uses the voronoi method only.** `method="straight"` is accepted but builds the same voronoi roof, without a warning.

## License

MIT.
