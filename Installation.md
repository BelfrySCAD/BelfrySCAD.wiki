# Installation

BelfrySCAD requires **Python 3.12 or newer** and a GPU/driver supporting OpenGL 3.3 core profile.

The prebuilt downloads bring their own Python: 3.14 in the Windows installers and the Flatpaks, 3.12 in the AppImage.

---

## Prebuilt downloads

Attached to every [release](https://github.com/BelfrySCAD/BelfrySCAD/releases/latest):

| | |
|---|---|
| **Windows** | `BelfrySCAD-<version>-x86_64.msi` or `BelfrySCAD-<version>-arm64.msi` |
| **Linux** | `BelfrySCAD-<version>-x86_64.AppImage`, or `BelfrySCAD-<version>-x86_64.flatpak` / `BelfrySCAD-<version>-aarch64.flatpak` |
| **macOS** | No installer, since it can't be signed yet — [build the app yourself](#a-macos-app-of-your-own) or run from source, below |

The AppImage is x86_64 only: on Linux ARM, use the aarch64 Flatpak.

BelfrySCAD is also published to [PyPI](https://pypi.org/project/belfryscad/), so
`pip install belfryscad` (Python 3.12+) installs it without a clone.

### AppImage

```bash
chmod +x BelfrySCAD-*-x86_64.AppImage
./BelfrySCAD-*-x86_64.AppImage
```

No install, no sandbox, and it can be put on `PATH` — which keeps
`belfryscad --docsgen` and friends usable straight from a Makefile.

### Flatpak

```bash
flatpak install --user BelfrySCAD-*.flatpak
flatpak run com.belfrydw.belfryscad
```

Smaller than the AppImage, brings its own runtime (so it does not care how old
the distribution's glibc is), and updates cleanly over an older bundle.

**It is sandboxed**, so it asks for what this app actually needs: your home
directory — a script saying `import("../parts/x.stl")` names a path no file
dialog ever chose — the GPU, and your OpenSCAD libraries folder. It runs
natively on Wayland, falling back to X11 where there is no Wayland session.

Not on Flathub; the bundle from the release page is the way to get it.

---

## From source

### With `uv` (recommended)

```bash
git clone https://github.com/BelfrySCAD/BelfrySCAD.git
cd BelfrySCAD
uv sync
uv run belfryscad
```

### With `pip`

```bash
git clone https://github.com/BelfrySCAD/BelfrySCAD.git
cd BelfrySCAD
python3 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -e .
belfryscad
```

Opening a file directly:

```bash
belfryscad model.scad
belfryscad a.scad b.scad c.scad     # one tab each
```

If BelfrySCAD is already running, a second launch with a file — which is what double-clicking one in a file manager is — hands the file to the running instance as a new tab instead of opening another window. On Linux this goes over the session D-Bus, the way Linux desktop applications do it; on Windows and macOS, over a local connection. Untick **A file opened from the desktop goes to the running BelfrySCAD as a new tab** in [Preferences ▸ Editor](Preferences#editor-tab) to give every file its own BelfrySCAD.

---

## Dependencies

Everything installs automatically. For reference:

| Package | Role |
|---|---|
| `PySide6-Essentials` | Qt UI |
| `openscad_cpp_evaluator` | Parser and evaluator (C++ extension) |
| `manifold3d` | CSG kernel |
| `moderngl` | GPU rendering |
| `numpy` | Mesh arrays |
| `keyring` | OS keychain storage for AI API keys |
| `setproctitle`, `certifi` | Process naming, TLS roots |
| `PyYAML` | Reading `.openscad_mdimggen_rc` for `--mdimggen` |

PNG heightmaps for `surface()` and `.dxf` files for `import()` are read by the evaluator itself; nothing extra needs installing.

---

## Building installers

BelfrySCAD packages with [Briefcase](https://briefcase.readthedocs.io/).

```bash
# macOS (.dmg)
uv run briefcase create macOS app
uv run briefcase build macOS app
uv run briefcase package macOS app --adhoc-sign

# Windows (.msi)
uv run briefcase create windows app
uv run briefcase build windows app
uv run briefcase package windows app

# Linux (.AppImage)
uv run briefcase create linux appimage
uv run briefcase build linux appimage
uv run briefcase package linux appimage

# Linux (.flatpak) -- needs flatpak and flatpak-builder, plus the runtime:
#   flatpak install flathub org.freedesktop.Platform//26.08 org.freedesktop.Sdk//26.08
uv run briefcase create linux flatpak
uv run briefcase build linux flatpak
uv run briefcase package linux flatpak
```

The macOS bundle registers `.scad` as a document type, so double-clicking a `.scad` file in Finder opens it in BelfrySCAD.

### A macOS app of your own

Releases include no macOS app, because it can't be signed yet. From a
clone, the first two steps above build one, ad-hoc signed for your own Mac:

```bash
uv run briefcase create macOS app
uv run briefcase build macOS app
```

The first `create` downloads every dependency (PySide6 alone is ~440 MB), so
it takes a few minutes. The result is `build/belfryscad/macos/app/BelfrySCAD.app`.
Drag it to Applications, or run it in place. Run from a terminal, its output
(echo, warnings, errors) stays in the terminal:

```bash
build/belfryscad/macos/app/BelfrySCAD.app/Contents/MacOS/BelfrySCAD
```

The first launch after a build pauses for a while as macOS checks the bundle.

**To update it after pulling a newer version, rebuild from scratch:**

```bash
rm -rf build/belfryscad/macos/app
uv run briefcase create macOS app
uv run briefcase build macOS app
```

A plain `briefcase update` refreshes only BelfrySCAD's own code. The
dependencies stay at the versions first installed (`-r` updates those), and
the app's `Info.plist` keeps the old version number and minimum macOS
version, since only `create` writes it.

---

## Running the tests

```bash
uv run pytest
```

---

## Where things live

| | Path |
|---|---|
| OpenSCAD libraries | macOS: `~/Documents/OpenSCAD/libraries`<br>Windows: `OpenSCAD\libraries` in your Documents folder, wherever Windows keeps it (OneDrive may move it)<br>Linux: `~/.local/share/OpenSCAD/libraries` |
| Preferences | `QSettings` under the `BelfrySCAD` organization (macOS: `~/Library/Preferences`, Windows: registry, Linux: `~/.config`) |
| AI API keys | The OS keychain — never in the settings file |
| Library thumbnails cache | `~/.cache/BelfrySCAD/thumbnails` |

The library path is the same one OpenSCAD itself uses, so an existing OpenSCAD installation's libraries are picked up with no extra work.

---

## Troubleshooting a fresh install

**A black viewport.** The OpenGL 3.3 core context failed to initialize. On a remote desktop or a VM, check that hardware acceleration is enabled.

**No fonts available to `text()`.** BelfrySCAD ships a default font; system fonts are resolved by name where the platform provides them.

See [Troubleshooting](Troubleshooting) for more.
