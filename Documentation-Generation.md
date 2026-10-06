# Documentation Generation

BelfrySCAD generates library documentation from `openscad_docsgen` comment blocks — the format BOSL2 is written in — and previews the same output live while you edit.

It replaces two upstream tools, option for option:

| | Replaces | |
|---|---|---|
| `belfryscad --docsgen` | `openscad-docsgen` | Library docs from `//` comment blocks |
| `belfryscad --mdimggen` | `openscad-mdimggen` | Renders the ` ```openscad ` blocks in markdown files to images |
| **View ▸ Show Docs** | *(nothing upstream)* | The same output, live, over the buffer you are editing |

The markdown is the same as the upstream tools produce, and so are the validation errors — the parser is vendored very nearly unchanged for exactly that reason; the few deliberate differences are listed [below](#where-it-differs-from-upstream). What differs is speed: upstream launches the OpenSCAD binary once per image, and on a library the size of BOSL2 that is thousands of process launches. BelfrySCAD runs the same scripts in its own evaluator, in-process.

---

## The Docs pane

![The Docs pane](images/docs-pane.png)

**View ▸ Show Docs** opens it on whatever file you are editing. Rendered documentation on top, everything the parser objects to in a table underneath — **click a complaint to jump the editor to that line**.

It rebuilds when the pane appears, when you switch tabs, and when you press **Refresh**. Not on every keystroke: rendering a large file's examples is real work, and a pane that fought your typing would be useless.

**Images render on demand.** A refresh renders none of them — the document appears at once with a click-to-render placeholder where each Example goes, and the status line says how many are outstanding. Click one for that image, or **render all N** for the lot. Rendering every Example in a big BOSL2 file is minutes of work; making that the default made the pane feel hung.

Rendered images are cached on disk, so they accumulate across refreshes *and* across sessions. Rendering one re-anchors the view where you were reading rather than snapping you back to the top.

Since a refresh renders no images, it is already a fast, text-only validation pass — the right mode when you are fixing comment syntax rather than looking at pictures.

**A−** / **A+** change the pane's text size, and it is remembered.

**Folder ▸ Preview As If In Folder…** previews the file as though it already lived in another folder — the `.openscad_docsgen_rc` above it, the folder its examples run in and its sibling files for cross-links all come from where a file sits, so a file written elsewhere, or not yet saved, would otherwise preview wrongly. The status line says *As if in …* while it is set, and the choice is remembered per file. **Use the File's Own Folder** turns it off.

Three things the pane does that a browser would do for you, and Qt will not:

- **LaTeX math becomes Unicode** where Unicode can express it (superscripts, roots, Greek, the common operators). Anything it cannot set faithfully is left as raw LaTeX rather than silently mangled — you can decode `\frac{a}{b}`, but not a formula that quietly lost its numerator. `$fn`, `$fa` and `$fs` are *not* treated as math, so "Uses $fn/$fa/$fs to control the number of facets" reads correctly here even though the published wiki renders it as an equation.
- **Remote images become labelled links** that open in your browser. QTextBrowser does no network fetching, and offering to "render" an image with no Example behind it would be a lie.
- **Table spacing collapses** the way HTML would collapse it, so argument tables don't come out with docsgen's column padding still in them.

### Editing a library from a checkout

A library's examples include the library **by name** — BOSL2's say `include <BOSL2/std.scad>`. That name normally resolves to your *installed* copy, so previewing docs from a clone, a worktree or a PR review checkout would render every example against the installed library instead of the one in front of you. Nothing would report it. The examples render; they just render the wrong code.

BelfrySCAD detects this and redirects the name to the checkout. The status line says so — *"Examples resolve BOSL2 to this folder."* — and stays quiet when no redirect was needed.

This covers the Docs pane, `--docsgen`, `--mdimggen`, `--test` and the [Testing pane](Testing-and-Coverage) alike. The redirect lasts for the one script being run, so an ordinary model in another tab still gets your installed libraries.

---

## `belfryscad --docsgen`

```
belfryscad --docsgen [options] file.scad ...
```

Takes over the rest of the command line; `belfryscad --docsgen -h` lists everything.

```
Parsing...
  widget.scad
Writing out/widget.scad.md...
  widget.png... NEW
  widget_2.png... NEW
```

Errors name the file and the line:

```
!! ERROR at bad.scad:4: Must declare File or LibFile block before declaring block: "Bogus"
WARNING: Errors encountered.
```

**Exit code is 0 on a clean run and 255 if anything errored** — upstream's own convention, kept so an existing build script reads it correctly.

| Option | |
|---|---|
| `-D DIR`, `--docs-dir DIR` | Where to write. Default `docs`, or the rc file's `DocsDirectory`. **Given explicitly, this wins over the rc** |
| `-m`, `--gen-files` | Generate a document per source file |
| `-i`, `--gen-index` | Generate `AlphaIndex.md` |
| `-I`, `--gen-topics` | Generate `Topics.md` |
| `-t`, `--gen-toc` | Generate `TOC.md` |
| `-g`, `--gen-glossary` | Generate `Glossary.md` |
| `-c`, `--gen-cheat` | Generate `CheatSheet.md` from the Usage lines |
| `-s`, `--gen_sidebar` | Generate `_Sidebar.md` |
| `-n`, `--no-images` | Skip image generation |
| `-T`, `--test-only` | Run the scripts but generate no images |
| `-f`, `--force` | Regenerate images that are already up to date |
| `-S`, `--strict` | Require File/LibFile and Section headers |
| `-P NAME`, `--project-name NAME` | The project name shown in titles |
| `-p PROFILE`, `--target-profile PROFILE` | `githubwiki` (default) or `wiki` |
| `-r`, `--report` | Write every warning and error to `docsgen_report.json` |
| `-q` / `-v` | Quieter / more verbose progress |
| `-d`, `--dump-tree` | Dump the documentation tree, for debugging |

`-a`/`--png-animation` and `-e`/`--enabled_features` are accepted and ignored — animations are always APNG here, and there are no optional evaluator features to switch on.

**`-D` beats the rc file.** Worth knowing, because the alternative bit hard once: the rc is re-read per file, so a `-D /tmp/out` run inside a library checkout used to write the first file where you asked and every file after it into the library's real docs tree.

---

## `belfryscad --mdimggen`

Renders the ` ```openscad ` code blocks in markdown files to images — BOSL2 builds its tutorials this way.

```
belfryscad --mdimggen [options] tutorial.md ...
```

| Option | |
|---|---|
| `-D DIR`, `--docs-dir DIR` | Where to write the generated markdown |
| `-I DIR`, `--image_root DIR` | Where to put the images |
| `-P PREFIX`, `--file-prefix PREFIX` | Prefix for each output markdown file |
| `-C NAME`, `--colorscheme NAME` | Colour scheme to render with, e.g. `Tomorrow` |
| `-T`, `--test-only` | Run the scripts, generate no images |
| `-f`, `--force` | Regenerate everything |
| `-v` | Verbose progress |

The output directory must already exist — in practice it is a checked-out wiki repo. That is upstream's behaviour, kept.

---

## Comment block syntax

A documentation comment is a run of `//` lines. A block is `// Name: value`, and its body is the more-indented `//` lines under it.

```openscad
// LibFile: widget.scad
//   A demonstration library.
// Includes:
//   include <widget.scad>

// Section: Widgets

// Module: widget()
// Synopsis: Makes a widget.
// Topics: Shapes
// Usage:
//   widget(size, [hole]);
// Description:
//   Makes a widget of the given size, with an optional hole.
// Arguments:
//   size = The width of the widget.
//   hole = Diameter of the hole. Default: 0
// Example: A plain widget
//   widget(20);
// Example: One with a hole
//   widget(20, hole=6);
module widget(size, hole=0) { ... }
```

The block names the parser knows: **File**, **LibFile**, **Includes**, **CommonCode**, **Section**, **Subsection**, **Module**, **Function**, **Constant**, **Synopsis**, **Topics**, **See Also**, **Usage**, **Description**, **Arguments**, **Example** / **Examples**, **Figure** / **Figures**, and **DefineHeader** for declaring your own.

The full specification is [openscad_docsgen's own documentation](https://github.com/BelfrySCAD/openscad_docsgen) — BelfrySCAD implements it, it does not extend it.

### Example metadata

`// Example(Big,Spin,VPD=400): caption` — the same modifiers upstream accepts:

| | |
|---|---|
| Size | `Small` `Med` `Big` `Huge` `Size=WxH` |
| Kind | `2D` `3D` `Edges` `NoAxes` `NoScales` `Perspective` |
| Motion | `Spin` `FlatSpin` `XSpin` `YSpin` `Anim`, with `Frames=` `FPS=` `FrameMS=` |
| Camera | `VPT=` `VPR=` `VPD=` `VPF=` |
| Other | `ColorScheme=` `ScriptUnder` `NORENDER` |

**Animations are APNG, never GIF.** Frame 0 is an ordinary PNG, so a viewer without APNG support still shows a still image.

### A doc comment inside `/* ... */` is not documentation

Commenting a chunk of a library out with a block comment used to leave every `// Function:` inside it still documented, still validated, and still rendering images — the parser recognised doc comments by the leading `//` and had no idea block comments existed. BelfrySCAD blanks block comments before parsing, so commented-out code stays commented out. Line numbers in error messages are unaffected.

Upstream `openscad_docsgen` still has this gap, which is worth knowing if you compare output.

### Where it differs from upstream

Besides block comments above, a handful of deliberate changes, each fixing something upstream gets wrong:

- **Examples see the file they document.** Upstream builds an example's script from the `Includes:` lines alone, so in a library outside BOSL2's own arrangement every example failed with `Ignoring unknown function` for the functions it documents. BelfrySCAD adds `include <the file>` after the `Includes:` lines when they don't already reach it. The Docs pane includes a copy of your live buffer instead, so examples see unsaved edits. A BOSL2 docs build is unchanged by this.
- **Code spans are left alone.** `` `{{r}}` `` keeps its braces instead of being read as a link and reported as an invalid one, so a library can document its own inline syntax.
- **Errors name the line at fault.** An error inside a block's body points at that line; upstream crashed trying to report some of them at all. A `SynTags:` tag the rc file never defines is reported at its line by name, where upstream stops with a bare `KeyError`.

---

## Tips

- Start with `-n` (no images) while you are getting the comment syntax right. It is seconds instead of minutes, and the validation is identical.
- `-S` (strict) is the flag to gate CI on: it requires the File/LibFile and Section headers that make a library's docs navigable, and the 255 exit code does the rest.
- The Docs pane and `--docsgen` share one implementation, so a file that previews clean generates clean. That is the whole point of vendoring the parser nearly unchanged.
- Working on a library outside your libraries folder is supported and needs no configuration — but do check the status line says it redirected, if the examples look suspiciously unchanged.
