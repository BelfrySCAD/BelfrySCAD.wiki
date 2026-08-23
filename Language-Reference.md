# Language Reference

BelfrySCAD implements the OpenSCAD language. A `.scad` file written for OpenSCAD renders in BelfrySCAD and vice versa, and libraries such as [BOSL2](https://github.com/BelfrySCAD/BOSL2) work unchanged.

This reference documents the language *as BelfrySCAD implements it* — where behaviour differs from the OpenSCAD reference implementation, it is called out explicitly.

## Pages

- **[Syntax](Language-Syntax)** — values, variables, operators, control flow, modules, functions, list comprehensions, `include`/`use`
- **[3D Primitives](Language-3D-Primitives)** — `cube` `sphere` `cylinder` `polyhedron`
- **[2D Primitives](Language-2D-Primitives)** — `circle` `square` `polygon` `text`
- **[Transformations](Language-Transformations)** — `translate` `rotate` `scale` `mirror` `multmatrix` `resize` `color` `offset`
- **[Boolean Operations](Language-Boolean-Operations)** — `union` `difference` `intersection`
- **[2D to 3D](Language-2D-to-3D)** — `linear_extrude` `rotate_extrude` `roof` `projection`
- **[Other Modules](Language-Other-Modules)** — `hull` `minkowski` `import` `surface` `render` `children` `echo` `assert` `breakpoint` `intersection_for`
- **[Functions](Language-Functions)** — math, string, list, type-check, object and font functions
- **[Special Variables](Language-Special-Variables)** — `$fn` `$fa` `$fs` `$t` `$vpt` `$vpr` `$vpd` `$vpf` `$children` `$parent_modules` `$preview` `$export_name`†
- **[Modifier Characters](Language-Modifier-Characters)** — `*` `!` `#` `%`

---

## Quick lookup

### Statements that produce geometry

| | |
|---|---|
| **3D** | `cube` `sphere` `cylinder` `polyhedron` `surface` `import` |
| **2D** | `circle` `square` `polygon` `text` `import` |
| **2D → 3D** | `linear_extrude` `rotate_extrude` `roof` |
| **3D → 2D** | `projection` |
| **Transform** | `translate` `rotate` `scale` `mirror` `multmatrix` `resize` `color` `offset` |
| **Boolean** | `union` `difference` `intersection` |
| **Topology** | `hull` `minkowski` `minkowski_difference`† `fill` `simplify`† |
| **Control** | `for` `intersection_for` `if` / `else` `let` `children` |
| **Other** | `echo` `assert` `render`† `breakpoint` |

### Functions

| | |
|---|---|
| **Math** | `abs` `sign` `ceil` `floor` `round` `sqrt` `ln` `log` `exp` `pow` `min` `max` `norm` `cross` `rands` `lookup` |
| **Trig** | `sin` `cos` `tan` `asin` `acos` `atan` `atan2` |
| **String/list** | `str` `chr` `ord` `concat` `len` `search` |
| **Type checks** | `is_undef` `is_bool` `is_num` `is_string` `is_list` `is_function` `is_object` |
| **Objects** | `object` `has_key` |
| **Fonts** | `textmetrics` `fontmetrics` |
| **DXF** | `dxf_dim` `dxf_cross` |
| **Other** | `version` `version_num` `parent_module` |
| **Constant** | `PI` |

† Not in OpenSCAD — see [Extensions](#extensions-beyond-openscad) below.

### Not built in

These look like builtins but are **not** — they are ordinary functions defined by BOSL2's `utility.scad`, matching real OpenSCAD:

`is_range` `is_nan` `is_finite`

Calling them without BOSL2 included warns `Ignoring unknown function '...'` and yields `undef`.

---

## Extensions beyond OpenSCAD

These exist here with no OpenSCAD equivalent:

| | |
|---|---|
| [`render()` as an **expression**](Language-Other-Modules#as-an-expression--measuring-your-own-geometry) | **Measuring your own geometry.** `obj = render() { … };` builds its children, measures them and returns an object of `volume`/`area`/`genus`/`boundingbox` plus the mesh — then discards the geometry. Those numbers only exist *after* the CSG runs, so the language otherwise has no way to reach them. Note this makes `render` a reserved word. |
| [`minkowski_difference()`](Language-Other-Modules#minkowski_difference) | **Erosion** — shrink a solid by a tool shape. `minkowski()` only ever sums, and OpenSCAD has no module to pair with it, so this cannot be expressed in the language at all. 3D only; for 2D, `offset(r=-N)` already erodes. |
| [`simplify()`](Language-Other-Modules#simplify) | **Mesh decimation** — cut an object's triangle count within a tolerance. Nothing in the language can reduce a triangle count, so imported or library-generated density can only be lived with otherwise. Works in 2D and 3D. |
| [`children(separate=true)`](Language-Syntax#separatetrue--children-as-separate-operands) | **Children as separate operands.** `difference() children(separate=true)` subtracts children 1..n from child 0; plain `children()` hands them over as one grouped operand, so the difference has nothing to subtract from. `intersection()` has no workaround at all without it. OpenSCAD can only do this via the global `--enable=lazy-union`, which also reinterprets `for`/`if`/`let` and the top-level union; this is per-call-site. |
| [`sphere(style=)`](Language-3D-Primitives#style) | Chooses the sphere's **tessellation** — `"orig"` (the default, and what OpenSCAD builds), `"aligned"`, `"stagger"`, `"octa"` or `"icosa"`, matching BOSL2's `spheroid()`. Only `"orig"` renders the same elsewhere. |

Note that a *positive* 3D offset needs no extension — `minkowski() { X; sphere(r); }` already is one, which is why `offset()` remains 2D-only exactly as in OpenSCAD.

Everything else on these pages behaves as OpenSCAD does. Where it doesn't, it is a gap rather than an addition:

---

## Differences from OpenSCAD

| Area | BelfrySCAD |
|---|---|
| CSG backend | Manifold only; no CGAL. `--backend` on the CLI must be `Manifold`. |
| Preview mode | None. Every render is a full CSG render (see [Rendering](Rendering)). |
| `roof(method=)` | Only `"voronoi"` is implemented. `"straight"` warns and falls back to voronoi. |
| `text()` | `direction`, `language` and `script` arguments are not implemented. |
| `import()` DXF | Requires the optional `ezdxf` package (`pip install ezdxf`). |
| `surface()` PNG | Requires Pillow. `.dat` heightmaps need nothing extra. |
| `import()` in expressions | `.json` files load as objects/lists — see [Other Modules](Language-Other-Modules#import). |
| `render` | A **reserved word**, so it cannot be a variable, module, function, argument or member name. Needed to make the expression form above unambiguous. |
| `$export_name` | Seeds the Export dialog's default filename from the source file, and the script can change it — see [Special Variables](Language-Special-Variables#export-name-export_name). |
| `polyhedron()` | Also accepts a VNF `[vertices, faces]` or an object — see [3D Primitives](Language-3D-Primitives#polyhedron). |
| `polyhedron()` | Coincident vertices are welded and degenerate triangles dropped before building the solid, so library-generated VNFs with seam/pole duplicates don't fail as non-manifold. An **open** mesh renders as a surface with a warning rather than producing nothing. |
| Backwards ranges | Warned about only when the step was **not** written. `[3:1]` warns; `[3:1:1]` and `[0:-1:3]` stay quiet, where OpenSCAD warns for those too — an explicit step is taken as deliberate. See [Syntax](Language-Syntax#backwards-ranges). |
