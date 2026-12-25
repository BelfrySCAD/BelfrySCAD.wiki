# Command Line

```
belfryscad [FILE] [options]
```

With **no `-o`**, BelfrySCAD opens its window. Any files given open as tabs.

```bash
belfryscad
belfryscad model.scad
belfryscad a.scad b.scad c.scad
belfryscad --render model.scad
```

Add `--preview` or `--render` to preview or render the file once it is open —
see [below](#preview-or-render-from-another-program).

With **`-o`**, it renders headlessly and exits — no window, no GUI. Options marked *(export only)* below have no effect without `-o`.

The option set deliberately mirrors OpenSCAD's, so existing build scripts and Makefiles port across.

---

## Output

| Option | |
|---|---|
| `-o`, `--output FILE` | Render headlessly and export to FILE (`.3mf` `.stl` `.obj` `.amf` `.off` `.ply` `.wrl` `.x3d` `.pov` `.svg` `.pdf` `.dxf` `.csg` `.step` `.png`; `.step` needs FreeCAD installed) |
| `--export-format FORMAT` | `asciistl` or `binstl` — overrides `.stl` format (default `binstl`) *(export only)* |
| `-q`, `--quiet` | Print nothing but errors *(export only)* |
| `--split-components` | Give every disjoint piece its own object in `.3mf` `.amf` `.obj` `.ply` `.wrl` `.x3d` *(export only)* |
| `--strict-commas` | Reject a trailing comma in a call or `let`/`for` list, as OpenSCAD 2021.01 did *(export only)* |
| `--hardwarnings` | Treat the first warning as a fatal error *(export only)* |

```bash
belfryscad -o part.stl model.scad
belfryscad -o part.stl --export-format asciistl model.scad
belfryscad -o part.3mf model.scad
```

---

## Preview or Render

| Option | |
|---|---|
| `--preview` | For `.png` output, the default: `$preview` is true and `#` and `%` objects are shown, as in the GUI's [Preview](Rendering#preview-and-render) |
| `--preview=throwntogether` | The same, with the backs of faces painted magenta, like `--view backfaces` |
| `--render` | For `.png` output: `$preview` is false and the image shows the model as it exports |

**Mesh and 2D exports are always a Render**, whichever you give, as in OpenSCAD.
A value attaches only with `=`, so in `--render part.scad` the `part.scad` is
still the input file.

```bash
belfryscad -o preview.png model.scad            # a Preview
belfryscad -o final.png --render model.scad     # a Render
```

### Preview or Render from another program

Without `-o`, `--preview FILE` and `--render FILE` open the file in the window
and then preview or render it — whatever **Preferences ▸ Render ▸ Render a file
when it is opened** says. This is for an external editor: save, then run
`belfryscad --render FILE` to see the result.

If BelfrySCAD is already running, the file goes to that window instead of a
new one (unless **Preferences ▸ Editor ▸ Opening files** is off). A file it already has
open is switched to and reloaded from disk first. Saving the file would also
wake [Automatic Reload and Preview](Rendering#automatic-reload-and-preview);
that Preview is dropped, so it can't land after, and replace, the Render you
asked for.

A BelfrySCAD 1.86.1 or older that is already running doesn't understand the
request, and may report an error opening a file named `--render`.

---

## Parameters

| Option | |
|---|---|
| `-D var=value` | Override a top-level variable. Repeatable *(export only)* |
| `-p`, `--param-file FILE` | Customizer parameter-set JSON. Requires `-P` *(export only)* |
| `-P`, `--param-set NAME` | Which set to apply from `-p`'s file *(export only)* |

```bash
belfryscad -o part.stl -D 'width=40' -D 'holes=6' model.scad
belfryscad -o part.stl -p model.json -P Large model.scad
```

`-D` and `-p`/`-P` both work by appending top-level assignments, and — since **the last top-level assignment wins** in OpenSCAD — that override beats whatever the file itself assigns. `-D` is appended *after* the preset values, so **`-D` wins over a same-named preset value**, matching OpenSCAD's precedence.

`-p` and `-P` must be given together. An unknown set name lists the ones that do exist in that file.

See [Customizer ▸ Presets](Customizer#presets) for the file format.

---

## Animation

| Option | |
|---|---|
| `--animate N` | Export N frames with `$t = i/N` instead of one render *(export only)* |
| `--animate_dir DIR` | Write frames to DIR instead of `-o`'s directory |

```bash
belfryscad -o frame.png --animate 60 model.scad
belfryscad -o out.stl --animate 24 --animate_dir ./frames model.scad
```

Frames are named `{stem}{00000…N-1}{ext}` — `frame00000.png`, `frame00001.png`, … Byte-for-byte the same naming OpenSCAD uses.

---

## Image output

Used when `-o`'s extension is `.png`. The image is a Preview unless you give
`--render` — see [above](#preview-or-render).

| Option | Default | |
|---|---|---|
| `--imgsize W,H` | `1024,768` | Image size in pixels |
| `--camera SPEC` | | `tx,ty,tz,rx,ry,rz,dist` or `eye_x,y,z,center_x,y,z` |
| `--autocenter` | | Center the camera on the object |
| `--viewall` | | Fit the camera to the whole object |
| `--projection o\|p` | | `(o)rtho` or `(p)erspective` |
| `--view OPTS` | | Comma-separated: `axes` `backfaces` `crosshairs` `edges` `scales` `wireframe`. `backfaces` paints the back of every face magenta, which shows up an open surface or a non-manifold mesh |
| `--colorscheme NAME` | | A [color theme](Preferences#color-themes) name |

```bash
belfryscad -o preview.png --viewall --imgsize 1600,1200 model.scad
belfryscad -o preview.png --camera 0,0,0,55,0,25,140 --projection o model.scad
belfryscad -o preview.png --view axes,scales --colorscheme Nature model.scad
```

To reproduce a camera you like: set it up in the GUI, then right-click the status bar's camera fields for **Copy all $vp\* values**.

`--camera` also sets the camera of a `.pov` scene, so it frames what `-o x.png` with the same `--camera` would. Without it, a `.pov` scene is framed to fit the model.

---

## 2D output

`.svg`, `.pdf` and `.dxf` write the drawing itself rather than a mesh, and need a model
that is [entirely 2D](Exporting#2d-export-svg-pdf-and-dxf). All three are 1:1 in
millimeters. Only `.pdf` has options.

| Option | Default | |
|---|---|---|
| `--pdf-paper-size SIZE` | `a4` | `a6` `a5` `a4` `a3` `letter` `legal` `tabloid` |
| `--pdf-orientation NAME` | `portrait` | `portrait` `landscape` `auto` (landscape when the model is wider than tall) |
| `--pdf-no-scale` | | Leave off the ruler and its caption, drawing the model alone |
| `--pdf-grid` | | Draw a grid across the page |

```bash
belfryscad -o outline.svg plate.scad
belfryscad -o outline.dxf plate.scad
belfryscad -o scale.pdf --pdf-paper-size letter --pdf-grid scale.scad
```

An unknown paper size is an error naming the ones that exist, not a silent
fall back to A4.

---

## Dependencies

| Option | |
|---|---|
| `-d`, `--deps FILE` | Write a Makefile-style dependency rule *(export only)* |
| `-m`, `--make-cmd CMD` | Run `CMD <path>` for any missing input *(export only)* |

```bash
belfryscad -o part.stl -d part.deps part.scad
```

The rule lists every `use`, `include` and `import()` target the file reaches.

The two are asymmetric on purpose, matching OpenSCAD:

- **`use`/`include` targets are listed only if they exist.** A missing one is a mistake, not something to generate.
- **`import()`/`surface()` targets are listed unconditionally** — those are exactly the files a build step might produce.

That second case is what `-m` is for. Given a target that doesn't exist yet, `-m` runs your command to build it before evaluation:

```bash
belfryscad -o part.stl -m 'make -f meshes.mk' -d part.deps part.scad
```

Together they let a `.scad` file participate in an ordinary `make` dependency graph.

---

## Summary

| Option | |
|---|---|
| `--summary KEYS` | Comma-separated: `all` `time` `geometry` `bounding-box` `area` `camera` *(export only)* |
| `--summary-file FILE` | Write the summary as JSON to FILE (`-` for stdout) |

```bash
belfryscad -o part.stl --summary all model.scad
belfryscad -o part.stl --summary geometry,bounding-box --summary-file stats.json model.scad
```

`camera` is `.png`-only.

---

## Running tests

| Option | |
|---|---|
| `--test` | Run `.scadtest` files. Takes over the rest of the command line; `belfryscad --test -h` lists its own options |
| `-j N`, `--jobs N` | Run N tests at once (default 1) |
| `--coverage` | With `--test`: report what the tests exercised |
| `--coverage-json PATH` | Also write the merged coverage as JSON |
| `--coverage-min PERCENT` | Exit 1 below this, even when every test passed |

```
belfryscad --test --coverage --coverage-min 80 tests/*.scadtest
```

Exit code is 0 if every test passed, 1 otherwise. The format, the output and
the exit code are `openscad-test`'s, so an existing runner script needs no
change. The last three only apply alongside `--test`; `--coverage-json` and
`--coverage-min` turn on `--coverage` by themselves. `--coverage` without
`--test` exits 2 and says so.

Full reference: **[Testing and Coverage](Testing-and-Coverage)**.

---

## Generating documentation

| Option | |
|---|---|
| `--docsgen` | Generate library documentation from doc comment blocks. Takes over the rest of the command line; `belfryscad --docsgen -h` lists its own options |
| `--mdimggen` | Render the ` ```openscad ` blocks in markdown files to images; `belfryscad --mdimggen -h` for its options |

Drop-in replacements for `openscad-docsgen` and `openscad-mdimggen` — same
options, same markdown, same exit codes (0 clean, 255 on errors), but the
Examples render through this evaluator instead of launching the OpenSCAD
binary once per image.

Full reference: **[Documentation Generation](Documentation-Generation)**.

---

## Testing the app

| Option | |
|---|---|
| `--no-save-prompts` | Never ask about unsaved changes |
| `--testing` | Implies `--no-save-prompts`, and throws away every settings change on exit |
| `--ai-echo` | Echo AI chat messages, tool calls and replies to stdout |
| `--ai PROMPT` | Send PROMPT to the AI once the window is up (implies `--ai-echo`) |

Closing a modified tab, and quitting with modified tabs, both discard the
edits without asking. Intended for repeated launch-poke-quit testing, where
the confirmation is the only thing standing between you and the next run.

**It discards without asking** — don't launch real work with it.

`--ai-echo` mirrors the AI conversation to stdout as it happens, tagged by
speaker:

```
[you] make the walls 3mm
[tool] list_parameters
[proposed] set wall to 3 (bracket.scad)
[ai] Proposed changing `wall` from 2 to 3.
```

`--ai PROMPT` additionally sends one prompt once the window is up, which
makes a whole exchange scriptable — launch, ask, read the answer from a
terminal or a log. It needs a provider already configured in
**Preferences ▸ AI**; if none is, the error is echoed like anything else.

---

## Informational

| Option | |
|---|---|
| `-v`, `--version` | Print the version and exit |
| `--info` | Print build and environment information and exit |
| `-h`, `--help` | Print usage and exit |

---

## Accepted for compatibility

| Option | |
|---|---|
| `--backend NAME` | Must be `Manifold`. There is no CGAL backend |

It exists so OpenSCAD command lines run unmodified.

---

## Batch examples

Every preset in a file:

```bash
for p in Small Medium Large; do
    belfryscad -o "bracket-$p.stl" -p bracket.json -P "$p" bracket.scad
done
```

A parameter sweep:

```bash
for w in 10 20 30 40; do
    belfryscad -q -o "part-w$w.stl" -D "width=$w" part.scad
done
```

A contact sheet of orientations:

```bash
for v in "0,0,0,90,0,0,200" "0,0,0,0,0,0,200" "0,0,0,55,0,25,200"; do
    belfryscad -o "view-${v//,/_}.png" --camera "$v" --projection o part.scad
done
```

A `make` rule:

```make
%.stl: %.scad
	belfryscad -q -o $@ -d $*.deps -m 'make' $<

-include $(wildcard *.deps)
```
