# 2D to 3D

Turning 2D shapes into solids, and solids back into 2D shapes.

---

## `linear_extrude`

<img src="images/lang/linear-extrude.png" width="220"> <img src="images/lang/linear-extrude-twist.png" width="220">

*A plain extrude, and the same square with `twist=90`.*

```openscad
linear_extrude(height = 1, center = false, twist = 0, slices = 0, scale = 1)
```

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `height` | 1st | `1` | Extrusion height along Z |
| `center` | named only | `false` | `true` centres on Z |
| `twist` | named only | `0` | Total rotation in degrees from bottom to top |
| `slices` | named only | auto | Number of intermediate layers; raise for smoother twists |
| `scale` | named only | `1` | Top-face scale — a number or `[x, y]` |

```openscad
linear_extrude(10) square(20, center=true);
linear_extrude(height=10, center=true) circle(5);
linear_extrude(height=30, twist=180, slices=60) square([10,2], center=true);
linear_extrude(height=20, scale=0)   square(10, center=true);   // pyramid
linear_extrude(height=20, scale=[2,0.5]) circle(5);
```

A negative `twist` rotates the other way. `scale=0` collapses the top face to a point.

> **Only `height` is positional.** Everything else must be named. (OpenSCAD's positional order for this module is a legacy DXF-import signature that means something entirely different; naming your arguments is correct in both programs.)

---

## `rotate_extrude`

<img src="images/lang/rotate-extrude.png" width="240">

```openscad
rotate_extrude(angle = 360)
```

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `angle` | 1st | `360` | Sweep angle in degrees about the Z axis |

The 2D child is swept around the Z axis. **The child must lie entirely at `x ≥ 0`** — geometry crossing the Y axis cannot be revolved.

```openscad
// A torus
rotate_extrude($fn=64) translate([20, 0]) circle(5, $fn=32);

// A half-revolved profile
rotate_extrude(angle=180) polygon([[5,0],[10,0],[10,20],[5,15]]);
```

`$fn` / `$fa` / `$fs` control the number of steps around the sweep.

> Passing `angle` positionally (`rotate_extrude(180)`) works in BelfrySCAD but not in OpenSCAD, where the first positional argument is a legacy DXF filename. Write `angle=180` for portability.

---

## `roof`

> Feature name **`roof-op`** — `supported_feature("roof-op")` is `1` here. Only `method="voronoi"` is implemented; `"straight"` warns and falls back to it, so a script depending on straight-skeleton roofs cannot rely on this yet.

```openscad
roof(method = "voronoi")
```

Raises a 2D shape into a roof-like solid: every point of the outline rises at 45°, meeting in ridges along the shape's medial axis. Useful for chamfers, pyramidal caps, and self-supporting overhang treatments.

| `roof() square([30,18], center=true);` | a cross-shaped outline |
|:---:|:---:|
| <img src="images/lang/roof.png" width="250"> | <img src="images/lang/roof-complex.png" width="250"> |

A rectangle gives the familiar hipped roof — a ridge down the middle, the ends sloping in. Anywhere the outline is more involved, the ridges follow the medial axis and valleys appear where two slopes meet, which is what the cross on the right shows.

Text is where that gets interesting, since a letter is all branching strokes and holes:

```openscad
roof() offset(r=2)
    text("R", size=60, font="Helvetica:style=Bold",
         halign="center", valign="center");
```

<img src="images/lang/roof-letter.png" width="300">

Every stroke gets its own ridge down the middle; the ridges **branch** where
strokes meet, at the shoulder and where the leg leaves the bowl. The counter —
the hole in the bowl — is an outline too, so it slopes *inward* from its own
edge and the roof falls away on both sides of it.

It also shows the height rule below at work. That letter is about 54 × 64, but
its roof peaks at only **9.6**, because the peak is set by the thickest *stroke*
and not by the letter's size. Scaling the text up doesn't change that ratio;
thickening it with `offset()` does, which is why the example fattens the glyph
before roofing it — an unmodified light-weight font roofs almost flat.

Height is not a parameter and cannot be one: every face rises at exactly 45°, so a roof is exactly as tall as the **radius** of the largest circle that fits inside the outline. Measured:

| outline | inradius | peak |
|---|---|---|
| `square([30,18])` | 9 | 9 |
| `square([40,10])` | 5 | 5 |
| `circle(d=20)` | 10 | 9.99 — the tessellated polygon's inradius, just under the true one |

A circle therefore roofs into a cone, and a long thin rectangle into a low ridge however long it is.

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `method` | named only | `"voronoi"` | Roof construction method |

```openscad
roof() square(20, center=true);          // a pyramid
roof() offset(r=3) square([40,20], center=true);

// Chamfer the top of an extrusion
union() {
    linear_extrude(10) square(20, center=true);
    translate([0,0,10]) roof() square(20, center=true);
}
```

Holes in the input shape are handled correctly and produce interior valleys.

> **`method="straight"` is not implemented.** It is accepted, but warns (`Unknown roof method ... Using 'voronoi'`) and falls back to the voronoi construction. The two differ only on shapes with reflex corners.

`$fa` / `$fs` control how finely curved sections of the roof are discretised.

---

## `projection`

The one that goes the other way: it takes a **3D solid and returns a 2D shape** — the shadow it would cast on the XY plane, seen from directly above.

| `projection()` | `projection(cut=true)` |
|:---:|:---:|
| <img src="images/lang/projection.png" width="250"> | <img src="images/lang/projection-cut.png" width="250"> |
| the whole silhouette from above | only what crosses `z = 0` |

*The solid is drawn lifted clear so its 2D result is visible underneath; the projection itself is of the unlifted shape.*

```openscad
projection(cut = false)
```

Every other module on this page turns a 2D shape into a solid. This is the inverse, and the result is 2D — you can `offset()` it, `linear_extrude()` it, or export it as SVG/DXF, but you cannot treat it as a solid without extruding it first.

| Argument | Positional | Default | Meaning |
|---|---|---|---|
| `cut` | named only | `false` | `true` takes the cross-section at `z = 0`; `false` takes the shadow |

```openscad
// Silhouette from above
projection() rotate([45,0,0]) cube(10, center=true);

// Cross-section through the middle
projection(cut=true) translate([0,0,-5]) sphere(10);

// Turn a slice back into a plate
linear_extrude(2) projection(cut=true) my_model();
```

**`cut=false`** — the default — is the shadow: the outline of the solid seen looking straight down Z, flattened with no perspective, as if lit by parallel light from directly above. Height is irrelevant: a tall thin spike and a flat plate of the same footprint project identically. Overhangs are included, so the shadow can be far wider than the shape stands on — an upward-flaring cone `cylinder(h=10, d1=6, d2=20)` casts a shadow of area **312**, while its slice at the base is **28**.

**`cut=true`** is not a shadow at all but a **slice**: only material actually intersecting the `z = 0` plane is kept. That is what you want for cross-sections and 2D drawings. Move the model through Z to take the slice somewhere else — `projection(cut=true) translate([0,0,-5]) part()` cuts the part at `z = 5`.

The two coincide only for a prism standing on the plane.

---

## See also

- [2D Primitives](Language-2D-Primitives) — what you extrude
- [`offset()`](Language-Transformations#offset) — shrink or grow the profile before extruding
- [Special Variables](Language-Special-Variables) — `$fn` / `$fa` / `$fs` govern every curve here
