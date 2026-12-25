# Getting Started

This walks through building a small parametric part and using the features that make BelfrySCAD different from a plain text editor plus OpenSCAD.

If you already know OpenSCAD, the keys are the ones you know: **F5** previews and **F6** renders. Both are full renders through the geometry kernel — Preview just sets `$preview` to true and shows `#` and `%` objects, while Render shows the model as it will export. Nothing renders as you type; a preview happens when you press F5, open a file, save with **Design ▸ Automatic Reload and Preview** on, or use the Customizer. See [Rendering](Rendering).

---

## 1. A first shape

Launch the app. You get one blank untitled tab. Type:

```openscad
cube(20, center=true);
```

Press **F5** (or **Design ▸ Preview**). The cube appears in the viewport, and the [Console](User-Interface#console) reports its bounding box and the camera position.

Drag with the left mouse button to orbit, right-drag to pan, turn the mouse wheel to zoom toward the cursor (a trackpad swipe pans — see [Viewport and Navigation](Viewport-and-Navigation#trackpad)). **⌘0** returns to the isometric view, **⇧⌘V** fits the model to the window.

---

## 2. Cut a hole

```openscad
difference() {
    cube(20, center=true);
    cylinder(h=30, r=6, center=true, $fn=48);
}
```

**F5** again.

Note `h=30` on a 20 mm cube: a cutter should overhang the surfaces it cuts through. A cutter whose face sits exactly on the surface leaves a zero-thickness sliver.

Can't see what the cutter is doing? Prefix it with `#`:

```openscad
difference() {
    cube(20, center=true);
    #cylinder(h=30, r=6, center=true, $fn=48);
}
```

In a Preview (**F5**) the cylinder is now drawn as a translucent overlay *in addition to* doing its job. A Render (**F6**) leaves it out, since `#` is a preview aid — the model is shown as it would export. See [Modifier Characters](Language-Modifier-Characters).

---

## 3. Make it parametric

```openscad
// Outer size of the block
size = 20;      // [10:60]
// Diameter of the bore
bore = 12;      // [2:0.5:30]
// Round the corners
rounded = true;

$fa = 2;
$fs = 0.5;

difference() {
    if (rounded)
        minkowski() { cube(size - 4, center=true); sphere(2, $fn=16); }
    else
        cube(size, center=true);

    cylinder(h=size*2, d=bore, center=true);
}
```

Open **Window ▸ Show Customizer**. Every top-level assignment with a simple literal value becomes a form control, and the `// [min:max]` comments turn the numeric ones into sliders. Drag a slider — the source updates immediately and a preview fires two seconds after you stop moving.

The `// comment` line *above* an assignment becomes that control's description. See [Customizer](Customizer) for the full constraint syntax, tab groups, and saved presets.

---

## 4. Reuse it as a module

```openscad
module bored_block(size=20, bore=12, rounded=true) {
    difference() {
        if (rounded)
            minkowski() { cube(size - 4, center=true); sphere(2, $fn=16); }
        else
            cube(size, center=true);
        cylinder(h=size*2, d=bore, center=true);
    }
}

for (i = [0:3])
    translate([i * 30, 0, 0])
        bored_block(size = 20 + i*4, bore = 6 + i*2);
```

Right-click `bored_block` anywhere it is used and choose **Go to Definition** to jump to the declaration — across files, if it lives in another one.

---

## 5. Step through it

Set a breakpoint by clicking the line-number gutter next to the `translate(...)` line, then press **⇧F6** (Debug).

Execution stops at the breakpoint. You now have:

- a **call stack** — click any frame to jump to its source
- a **variables panel** filtered into Local / Global / `$special` / CONST
- a **live partial model** in the viewport that grows as you step

Press **F10** to step over, **F11** to step into, **⌘F11** to step to the children of a module call, **F12** to continue.

Hover isn't needed — right-click any variable name in the editor while paused to print its value to the console, or open it in a [data viewer](Data-Viewers).

For a conditional stop, put `breakpoint(i == 2);` in the source instead. It does nothing outside a debug session.

---

## 6. Use a library

**Design ▸ Manage Libraries…** lists 27 curated OpenSCAD libraries. Install [BOSL2](https://github.com/BelfrySCAD/BOSL2), then **Design ▸ Use Library…**, pick BOSL2 and `std.scad`, and it inserts the right include line:

```openscad
include <BOSL2/std.scad>

diff()
    cuboid([40,40,20], rounding=4)
        tag("remove") cyl(h=30, d=12);
```

Library files open read-only, so **Go to Definition** into BOSL2 can't accidentally modify it. See [Libraries](Libraries).

---

## 7. Export

**File ▸ Export…** writes 3MF, STL, OBJ, AMF, OFF, PLY, VRML, X3D, POV-Ray or CSG (SVG, PDF or DXF for a 2D model, and STEP if FreeCAD is installed). 3MF is the default because it keeps your model's colors — which is what a multimaterial slicer needs; STL and OFF store geometry only. See [Exporting](Exporting). Export writes a Render: if nothing has been rendered yet, or what is on screen is a Preview, it makes a Render first and then carries on. **File ▸ Quick Export…** (**F7**) repeats the last export's format and options, asking only for the name.

For batch or scripted work, use the [command line](Command-Line):

```bash
belfryscad -o part.stl -D 'size=40' model.scad
belfryscad -o preview.png --viewall --imgsize 1600,1200 model.scad
```

---

## Where to go next

- **[Language Reference](Language-Reference)** — every module, function and special variable
- **[Viewport and Navigation](Viewport-and-Navigation)** — selection, transform gizmos, drag-to-edit
- **[Keyboard Shortcuts](Keyboard-Shortcuts)** — the whole table
- **[AI Chat](AI-Chat)** — an assistant that can read your libraries, look at the render, measure the geometry, and propose edits
