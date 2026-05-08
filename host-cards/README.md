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
| `-f FONT`    | `Inter` | Fontconfig font name |
| `-c COLOUR`  | `black` | Text fill colour |
| `-l "HOSTED BY"`     | `HOSTED BY`     | Top label |
| `-L "SPONSORED BY"`  | `SPONSORED BY`  | Bottom label |

## Example

```
./make-host-card.sh -p ../headshots/steffenkelch.jpeg -n "Steffen Kelch" -s ../logos/sap.svg -o steffen-host-card.png
```

Run from the `host-cards/` directory. Produces `steffen-host-card.png` —
1920×1080, Steffen's circular crop on the SecurityNative background, SAP
logo as sponsor credit at the bottom.

## Requirements

- ImageMagick (`convert`)
- `rsvg-convert` (recommended for clean SVG rendering); falls back to IM's
  SVG handling if missing.
- A font installed via fontconfig matching the `-f` value (default
  `Inter`).
