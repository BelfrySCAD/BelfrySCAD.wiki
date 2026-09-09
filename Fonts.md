# Fonts

`text()` takes a `font=` string. Getting that string right is the whole
difficulty, because **the name your system shows you is often not the name
OpenSCAD wants** — pick an interesting font in a font menu, type what it said,
and you get the default instead.

BelfrySCAD gives you the real list, and a picker that writes the string for you.

---

## The `font=` string

```openscad
text("Hello", font = "Liberation Sans");
text("Hello", font = "Liberation Sans:style=Bold");
text("Hello", font = "Helvetica Neue:style=Condensed Black");
```

A family name, optionally followed by `:style=` and a **style name**. The
regular face of a family is just the family name — `:style=Regular` is never
needed.

The style is a *preference*, not a filter: a family that has no such style
falls back to its regular face rather than failing. The family is required,
and matched case-insensitively.

A comma-separated list is allowed — `"Helvetica,Arial,sans-serif"` — and the
generic names `sans-serif`, `serif` and `monospace` expand to concrete
families.

---

## Help ▸ Font List

Every face `text()` can actually resolve, with the exact `font=` spec beside
it. Filter by family or style, sort any column, and **double-click a row** (or
press **Copy font= Spec**) to put the string on the clipboard.

This list comes from BelfrySCAD's own font index — the same one `text()`,
`textmetrics()` and `fontmetrics()` match against — not from the window
system's font database. That is exactly why it is worth consulting: the two
disagree, and it is the disagreement that wastes your afternoon.

---

## Choosing a font

Right-click a `font="…"` argument in the editor and pick **Choose Font…**.

- **Families** on the left, filterable.
- **That family's own styles** on the right — not a fixed Bold/Italic pair.
  Many families have far more: Helvetica Neue offers fourteen faces, including
  Thin, UltraLight, Medium and Condensed Black. What you see listed is exactly
  what goes after `:style=`.
- **A preview you type into**, set in the chosen face. It starts as the text
  your `text()` call draws, if it has a literal string, and otherwise as a
  pangram.

**Save** writes the spec back into your source and re-renders.

The **Customizer** offers the same picker for a font parameter — one named
`font`, `title_font`, `font_face` and the like gets a **Choose…** button beside
its text field. The field stays editable, since a script may legitimately name
a font that your machine does not have but someone else's does.

---

## What is always available

BelfrySCAD bundles the **Liberation Sans** family — Regular, Bold, Italic and
Bold Italic — so those four resolve on every machine whether or not anything
is installed. It is metrically compatible with Arial, and it is what an
unresolvable `font=` falls back to.

Everything else comes from your system's font directories, plus anything on
`OPENSCAD_FONT_PATH` (the same environment variable OpenSCAD reads).

---

## Measuring text

[`textmetrics()`](Language-Functions#textmetrics) and
[`fontmetrics()`](Language-Functions#fontmetrics) measure a string and a face
before you lay them out — the width of a label, the ascent of a line.

```openscad
m = textmetrics("BelfrySCAD", size = 12, font = "Liberation Sans:style=Bold");
translate([-m.size.x / 2, 0]) text("BelfrySCAD", size = 12,
                                   font = "Liberation Sans:style=Bold");
```

Both take `font` as their third and second argument respectively, so it can be
passed positionally or by name.

---

## Troubleshooting

**I asked for a font and got Liberation Sans.** The family was not found. Check
the spelling against **Help ▸ Font List** — that list is the authority, and the
name there may differ from the one your system shows.

**I asked for a style and got the regular face.** The family exists but that
style does not. Open **Choose Font…** and look at the style list: it shows only
the faces that family really has.

**It works on my machine but not on someone else's.** Only the bundled
Liberation Sans faces are guaranteed. Anything else depends on what is
installed — worth a comment in the script, or a Customizer parameter so the
font can be changed without editing code.
