# Code Editor

---

## Find and Replace

**⌘F** opens the find bar in the editor's top-right corner; **⇧⌘F** adds the replace row.

- Plain text or **regex** (`.*` toggle), and a case-sensitivity toggle (`Aa`)
- All matches highlighted pale yellow, the current one orange
- Match counter (`3 of 17`), with ◀ ▶ or ⇧Enter / Enter to navigate
- **Replace** (current match) and **Replace All** — Replace All is one undo step
- A single selected word pre-fills the search field when the bar opens
- Editing the document while the bar is open re-runs the search live
- **Escape** closes and returns focus to the editor

---

## Code folding

Fold markers (`▼` open, `▶` folded) sit in the right side of the line-number gutter. Click one to fold.

Regions come from two sources:

1. **Delimiter pairs** — `{ }`, `( )`, `[ ]` spanning more than one line
2. **Indentation** — any line followed by more-indented lines, which covers function bodies, ternary chains and nested comprehensions that have no braces

---

## Bracket colours

`()`, `[]` and `{}` are coloured by how deeply they nest, so a pair shares a colour and you can see at a glance which closer belongs to which opener.

```
{ callit([3,4,5]); }
^        ^^      ^ ^
0        1 2     2 0
```

Five colours cycle, so depth 5 reuses depth 0's — by then they are far enough apart on screen to be unambiguous.

They are deliberately **not** in spectrum order. Each depth bounces to the far side of the wheel instead of walking along it, so neighbouring levels never look alike:

| depth | colour | | hue | gap to next |
|---|---|---|---|---|
| 0 | `#C4921C` | dark goldenrod | 42° | 144° |
| 1 | `#59CAD7` | cyan | 186° | 144° |
| 2 | `#E65FA2` | rose | 330° | 144° |
| 3 | `#68CD5C` | green | 114° | 144° |
| 4 | `#C3ACFA` | violet (pastel) | 258° | 144° |

The last gap is the wrap from depth 4 back to depth 0, which is just as adjacent as any other pair.

**144° is the ceiling, not a compromise.** A full 180° jump every time cannot close a five-step cycle — five signed steps of 180° sum to an odd multiple of 180°, never a multiple of 360°. 5 × 144° = 720° closes it in exactly two turns round the wheel.

Brackets inside **strings and comments are ignored**, including a `/* … */` that opened lines earlier. Counting them would shift the colour of everything after. A stray closing bracket does not push the depth below zero, so one typo doesn't recolour the rest of the file.

## Indent and column guides

**Indent guides** are faint vertical lines inside each line's leading whitespace, one per indent level. **The column guide** is a single line marking a chosen column (default 80). Both are configurable in [Preferences](Preferences).

Neither ever hides the text cursor — the line breaks around it.

---

## Indentation

| | |
|---|---|
| Tab / ⇧Tab | Indent / undent the line or selection |
| Return | Auto-indent, adding a level after `{`, `[`, `(`, or a line starting with `function` or `module` |
| `}` `]` `)` on a blank line | Removes one indent level |
| Down arrow on the last line | Appends a new empty line and moves to it |

Indent size is a preference and applies to every open tab immediately.

---

## Code completion

The completion popup appears after two identifier characters and lists:

- 95 built-in names — keywords, modules, functions, constants and `$` variables
- every user-defined variable, function and module from the last successful render

So completion of your own names becomes available once the file has rendered at least once.

Enter or Tab accepts, Escape dismisses. Tab only indents while the popup is closed.

---

## Go to Definition

Right-click any identifier and choose **Go to Definition of 'name'**.

Lookup order is variable → function → module. If the definition lives in another file, that file opens in a tab (or the existing tab is focused) and scrolls to the line with context above and below.

This requires a successful render first, since it uses the scope table built during evaluation. If you haven't rendered, the console says so.

**Library files open read-only** — following a definition into BOSL2 can't accidentally modify it. The tab is marked `(ro)`. Use **Edit ▸ Read Only** to unlock a tab if you really are developing the library.

---

## Right-click menu

The editor's context menu adapts to what is under the cursor.

### Always

- **Go to Definition of 'name'** (for any identifier, including `$`-prefixed ones)

### On a numeric literal

- **View as…** — List, VNF, Grid, Path, Region
- **Edit as…** — Path, Grid, Matrix, Affine, VNF, Region

These are **lexical** — they read the literal straight out of the source text, so they work with no render and no debug session. Each shape is matched independently, so clicking inside a grid row offers both *Edit as Path* (the row) and *Edit as Grid* (the whole structure).

An **Edit as…** dialog edits a copy with a live 3D preview; **Save** writes back to that exact span and triggers a render, **Cancel** discards. While it is open the source is locked read-only so the span can't move underneath it. See [Data Viewers](Data-Viewers).

### While the debugger is paused

- **`Variable: x`** and **`Value: …`** — greyed-out headers showing the value under the cursor
- **Print 'x' to Console**
- **View 'x'…** — opens a data viewer, for values whose type supports one

Available names come from the innermost stack frame — locals, globals, constants and `$` specials. `$`-prefixed names are matched correctly even though the platform's word selection would exclude the `$`.

### Selection

- **Reformat Selection** — pretty-prints the selected OpenSCAD source. Only offered when the selection parses.

  Indentation is normalised, and `a,b` becomes `a, b` between arguments and vector elements. Everything else is left as you wrote it: numbers keep their exact spelling (`1.500` and `1e3` are not rewritten), and a list you deliberately wrapped across lines, or one with a comment inside it, is not collapsed onto one line.

---

## Breakpoints

Click the line-number gutter to toggle a breakpoint. They can be added or removed **while a debug session is paused** and take effect immediately — useful for catching the next iteration of a loop you have already entered.

For a conditional stop, put [`breakpoint(cond)`](Language-Other-Modules#breakpoint) in the source instead.

---

## Undo and Redo

Everything routes through one undo stack per window: typing, gizmo drags in the viewport, **Edit as…** saves, AI-proposed edits, and Customizer writes. So ⌘Z takes back a gizmo drag exactly as it takes back a keystroke.

Editable data-viewer dialogs keep their **own** undo stack while open, scoped to that dialog. A continuous gesture — dragging a vertex, or a keyboard nudge — collapses into one undo step rather than one per frame.

---

## Error display

Parse errors get a squiggly underline at the error position and a message in the [Console](User-Interface#console) with file, line and column.

The parser is strict: a file either parses completely or not at all. While the source is invalid, the viewport keeps showing the last good render rather than going blank.

---

## Syntax highlighting

Keywords, types, numbers, strings and comments are coloured. Multi-line `/* */` comments highlight correctly across lines.

---

## Word wrap and read-only

Both are checkable **Edit** menu items. Word wrap is a global preference; Read Only is per-tab and reflects whether the file is a library file.
