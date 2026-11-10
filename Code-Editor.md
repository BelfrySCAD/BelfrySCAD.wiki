# Code Editor

![The code editor](images/code-editor.png)

Syntax highlighting, indent guides inside the leading whitespace, a column
guide, and fold markers in the gutter beside every foldable block.

---

## Split editor

To see two parts of one file at once, use **View ▸ Split Editor Right** (⌘\\) or **Split Editor Below** (⇧⌘\\). Both are also in the editor's right-click menu. Either one opens another view of the same file beside or below the one you're working in. Each tab keeps its own splits.

- **Nesting:** a split can be split again in either direction, so any layout works. Drag the dividers to resize, down to a few lines or about 30 columns.
- **Edits:** typing in any split changes the file, and every split shows the change straight away.
- **Per split:** each split has its own caret, scroll position, folds and word-wrap width. Menu commands, Find and Undo act on the split you're in, and typing in two splits makes two undo steps.
- **Same in every split:** syntax colouring, Find matches, error highlights, coverage colouring and the code picked out by a viewport selection. So are bookmarks and breakpoints; click any split's gutter to add or remove a breakpoint.
- **Debugger:** every split shows the paused line, but only the split you last worked in scrolls to it. A split you've parked elsewhere for reference stays where it is.
- **Closing:** **View ▸ Close Editor Split**, or **Close Editor Split** on a split's right-click menu, closes the split you're in. The tab's original view can't be closed. Splits aren't saved when you quit.

---

## Find and Replace

![Find and Replace](images/find-replace.png)

**⌘F** opens the find bar in the editor's top-right corner; **⇧⌘F** adds the replace row.

- Plain text or **regex** (`.*` toggle), a case-sensitivity toggle (`Aa`), and **Match Whole Word** (`ab` with a rule under it) — so searching `cube` matches `cube(4);` but not `rounded_cube` or `cube_size`
- All matches highlighted pale yellow, the current one orange
- Match counter (`3 of 17`), with ◀ ▶ or ⇧Enter / Enter to navigate
- **Replace** (current match) and **Replace All** — Replace All is one undo step
- A single selected word pre-fills the search field when the bar opens
- Editing the document while the bar is open re-runs the search live — the highlights follow your edit, but the cursor stays where you are typing. (It used to jump to and *select* the next match, so the next keystroke replaced it: typing a word with the bar open could silently overwrite a different occurrence per letter.)
- **Escape** closes and returns focus to the editor

---

## Code folding

Fold markers (`▼` open, `▶` folded) sit in the right side of the line-number gutter. Click one to fold.

Two commands do the same from the keyboard or a menu, in **Edit** and on the editor's right-click menu:

- **Fold/Unfold** folds or unfolds the innermost block around the cursor's line (from the right-click menu, the line you clicked).
- **Fold/Unfold All**, as in OpenSCAD: if the first top-level block is open, it folds every top-level block; otherwise it unfolds everything.

Neither has a key by default, as in OpenSCAD; give them one in [Preferences ▸ Keyboard](Preferences#keyboard-tab). If folding hides the line the cursor is on, the cursor moves to the fold's first line.

Regions come from two sources:

1. **Delimiter pairs** — `{ }`, `( )`, `[ ]` spanning more than one line
2. **Indentation** — any line followed by more-indented lines, which covers function bodies, ternary chains and nested comprehensions that have no braces

---

## Bracket colors

`()`, `[]` and `{}` are colored by how deeply they nest, so a pair shares a color and you can see at a glance which closer belongs to which opener.

```
{ callit([3,4,5]); }
^        ^^      ^ ^
0        1 2     2 0
```

Five colors cycle, so depth 5 reuses depth 0's — by then they are far enough apart on screen to be unambiguous.

They are deliberately **not** in spectrum order. Each depth bounces to the far side of the wheel instead of walking along it, so neighboring levels never look alike:

| depth | color | | hue | gap to next |
|---|---|---|---|---|
| 0 | `#C4921C` | dark goldenrod | 42° | 108° |
| 1 | `#59D798` | spring green | 150° | 108° |
| 2 | `#C3ACFA` | violet (pastel) | 258° | 163° |
| 3 | `#8BCD5C` | green | 95° | 110° |
| 4 | `#54A5DE` | blue | 205° | 163° |

The last gap is the wrap from depth 4 back to depth 0, which is just as adjacent as any other pair.

**There is no pink or magenta in the set, on purpose.** Those read as red-adjacent next to the red used for [unmatched brackets](#unmatched-brackets), even when they sit a long way round the wheel from it — a rose at 330° and then an orchid at 310° both had to go. Every color but the goldenrod is now at least 95° away from that red, and the goldenrod is dark and yellow-side enough that it never gets confused for it.

Giving up that third of the wheel is why the gaps are uneven. An even five-way split would put some color within 36° of red however it was rotated, so the ring trades a uniform 144° for 108°–163°.

Brackets inside **strings and comments are ignored**, including a `/* … */` that opened lines earlier. Counting them would shift the color of everything after. A stray closing bracket does not push the depth below zero, so one typo doesn't recolor the rest of the file.

## Unmatched brackets

Any bracket without a partner is shown in **bold red** rather than a depth color — an opener that is never closed, and equally a closer that closes nothing:

```
module m() {
            ^ red — nothing closes it
    cube(1);
```

```
    cube(1);
}
^ red — nothing opened it
```

The mark is on the bracket that is actually missing its partner, not merely on the innermost one that happens to be open. Whether a bracket is unmatched depends on the whole file — its closer might be a thousand lines down — so the editor re-checks the entire document as you type, and the red appears and clears live.

Brackets that *do* pair keep their normal depth colors, including ones nested inside an unmatched opener.

### Crossed brackets

Brackets that overlap instead of nesting are all flagged:

```
( [ { ] ) }
^ ^ ^ ^ ^ ^   every one
```

The `]` here closes a `[` that was opened *before* the `{`, so the two spans cross rather than nest. Once that has happened there is no honest answer to which open bracket the `]` should have closed — so everything still open is marked along with it.

That is why all six go red rather than just the obviously-wrong ones: without it, the `{` and `}` would quietly pair up around the wreckage and look fine.

Whatever follows the damage is judged on its own merits, so one crossing does not turn the rest of the file red.

## Indent and column guides

**Indent guides** are faint vertical lines inside each line's leading whitespace, one per indent level. **Column guides** mark chosen columns — one by default (80), but you can have several: type them comma-separated in [Preferences](Preferences), such as `67, 100` to keep an eye on code width and prose width at once. Both are configurable in [Preferences](Preferences).

Neither ever hides the text cursor — the line breaks around it.

Both follow the light/dark theme, and are deliberately kept at the same low contrast in either — a hint of structure, not lines competing with the code.

---

## Indentation

| | |
|---|---|
| Tab | With lines selected, indent them to the next indent stop. With nothing selected, insert spaces up to the next stop **from the cursor's column** — it types, it does not move the line |
| ⇧Tab | Undent the line or selection to the previous indent stop, selection or not |
| Return | Keeps the line's indent exactly as written, adding one level if the line leaves any bracket unclosed |
| Backspace in leading whitespace | Back to the previous indent stop |
| `}` `]` `)` on a blank line | Lines up with the line that opened its block. With nothing for it to close, back to the previous indent stop |
| Down arrow on the last line | Appends a new empty line and moves to it |

Indent size is a preference and applies to every open tab immediately.

Tab and ⇧Tab are **Edit ▸ Indent** and **Edit ▸ Undent**'s keys, and the editor follows those bindings. Move Indent to another key in [Preferences ▸ Keyboard](Preferences#keyboard-tab) and Tab only types; move Undent and ⇧Tab does nothing; give Tab or ⇧Tab to another command and it runs that command in the editor too.

### Indent with tabs

Indentation is measured in **columns**, with a tab reaching the next indent stop, so a file indented with tabs and one indented with spaces behave the same. Turn on **Indent with tabs** in [Preferences ▸ Editor](Preferences#editor-tab) and Tab, Indent, Return and templates write a tab character per level, and a Tab typed mid-line is a real tab, so aligned trailing comments stay aligned as the code before them grows.

In either mode, an existing indent is kept as written: Return copies it, and Indent and Undent rewrite only the lines they change. Backspace takes a whole level only from a run of spaces; a tab goes one at a time.

### Everything moves to a stop, not by a fixed amount

A line indented by a number of spaces that is *not* a multiple of the indent size has extra spaces past the last stop. Those come off one at a time; a whole level only ever moves from one stop to the next. With an indent size of 4:

```
        cube(1);     ⇧Tab → 4      Tab → 12
      cube(1);       ⇧Tab → 4      Tab → 8     (6 is off the grid)
```

(The `Tab` column is what a **selected** line does; with nothing selected Tab types spaces at the cursor instead, to the next stop from the cursor's own column.)

Backspace inside the leading whitespace works the same way, so an off-grid line snaps onto the grid rather than staying off it:

```
7 → 6 → 5 → 4 → 0
```

### Return indents on unclosed brackets

Return adds **one** level — one, however many are open — when the line leaves a bracket unclosed at the cursor:

```openscad
module foo() {        // indents
foo(a,                // indents — broken mid-call
x = [1, 2,            // indents
} else {              // indents — the } closes an earlier line, the { opens
});                   // does not — closes only
function f(x) = 1;    // does not — complete statement
s = "a { brace";      // does not — not a real bracket
```

Brackets inside strings and comments do not count.

---

## Auto-closing brackets and quotes

Off by default. Turn on **Typing a bracket or quote adds its closer** in [Preferences ▸ Editor](Preferences#editor-tab) and it behaves as VS Code does:

- `(`, `[`, `{` and `"` add their closer only before whitespace, the end of the line or another closer — never inside a comment or a string, and a quote never right after a word.
- Typing the closer it added steps over it. A closer you typed yourself is never swallowed.
- Backspace between a pair it added deletes both.
- Return between brackets puts the closer on its own line, with an indented line between.
- An opener typed over a selection wraps the selection in the pair.

---

## Commenting

| | |
|---|---|
| **Edit ▸ Toggle Comment** (⌘/) | Removes the comments if every line is already commented, otherwise comments them all |
| **Edit ▸ Comment** (no key) | Only ever adds |
| **Edit ▸ Uncomment** (⇧⌘/) | Only ever removes |

These follow VS Code's rules. Commenting puts `// ` at the selection's smallest indent, so the comment markers line up. Uncommenting removes one `//`, and the space after it, from each line — `//// x` becomes `// x`. Blank lines are left alone unless every line is blank, and a selection that ends at the very start of a line does not include that line. The edited lines stay selected, so you can toggle again.

Two preferences on the [Editor tab](Preferences#editor-tab), both on by default, adjust it: **Comment adds a space after //** and **Comment leaves blank lines alone**.

---

## Down arrow at the end of the file

By default the cursor stops at the last line, as it does in other editors.

If you would rather Down keep going and add a line — the old behavior — turn on **Down arrow at the last line adds a new line** in [Preferences ▸ Editor](Preferences#editor-tab). Selecting with ⇧Down always stops at the end either way; extending a selection never changes the document.

---

## Code completion

The completion popup appears after two identifier characters and lists:

- the built-in names — keywords, modules, functions, constants and `$` variables
- every user-defined variable, function and module from the last successful render

So completion of your own names becomes available once the file has rendered at least once.

Enter or Tab accepts, Escape dismisses. Tab only indents while the popup is closed. Accepting a module or function name also types its `(`.

### Argument hints

Typing `(` after a module or function name shows its argument list under the `(`, such as `cube(size=1, center=false)`. It stays up while you type the arguments, and goes when the cursor leaves the call — past its `)` or before its `(` — or on Escape, or when the editor loses focus. Built-ins (including `profile_time`) have their signatures written in; for your own modules and functions, and those reached through `include`/`use`, the declaration is read from its file, so you see exactly what the author wrote, defaults included. Those need a successful render first, as completion does. An unknown name shows nothing.

---

## Go to Definition

Right-click any identifier and choose **Go to Definition of 'name'**.

Lookup order is variable → function → module. If the definition lives in another file, that file opens in a tab (or the existing tab is focused) and scrolls to the line with context above and below.

This requires a successful render first, since it uses the scope table built during evaluation. If you haven't rendered, the console says so.

**Library files open read-only** — following a definition into BOSL2 can't accidentally modify it. The tab is marked `(ro)`. Use **Edit ▸ Read Only** to unlock a tab if you really are developing the library.

---

## Right-click menu

![The editor's right-click menu](images/editor-menu.png)

The editor's context menu adapts to what is under the cursor.

### On an `include` or `use` line

- **Open "file"** — first in the menu, opens the included file in a tab. See [Opening an included file](#opening-an-included-file).

### Always

- **Use Library…** — opens the [library picker](Libraries#using-an-installed-library) to insert an `include`/`use` line. Not offered on a read-only library file, which there is nothing to insert into.
- **Insert Template…** — a list of named snippets, opened where you clicked, and inserted there (or in place of the selection, if you clicked inside it). See [Templates](#templates). Not offered on a read-only file.
- **Go to Definition of 'name'** (for any identifier, including `$`-prefixed ones). For a built-in such as `cube` or `$fn`, which has no definition to jump to, this is **OpenSCAD Manual for module 'cube'…** instead, opening that entry of the OpenSCAD manual in your browser.
- **Edit Parameter 'name'…** — when the name is a [Customizer](Customizer) parameter, opens its definition for editing.

On a read-only file a grayed **Read Only Buffer** line marks where the editing items would have been.

### In a script that includes BOSL2

- **BOSL2 Documentation for 'name'…** — opens that function, module or constant's page in [the BOSL2 wiki](https://github.com/BelfrySCAD/BOSL2/wiki), scrolled to its own entry, in your browser. The wiki's rendered example images are most of what makes those pages worth reading, which is why this leaves the app rather than showing the text inline.

  The name index is fetched once and cached for a week, so the first lookup after an update pauses for a moment and the rest are instant. A name BOSL2 does not document says so rather than opening a page that isn't there. The item only appears in scripts with an `include <BOSL2/…>` or `use <BOSL2/…>` line — in a plain OpenSCAD script it would lead nowhere.

### On a color

- **Choose Color…** — on a color name, hex string or 0..1 vector: the Color List's table with your own palettes, a hex field and the system color panel. See [Colors](Colors#choosing-a-color).

### On a `font=` argument

- **Choose Font…** — a font picker with a family list, that family's own styles, and a preview you type into. See [Fonts](Fonts#choosing-a-font).

### On a value <a name="adjust-value"></a>

- **Adjust Value…** — arms the number or expression under the cursor for ↑/↓ stepping, right there in the editor.

  ![Adjusting a value](images/adjust-value.png)

  The `2` is armed, and the status bar names the value, the step sizes and the way out.

  This reaches what a gizmo cannot: a `$fn`, a wall thickness, a `left(wall/2)` whose argument is not a literal at all. The status bar says what is armed and how big a step is; **Escape**, or a click anywhere, ends it.

  | | length | angle |
  |---|---|---|
  | ↑ / ↓ | 1 | 15° |
  | **⇧** | 10 | 90° |
  | **⌘** | 0.1 | 1° |

  It knows an angle from a length by the call it sits in — `rotate`, `rot`, `xrot`, `yrot`, `zrot` — or by the argument's name, which is what makes `rotate_extrude(angle=90)` and `linear_extrude(twist=90)` step in degrees too.

  What counts as "the value" is what you would expect, and each rule is there because the obvious alternative is wrong:

  | In | Click on | Adjusts |
  |---|---|---|
  | `translate([1, 2, 3])` | the `2` | just the `2` |
  | `translate([1, 2, 3])` | a comma or a bracket | the whole vector |
  | `left(wall/2)` | anywhere in it | `wall/2` → `wall/2 + 1` |
  | `rotate_extrude(angle=90)` | the name, the `=` or the value | the `90` |
  | `f(a == b)` | anywhere | `a == b` — a comparison is not an argument |

  **An expression grows a delta rather than being replaced**, so a nudged `left(wall/2 + 1)` still tracks `wall`. Holding the key is a single undo step, and the re-render waits until you stop.

### On a comment

- **Reflow Comment…** — rewraps a comment block to a column you are asked for, repeating each line's own prefix. See [Reflowing a comment](#reflowing-a-comment) below.

### On a literal

- **View as…** — Object, List, VNF, VNF Tile, Grid, Heightfield, Path, Region
- **Edit as…** — Object, Path, Grid, Heightfield, Matrix, Affine Transform, VNF, VNF Tile, Region, Turtle Path, 3D Turtle Path

These are **lexical** — they read the literal straight out of the source text, so they work with no render and no debug session. Each shape is matched independently, so clicking inside a grid row offers both *Edit as Path* (the row) and *Edit as Grid* (the whole structure). Comments inside a literal, such as a commented-out point or turtle command, are ignored when reading it — but Save rewrites the whole literal, so they are not kept.

An **Edit as…** dialog edits a copy with a live 3D preview; **Save** writes back to that exact span and previews, **Cancel** discards. While it is open the source is locked read-only so the span can't move underneath it. See [Data Viewers](Data-Viewers).

### Creating a shape

- **New ▸ Object / 2D Path / 3D Path / Region / Turtle Path / 3D Turtle Path / Grid / Heightfield / Matrix / Affine Transform / VNF / VNF Tile** — opens that editor on a new value and writes the result in. Offered on every file you can edit.

Draw the path or type the matrix in the dialog rather than working out the literal's punctuation by hand. A 2D path, a 3D path or a region starts **empty**: right-click off the path and choose **Add Vertex** to add a point where you clicked. The other shapes start from the smallest value of their kind.

Where the result goes depends on the line you right-clicked:

- On an assignment with **no value yet** — `foo =`, with or without the `;` — Save replaces the **whole line**, so the indent, the `=` spacing and the terminating `;` come out consistent however the half-typed line was left. (`foo =` is a syntax error, so this works from the text of the line, not from a render.)
- Anywhere else, the value is inserted where you clicked.

Either way it is one undo step, and a preview.

### While the debugger is paused

- **`Variable: x`** and **`Value: …`** — grayed-out headers showing the value under the cursor
- **Print 'x' to Console**
- **View 'x' as…** — opens a data viewer, for values whose type supports one

Available names come from the innermost stack frame — locals, globals, constants and `$` specials. `$`-prefixed names are matched correctly even though the platform's word selection would exclude the `$`.

### Selection

- **Reformat Selection ▸ Compact / Default / Expanded** — pretty-prints the selected OpenSCAD source with the profile you pick. Only offered when the selection parses.

  ![Reformat Selection](images/reformat-profiles.png)

  Indentation and brace placement are normalized (K&R, in every profile), and `a,b` becomes `a, b` between arguments and vector elements. Numbers keep their exact spelling — `1.500` and `1e3` are not rewritten.

  **How much vertical space it may spend is the profile's business**, picked from the submenu for that one reformat:

  | | Compact | Default | Expanded |
  |---|---|---|---|
  | `let(a=1) cube(a);` broken across lines | no | yes | yes |
  | Argument lists wrapped | only when too long | only when too long | always |
  | …one argument per line | no | no | yes |
  | Runs of blank lines collapsed | yes | yes | no |

  Wrapping measures against your **rightmost [column guide](#indent-and-column-guides)**, so the formatter and the line you are eyeing agree.

  **Default is BOSL2's own house style** for a function that does not fit: the body on its own indented line, each leading `assert()` on a line, and a ternary chain broken after each `:`.

  ```openscad
  function substr_match(str, start, pattern) =
      assert(_is_liststr(str), "str must be a string or list")
      len(str)-start < len(pattern) ? false :
      _substr_match_recurse(str, start, pattern, len(pattern));
  ```

  Any profile can reformat any other's output, so the submenu is not a one-way door — an argument list one profile broke apart is rejoined before the next one decides afresh.

  **Two things are never rearranged**: a `[...]` you laid out by hand, because the rows of a matrix or a path a point per line are your meaning rather than argument layout; and anything around a comment, because moving a comment changes what it is attached to.

---

## Reflowing a comment

Select the comment lines, right-click, and pick **Reflow Comment…**. It asks which column to wrap to, then rewraps them with each line's own prefix repeated — `//   ` stays `//   `, and an indented comment keeps its indentation.

The dialog opens on your rightmost [column guide](#indent-and-column-guides) and **remembers your answer for the rest of the session**, so working down a file is select-right-click-Enter for each block after the first. Canceling changes nothing, and so does reflowing something already wrapped to that width.

**The selection is the whole input** — what gets rewrapped is exactly what you highlighted, no more. That is what makes this usable on documentation comments:

```openscad
// Description:
//   Makes a widget of the given size, with an optional hole in the middle that goes all the way through.
//   Second body line.
// Arguments:
//   size = The width.
```

Selecting the two `//   ` body lines rewraps those and leaves `// Description:` and `// Arguments:` alone. Nothing is guessed from the prefix: a docsgen `//   .` spacer or a markdown table indented into a body is prose only if you say it is, and saying so is selecting it.

Every selected line has to be a whole-line comment. A selection reaching into code is refused, and a trailing comment after code (`cube(1); // why`) is never offered at all — the code before it is not prose.

Two more rules:

- **A long word is never broken.** A URL or a `some_function()` stays on one line even if it overshoots, since splitting either destroys it.
- **A bare `//` line is a paragraph break.** It survives, and the paragraphs either side wrap separately.

**Neither reflowing nor reformatting renders.** Both only move whitespace and
comment text, so the geometry cannot have changed — and a render mid-edit
would report syntax errors in the lines you have not finished writing.

---

## Templates

**Edit ▸ Insert Template…** (Alt+Insert) lists named snippets and inserts the one you pick at the cursor. From the right-click menu, the list opens where you clicked and the template goes in there — or replaces the selection, if you clicked inside it — wherever the cursor happened to be. **Edit ▸ Manage Templates…** adds, edits and deletes them.

The format and folder are OpenSCAD's, so templates written for either work in both: one JSON file per template, `{"key": "for", "content": "for (i = [^~^ : ]) {\n\t\n}"}`, where `key` is the name listed, `^~^` is where the cursor is left, and a tab is one indent level. Yours live in OpenSCAD's user folder (`~/Library/Application Support/OpenSCAD/templates` on macOS, `%LOCALAPPDATA%\OpenSCAD\templates` on Windows, `~/.config/OpenSCAD/templates` on Linux). A few built-ins ship with the app; editing one saves your own copy under the same name, which replaces it.

---

## Opening an included file

**⌘-click** (Ctrl-click on Windows and Linux) on an `include <…>` or `use <…>` statement opens that file in a tab, as OpenSCAD's Ctrl-click does. Right-clicking one puts **Open "file"** first in the menu.

The file is found the way a render finds it: beside the current file first, then in the [library folder](Libraries). A file from the library folder opens read-only, as Go to Definition's do. If the file can't be found, the status bar says so.

---

## Breakpoints

Click the line-number gutter to toggle a breakpoint. They can be added or removed **while a debug session is paused** and take effect immediately — useful for catching the next iteration of a loop you have already entered.

For a conditional stop, put [`breakpoint(cond)`](Language-Other-Modules#breakpoint) in the source instead.

---

## Undo and Redo

**Each tab has its own undo history**, and ⌘Z applies to the tab you are looking at. Undoing past the beginning of one tab's history does nothing; it never reaches into another tab.

Within a tab, everything routes through that one history: typing, gizmo drags in the viewport, **Edit as…** saves, AI-proposed edits, and Customizer writes. So ⌘Z takes back a gizmo drag exactly as it takes back a keystroke.

Editable data-viewer dialogs keep their **own** undo stack while open, scoped to that dialog. A continuous gesture — dragging a vertex, or a keyboard nudge — collapses into one undo step rather than one per frame.

Redo answers to **⇧⌘Z** (⇧Ctrl+Z on Windows and Linux) *and* **Ctrl+Y**, so whichever convention your other tools use works here.

---

## Error display

Parse errors get a squiggly underline at the error position and a message in the [Console](User-Interface#console) with file, line and column.

The parser is strict: a file either parses completely or not at all. While the source is invalid, the viewport keeps showing the last good render rather than going blank.

---

## Dropping files

Drop a file on the window, or paste one copied in Finder or Explorer:

- A `.scad` file opens in a tab.
- A mesh or drawing (`.stl .obj .off .3mf .amf .x3d .wrl .svg .dxf`) inserts an `import("...");` line.
- An image (`.png .jpg .jpeg .gif .bmp`) inserts a `surface(file="...");` line.

Each file gets its own line, above the line you drop on (or the cursor's line, for a drop anywhere else in the window), at that line's indent. The path is relative to the tab's file, as OpenSCAD reads it; it is absolute in an unsaved tab. One drop is one Undo.

---

## Files changed by another program

When another program changes a file you have open, BelfrySCAD reloads it by itself if **Design ▸ Automatic Reload and Preview** is on and the tab has no unsaved edits. Otherwise it asks, once per change: **Reload** or **Keep Mine**. If BelfrySCAD isn't the active app it waits until you come back to it.

---

## Crash backups

As in OpenSCAD, rendering a tab that has **unsaved edits** first writes its text to a backup file named `<name>-backup-XXXXXXXX.scad` (`unsaved-backup-…` for a tab never saved), and the Console says where: `Saved backup file: …`. There is one per tab, rewritten at each render and deleted when the tab or window closes — so a backup only outlives a crash.

| Platform | Backup folder |
|---|---|
| macOS | `~/Library/Application Support/BelfrySCAD/backups` |
| Windows | `BelfrySCAD\backups` under `%LOCALAPPDATA%` |
| Linux | `~/.local/share/BelfrySCAD/backups` |

---

## Syntax highlighting

Keywords, types, numbers, strings and comments are colored. Multi-line `/* */` comments highlight correctly across lines.

---

## Selection

The selection keeps its full color when the editor loses focus — while a right-click menu, the Find bar or a dialog is open — so it doesn't seem to vanish just as you act on it.

---

## Exact text

The editor keeps every character exactly as it was loaded or typed. A non-breaking space (U+00A0) or a U+2028 line separator in a file stays what it is when you save, rather than being turned into a plain space or a newline.

---

## Word wrap and read-only

Both are checkable **Edit** menu items. Word wrap is a global preference; Read Only is per-tab and reflects whether the file is a library file.

With word wrap on, a long line is shown the way OpenSCAD's editor shows one, so it can't be mistaken for two statements:

- **Continuation rows are indented** by one indent step (your indent width), while the line's first row starts in the same column as every other line.
- **A ⏎ marker** sits at the right edge of every row that carries on below.

Wrapping only changes the display. Line numbers, error locations, breakpoints and Go to Line all count source lines, not wrapped rows.
