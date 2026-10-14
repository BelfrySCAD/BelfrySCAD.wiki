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

BelfrySCAD gives you the full list, a picker that writes the value for you,
and palettes of your own colors — the filament on your shelf, say.

---

## Help ▸ Color List

Every color `color()` accepts, with its swatch, hex and `[r, g, b]`. Choose
what to list in **Colors:**:

| | |
|---|---|
| **Web colors** | The CSS names (the default) |
| **XKCD colors** | The 949 `xkcd:` names |
| **All named colors** | Both, so one filter searches everything |
| *your palettes* | Below a separator — see [Your own palettes](#your-own-palettes) |

Filter by name or hex, and **Sort by** Name, Hue, Saturation, Chroma,
Lightness, Value or Luminance. **Double-click a row** (or press **Copy Name**)
to put the quoted value on the clipboard, ready to paste into `color(...)`.

---

## Choosing a color

Right-click a color in the editor — a name or hex string, or a vector of
three or four numbers from 0 to 1 — and pick **Choose Color…**. The picker
shows the same table as the Color List, with the same **Colors:** chooser,
plus a **Hex** field and **Other Colors…** for your system's color panel.
Select a row to pick it, or double-click it to pick it and save.

The value is written back in the shape it had:

- a string stays a string — the name you picked, or the hex you typed;
- a vector stays a vector of 0..1 components, and keeps its alpha if it had
  one, since a script may index it or pass it to `concat()`.

The picker opens on the view that lists the color you're editing, even if
you last chose another — `"xkcd:dark mint"` opens on **XKCD colors** — without
changing which view it remembers.

---

## Your own palettes

Click **Palettes…** in the Color List or the picker to make, rename, delete
and edit palettes. Each palette is a table:

| Column | |
|---|---|
| **Name** | Anything you like — "Sunlu Cyan", "Silk Gold" |
| **Hex** | `#rrggbb`, `#rgb`, or `r, g, b` from 0 to 255, which is rewritten as hex |
| *(swatch)* | The color, updated as you type. **Double-click** it to pick a color from your system's color panel |

**Add Color** and **Remove** add and delete rows. A value that isn't a color
turns red, the status line says which row, and it is left out when you save.

To add many colors at once, copy a list — one color per line, a name then its
color — and **paste it into the table** (⌘V / Ctrl+V):

```
Sunlu Cyan      #0074c3
Sunlu Magenta   196, 65, 136
Sunlu Yellow    [206, 189, 42]   // measured
```

so a list from [filamentcolors.xyz](https://filamentcolors.xyz), a
spreadsheet or your own notes goes in in one step. Text after `//` is a
comment. (Pasting while editing a single cell pastes into that cell, as
usual.)

Your palettes then appear in **Colors:** in both windows. Since `color()`
doesn't know your names, **picking a palette color writes its hex** (or a
vector, if the value was a vector). A script already using one of your colors
shows its row selected when you open the picker.

Palettes are saved with your preferences, and the view you last chose is
remembered.
