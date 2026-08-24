# Transformations

Every transformation applies to all of its children, which are implicitly unioned. They work on both 2D shapes and 3D solids unless noted.

```openscad
translate([10,0,0]) cube(5);            // one child, no braces needed

translate([10,0,0]) {                   // several children
    cube(5);
    sphere(3);
}
```

---

## `translate`

```openscad
translate(v)
```

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `v` | 1st | `[0,0,0]` | Offset vector `[x, y, z]` (or `[x, y]` for 2D) |

```openscad
translate([10, 0, 5]) cube(5);
translate([10, 20])   square(5);
```

---

## `rotate`

```openscad
rotate(a)              // Euler angles, or a single angle about Z
rotate(a, v)           // angle a about arbitrary axis v
```

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `a` | 1st | `0` | A number (degrees about Z) or `[x, y, z]` Euler angles |
| `v` | 2nd | — | Rotation axis; when given, `a` must be a number |

Angles are in **degrees**. Euler rotations are applied X, then Y, then Z.

```openscad
rotate(45)              cube(5);     // 45° about Z
rotate([0, 0, 45])      cube(5);     // same
rotate([90, 0, 0])      cube(5);     // tip onto its side
rotate(45, [1, 1, 0])   cube(5);     // 45° about the diagonal axis
```

---

## `scale`

```openscad
scale(v)
```

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `v` | 1st | `1` | A number (uniform) or `[x, y, z]` factors |

```openscad
scale(2)            cube(5);
scale([1, 2, 0.5])  cube(5);
```

A negative factor mirrors along that axis.

---

## `mirror`

```openscad
mirror(v)
```

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `v` | 1st | — | Normal of the mirror plane, which passes through the origin |

```openscad
mirror([1, 0, 0]) translate([10,0,0]) cube(5);   // reflected across the YZ plane
```

`mirror()` does not keep the original — combine with `union` if you want both:

```openscad
module both() { children(); mirror([1,0,0]) children(); }
both() translate([10,0,0]) cube(5);
```

---

## `multmatrix`

```openscad
multmatrix(m)
```

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `m` | 1st | identity | A 4×4 (or 4×3 / 3×3) affine transformation matrix |

```openscad
// shear along X proportional to Z
multmatrix([[1, 0, 0.5, 0],
            [0, 1, 0,   0],
            [0, 0, 1,   0],
            [0, 0, 0,   1]])
    cube(10);
```

Rows beyond the third are ignored; a missing fourth row is assumed to be `[0,0,0,1]`.

Right-click a matrix literal in the editor and choose **Edit as Matrix…** or **Edit as Affine…** to edit it in a table with a live 3D preview — see [Data Viewers](Data-Viewers).

---

## `resize`

```openscad
resize(newsize, auto = false)
```

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `newsize` | 1st | — | Target bounding-box size `[x, y, z]` |
| `auto` | 2nd | `false` | Proportionally scale the axes left at `0` |

Scales the children so their bounding box matches `newsize`. A component of `0` leaves that axis unscaled, unless `auto` says otherwise.

```openscad
resize([30, 0, 0]) sphere(5);      // stretched along X only
resize([30, 10, 5]) cube(1);
```

### `auto`

`auto` scales the axes you left at `0` instead of leaving them alone. `true` applies to all three axes; a list applies element-wise.

```openscad
resize([20, 0, 0], auto = true) cube(5);              // 20 × 20 × 20 — all scaled by 4
resize([20, 0, 0], [false, true, false]) cube(5);     // 20 × 20 ×  5 — only Y follows
```

The factor comes from whichever axis asked for the **largest** new size — not the first one you specified:

```openscad
resize([20, 30, 0], true) cube([5, 10, 20]);
// X: 20/5 = 4    Y: 30/10 = 3    Z: auto → 3 (Y's factor, since 30 > 20)
// → 20 × 30 × 60
```

With no axis specified at all, `auto` has nothing to derive a factor from and the call is a no-op.

---

## `color`

```openscad
color(c = [1,1,1,1], alpha = 1)
```

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `c` | 1st | white | A colour name, a `#`-hex string, `[r,g,b]` or `[r,g,b,a]` |
| `alpha` | 2nd | `1` | Opacity, 0–1. Ignored when `c` is a 4-element list |

Components are 0–1, not 0–255.

```openscad
color("red")            cube(5);
color("SteelBlue")      cube(5);
color("#3366ff")        cube(5);
color("#36f")           cube(5);     // 3-digit shorthand
color([1, 0, 0])        cube(5);
color([1, 0, 0, 0.25])  cube(5);     // translucent
color("green", 0.5)     cube(5);
```

All standard CSS colour names are recognised. Colour is inherited by every descendant, and an inner `color()` overrides an outer one. Exported 3MF files carry per-object colour; STL and OBJ do not.

---

## `offset`

<img src="images/lang/offset.png" width="220">

```openscad
offset(r = ...)         // rounded offset
offset(delta = ..., chamfer = false)    // straight offset
```

**2D only.**

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `r` | 1st | `1` | Radial offset — outside corners are rounded |
| `delta` | named only | — | Straight offset — outside corners stay sharp |
| `chamfer` | named only | `false` | With `delta`, cut the corners off instead of extending them |

Positive values grow the shape, negative values shrink it.

```openscad
offset(2)       square(10);      // same as offset(r = 2)
offset(r = 2)   square(10);      // rounded corners
offset(delta = 2)  square(10);   // sharp, mitred corners
offset(delta = 2, chamfer = true) square(10);
offset(r = -1)  square(10);      // inset

// A 1 mm wall
difference() { offset(r=1) circle(10); circle(10); }
```

`r` wins if both are given. A bare `offset()` means `offset(r = 1)`, not a pass-through.

---

## See also

- [Boolean Operations](Language-Boolean-Operations)
- [Modifier Characters](Language-Modifier-Characters) — `#` `%` `!` `*`
- [Viewport and Navigation](Viewport-and-Navigation#transform-gizmos) — drag geometry and let BelfrySCAD rewrite these calls for you
