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
| **Other** | `version` `version_num` `parent_module` `supported_feature`† |
| **Constant** | `PI` |

† Not in OpenSCAD — see [Language Extensions](Language-Extensions).

### Not built in

These look like builtins but are **not** — they are ordinary functions defined by BOSL2's `utility.scad`, matching real OpenSCAD:

`is_range` `is_nan` `is_finite`

Calling them without BOSL2 included warns `Ignoring unknown function '...'` and yields `undef`.

---

## Extensions beyond OpenSCAD

Eleven things this language can do that OpenSCAD's cannot — measuring your own
geometry, erosion, mesh decimation, and more. Each with an example and why it
exists, plus how a script can **detect** which of them are available:

**→ [Language Extensions](Language-Extensions)**

Everything else on these pages behaves as OpenSCAD does. Where it doesn't, it
is a gap rather than an addition:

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
| `render` | A **reserved word**, so it cannot be a variable, module, function, argument or member name. Needed to make the expression form above unambiguous. |
| `polyhedron()` | Coincident vertices are welded and degenerate triangles dropped before building the solid, so library-generated VNFs with seam/pole duplicates don't fail as non-manifold. An **open** mesh renders as a surface with a warning rather than producing nothing. |
| `$children` | Counts child *statements*, identically to OpenSCAD — **except** for a block using [`children(separate=true)`](Language-Extensions#childrenseparatetrue), which splices its forward in as one statement per child, so they are counted. OpenSCAD does not reject that argument, it silently ignores it, so such a script runs there and quietly produces different geometry. |
| Backwards ranges | Warned about only when the step was **not** written. `[3:1]` warns; `[3:1:1]` and `[0:-1:3]` stay quiet, where OpenSCAD warns for those too — an explicit step is taken as deliberate. See [Syntax](Language-Syntax#backwards-ranges). |
