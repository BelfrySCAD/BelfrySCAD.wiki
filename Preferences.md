# Preferences

**Edit ▸ Preferences…** (⌘, — in the application menu on macOS).

The dialog is **non-modal** and has no OK/Cancel — only **Close**. Every control saves and applies **immediately**, to every open tab and viewport, so you can leave it open and adjust things while looking at the result.

It has five tabs: **Viewport** (selected when it opens), **Editor**, **Render**, **AI** and **Keyboard**.

---

## Editor tab

![The Editor tab](images/preferences-editor.png)

| Setting | Default | |
|---|---|---|
| Font family | `Menlo` | Any monospaced font |
| Font size | `13` | Also ⌘+ / ⌘− in the editor |
| Indent size | `4` | Applies to Tab, auto-indent and indent guides |
| Indent with tabs | off | On, Tab, Indent, Return and templates write a tab character per level, shown as wide as the indent size. Existing indents are kept as written either way. See [Code Editor](Code-Editor#indent-with-tabs) |
| Down arrow at the last line adds a new line | off | Off stops at the end of the file, as other editors do. ⇧Down stops there either way |
| Highlight the current line | on | |
| Leave .scad off tab names | on | The tooltip and dialogs still give the full name. A file with another extension keeps it |
| Comment adds a space after // | on | Uncomment then takes that space off too. See [Code Editor](Code-Editor#commenting) |
| Comment leaves blank lines alone | on | |
| Typing a bracket or quote adds its closer | off | See [Code Editor](Code-Editor#auto-closing-brackets-and-quotes) |
| A file opened from the desktop goes to the running BelfrySCAD as a new tab | on | Off gives each file its own window. Read once at launch |
| Check for a new release when BelfrySCAD starts | on | **Help ▸ Check for Updates…** works either way |
| Show the Welcome window when BelfrySCAD starts without a file | on | **Help ▸ Welcome Screen…** reopens it |
| Reopen the files that were open when BelfrySCAD last quit | off | Only when BelfrySCAD starts without a file to open. The tabs come back in their order with the current one in front, and the Welcome window is not shown. Only the current tab renders (if **Render a file when it is opened** is on). Untitled tabs, and files that have since gone, are skipped. With several windows, the last one closed wins |
| Coverage overlay also tints covered spans green | on | Off marks only what never ran (red). See [Testing and Coverage](Testing-and-Coverage#the-coverage-overlay) |
| Column guide: Show at column | on, `80` | One column, or several separated by commas — `67, 100` draws both |

Word Wrap lives in the **Edit** menu, not here — it's a per-window toggle.

Export options are not here either: they are asked when you export, for the format you chose. See [Exporting](Exporting#export-options).

---

## Viewport tab

| Setting | Default | |
|---|---|---|
| Stereo mode | Cross-eyed Stereo | What **View ▸ Stereo** turns on: Cross-eyed Stereo, Wall-eyed Stereo, Grayscale Anaglyph or Color Anaglyph. **Calibrate Anaglyph Colors…** beside it matches Grayscale Anaglyph's red and cyan to your glasses ([how](Viewport-and-Navigation#display-options)) |
| Eye separation (IPD) | `65.0` mm | Your interpupillary distance |
| Screen distance | `600.0` mm | Eye-to-screen distance |
| Stereo depth scale | `0.75` | Comfort trim |
| Color theme | `Cornfield` | See below |
| Faces cut by `difference()` keep the color of the object they were cut from | off | Off paints a cut face with the *cutting* object's color, or green when it has none, as OpenSCAD does. Toggling it re-renders the current design |
| Orientation | Orientation cube and reference axes | Or just the **Orientation cube** (top-right corner; click a face to look from that side), or just the **Reference axes, as in OpenSCAD** (lower-left corner) |

The stereo settings only matter with **View ▸ Stereo** enabled. Eye separation is computed from your actual physical measurements and your monitor's DPI, rather than a fixed percentage — so the depth reads correctly at your real seating position.

**Stereo depth scale** trims the geometrically exact separation, which can exceed comfortable disparity for objects near the camera. Lower it if stereo makes your eyes work.

---

## Render tab

| Setting | Default | |
|---|---|---|
| Render a file when it is opened | on | Off opens a file without rendering it, so a file that hangs the renderer, or floods the Console, can still be opened and fixed. Press **F5** to preview or **F6** to render. `belfryscad --render FILE` or `--preview FILE` renders the file it opens whatever this says — see [Command Line](Command-Line) |
| Stop rendering after | Never | Stop a render once it has produced this many warnings; nothing is drawn for a render stopped this way |

---

## Color themes

13 built-in themes. They share their names with OpenSCAD's color schemes, so `--colorscheme` and docs settings carry over, but the colors are BelfrySCAD's own. Solarized and Tomorrow / Tomorrow Night use their authors' original palettes. (BelfrySCAD 1.70 recolored every theme; Cornfield's default object color is now a muted gold.)

BeforeDawn · ClearSky · **Cornfield** · Daylight Gem · DeepOcean · Metallic · Nature · Nocturnal Gem · Solarized · Starnight · Sunset · Tomorrow · Tomorrow Night

Each theme is four colors:

| Field | What it colors |
|---|---|
| **Background** | The viewport background |
| **Object** | Geometry with no explicit `color()` |
| **Axes** | The negative axis lines, ticks and tick labels. Positive X/Y/Z stay red/green/blue |
| **Vertex** | Unselected vertex markers in [data viewers](Data-Viewers) |

Theme changes take effect on the next repaint — no re-render needed.

A model's own `color()` calls always win over the theme.

### Managing themes

![The color theme manager](images/color-theme-manager.png)

The Color theme dropdown ends with **Manage Color Themes…**, which opens a manager: a theme list on the left, a **live 3D preview** on the right, and New / Copy / Edit / Delete / Import / Export below.

- The preview is a real rendered viewport, not a swatch mockup — an octahedron with vertex markers, so you can see all four colors doing their actual jobs.
- Selecting a theme in the list applies it to the **whole app** immediately, so you can browse themes against your real model.
- Built-ins are marked `(built-in)` and can't be edited or deleted. **Copy** one to start from it.
- Import/Export handle one theme at a time as JSON:

```json
{
  "name": "My Theme",
  "background": [0.1, 0.1, 0.12, 1.0],
  "object": [0.9, 0.85, 0.1, 1.0],
  "axes": [0.5, 0.5, 0.5, 1.0],
  "unselected_vertex": [0.0, 0.9, 0.9, 1.0]
}
```

Custom themes are stored in your preferences, not in a file you have to manage.

---

## AI tab

See [AI Chat](AI-Chat#setting-up-a-provider) for the full picture. In brief:

| Setting | |
|---|---|
| Service | Claude, ChatGPT, Gemma/Gemini, Kimi, Ollama, GitHub Copilot, Custom |
| Base URL | Per service — hidden for Copilot, which has no endpoint of its own |
| Model | Editable combo with a **Fetch** button |
| API key | Per service — stored in the **OS keychain**, never in the settings file. Absent for Ollama and Copilot, which never use one |
| Claude CLI / Copilot CLI | Where to find that CLI, when it isn't on `PATH`. Shown only for those two services |
| Test | Sends one tiny request with these settings and says how it went |

Under **Service**, each service shows step-by-step instructions for getting it working. The tab scrolls when they push the fields past the bottom of the dialog.

Everything is stored per service, so several can be configured at once and switching keeps each one's key. The rows shown follow the service — a field that could not do anything for the selected one is hidden rather than left inert.

---

## Keyboard tab

Every command and its shortcut: everything in the menus (listed by menu path, such as `Edit > Toggle Comment`), the toolbar's Debug and Animate, and the debugger's keys. A search box filters by command or by key.

- **Double-click a row** (or select it and press Return), then press the new key in the Shortcut cell. The first key you press is the shortcut. **Delete** or **Backspace** removes it; **Escape**, or a click elsewhere, leaves it as it was.
- Tab and ⇧Tab can be entered as keys, so Indent can be given Tab back after you move it.
- If another command already has that key, you are asked before it moves. The other command is left with no shortcut; restoring the first command's default later gives the second its own default back, if that is free.
- **Restore Default** puts the selected command back; **Restore All Defaults** puts back every one. Changed rows are shown in bold, with the default in the tooltip.
- **Standard shortcuts are fixed**: New, Open, Close, Save, Save As, Quit, Undo, Redo, Cut, Copy, Paste, Select All, Find, Preferences, Minimize, and next/previous tab are grayed out. They can't be changed, and their keys can't be given to another command.

Changes apply at once to every open window, like the rest of Preferences, and tooltips that name a key follow it.

**Tab and ⇧Tab in the editor follow Edit ▸ Indent and Undent.** While those are still their keys, Tab and ⇧Tab behave as described in [Code Editor](Code-Editor#indentation). Give Indent another key and Tab only types; give Undent another key and ⇧Tab does nothing. Give Tab or ⇧Tab to some other command and it runs that command in the editor too.

---

## What else persists

Saved automatically, without a preferences entry:

- Window geometry, dock positions, floating state, and which panes are visible
- Word Wrap
- **Design ▸ Automatic Reload and Preview** and **Design ▸ Preview After Drag**
- The files open at the last quit, for **Reopen the files that were open when BelfrySCAD last quit** — recorded at every quit, so turning the option on picks up the session just ended
- The folder each design was last exported to, and the last export format
- Perspective / orthographic
- Stereo on/off
- Recent Files (stale entries pruned automatically)
- Customizer presets — in a `<file>.json` sidecar next to each `.scad` file, not in preferences

**Spin is deliberately not saved.** The app always starts with it off.

### Resetting the panel layout

**View ▸ Reset Panel Layout** puts every dock back where it started — right area, default tab grouping, default visibility.

It applies **immediately**, not on the next launch. That matters: the layout is saved again when you quit, so a reset that only cleared the saved copy would be overwritten on the way out and appear to have done nothing.

---

## Where preferences live

`QSettings` under the `BelfrySCAD` organization:

| Platform | |
|---|---|
| macOS | `~/Library/Preferences/com.belfryscad.BelfrySCAD.plist` |
| Windows | The registry, under `HKEY_CURRENT_USER\Software\BelfrySCAD` |
| Linux | `~/.config/BelfrySCAD/BelfrySCAD.conf` |

API keys are **not** here — they're in the OS keychain (Keychain on macOS, Credential Manager on Windows, Secret Service on Linux).
