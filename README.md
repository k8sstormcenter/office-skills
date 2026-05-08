# office-skills

Templates and small tools for producing branded talk, panel and event
materials. Default branding is the SecurityNative event slot; CNCF section
is a scaffold for users to drop in their own assets.

## Layout

| Path | What it is |
| --- | --- |
| `backgrounds/` | Slide / signage background images |
| `logos/`      | Sponsor and partner logos (SVG preferred) |
| `headshots/`  | Profile pictures of organisers / hosts / panelists |
| `slides/`     | LaTeX (Beamer) slide template |
| `slideshow/`  | `make-slideshow.sh` — crossfade MP4 from a folder of frames |
| `host-cards/` | `make-host-card.sh` — 16:9 host announcement PNG |

## Quick starts

### Branded slides

```bash
cd slides/
pdflatex -interaction=nonstopmode beamer-securitynative.tex
```

Produces `beamer-securitynative.pdf` with the SecurityNative background applied
to every slide.

### Crossfade MP4 from PNGs

```bash
slideshow/make-slideshow.sh -d "5,4,4,10,4" -s 1240x1754 out.mp4 frames/*.png
```

Builds a portrait A4 video with the durations you give per frame and 1 s
crossfades. See `slideshow/README.md` for all flags.

### Host announcement card

```bash
cd host-cards/
./make-host-card.sh -p ../headshots/PERSON.jpg -n "Person Name" \
                    -s ../logos/SPONSOR.svg -o out.png
```

16:9 PNG with a circular profile pic, host name, and sponsor logo on the
event background. See `host-cards/README.md` for all flags.

## Brand assets

- `backgrounds/securitynative-muc.png` — 1920×1080 SecurityNative Munich
  background.
- CNCF logos and the various project marks are not redistributed here; drop
  your own copies (per the CNCF brand guidelines) into a sibling folder
  before building.

## Licensing

Code: Apache License 2.0 — see [LICENSE](LICENSE). Also available under
GPL v2 on request (dual-licensable).

The bundled background image belongs to its event organisers and is included
here for use in materials produced for that event. Don't reuse it for
unrelated work.

## Status

Early scaffold. Add new tools as folders next to `slides/` and `slideshow/`,
each with its own `README.md`.
