# Preferences

**Edit ▸ Preferences…** (⌘, — in the application menu on macOS).

The dialog is **non-modal** and has no OK/Cancel — only **Close**. Every control saves and applies **immediately**, to every open tab and viewport, so you can leave it open and adjust things while looking at the result.

It has four tabs: **Viewport** (selected when it opens), **Editor**, **Render** and **AI**.

---

## Editor tab

![The Editor tab](images/preferences-editor.png)

| Setting | Default | |
|---|---|---|
| Font family | `Menlo` | Any monospaced font |
| Font size | `13` | Also ⌘+ / ⌘− in the editor |
| Indent size | `4` | Applies to Tab, auto-indent and indent guides |
| Show column guides | on | The faint vertical lines |
| Column guide column(s) | `80` | One column, or several separated by commas — `67, 100` draws both |
| Down arrow at the last line adds a new line | off | Off stops at the end of the file, as other editors do. ⇧Down stops there either way |
| Highlight the current line | on | |
| A file opened from the desktop goes to the running BelfrySCAD as a new tab | on | Off gives each file its own window. Read once at launch |
| Check for a new release when BelfrySCAD starts | on | **Help ▸ Check for Updates…** works either way |
| Show the Welcome window when BelfrySCAD starts without a file | on | **Help ▸ Welcome Screen…** reopens it |
| Coverage overlay also tints covered spans green | on | Off marks only what never ran (red). See [Testing and Coverage](Testing-and-Coverage#the-coverage-overlay) |

Word Wrap lives in the **Edit** menu, not here — it's a per-window toggle.

Export options are not here either: they are asked when you export, for the format you chose. See [Exporting](Exporting#export-options).

---

## Viewport tab

| Setting | Default | |
|---|---|---|
| Stereo mode | Cross-eyed Stereo | What **View ▸ Stereo** turns on: Cross-eyed Stereo, Wall-eyed Stereo, Grayscale Anaglyph or Color Anaglyph |
| Eye separation (IPD) | `65.0` mm | Your interpupillary distance |
| Screen distance | `600.0` mm | Eye-to-screen distance |
| Stereo depth scale | `0.75` | Comfort trim |
| Color theme | `Cornfield` | See below |
| Faces cut by `difference()` keep the colour of the object they were cut from | off | Off paints a cut face with the *cutting* object's colour, or green when it has none, as OpenSCAD does. Toggling it re-renders the current design |

The stereo settings only matter with **View ▸ Stereo** enabled. Eye separation is computed from your actual physical measurements and your monitor's DPI, rather than a fixed percentage — so the depth reads correctly at your real seating position.

**Stereo depth scale** trims the geometrically exact separation, which can exceed comfortable disparity for objects near the camera. Lower it if stereo makes your eyes work.

---

## Render tab

| Setting | Default | |
|---|---|---|
| Render a file when it is opened | on | Off opens a file without rendering it, so a file that hangs the renderer, or floods the Console, can still be opened and fixed. Press **F6** to render |
| Stop rendering after | Never | Stop a render once it has produced this many warnings; nothing is drawn for a render stopped this way |

---

## Color themes

13 built-in themes. They share their names with OpenSCAD's colour schemes, so `--colorscheme` and docs settings carry over, but the colours are BelfrySCAD's own. Solarized and Tomorrow / Tomorrow Night use their authors' original palettes. (BelfrySCAD 1.70 recoloured every theme; Cornfield's default object colour is now a muted gold.)

BeforeDawn · ClearSky · **Cornfield** · Daylight Gem · DeepOcean · Metallic · Nature · Nocturnal Gem · Solarized · Starnight · Sunset · Tomorrow · Tomorrow Night

Each theme is four colours:

| Field | What it colours |
|---|---|
| **Background** | The viewport background |
| **Object** | Geometry with no explicit `color()` |
| **Axes** | The negative axis lines, ticks and tick labels. Positive X/Y/Z stay red/green/blue |
| **Vertex** | Unselected vertex markers in [data viewers](Data-Viewers) |

Theme changes take effect on the next repaint — no re-render needed.

A model's own `color()` calls always win over the theme.

### Managing themes

![The colour theme manager](images/color-theme-manager.png)

The Color theme dropdown ends with **Manage Color Themes…**, which opens a manager: a theme list on the left, a **live 3D preview** on the right, and New / Copy / Edit / Delete / Import / Export below.

- The preview is a real rendered viewport, not a swatch mockup — an octahedron with vertex markers, so you can see all four colours doing their actual jobs.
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

## What else persists

Saved automatically, without a preferences entry:

- Window geometry, dock positions, floating state, and which panes are visible
- Word Wrap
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

`QSettings` under the `BelfrySCAD` organisation:

| Platform | |
|---|---|
| macOS | `~/Library/Preferences/com.belfryscad.BelfrySCAD.plist` |
| Windows | The registry, under `HKEY_CURRENT_USER\Software\BelfrySCAD` |
| Linux | `~/.config/BelfrySCAD/BelfrySCAD.conf` |

API keys are **not** here — they're in the OS keychain (Keychain on macOS, Credential Manager on Windows, Secret Service on Linux).
