# Colors

`color()` takes a color as a name, a hex string or a vector:

```openscad
color("cornflowerblue") cube(10);
color("xkcd:dark mint") cube(10);
color("#0074c3") cube(10);
color([0.77, 0.25, 0.53]) cube(10);
color([1, 0, 0, 0.5]) cube(10);      // with alpha
```

The names are the **Web** (CSS) names, plus `rebeccapurple`, and the 949
**XKCD** survey names, written `xkcd:<name>`. Hex is `#rgb`, `#rgba`,
`#rrggbb` or `#rrggbbaa`, alpha last. Vector components run from 0 to 1.

BelfrySCAD gives you the full list in a panel beside the editor, inserts the
color you pick into your script, and keeps palettes of your own colors — the
filament on your shelf, say.

---

## The Color List

**Window ▸ Show Color List** (or **Help ▸ Color List**) opens the Color List
panel, tabbed with the Customizer. Like any panel it stays open while you
edit, and can be dragged to another side of the window or floated.

It lists every color `color()` accepts, with its swatch, hex and
`[r, g, b]`. Choose what to list in **Palette:**:

| | |
|---|---|
| **Web colors** | The CSS names (the default) |
| **XKCD colors** | The 949 `xkcd:` names |
| **All named colors** | Both, so one filter searches everything |
| *your palettes* | Below a separator — see [Your own palettes](#your-own-palettes) |
| **Edit palette list…** | Last: makes, renames and deletes palettes |

Filter by name or hex, and **Sort by** Name, Hue, Saturation, Chroma,
Lightness, Value or Luminance.

### Inserting a color

Select a row and press **Insert**. The color goes into the editor at the
cursor, replacing whatever is selected there, and stays selected:

- a named color goes in as a quoted name, `"cornflowerblue"`;
- one of your palette colors goes in as its hex, `"#0074c3"`, since
  `color()` doesn't know your names;
- if the selected text is a color vector, the color goes in as a vector of
  0..1 components, and keeps its alpha if it had one, since a script may
  index it or pass it to `concat()`.

Replacing a color that is already in the script re-renders, so you see it
straight away.

### Choosing a color

Right-click a color in the editor — a name or hex string, or a vector of
three or four numbers from 0 to 1 — and pick **Choose Color…**. The color
is selected in the editor and the Color List opens on its row, switching to
whichever view lists it (`"xkcd:dark mint"` opens on **XKCD colors**) without
changing which view it remembers. Pick another row and press **Insert** to
replace it.

---

## Your own palettes

Pick **Edit palette list…** in **Palette:** to make, rename and delete
palettes. Each palette is a table you edit right in the Color List:

| Column | |
|---|---|
| *(swatch)* | The color. **Double-click** it to pick a color from your system's color panel |
| **Name** | Anything you like — "Sunlu Cyan", "Silk Gold". Double-click to type over it |
| **Hex** | Double-click to type `#rrggbb`, `#rgb`, or `r, g, b` from 0 to 255, which is rewritten as hex. A value that isn't a color puts the old one back |

**+** adds a color (pick it, then name it) and **−** removes the selected one.
They are only enabled in one of your palettes; the built-in lists can't be
edited.

To add many colors at once, copy a list — one color per line, a name then its
color — click the table and **paste** (⌘V / Ctrl+V):

```
Sunlu Cyan      #0074c3
Sunlu Magenta   196, 65, 136
Sunlu Yellow    [206, 189, 42]   // measured
```

so a list from [filamentcolors.xyz](https://filamentcolors.xyz), a
spreadsheet or your own notes goes in in one step. Text after `//` is a
comment, and lines that don't name a color are skipped.

Palettes are saved with your preferences, and the view you last chose is
remembered.
