# Libraries

BelfrySCAD uses **the same library directory as OpenSCAD**, so an existing OpenSCAD installation's libraries are picked up with no setup.

| Platform | Path |
|---|---|
| macOS | `~/Documents/OpenSCAD/libraries` |
| Windows | `OpenSCAD\libraries` in your Documents folder — wherever Windows keeps it, which OneDrive may have moved to `~\OneDrive\Documents` |
| Linux | `~/.local/share/OpenSCAD/libraries` |

---

## The Library Manager

**Design ▸ Manage Libraries…** opens a catalog of 27 curated OpenSCAD libraries with descriptions, licenses, thumbnails and links to their documentation and tutorials.

![The Library Manager](images/library-manager.png)

A tick beside a name means it is installed. Selecting one shows its license, description, thumbnail and version — both what the catalog offers and what you actually have — with **Install** / **Uninstall** in the corner.

| | |
|---|---|
| BOSL | The original Belfry OpenSCAD Library |
| **BOSL2** | Belfry OpenSCAD Library v2 — the big general-purpose one |
| dotSCAD | Mathematical modeling helpers |
| NopSCADlib | Printed parts, vitamins, and a full BOM/assembly system |
| Round Anything | Rounding and filleting |
| BOLTS | Standard mechanical parts |
| threads.scad | Threads and screws |
| Constructive | A constructive-solid-geometry style layer |
| funcutils | Functional programming helpers |
| Pathbuilder | SVG-style path construction |
| SCON | JSON for OpenSCAD |
| …and 16 more | Enclosures, trays, board-game parts, STEMFIE, dimensioning, and others |

Install, update and remove from the same window. Versions are checked against the upstream repository's latest release (or its default branch, for libraries that don't tag releases).

---

## Using an installed library

**Design ▸ Use Library…** opens a window for picking what to pull in:

![The Use Library picker](images/use-library.png)

Choose the library from the dropdown, pick a file from the list, and its description appears beside it. **Insert** puts the line in your script at the cursor; the window stays open, so adding two or three files from the same library is a few clicks rather than a few trips. Double-clicking a file inserts it as well.

The **entry point comes first**, above the separator — for BOSL2, `include <BOSL2/std.scad>`. That saves guessing between `std.scad`, `constants.scad` and the rest.

Below it are the files that entry point does **not** already pull in. `std.scad` brings in most of BOSL2, but not gears, hinges, NURBS, screws and a dozen more; those are included on their own, alongside `std.scad` rather than instead of it:

```openscad
include <BOSL2/std.scad>
include <BOSL2/gears.scad>
```

Files the entry point already brings in are deliberately absent — including them again does nothing. So is anything the library itself marks as not worth documenting, and its own test files.

Files are listed by name; the exact statement being inserted is shown under the list.

### Libraries you installed yourself

A folder in the library directory that the catalog doesn't know — a library you cloned or unzipped there by hand — is offered too, after the catalog's libraries:

- Every `.scad` file in it is listed, top-level files first. Hidden folders and `tests`, `examples`, `docs` and `tutorials` folders are skipped.
- A top-level `NAME.scad`, `std.scad` or `main.scad` (where `NAME` is the folder's name) is taken as the entry point and listed first.
- Each file is described by its opening `//` comment.
- Every file is inserted as `include <NAME/file.scad>`. Nothing says which a hand-installed library wants, and `include` works for module and function libraries alike — and, unlike `use`, keeps their variables. Change it to `use` if that is what the library's documentation says.

---

## `include` vs `use`

```openscad
include <BOSL2/std.scad>
use <my_helpers.scad>
```

| | `include <f>` | `use <f>` |
|---|---|---|
| Module and function definitions | imported | imported |
| Top-level variable assignments | imported | **not** imported |
| Top-level geometry in that file | **rendered** | not rendered |

Angle brackets `<…>` search the library directory. Quotes `"…"` resolve relative to the including file.

Because `include` also brings in top-level assignments, you can override a library's defaults simply by assigning after it:

```openscad
include <BOSL2/std.scad>
$slop = 0.1;               // override BOSL2's default clearance
```

Use `use <>` for your own helper files, so their example geometry doesn't render into your model.

### `import()`: a library as one value

Both `include` and `use` pour a library's names in beside your own, so a library's `box()` and yours, or two libraries' `box()`es, collide. BelfrySCAD can import a library as **one value** instead:

```openscad
b = import("BOSL2/std.scad");
b.cuboid([10, 20, 30], rounding=2);   // BOSL2's module
v = b.cyl(h=10, r=2);                 // BOSL2's function
echo(b.UP);                           // BOSL2's value
```

It is found as `use` finds a library, loaded once however many times you import it, and nothing leaks either way. It is a BelfrySCAD extension that OpenSCAD cannot parse: see [Libraries as objects](Language-Extensions#libraries-as-objects) for the details and for how to guard it.

---

## Read-only library files

A file opened from the library directory — via **Go to Definition**, ⌘-clicking an `include`/`use` line, or File ▸ Open — is marked **read-only**, and its tab shows `(ro)`.

This stops **Go to Definition** into BOSL2 from turning into an accidental edit of BOSL2. If you genuinely are developing the library, untick **Edit ▸ Read Only** for that tab.

---

## Writing your own

A library is just `.scad` files in the library directory:

```
~/Documents/OpenSCAD/libraries/
└── mylib/
    ├── std.scad
    └── gears.scad
```

```openscad
include <mylib/std.scad>
```

Two conventions worth following:

- Put **only** definitions in a library file. Any top-level geometry renders into every model that `include`s it.
- Prefix your `$` variables (`$mylib_slop`) — they are dynamically scoped and share one namespace with every other library the user has loaded.

---

## Dependency tracking

The CLI can emit a Makefile-style dependency rule listing every `use`, `include` and `import()` target a file reaches:

```bash
belfryscad -o part.stl -d part.deps part.scad
```

`use`/`include` targets are listed only if they were actually found; `import()`-family targets are listed unconditionally — which is what `-m` is for, generating a file that doesn't exist yet. See [Command Line](Command-Line).

---

## Troubleshooting

**`WARNING: Ignoring unknown function 'foo'`** — the file defining `foo` wasn't included, or was `use`d where `include` was needed. Note that `is_range`, `is_nan` and `is_finite` come from BOSL2's `utility.scad`, not from the language, so they produce this warning without BOSL2.

Warnings raised *inside* a library also name the line of your own script that reached them (a `from …` clause plus a `TRACE:` chain), so you don't have to work backwards from a library's internals — see [Troubleshooting](Troubleshooting#a-warning-points-into-a-library-not-my-code).

**`include` finds nothing** — check that the path under the library directory matches exactly, including case. The Library Manager shows where each library was installed.

**A library renders unexpected geometry** — you probably `include`d a file with example geometry at top level. `use` it instead, or include the library's proper entry point.
