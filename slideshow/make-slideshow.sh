#!/usr/bin/env bash
# make-slideshow — build a crossfade MP4 from a sequence of images.
#
# Wraps ffmpeg's xfade filter so you don't have to hand-write the filter graph.
# Each image is held for N seconds, then crossfades into the next.
#
# Usage:
#   make-slideshow.sh [-d "d1,d2,..."] [-x XFADE] [-r FPS] [-s WxH] [-b "#hex"] OUT.mp4 IMG [IMG ...]
#
# Options:
#   -d "5,4,10,4"   Per-image durations in seconds (default: 4s each).
#                   Count must match the number of images.
#   -x SEC          Crossfade duration in seconds (default 1.0).
#   -r FPS          Output framerate (default 30).
#   -s WxH          Scale+pad every frame to this resolution, preserving aspect.
#                   Letterboxes/pillarboxes with -b background colour. Skip if
#                   all your inputs are already the same size.
#   -b "#400049"    Pad colour when -s is used (default brand purple).
#
# Examples:
#   ./make-slideshow.sh out.mp4 frames/*.png
#   ./make-slideshow.sh -d "5,4,10,4" -s 1240x1754 out.mp4 a.png b.png c.png d.png
#   ./make-slideshow.sh -d "5,4,4,10,4,4,4" -x 1.0 -s 1920x1080 out.mp4 scene*.png
#
# Total video duration = sum(durations) - (N-1) * xfade
#
# Requirements: ffmpeg (with libx264), awk. No Docker required.

set -euo pipefail

DUR_DEFAULT=4
XFADE=1.0
FPS=30
SIZE=""
BG="#400049"

usage() {
  sed -n '2,30p' "$0" | sed 's/^# \{0,1\}//'
}

DURS=""
while getopts "d:x:r:s:b:h" opt; do
  case "$opt" in
    d) DURS="$OPTARG" ;;
    x) XFADE="$OPTARG" ;;
    r) FPS="$OPTARG" ;;
    s) SIZE="$OPTARG" ;;
    b) BG="$OPTARG" ;;
    h) usage; exit 0 ;;
    *) usage >&2; exit 1 ;;
  esac
done
shift $((OPTIND - 1))

if [ $# -lt 2 ]; then
  usage >&2
  exit 1
fi

OUT="$1"; shift
IMGS=("$@")
N=${#IMGS[@]}

# Per-image durations
if [ -n "$DURS" ]; then
  IFS=',' read -ra DARR <<< "$DURS"
  if [ "${#DARR[@]}" -ne "$N" ]; then
    echo "error: -d listed ${#DARR[@]} values but $N images given" >&2
    exit 1
  fi
else
  DARR=()
  for ((i=0; i<N; i++)); do DARR+=("$DUR_DEFAULT"); done
fi

# ffmpeg inputs (one -loop -t -i triple per image)
INPUTS=()
for i in "${!IMGS[@]}"; do
  INPUTS+=(-loop 1 -t "${DARR[$i]}" -i "${IMGS[$i]}")
done

# Per-input prep: optional scale+pad, always setsar=1 (xfade requires matching SAR)
PREP=""
SRC=()
for i in "${!IMGS[@]}"; do
  L="[s${i}]"
  if [ -n "$SIZE" ]; then
    W=${SIZE%x*}; H=${SIZE#*x}
    PREP+="[${i}:v]scale=${W}:${H}:force_original_aspect_ratio=decrease,pad=${W}:${H}:(ow-iw)/2:(oh-ih)/2:${BG},setsar=1${L};"
  else
    PREP+="[${i}:v]setsar=1${L};"
  fi
  SRC+=("$L")
done

# Crossfade chain
if [ "$N" -eq 1 ]; then
  CHAIN="${SRC[0]}null[v]"
else
  CHAIN=""
  LAST="${SRC[0]}"
  OFFSET=0
  for ((i=1; i<N; i++)); do
    OFFSET=$(awk "BEGIN { printf \"%.3f\", $OFFSET + ${DARR[$((i-1))]} - $XFADE }")
    if [ "$i" -eq "$((N-1))" ]; then OL="[v]"; else OL="[v${i}]"; fi
    CHAIN+="${LAST}${SRC[$i]}xfade=transition=fade:duration=${XFADE}:offset=${OFFSET}${OL};"
    LAST="$OL"
  done
  CHAIN="${CHAIN%;}"
fi

FILTER="${PREP}${CHAIN}"

ffmpeg -y "${INPUTS[@]}" \
  -filter_complex "$FILTER" \
  -map "[v]" \
  -r "$FPS" \
  -pix_fmt yuv420p \
  -c:v libx264 -preset medium -crf 20 \
  "$OUT"

echo "Wrote $OUT"
