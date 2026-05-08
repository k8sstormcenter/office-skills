# host-cards

Single-image deliverables that announce a host (or speaker) and credit a
sponsor on top of the event background. Use case: digital signage, social
post, slide-deck title card.

## Build

```
./make-host-card.sh -p ../headshots/PERSON.jpg -n "Person Name" -s ../logos/SPONSOR.svg -o OUT.png
```

### Required flags

| Flag | Meaning |
| --- | --- |
| `-p PIC`  | Path to profile picture (any size; cropped to circle) |
| `-n NAME` | Host name |
| `-s LOGO` | Sponsor logo (SVG or PNG) |

### Optional

| Flag | Default | Meaning |
| --- | --- | --- |
| `-t TITLE`   | _(none)_ | Sub-line under the name (role/affiliation) |
| `-o OUT`     | `host-card.png` | Output path |
| `-b BG`      | `../backgrounds/securitynative-muc.png` | Background image |
| `-W WIDTH`   | `1920` | Canvas width |
| `-H HEIGHT`  | `1080` | Canvas height (use `1080` for 16:9, `1754` for A4 portrait) |
| `-f FONT`    | `Barlow` | Fontconfig font name (CNCF primary typeface) |
| `-c COLOUR`  | `black` | Text fill colour |
| `-l "HOSTED BY"`     | `HOSTED BY`     | Top label |
| `-L "SPONSORED BY"`  | `SPONSORED BY`  | Bottom label |

## Example

```
./make-host-card.sh -p ../headshots/steffenkelch.jpeg -n "Steffen Kelch" -s ../logos/sap.svg -o steffen-host-card.png
```

Run from the `host-cards/` directory. Produces `steffen-host-card.png` —
1920×1080, Steffen's circular crop on the SecurityNative background, SAP
logo as sponsor credit on the left, vertically centred between the top
logo strip and the bottom-1/4 banner of the background.

## Layout

The script assumes a background with a logo strip at the top and a banner
across the bottom quarter (the SecurityNative MUC layout). It places:

- `HOSTED BY` + circular profile pic + name → centred in the middle band
- `SPONSORED BY` + sponsor logo → left side, vertically centred in the
  middle band

If you swap in a different background, you may want to tweak the
`-geometry` offsets in the script.

## Requirements

- ImageMagick (`convert`)
- `rsvg-convert` (recommended for clean SVG rendering); falls back to IM's
  SVG handling if missing.
- A font installed via fontconfig matching the `-f` value (default
  `Barlow` — the CNCF primary typeface). Install via Google Fonts or
  `apt install fonts-barlow` on Debian/Ubuntu. Override with `-f Inter`
  etc. if you want a different typeface.
