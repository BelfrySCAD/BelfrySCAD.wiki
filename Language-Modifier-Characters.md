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
| `*` | disable | The statement produces no geometry at all |
| `!` | show only | Only this subtree is shown; every sibling is suppressed |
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

Equivalent to commenting the statement out, but it stays syntactically part of the file — handy for toggling a branch on and off without disturbing the surrounding structure or breaking a `difference()`'s operand order.

---

## `!` — show only

```openscad
difference() {
    cube(20, center=true);
    !cylinder(h=30, r=6, center=true);     // show just the cylinder
}
```

Isolates a subtree so you can look at it on its own. Everything not marked `!` (or `#`) disappears from the render.

`!` works at any depth, not just at the top level. A `!`-marked child inside a `difference()`, `union()`, `hull()` or `minkowski()` is pulled out of that operation rather than participating in it — so the above shows the bare cylinder, not the cylinder somehow differenced.

If several statements are marked `!`, all of them show.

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

The subtree is evaluated and displayed as a translucent ghost, but is **excluded from every operation** — `union`, `difference`, `intersection`, `hull` and `minkowski` all ignore it — and it is not exported.

Use it for reference geometry: a build-plate outline, the mating part your bracket has to clear, an envelope you must stay inside. Background geometry is also not selectable by clicking in the viewport, so it never gets in the way of picking the real model.

---

## Interaction with export

`%` and `*` geometry is never exported. `#` geometry **is** exported, exactly as it would be without the `#` — the highlight is only a display effect. So a `#`-marked cutter in a `difference()` is cut away in the file, not added to it. (BelfrySCAD 1.67 and earlier also wrote the pink overlay copy into the file as real geometry: `difference() { cube(2); #translate([1,1,1]) cube(2); }` exported a volume of 15 instead of 7.) `!` restricts the export to the shown subtree, since it restricts the render itself.

If an export comes out missing parts or containing an unexpected extra, search the source for stray modifier characters first.

---

## Colours

The overlay colours (`#` pink, `%` translucent grey) come from the active colour theme — see [Preferences](Preferences#color-themes).
