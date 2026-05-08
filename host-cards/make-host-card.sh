#!/usr/bin/env bash
# make-host-card.sh — compose a 16:9 (or A4-portrait) host-card PNG with
# profile pic + sponsor logo on top of an event background.
#
# Usage:
#   ./make-host-card.sh -p PROFILE.jpg -n "Host Name" -s SPONSOR.svg -o OUT.png
#   ./make-host-card.sh -p ../headshots/steffen-kelch.jpg -n "Steffen Kelch" \
#                       -t "Host" -s ../logos/sap.svg -o steffen-host-card.png
#
# See host-cards/README.md for all flags.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

OUT="host-card.png"
BG="$REPO_ROOT/backgrounds/securitynative-muc.png"
PROFILE=""
NAME=""
TITLE=""
SPONSOR=""
SPONSOR_LABEL="SPONSORED BY"
HOST_LABEL="HOSTED BY"
W=1920
H=1080
FONT="Inter-Black"
TEXT_COLOR="#0089FF"   # SecurityNative blue, sampled from the logo

usage() {
  sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'
}

while getopts "p:n:t:s:o:b:W:H:f:c:l:L:h" opt; do
  case "$opt" in
    p) PROFILE="$OPTARG" ;;
    n) NAME="$OPTARG" ;;
    t) TITLE="$OPTARG" ;;
    s) SPONSOR="$OPTARG" ;;
    o) OUT="$OPTARG" ;;
    b) BG="$OPTARG" ;;
    W) W="$OPTARG" ;;
    H) H="$OPTARG" ;;
    f) FONT="$OPTARG" ;;
    c) TEXT_COLOR="$OPTARG" ;;
    l) HOST_LABEL="$OPTARG" ;;
    L) SPONSOR_LABEL="$OPTARG" ;;
    h) usage; exit 0 ;;
    *) usage >&2; exit 1 ;;
  esac
done

if [ -z "$PROFILE" ] || [ -z "$NAME" ] || [ -z "$SPONSOR" ]; then
  echo "error: -p (profile pic), -n (name), -s (sponsor logo) are required" >&2
  usage >&2
  exit 1
fi

for f in "$PROFILE" "$SPONSOR" "$BG"; do
  if [ ! -f "$f" ]; then
    echo "error: file not found: $f" >&2
    exit 1
  fi
done

if ! command -v convert >/dev/null 2>&1; then
  echo "error: ImageMagick 'convert' not on PATH — install imagemagick" >&2
  exit 1
fi

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

# 1. Profile pic → circular crop
DIAM=480
PROF_PNG="$TMPDIR/profile.png"
convert "$PROFILE" \
  -resize "${DIAM}x${DIAM}^" -gravity center -extent "${DIAM}x${DIAM}" \
  \( +clone -threshold 100% -fill white \
     -draw "circle $((DIAM/2)),$((DIAM/2)) $((DIAM/2)),0" \) \
  -alpha off -compose CopyOpacity -composite \
  "$PROF_PNG"

# 2. Sponsor logo → ~100px tall PNG (preserves SVG sharpness via rsvg if avail)
SPONSOR_PNG="$TMPDIR/sponsor.png"
case "$SPONSOR" in
  *.svg|*.SVG)
    if command -v rsvg-convert >/dev/null 2>&1; then
      rsvg-convert -h 220 "$SPONSOR" -o "$SPONSOR_PNG"
    else
      convert -density 300 -background none "$SPONSOR" -resize x220 "$SPONSOR_PNG"
    fi
    ;;
  *)
    convert "$SPONSOR" -background none -resize x220 "$SPONSOR_PNG"
    ;;
esac

# 3. Compose: bg → profile circle → sponsor logo → text on top.
# All text rendered in UPPERCASE per the SecurityNative / CNCF visual style.
NAME_UC="${NAME^^}"
TITLE_UC="${TITLE^^}"
HOST_LABEL_UC="${HOST_LABEL^^}"
SPONSOR_LABEL_UC="${SPONSOR_LABEL^^}"

ANNOTATE_TITLE=()
if [ -n "$TITLE" ]; then
  ANNOTATE_TITLE=(-pointsize 36 -annotate +0+830 "$TITLE_UC")
fi

# Layout convention (1920×1080 SecurityNative-style background):
#   - bg has a top logo strip and a bottom-1/4 banner; keep content in the
#     middle band (~y=180..810).
#   - Profile pic + name + HOSTED BY: centred horizontally in middle band.
#   - Sponsor logo + SPONSORED BY: left side, vertically centred in middle
#     band, between the top logo and the bottom banner.
convert "$BG" -resize "${W}x${H}!" \
  "$PROF_PNG"    -gravity north     -geometry +0+200   -composite \
  "$SPONSOR_PNG" -gravity northwest -geometry +120+395 -composite \
  -font "$FONT" -fill "$TEXT_COLOR" \
  -gravity north \
  -pointsize 36 -annotate +0+140 "$HOST_LABEL_UC" \
  -pointsize 80 -annotate +0+710 "$NAME_UC" \
  "${ANNOTATE_TITLE[@]}" \
  -gravity northwest \
  -pointsize 28 -annotate +120+360 "$SPONSOR_LABEL_UC" \
  "$OUT"

echo "Wrote $OUT"
