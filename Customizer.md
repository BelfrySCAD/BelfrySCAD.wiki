# Customizer

The Customizer turns the top-level variables of a script into a form. Change a control and the **source code** changes — the model stays a plain `.scad` file that anyone can open, in any tool.

Open it with **Window ▸ Show Customizer**.

<img src="images/customizer.png" width="330" align="right">

Parameters are grouped into sections by their `/* [Section] */` comments, and each
control's label comes from the description comment beside the variable — not
from the variable name, so the form reads as prose rather than as identifiers.

The row at the top manages [presets](#presets): pick one from the dropdown,
**+** saves the current values as a new one, **−** deletes it, and the disk
icon updates it in place.

The **+** in the bottom-left corner adds a parameter *definition* to the
script — see [Adding and editing parameters from the UI](#adding-and-editing-parameters-from-the-ui).

<br clear="right">

It is compatible with OpenSCAD's Customizer, including the comment syntax and the preset file format.

---

## What becomes a parameter

A top-level assignment qualifies when:

- it is at the **outermost brace depth** (nested scopes are skipped)
- its name is not a keyword
- its value is a literal: an integer, a float, `true`/`false`, a `"string"`, or a vector of 1–4 numbers

```openscad
width  = 20;          // ✓
label  = "part A";    // ✓
pos    = [10, 0, 5];  // ✓
$fn    = 64;          // ✓ — special variables count too
scaled = width * 2;   // ✗ — an expression, not a literal
$vpr   = [55, 0, 25]; // ✗ — a camera variable
```

**Special variables appear as parameters.** OpenSCAD's own Customizer hides them, but a script that sets `$fn = 32;` at the top is tuning the model with it exactly as it does with `wall = 2;` — so it gets a control, takes a description comment and a `// [8:128]` range like anything else, and belongs to whatever group it sits in. A `$fn` set inside a module is nested, so it is skipped as usual. **Add Parameter…** still won't create one; only `$vars` the script already declares show up.

**The camera variables are the exception.** `$vpr`, `$vpt`, `$vpd` and `$vpf` say where the viewport is looking, not what the model is, and the camera is already both ends of that conversation: every render is handed the live camera as `$vp*`, and whatever the script evaluates them to is applied back to it. A control for one would be editing a value the next render overrides.

---

## Descriptions and groups

A `//` comment on the line **above** an assignment becomes that control's description:

```openscad
// Outer diameter of the flange
od = 40;
```

A `/* [Name] */` block comment on its own line starts a **group**; everything after it goes in that group until the next one. Groups are shown as sections in one scrolling list. Click a group's title to close or open it; BelfrySCAD remembers which are closed, by name, for the rest of the session. A file with only one group shows no titles.

```openscad
/* [Dimensions] */
width = 20;
height = 10;

/* [Appearance] */
color_name = "red";

/* [Hidden] */
internal_fudge = 0.01;      // and everything after it — never shown
```

Two group names are special:

| Group | Effect |
|---|---|
| `[Global]` | Its parameters are added at the top of **every** group, rather than getting a section of their own. All copies stay in sync. |
| `[Hidden]` | Suppresses every parameter from there to the next group. |

If `[Global]` is the only group, its parameters just fill the single default group.

---

## Constraint syntax

A trailing `//` comment on the assignment line chooses the widget:

| Constraint | Widget | |
|---|---|---|
| `// [max]` | Slider + spin box | Range 0…max |
| `// [min:max]` | Slider + spin box | |
| `// [min:step:max]` | Slider + spin box | Explicit step |
| `// [a, b, c]` | Dropdown | Numeric or string values |
| `// [a:Label A, b:Label B]` | Dropdown | Values with display labels |
| `// N` | Text field | Maximum length N — strings only |
| *(none, bool)* | Checkbox | |
| *(none, number)* | Spin box | Step inferred from the literal's decimal places |
| *(none, vector)* | A row of spin boxes | One per element |

```openscad
// Wall thickness
wall = 2;               // [0.8:0.2:5]

// Number of holes
holes = 6;              // [1:12]

// Thread profile
profile = "metric";     // [metric:Metric (ISO), unc:Unified Coarse, none:Smooth]

// Print orientation
flipped = false;

// Nozzle sizes to support
nozzles = [0.4, 0.6];
```

---

## Editing and rendering

Every slider carries a spin box on its right. The slider only lands on step-sized positions, so the spin box is how you reach a value between them — type one and it sticks, with the slider moving to the nearest step. Typing a multi-digit number counts as one change, not one per keystroke.

Changing a control does **not** change your code, as in OpenSCAD. The value is applied when the model renders, exports or runs in the debugger, and the source keeps its own value. Setting a control back to the source's value drops the change.

- **Write to Source** puts the values you have set into the code, keeping any trailing constraint comment. It is one step to undo.
- **Reset** goes back to the values in the source.

The values belong to the tab and last until it is closed. To keep a set of them, save a preset.

With **Automatic update** ticked — the checkbox beside the **+** button, on by default — a [Preview](Rendering#preview-and-render) then fires **two seconds after you stop editing**. The timer restarts on each change, so dragging a slider doesn't queue a render per pixel, and a render already in flight is canceled when a new edit lands.

Unticked, nothing renders until you ask: what you want while tuning a model that takes minutes to build. The box is a preference, so it stays as you left it across sessions.

**F5** (Preview) and **F6** (Render) still work immediately at any time.

If the source changes but the *set* of parameters (names, groups, descriptions, constraints) is unchanged, only the widget values update — the form isn't rebuilt underneath you.

Parameters are found by parsing the file, so an assignment is recognized wherever it validly sits rather than only where a line-by-line reading would spot it. Values keep the spelling you gave them: `1` stays an integer, `1.0` stays a float. While the source does not parse — mid-edit, most of the time — the pane falls back to a line-based scan, so the form keeps working instead of emptying out on every keystroke.

---

## Adding and editing parameters from the UI

You don't have to write the comment syntax by hand.

- **The `+` button** in the bottom-left corner of the pane opens the **Parameter Editor** to create a new parameter.
- **Right-click any parameter row** for **Edit Parameter…** and **Delete Parameter…**.
- In the code editor, right-click a parameter's name (anywhere it is used) for **Edit Parameter 'name'…**.

The Parameter Editor covers the name, type, default, description, group, and the constraint — including a table for building dropdown option/label pairs. Saving writes the assignment and its comments into the source in the right place; deleting removes them.

---

## Presets

A **Presets** combo box with **`+`**, **`−`** and **Update** (disk icon) buttons sits above the parameters.

| Button | |
|---|---|
| **`+`** | Save the current values as a new named preset |
| **Update** (disk icon) | Overwrite the selected preset with the current values |
| **`−`** | Delete the selected preset, after confirmation |

Selecting a preset sets its values as if you had changed the controls: the source is unchanged, and the same debounced Preview follows if Automatic update is on.

Presets are stored in a **`<file>.json` sidecar** next to the `.scad` file, with values in OpenSCAD literal syntax:

```json
{
  "fileFormatVersion": "1",
  "parameterSets": {
    "Large": { "width": "40", "label": "\"big\"" },
    "Small": { "width": "10", "label": "\"tiny\"" }
  }
}
```

Plain text, diffable, and readable by real OpenSCAD's own Customizer and its `-p`/`-P` options.

The preset buttons are disabled for a tab with no saved file path, since the sidecar would have nowhere to go. Save the file first.

### From the command line

```bash
belfryscad -o out.stl -p model.json -P Large model.scad
```

`-p` and `-P` must be given together. `-D` overrides win over a same-named preset value, matching OpenSCAD. See [Command Line](Command-Line).

---

## Tips

- Put the parameters you actually adjust in a `[Global]` group so they're visible in every group.
- Use `[Hidden]` for derived constants and fudge factors — they clutter the form and shouldn't be edited by hand.
- Constrain aggressively. A slider with a sensible range is a much better interface than a bare spin box that accepts `-1` — and you lose nothing by it, since every slider comes with a spin box anyway for the values between its steps.
- Presets are a good way to keep the handful of real configurations you build (`M3`, `M4`, `M5`) rather than remembering numbers.
