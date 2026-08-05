# Animation

BelfrySCAD implements OpenSCAD's `$t` animation. Open the pane with **F7** or **View ▸ Show Animate**.

---

## How it works

`$t` is a [special variable](Language-Special-Variables#animation-t) that runs from `0` toward `1` over one cycle. Your script reads it and positions things accordingly. Each frame is a full re-render with a different `$t`.

```openscad
// A spinning part
rotate([0, 0, $t * 360]) my_part();

// A piston
translate([0, 0, 20 * sin($t * 360)]) piston();

// An exploded view that assembles and comes apart
d = 40 * (1 - abs(2*$t - 1));
translate([0,0,  d]) lid();
              body();
translate([0,0, -d]) base();
```

`$t = step / steps` for `step` in `0 … steps−1`, so the cycle reaches `1 − 1/steps` and **never `1`**. That's what keeps `rotate([0,0,$t*360])` from hitching as it wraps — frame 0 and frame `steps` would otherwise be identical.

---

## The pane

| Field | |
|---|---|
| **Time** | The current `$t`. Type a value to jump to the nearest step |
| **FPS** | Playback rate, 1–1000 |
| **Steps** | Frames in one cycle, 1–1,000,000 |

Tab and ⇧Tab move between the three fields; Enter confirms.

**Transport**: a large play/pause button, plus First · Previous · Play · Pause · Next · Last. Any transport action other than Play pauses first.

---

## Exporting frames

Tick **Dump Pictures** before pressing Play. You'll be asked once per tab for a destination folder, then each frame of one full cycle is written as `frameNNNN.png`. Playback pauses automatically after the last frame instead of looping.

Turn them into a video with ffmpeg:

```bash
ffmpeg -framerate 30 -i frame%04d.png -c:v libx264 -pix_fmt yuv420p out.mp4
ffmpeg -framerate 30 -i frame%04d.png -vf "scale=640:-1" out.gif
```

### From the command line

Headless, without opening a window:

```bash
belfryscad -o frame.png --animate 60 model.scad
belfryscad -o out.stl  --animate 24 --animate_dir ./frames model.scad
```

Frames are named `{stem}{00000…N-1}{ext}`. See [Command Line](Command-Line).

---

## Notes

- **The camera stays put during playback.** Unlike a normal render, frames don't auto-fit to the model's bounding box — otherwise the camera would lurch every time the model's extents changed. Frame your shot first, then press Play.
- Animation re-renders **whichever file tab is currently visible**.
- A slow model means slow playback: each frame is a full CSG render. Drop `$fn`, or reduce Steps, while you get the motion right.
- At rest (not playing), `$t` is `0`.
- Frames that don't depend on `$t` are cache hits, so the parts of your model that don't move cost nothing to re-render.
