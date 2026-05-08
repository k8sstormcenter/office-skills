# slideshow

`make-slideshow.sh` — crossfade MP4 from a sequence of images.

Wraps the ffmpeg `xfade` filter so you don't have to hand-write the filter
graph. Each image is held for N seconds, then crossfades into the next.

## Usage

```
make-slideshow.sh [-d DURATIONS] [-x XFADE] [-r FPS] [-s WxH] [-b "#hex"] OUT.mp4 IMG [IMG ...]
```

| Flag | Meaning | Default |
| --- | --- | --- |
| `-d "5,4,10,4"` | Per-image durations in seconds. Count must match images. | 4 s each |
| `-x SEC`        | Crossfade duration. | 1.0 |
| `-r FPS`        | Output framerate. | 30 |
| `-s WxH`        | Scale + pad every frame to this resolution, preserving aspect. Letterboxes / pillarboxes mismatched sources. | off |
| `-b "#hex"`     | Pad colour when `-s` is used. | `#400049` |

Total video duration = `sum(durations) - (N-1) * xfade`.

## Examples

```bash
# Equal-duration slideshow, native source resolution
./make-slideshow.sh out.mp4 frames/*.png

# A4 portrait digital-signage loop with one held frame
./make-slideshow.sh -d "5,4,4,10,4,4,4" -s 1240x1754 out.mp4 scene*.png

# Quick promo, half-second crossfades
./make-slideshow.sh -d "3,3,3,3" -x 0.5 promo.mp4 *.jpg
```

## Requirements

- `ffmpeg` with `libx264` and the `xfade` filter (any modern build)
- `awk` (for floating-point offset arithmetic)

No Docker required.
