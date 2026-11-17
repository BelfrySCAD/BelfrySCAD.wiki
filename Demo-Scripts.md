# Demo Scripts

A demo script types code into the editor at a steady pace and drives the 3D view, for a live demo or a screen recording. You never have to type in front of an audience, and every take of a recording comes out the same.

**File ▸ Play Demo Script…** plays one. **File ▸ Record Demo Script** writes one from what you do.

---

## Writing one

A demo script is plain text, usually saved with a `.demo` extension. Each line is one of these:

- **Code:** any line not starting with `@` is typed into the editor, followed by a newline.
- **A directive:** a line starting with `@`. It may end in a `//` comment.
- **Code starting with `@`:** write `@@` to type a line that begins with `@`.
- **A blank line** types nothing, so you can space a script out to read it. To type an empty line, write `@enter`.

```
@new
@rate 12                // characters per second
include <BOSL2/std.scad>
@enter
cuboid([30, 20, 10], rounding=2);
@preview
@pause key              // wait for the presenter
@rotate 30 20 over 1.5s
@zoom 2 over 1s
```

| Directive | Does |
|---|---|
| `@enter` | types a Return |
| `@new` | opens a new tab to type into |
| `@open parts/gear.scad` | opens a file, or switches to its tab if it is already open. See [Opening files](#opening-files) |
| `@close` | closes the tab in front, without asking to save. A tab with unsaved edits of your own, made before the demo reached it, is left open instead, so a demo never throws away your work |
| `@export out/part.stl` | makes a Render if what's on screen is a Preview, then exports it, in the format the name gives, with the options you used last for that format. See [Opening files](#opening-files) |
| `@show customizer` / `@hide console` | shows or hides a docked pane: `editor`, `console`, `customizer`, `debugger`, `animate`, `ai`, `testing`, `docs` or `colors` |
| `@show edges` / `@hide axes` | turns a View-menu display on or off: `edges`, `axes` or `crosshairs` (⌘1, ⌘2, ⌘3) |
| `@show customizer 300` | shows the pane 300 pixels wide (high, for a pane docked at the top or bottom). It can't grow past the room the rest of the window leaves |
| `@mainwin size 1280 800` | resizes the main window, for a recording at a set size |
| `@mainwin position 100 100` | moves the main window |
| `@scroll customizer 40%` | scrolls a pane 40% of the way down; `end` is the bottom (`over 1s` sets how long) |
| `@set width 30` | sets a Customizer parameter, as moving its control would: the control moves, the code changes, and the preview follows if Automatic update is on. The value is written as in the code: `30`, `true`, `"text"`, `[1, 2, 3]` |
| `@tab 2` | switches to the second tab. A tab that doesn't exist is reported on the console and skipped |
| `@rate 8` | typing speed in characters per second, from that line on (default 8) |
| `@speed 1.5` | plays everything after it 1.5 times as fast: typing, pauses and camera moves |
| `@type TEXT` | types TEXT exactly as written, spaces and `//` included, with no newline after it |
| `@goto 3 5` | moves the cursor to line 3, column 5 |
| `@goto start` / `@goto end` | moves the cursor to the start or end of the text |
| `@delete 4` | deletes the 4 characters after the cursor, one at a time |
| `@remove 3 rounding=2, ` | deletes the first `rounding=2, ` on line 3, one character at a time, and leaves the cursor there, ready to type its replacement. The text is everything after the line number and its one space, taken exactly as with `@type`, so it may hold spaces and `//`. A line without it is reported on the console and skipped |
| `@scroll 40` | scrolls the editor so line 40 is at the top (`over 1s` sets how long; 0.3 s if left off) |
| `@pause 3` | waits 3 seconds |
| `@pause key` | waits until you press Space (or a presenter remote's "next") |
| `@preview` / `@render` | runs Preview (F5) or Render (F6), and waits until the result is on screen |
| `@view front` | goes to a View-menu view: `top`, `bottom`, `left`, `right`, `front`, `back`, `iso`, `all` or `center`. `@view top over 2s` swings there at that pace (`all` and `center` glide rather than cut) |
| `@rotate 30 20 over 1.5s` | swings the camera to azimuth 30, elevation 20 (1 s if `over` is left off) |
| `@zoom 1.5 over 1s` | zooms in 1.5 times; below 1 zooms out (0.5 s if `over` is left off) |
| `@zoom 2 at 10 0 5` | zooms, ending centred on the point [10, 0, 5] |

The whole script is checked before anything plays. A line it can't read is reported on the console by its line number, and nothing runs.

Text is inserted directly, not as key presses, so auto-indent and bracket closing never change what the script types.

### Opening files

`@open` takes a path relative to the folder the demo script is in, such as `@open gear.scad` or `@open parts/gear.scad`. Quotes around the name are optional, and spaces in it are fine.

The file has to be inside the script's folder or a folder within it. Absolute paths, `~`, and paths that lead out of the folder (with `..` or through a link) are refused. That way a demo script someone sends you can only open files that came with it, never put another file of yours on screen. A refused or missing file stops the demo with a message on the console.

`@export` follows the same rules, and the name must also end in a format Export writes, such as `.stl` or `.3mf`, in a folder that already exists. So a demo can only write model files beside itself, and can never overwrite a `.scad`. An existing file of that name is replaced. A refused export is reported on the console, and the demo carries on.

A recording that hasn't been saved yet opens and exports files in the folder it was recorded in.

---

## Playing one

**File ▸ Play Demo Script…** asks for a script and plays it into the tab in front, at the cursor. If the tab in front is itself a demo script (a recording, or an open `.demo` file), it plays that one, unsaved edits included, without asking. In that case it never types into the script itself: it starts on the script's opening `@new` or `@tab`, or in a new tab if there is neither.

While a demo plays:

| Key | |
|---|---|
| Space, PageDown, → | pause and resume, wherever the demo is, mid-word or mid-camera move. Also continues a `@pause key` |
| ↑ / ↓ | faster or slower, by a quarter each press, between 0.25× and 4×. The speed shows in the status bar |
| Esc | stops the demo, keeping what it typed |

A presenter remote works as a clicker: its "next" button is PageDown or →. The demo owns the keyboard while it plays, so every other plain key is ignored, menu shortcuts included. A remote's other buttons, F5 for "start slideshow" or B for a black screen, change nothing. Keys with ⌘, Ctrl or Alt still work, so you can always quit.

---

## Recording one

Choose **File ▸ Record Demo Script**, work as usual, then choose it again to stop. The script opens in a new tab named `demo.demo`, ready to tidy up and play. **Save As…** on it keeps the `.demo` name.

Recording starts in the tab in front, and the script begins with a `@tab` naming it, so playing it back types into that same tab, then `@mainwin` lines giving the window's size and position, so it plays back at the same size.

It records **what** you did, not how fast you did it:

- **Typing** becomes lines of code, `@enter` for an empty line, `@type`, `@delete` and `@goto`. The demo types at its own `@rate`, however fast or slowly you typed.
- **Moving the cursor** by clicking or with the arrow keys becomes a `@goto`.
- **Scrolling the editor** by hand becomes a `@scroll`. Scrolling that typing or a cursor move caused is left out, since playing those back scrolls the same way.
- **Opening a file** becomes `@open`, with its path relative to the folder of the file in front when you started recording. Save As offers that folder for the script, so the paths stay right.
- **Switching tabs** becomes `@tab`, **File ▸ New** becomes `@new`, **closing a tab** becomes `@close`, **showing or hiding a pane**, or **View ▸ Show Edges, Axes or Crosshairs**, becomes `@show` or `@hide`,  **scrolling a pane** becomes `@scroll` with a percentage, **changing a Customizer control** becomes `@set` (not typing, though the code changes too), and **exporting** becomes `@export`. An export made outside the recording's folder is written with its bare name, and the original path in a comment.
- **Preview and Render** become `@preview` and `@render`.
- **View-menu views** become `@view`.
- **Turning and zooming** the camera become `@rotate` and `@zoom` once the camera has been still for 0.4 s. A zoom toward the pointer also moves the view's centre, which is written as `at X Y Z`.

Cursor moves, scrolls and camera moves are written once they have been still for 0.4 s, so a run of arrow keys or a long drag is one line. Several `@goto` or `@scroll` lines in a row become the last of them, and `@type` lines in a row one.

Panning isn't recorded, since there is no directive to play it back. A pan does show up in the next zoom's `at`, so the view catches up there. Pauses are never recorded either, since how long you stopped while recording is rarely how long the demo should. Add `@pause 2` or `@pause key` where you want them.
