# Language Reference

BelfrySCAD implements the OpenSCAD language. A `.scad` file written for OpenSCAD renders in BelfrySCAD and vice versa, and libraries such as [BOSL2](https://github.com/BelfrySCAD/BOSL2) work unchanged.

This reference documents the language *as BelfrySCAD implements it* — where behavior differs from the OpenSCAD reference implementation, it is called out explicitly.

## Pages

- **[Cheat Sheet](Cheat-Sheet)**: everything on one page, with arguments
- **[Syntax](Language-Syntax)**: values, variables, operators, control flow, modules, functions, list comprehensions, `include`/`use`
- **[3D Primitives](Language-3D-Primitives)**: `cube` `sphere` `cylinder` `polyhedron`
- **[2D Primitives](Language-2D-Primitives)**: `circle` `square` `polygon` `text`
- **[Transformations](Language-Transformations)**: `translate` `rotate` `scale` `mirror` `multmatrix` `resize` `color` `offset`
- **[Boolean Operations](Language-Boolean-Operations)**: `union` `difference` `intersection`
- **[2D to 3D](Language-2D-to-3D)**: `linear_extrude` `rotate_extrude` `roof` `projection`
- **[Other Modules](Language-Other-Modules)**: `hull` `minkowski` `fill` `import` `surface` `render` `children` `echo` `assert` `breakpoint` `intersection_for`, and the extension modules
- **[Functions](Language-Functions)**: math, string, list, type-check, object and font functions
- **[Special Variables](Language-Special-Variables)**: `$fn` `$fe` `$fa` `$fs` `$t` `$vpt` `$vpr` `$vpd` `$vpf` `$children` `$parent_modules` `$preview` `$export_name`† `$_SUPPORTED_FEATURE`† `$_BELFRYSCAD`†
- **[Modifier Characters](Language-Modifier-Characters)**: `*` `!` `#` `%`
- **[Language Extensions](Language-Extensions)**: everything here that OpenSCAD does not have

---

## Quick lookup

### Statements that produce geometry

| | |
|---|---|
| **3D** | `cube` `sphere` `cylinder` `polyhedron` `surface` `import` `levelset`† |
| **2D** | `circle` `square` `polygon` `text` `import` |
| **2D → 3D** | `linear_extrude` `rotate_extrude` `roof` |
| **3D → 2D** | `projection` |
| **Transform** | `translate` `rotate` `scale` `mirror` `multmatrix` `resize` `color` `offset` |
| **Boolean** | `union` `difference` `intersection` |
| **Topology** | `hull` `minkowski` `minkowski_difference`† `fill` `simplify`† `mesh_repair`† `alpha_wrap`† |
| **Control** | `for` `intersection_for` `if` / `else` `let` `children` |
| **Other** | `echo` `assert` `render` `profile_time`† `export_as`† `breakpoint`† |

### Functions

| | |
|---|---|
| **Math** | `abs` `sign` `ceil` `floor` `round` `sqrt` `ln` `log` `exp` `pow` `min` `max` `norm` `cross` `rands` `lookup` `linear_solve`† |
| **Trig** | `sin` `cos` `tan` `asin` `acos` `atan` `atan2` |
| **String/list** | `str` `chr` `ord` `concat` `len` `search` |
| **Type checks** | `is_undef` `is_bool` `is_num` `is_string` `is_list` `is_function` `is_object` `is_module`† |
| **Objects** | `object` `has_key` `self`† |
| **Fonts** | `textmetrics` `fontmetrics` |
| **DXF** | `dxf_dim` `dxf_cross` |
| **References** | `function_ref`† `module_ref`† `render_module`† |
| **Other** | `version` `version_num` `parent_module` `fragments` `supported_feature`† |
| **Constant** | `PI` |

† Not in OpenSCAD — see [Language Extensions](Language-Extensions).

### Not built in

These look like builtins but are **not** — they are ordinary functions defined by BOSL2's `utility.scad`, matching real OpenSCAD:

`is_range` `is_nan` `is_finite`

Calling them without BOSL2 included warns `Ignoring unknown function '...'` and yields `undef`.

---

## Extensions beyond OpenSCAD

Measuring your own geometry, functions and modules as values, erosion, 3D offsets, mesh decimation and repair, shrink-wrapping, implicit surfaces, timing, named export parts, and more. Each has an example and the reason it exists, and a script can **detect** which of them are available:

**→ [Language Extensions](Language-Extensions)**

Everything else on these pages behaves as OpenSCAD does. Where it doesn't, it
is a gap rather than an addition:

---

## Differences from OpenSCAD

| Area | BelfrySCAD |
|---|---|
| CSG backend | Manifold only; no CGAL. `--backend` on the CLI must be `Manifold`. |
| Preview | Preview (F5) and Render (F6) both do the full CSG; there is no OpenCSG-style quick preview. They differ only in `$preview` and in how `#` and `%` are drawn (see [Rendering](Rendering#preview-and-render)). |
| `render`, `profile_time` | **Reserved words**, so neither can be a variable, module, function, argument or member name. Needed to make their [expression forms](Language-Extensions) unambiguous. |
| `polyhedron()` | Coincident vertices are welded and degenerate triangles dropped before building the solid, when the mesh needs it, so library-generated VNFs with seam/pole duplicates don't fail as non-manifold. An **open** mesh is kept as a display-only surface with a warning rather than producing nothing. Bad input otherwise follows OpenSCAD's rules and warnings: a bad point is `[0,0,0]`, a bad or out-of-range index is skipped. |
| `$children` | Counts child *statements*, identically to OpenSCAD, **except** for a block using [`children(separate=true)`](Language-Extensions#childrenseparatetrue), which splices its forward in as one statement per child, so they are counted. OpenSCAD does not reject that argument: it warns `variable "separate" not specified as parameter`, ignores it, and produces different geometry. |
| Backwards ranges | Warned about only when the step was **not** written. `[3:1]` warns; `[3:1:1]` and `[0:-1:3]` stay quiet, where OpenSCAD warns for those too: an explicit step is taken as deliberate. See [Syntax](Language-Syntax#backwards-ranges). |
| `assert()` | A passing assertion does not evaluate its message. See [Syntax](Language-Syntax#assertions-and-echo). |
| `version()` | `[2026, 1, 1]`, the OpenSCAD release BelfrySCAD tracks. OpenSCAD 2026.11-RC1 returns `[2026, 11]`. |
| Used files | A `use`d file's top-level assignments are evaluated once per run, not again on every call into the file. |
