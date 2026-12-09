# Modifier Characters

Four single-character prefixes change how a statement participates in the model. They are debugging tools — remove them before exporting.

```openscad
difference() {
    cube(20, center=true);
    #cylinder(h=30, r=6, center=true);     // show the cutter
}
```

| Prefix | Name | Effect |
|---|---|---|
| `*` | disable | The statement is never evaluated and produces nothing |
| `!` | show only | This subtree becomes the whole model |
| `#` | highlight | Rendered normally, plus a translucent pink overlay |
| `%` | background | Rendered as a translucent ghost, excluded from all operations |

---

## `*` — disable

```openscad
union() {
    cube(10);
    *sphere(8);        // as if commented out
}
```

Equivalent to commenting the statement out, but it stays syntactically part of the file — handy for toggling a branch on and off without disturbing the surrounding structure or breaking a `difference()`'s operand order. A disabled statement is not an operand at all: `intersection() { cube(10); *sphere(8); }` is the cube.

---

## `!` — show only

```openscad
difference() {
    cube(20, center=true);
    !cylinder(h=30, r=6, center=true);     // show just the cylinder
}
```

Makes the marked subtree **the whole model**. Everything else goes: its siblings, and every operation wrapped around it. So the example above gives the bare cylinder, not the cylinder somehow differenced; `translate([50,0,0]) !cube(5);` puts the cube at the origin; and `linear_extrude(10) !circle(10);` gives a 2D circle, because the extrude is an ancestor and ancestors are discarded.

`!` works at any depth, not just at the top level. `#` and `%` inside the marked subtree keep their own effect.

**Only one `!` counts.** With several, the first in the source wins and BelfrySCAD warns `More than one Root Modifier (!)`, as OpenSCAD does.

---

## `#` — highlight

<img src="images/lang/highlight.png" width="240">

*The example below. The cylinder cuts the cube — the hole is there — and is
drawn again in pink over the top, including the part of it that sticks out
into thin air.*

```openscad
difference() {
    cube(20, center=true);
    #translate([0,0,5]) cylinder(h=30, r=6);
}
```

The subtree still takes part in the model exactly as it would without the marker — this is the key difference from `%`. It is simply also drawn again as a pink translucent overlay, so you can see where a subtracting solid actually sits relative to what it cuts.

This is the everyday tool for debugging a `difference()` that isn't removing what you expected.

---

## `%` — background

<img src="images/lang/background.png" width="240">

*The example below. The plate is ghosted and is not part of the model: it does
not union with the part, and it will not appear in an export.*

```openscad
%cube([100, 100, 1], center=true);        // a reference plate
translate([0,0,10]) my_part();
```

The subtree is evaluated and displayed as a translucent ghost, but is **excluded from every operation** — `union`, `difference`, `intersection`, `hull`, `minkowski`, the extrusions and `offset()` all ignore it — and it is not exported. A `%` child is not an operand at all, so in `difference() { %a; b; c; }` the minuend is `b`.

Use it for reference geometry: a build-plate outline, the mating part your bracket has to clear, an envelope you must stay inside. Background geometry is also not selectable by clicking in the viewport, so it never gets in the way of picking the real model.

---

## Interaction with export

`%` and `*` geometry is never exported. `#` geometry **is** exported, exactly as it would be without the `#` — the highlight is only a display effect. So a `#`-marked cutter in a `difference()` is cut away in the file, not added to it. (BelfrySCAD 1.67 and earlier also wrote the pink overlay copy into the file as real geometry: `difference() { cube(2); #translate([1,1,1]) cube(2); }` exported a volume of 15 instead of 7.) `!` restricts the export to the shown subtree, since it restricts the render itself.

If an export comes out missing parts or containing an unexpected extra, search the source for stray modifier characters first.

---

## Colors

The overlay colors (`#` pink, `%` translucent gray) come from the active color theme — see [Preferences](Preferences#color-themes).
